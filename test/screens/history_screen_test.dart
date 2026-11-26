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

  late HydraDatabase db;
  late HydraController controller;

  setUp(() async {
    db = HydraDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    controller = HydraController(
      waterRepository: WaterRepository(db),
      settingsRepository: SettingsRepository(db),
      notificationClient: NoopNotificationClient(),
      clock: () => DateTime(2026, 11, 26, 11, 0),
    );
    await controller.initialize();
  });

  tearDown(() async {
    await db.close();
  });

  group('HistoryScreen', () {
    testWidgets('shows streaks, November 2026 calendar, and empty selected day', (tester) async {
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

      expect(find.text('Current streak'), findsOneWidget);
      expect(find.text('Longest ever'), findsOneWidget);
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('No logs for this day'), findsOneWidget);
    });

    testWidgets('displays logged entries when day is populated and switches days', (tester) async {
      await controller.addWater(
        2000,
        timestamp: DateTime(2026, 11, 25, 14, 0),
        note: 'Yesterday goal',
      );
      await controller.addWater(
        500,
        timestamp: DateTime(2026, 11, 26, 9, 0),
        note: 'Morning bottle',
      );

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

      expect(find.text('1 day'), findsNWidgets(2)); // current & longest streak
      expect(find.textContaining('Morning bottle'), findsOneWidget);

      await tester.tap(find.text('25').first);
      await tester.pump();

      expect(find.text('Yesterday'), findsOneWidget);
      expect(find.textContaining('Yesterday goal'), findsOneWidget);
    });
  });
}
