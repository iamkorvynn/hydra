import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/services/notification_service.dart';
import 'package:hydra/utils/reminder_calculator.dart';

void main() {
  group('NoopNotificationClient', () {
    test('records initialization, plan applications, and cancellations', () async {
      final client = NoopNotificationClient();
      await client.initialize();
      expect(client.initialized, isTrue);
      expect(await client.requestPermissions(), isTrue);

      final plan = ReminderCalculator.computePlan(
        settings: const HydraSettings(),
      );
      await client.applyPlan(plan);
      expect(client.applyCount, 1);
      expect(client.lastPlan, same(plan));

      await client.cancelAll();
      expect(client.cancelCount, 1);
    });
  });
}
