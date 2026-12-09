import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/staff/data/datasources/staff_api_datasource.dart';
import 'package:getlead_hq/features/staff/data/datasources/staff_sample_datasource.dart';
import 'package:getlead_hq/features/staff/data/repositories/staff_repository_impl.dart';
import 'package:getlead_hq/features/staff/domain/entities/leave_request_entity.dart';
import 'package:getlead_hq/features/staff/domain/usecases/cancel_leave_usecase.dart';
import 'package:getlead_hq/features/staff/presentation/widgets/leave_widgets.dart';

import 'staff_test_helpers.dart';

LeaveRequestEntity _request(LeaveStatus status) => LeaveRequestEntity(
  id: 1,
  leaveType: 'Casual Leave',
  leaveLabel: 'Casual Leave',
  fromDate: DateTime(2026, 12, 7),
  toDate: DateTime(2026, 12, 7),
  reason: 'Family functions',
  status: status,
);

/// Opens Staff -> Leave with one pending request (sample data).
Future<StaffTestProviders> _openLeaveWithPending(WidgetTester tester) async {
  final p = await pumpStaffPage(tester);
  await tester.runAsync(() => p.leave.load());
  await tester.runAsync(
    () => p.leave.applyLeave(
      leaveType: p.leave.balances.last.type,
      fromDate: DateTime(2026, 12, 7),
      toDate: DateTime(2026, 12, 7),
      reason: 'Family functions',
    ),
  );
  await tapStaffTab(tester, AppStrings.leave);
  await tester.scrollUntilVisible(
    find.text('Family functions'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  return p;
}

void main() {
  const storage = TokenStorage(FlutterSecureStorage());

  test('only a pending request can be cancelled', () {
    final useCase = CancelLeaveUseCase(StaffRepositoryImpl(StaffSampleDatasource(storage)));
    for (final status in [LeaveStatus.approved, LeaveStatus.rejected]) {
      expect(
        () => useCase(_request(status)),
        throwsA(
          isA<AppException>().having(
            (e) => e.message,
            'message',
            AppStrings.onlyPendingCanBeCancelled,
          ),
        ),
      );
    }
  });

  (Dio, List<RequestOptions>) dioReturning(Object? body, {int statusCode = 200}) {
    final requests = <RequestOptions>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final response = Response(requestOptions: options, data: body, statusCode: statusCode);
          if (statusCode >= 400) {
            handler.reject(
              DioException.badResponse(
                statusCode: statusCode,
                requestOptions: options,
                response: response,
              ),
            );
          } else {
            handler.resolve(response);
          }
        },
      ),
    );
    return (dio, requests);
  }

  test('live app: POSTs /leaves/{id}/cancel', () async {
    final (dio, requests) = dioReturning({'ok': true, 'message': 'Leave request cancelled'});

    await StaffApiDatasource(dio, fallback: StaffSampleDatasource(storage)).cancelLeave(158);

    expect(requests.single.method, 'POST');
    expect(requests.single.path, '/leaves/158/cancel');
  });

  test('live app: a refusal shows the server reason', () async {
    final (dio, _) = dioReturning({
      'ok': false,
      'error': 'Only pending requests can be cancelled',
    }, statusCode: 422);

    await expectLater(
      StaffApiDatasource(dio, fallback: StaffSampleDatasource(storage)).cancelLeave(158),
      throwsA(
        isA<AppException>().having(
          (e) => e.message,
          'message',
          'Only pending requests can be cancelled',
        ),
      ),
    );
  });

  testWidgets('Cancel on a card: only for pending requests', (tester) async {
    Future<void> pumpCard(LeaveStatus status) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LeaveRequestCard(request: _request(status), onCancel: () {}),
        ),
      ),
    );

    await pumpCard(LeaveStatus.pending);
    expect(find.text(AppStrings.cancel), findsOneWidget);
    await pumpCard(LeaveStatus.approved);
    expect(find.text(AppStrings.cancel), findsNothing);
    await pumpCard(LeaveStatus.rejected);
    expect(find.text(AppStrings.cancel), findsNothing);
  });

  testWidgets('popup like the web; Keep leaves the request', (tester) async {
    await _openLeaveWithPending(tester);

    await tester.tap(find.text(AppStrings.cancel));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.cancelLeaveTitle), findsOneWidget);
    expect(
      find.textContaining('Are you sure you want to cancel this', findRichText: true),
      findsOneWidget,
    );
    expect(find.text(AppStrings.keep), findsOneWidget);
    expect(find.text(AppStrings.cancelRequest), findsOneWidget);

    await tester.tap(find.text(AppStrings.keep));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.cancelLeaveTitle), findsNothing);
    expect(find.text('Family functions'), findsOneWidget);
  });

  testWidgets('Cancel Request removes it and shows "Leave request cancelled"', (tester) async {
    await _openLeaveWithPending(tester);

    await tester.tap(find.text(AppStrings.cancel));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.cancelRequest));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.leaveCancelled), findsOneWidget);
    expect(find.text('Family functions'), findsNothing);
  });
}
