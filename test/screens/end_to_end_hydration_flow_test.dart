import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/app.dart';
import 'package:hydra/services/database_helper.dart';
import 'package:hydra/services/hydra_controller.dart';
import 'package:hydra/services/notification_service.dart';
import 'package:hydra/services/settings_repository.dart';
import 'package:hydra/services/water_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  Future<void> pumpUntil(
    WidgetTester tester,
    bool Function() predicate,
  ) async {
    for (var i = 0; i < 60; i++) {
      if (predicate()) return;
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });
      await tester.pump();
    }
  }

  group('End-to-end Hydra flow', () {
    testWidgets('logs water on Dashboard and verifies updates in History and Patterns', (tester) async {
      late HydraDatabase db;
      late HydraController controller;
      await tester.runAsync(() async {
        db = HydraDatabase(
          databaseFactoryOverride: databaseFactoryFfi,
          databasePath: inMemoryDatabasePath,
        );
        controller = HydraController(
          waterRepository: WaterRepository(db),
          settingsRepository: SettingsRepository(db),
          notificationClient: NoopNotificationClient(),
          clock: () => DateTime(2026, 11, 26, 13, 0),
        );
        await controller.initialize();
      });

      await tester.pumpWidget(
        HydraApp(controller: controller, animateWave: false),
      );
      await tester.pump();

      // Scroll QuickAddBar comfortably above the bottom SnackBar area.
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -180),
      );
      await tester.pump();

      // Log 4 x 500 ml = 2,000 ml on Dashboard.
      for (var i = 1; i <= 4; i++) {
        await tester.tap(find.text('+500 ml'));
        await pumpUntil(tester, () => controller.todaySummary.totalMl == i * 500);
      }

      // Scroll back to top so the progress ring is visible.
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, 180),
      );
      await tester.pump();

      expect(find.text('Daily goal met!'), findsOneWidget);

      // Navigate to History and verify 1 day streak.
      await tester.tap(find.text('History'));
      await tester.pump();
      expect(find.text('1 day'), findsNWidgets(2));

      // Navigate to Patterns and verify 2,000 ml recorded.
      await tester.tap(find.text('Patterns'));
      await tester.pump();
      expect(find.text('2,000 ml'), findsWidgets);

      await tester.runAsync(() => db.close());
    });
  });
}
