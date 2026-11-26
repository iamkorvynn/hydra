import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/screens/history_screen.dart';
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

  group('HistoryScreen Jump to today shortcut', () {
    testWidgets('appears when selecting another day and returns selection to today', (tester) async {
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
          clock: () => DateTime(2026, 11, 26, 12),
        );
        await controller.initialize();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: controller,
              builder: (_, _) => HistoryScreen(controller: controller),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Jump to today'), findsNothing);

      await tester.ensureVisible(find.text('18').first);
      await tester.tap(find.text('18').first);
      await tester.pump();

      expect(find.text('Jump to today'), findsOneWidget);

      await tester.ensureVisible(find.text('Jump to today'));
      await tester.tap(find.text('Jump to today'));
      await tester.pump();

      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Jump to today'), findsNothing);

      await tester.runAsync(() => db.close());
    });
  });
}
