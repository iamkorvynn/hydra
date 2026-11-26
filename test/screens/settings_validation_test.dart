import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/screens/settings_screen.dart';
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

  group('SettingsScreen validation & inactivity nudge', () {
    testWidgets('validates out-of-range daily goal and keeps old goal unchanged', (tester) async {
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
          clock: () => DateTime(2026, 11, 26, 15),
        );
        await controller.initialize();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: controller,
              builder: (_, _) => SettingsScreen(controller: controller),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.enterText(find.byType(TextFormField).first, '200');
      await tester.tap(find.text('Save goal'));
      await tester.pump();

      expect(find.text('Goal must be 500–10000 ml'), findsOneWidget);
      expect(controller.settings.dailyGoalMl, 2000);

      await tester.runAsync(() => db.close());
    });
  });
}
