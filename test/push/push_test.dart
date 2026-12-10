import 'package:flutter_test/flutter_test.dart';
import 'package:getlead_hq/features/push/domain/push_message.dart';
import 'package:getlead_hq/features/push/domain/push_service.dart';
import 'package:getlead_hq/features/push/presentation/push_controller.dart';

class _FakeService implements PushService {
  bool fails = false;
  int starts = 0;
  int stops = 0;
  void Function(PushMessage)? open;

  @override
  Future<void> start({
    required void Function(PushMessage message) onOpen,
    required void Function(String token) onToken,
  }) async {
    starts++;
    if (fails) throw Exception('No Firebase');
    open = onOpen;
    onToken('sample-token');
  }

  @override
  Future<void> stop() async => stops++;
}

void main() {
  group('PushMessage', () {
    test('reads the text and where a tap should go', () {
      final m = PushMessage.fromData(
        title: 'New task',
        body: 'Prepare the demo',
        data: {'type': 'task_assigned', 'task_id': '42'},
      );
      expect(m.title, 'New task');
      expect(m.body, 'Prepare the demo');
      expect(m.target, PushTarget.tasks);
    });

    test('data-only messages carry their text in the data', () {
      final m = PushMessage.fromData(
        data: {'title': 'Leave approved', 'body': '2 days', 'type': 'leave'},
      );
      expect(m.title, 'Leave approved');
      expect(m.target, PushTarget.leave);
    });

    test('types are matched loosely; unknown opens nothing', () {
      expect(PushTarget.fromApi(' Daily_Report '), PushTarget.dailyReport);
      expect(PushTarget.fromApi('TASKS'), PushTarget.tasks);
      expect(PushTarget.fromApi('something_new'), PushTarget.none);
      expect(PushTarget.fromApi(null), PushTarget.none);
    });
  });

  group('PushController', () {
    test('a tapped notification opens its tab', () async {
      final service = _FakeService();
      final opened = <PushTarget>[];
      final controller = PushController(service, onOpen: opened.add);

      await controller.start();
      service.open!(PushMessage.fromData(data: {'type': 'daily_report'}));

      expect(opened, [PushTarget.dailyReport]);
    });

    test('starts once per session and stops (token deleted) at the end', () async {
      final service = _FakeService();
      final controller = PushController(service, onOpen: (_) {});

      await controller.start();
      await controller.start();
      expect(service.starts, 1);

      await controller.stop();
      expect(service.stops, 1);
    });

    test('without Firebase the app carries on (never throws)', () async {
      final service = _FakeService()..fails = true;
      final controller = PushController(service, onOpen: (_) {});

      await expectLater(controller.start(), completes);
      await controller.stop();
      expect(service.stops, 0); // never started, nothing to delete
    });
  });
}
