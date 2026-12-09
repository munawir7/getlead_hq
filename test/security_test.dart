import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/network/dio_client.dart';
import 'package:getlead_hq/core/network/safe_api_call.dart';
import 'package:getlead_hq/core/session/app_session.dart';
import 'package:getlead_hq/core/session/safe_change_notifier.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/auth/presentation/pages/login_page.dart';
import 'package:getlead_hq/features/home/presentation/pages/home_page.dart';
import 'package:getlead_hq/features/home/presentation/providers/home_provider.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_detail_entity.dart';
import 'package:getlead_hq/features/tasks/domain/entities/task_entity.dart';
import 'package:getlead_hq/features/tasks/domain/repositories/tasks_repository.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/add_comment_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/get_task_detail_usecase.dart';
import 'package:getlead_hq/features/tasks/domain/usecases/update_task_usecase.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/task_detail_provider.dart';
import 'package:getlead_hq/main.dart';
import 'package:provider/provider.dart';

DioException _error(int status, Object? body) {
  final options = RequestOptions(path: '/x');
  return DioException.badResponse(
    statusCode: status,
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );
}

TaskDetailEntity _task(int id) => TaskDetailEntity(
  task: TaskEntity(
    id: id,
    title: 'Task $id',
    description: '',
    priority: 'normal',
    status: TaskStatus.pending,
    dueDate: null,
    category: 'general',
    assigneeName: 'Test User',
    creatorName: 'Test User',
    createdAt: DateTime(2026),
  ),
  comments: const [],
  history: const [],
);

/// Answers each task id when its completer is completed (in any order).
class _SlowTasksRepository implements TasksRepository {
  final Map<int, Completer<TaskDetailEntity>> pending = {};

  @override
  Future<TaskDetailEntity> getTaskDetail(int id) => (pending[id] = Completer()).future;

  @override
  Future<void> addComment(int id, String comment) async {}

  @override
  Future<void> createTask(Map<String, dynamic> data) async {}

  @override
  Future<List<TaskEntity>> getTasks({int page = 1, int limit = 20, String? status}) async => [];

  @override
  Future<void> updateTask(int id, Map<String, dynamic> data) async {}
}

class _Notifier extends ChangeNotifier with SafeChangeNotifier {
  void ping() => notifyListeners();
}

void main() {
  group('server error messages', () {
    test('a short server reason is shown as it is', () {
      expect(mapDioException(_error(422, {'error': 'Admin only'})).message, 'Admin only');
    });

    test('a 5xx never shows the server text', () {
      final e = mapDioException(_error(500, {'message': 'SQLSTATE[42S22]: Column not found'}));
      expect(e.message, AppStrings.serverError);
    });

    test('technical or very long text is replaced by a general message', () {
      expect(
        mapDioException(
          _error(400, {'message': 'Call to undefined method in /var/www/app/Http/X.php'}),
        ).message,
        AppStrings.unknowError,
      );
      expect(mapDioException(_error(400, {'message': 'x' * 500})).message, AppStrings.unknowError);
      // HTML is never shown; a 404 gets its own clear sentence.
      expect(mapDioException(_error(404, '<html>Not found</html>')).message, AppStrings.notFound);
    });

    test('a parsing problem becomes a safe AppException', () {
      expect(
        safeApiCall<int>(() async => throw const FormatException('bad json')),
        throwsA(isA<AppException>().having((e) => e.message, 'message', AppStrings.unknowError)),
      );
    });
  });

  group('login token', () {
    Future<Map<String, dynamic>> headersFor(String url) async {
      FlutterSecureStorage.setMockInitialValues({'auth_token': 'test-token'});
      final dio = DioClient.create(
        const TokenStorage(FlutterSecureStorage()),
        onUnauthorized: () {},
      );
      late Map<String, dynamic> headers;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            headers = options.headers;
            handler.resolve(Response(requestOptions: options, statusCode: 200, data: {'ok': true}));
          },
        ),
      );
      await dio.get(url);
      return headers;
    }

    test('is sent to the Getlead HQ server', () async {
      expect((await headersFor('/tasks'))['Authorization'], 'Bearer test-token');
    });

    test('is never sent to another site or over plain HTTP', () async {
      expect((await headersFor('https://example.com/collect'))['Authorization'], isNull);
      expect((await headersFor('http://hq.getlead.co.uk/api/tasks'))['Authorization'], isNull);
    });
  });

  test('clearing the login removes token, name and role', () async {
    FlutterSecureStorage.setMockInitialValues({
      'auth_token': 'test-token',
      'staff_name': 'Test User',
      'staff_role': 'admin',
      'recent_mobile': '9000000000',
    });
    const storage = TokenStorage(FlutterSecureStorage());

    await storage.clearToken();

    expect(await storage.readToken(), isNull);
    expect(await storage.readStaffName(), isNull);
    expect(await storage.readStaffRole(), isNull);
  });

  test('a provider ignores updates after it is disposed', () {
    final notifier = _Notifier()..dispose();
    expect(notifier.ping, returnsNormally);
  });

  test('a late answer for another task never shows on the open task', () async {
    final repo = _SlowTasksRepository();
    final provider = TaskDetailProvider(
      GetTaskDetailUsecase(repo),
      UpdateTaskUsecase(repo),
      AddCommentUseCase(repo),
    );

    final first = provider.loadDetail(1);
    final second = provider.loadDetail(2);
    repo.pending[2]!.complete(_task(2));
    await second;
    repo.pending[1]!.complete(_task(1)); // task 1 answers last
    await first;

    expect(provider.detail?.task.id, 2);
  });

  testWidgets('ending the session throws away the previous user\'s data', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'auth_token': 'test-token',
      'staff_name': 'Test User',
      'staff_role': 'junior_flutter_developer',
    });

    await tester.pumpWidget(const MyApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(HomePage), findsOneWidget);

    final before = Provider.of<HomeProvider>(tester.element(find.byType(HomePage)), listen: false);
    expect(before.staffName, 'Test User');

    await const TokenStorage(FlutterSecureStorage()).clearToken();
    AppSession.end();
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
    final after = Provider.of<HomeProvider>(tester.element(find.byType(LoginPage)), listen: false);
    expect(identical(before, after), isFalse);
    expect(after.staffName, isEmpty);
  });
}
