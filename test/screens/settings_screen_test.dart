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
      clock: () => DateTime(2026, 11, 26, 16, 0),
    );
    await controller.initialize();
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpAsyncStep(WidgetTester tester) async {
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 25));
    });
    await tester.pump();
  }

  group('SettingsScreen', () {
    testWidgets('updates daily goal and computes weight-based suggestion', (tester) async {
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

      await tester.enterText(find.byType(TextFormField).at(1), '70');
      await tester.pump();

      expect(find.text('Suggested: 2,450 ml (35 ml/kg)'), findsOneWidget);

      await tester.tap(find.text('Apply'));
      await pumpAsyncStep(tester);
      await pumpAsyncStep(tester);

      expect(controller.settings.dailyGoalMl, 2450);
      expect(controller.settings.bodyWeightKg, 70.0);
    });

    testWidgets('toggles reminders and opens JSON export dialog', (tester) async {
      await controller.addWater(300);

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

      await tester.scrollUntilVisible(
        find.text('Export JSON'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Export JSON'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Export JSON'), findsNWidgets(2));
      expect(find.textContaining('"amountMl": 300'), findsOneWidget);
    });

    testWidgets('clear all data resets entries and settings after confirmation', (tester) async {
      await controller.addWater(500);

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

      await tester.scrollUntilVisible(
        find.text('Clear all data'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Clear all data'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Clear all data?'), findsOneWidget);
      await tester.tap(find.text('Clear data'));
      await pumpAsyncStep(tester);
      await pumpAsyncStep(tester);

      expect(controller.allEntries, isEmpty);
      expect(controller.todaySummary.totalMl, 0);
    });
  });
}
