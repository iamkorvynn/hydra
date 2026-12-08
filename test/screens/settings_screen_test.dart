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

  Future<({HydraDatabase db, HydraController controller})> createController(
    WidgetTester tester,
  ) async {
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
        clock: () => DateTime(2026, 11, 26, 16, 0),
      );
      await controller.initialize();
    });
    return (db: db, controller: controller);
  }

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

  group('SettingsScreen', () {
    testWidgets('updates daily goal and computes weight-based suggestion', (tester) async {
      final ctx = await createController(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: ctx.controller,
              builder: (_, _) => SettingsScreen(controller: ctx.controller),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.enterText(find.byType(TextFormField).at(1), '70');
      await tester.pump();

      expect(find.text('Suggested: 2,450 ml (35 ml/kg)'), findsOneWidget);

      await tester.tap(find.text('Apply'));
      await pumpUntil(tester, () => ctx.controller.settings.dailyGoalMl == 2450);

      expect(ctx.controller.settings.dailyGoalMl, 2450);
      expect(ctx.controller.settings.bodyWeightKg, 70.0);

      await tester.runAsync(() => ctx.db.close());
    });

    testWidgets('opens JSON export dialog with logged entries', (tester) async {
      final ctx = await createController(tester);
      await tester.runAsync(() => ctx.controller.addWater(300));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: ctx.controller,
              builder: (_, _) => SettingsScreen(controller: ctx.controller),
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

      await tester.runAsync(() => ctx.db.close());
    });

    testWidgets('clear all data resets entries and settings after confirmation', (tester) async {
      final ctx = await createController(tester);
      await tester.runAsync(() => ctx.controller.addWater(500));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: ctx.controller,
              builder: (_, _) => SettingsScreen(controller: ctx.controller),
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
      await pumpUntil(tester, () => ctx.controller.allEntries.isEmpty);

      expect(ctx.controller.allEntries, isEmpty);
      expect(ctx.controller.todaySummary.totalMl, 0);

      await tester.runAsync(() => ctx.db.close());
    });

    testWidgets('renders Stitch sections and adjusts quick-add preset sizes inline', (tester) async {
      final ctx = await createController(tester);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: ctx.controller,
              builder: (_, _) => SettingsScreen(controller: ctx.controller),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Preferences & hydration goals'), findsOneWidget);
      expect(find.text('HYDRATION GOAL & BODY WEIGHT'), findsOneWidget);
      expect(find.text('QUICK-ADD SIZES'), findsOneWidget);
      expect(find.text('REMINDERS'), findsOneWidget);
      expect(find.text('APPEARANCE'), findsOneWidget);
      expect(find.text('DATA & STORAGE'), findsOneWidget);
      expect(find.text('Fresh Aqua'), findsOneWidget);
      expect(find.text('Reset history, streaks, and preferences'), findsOneWidget);

      final initialFirst = ctx.controller.settings.quickAddPresets.first;
      await tester.scrollUntilVisible(
        find.byTooltip('Increase preset 1'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byTooltip('Increase preset 1'));
      await pumpUntil(
        tester,
        () => ctx.controller.settings.quickAddPresets.first == initialFirst + 50,
      );
      expect(ctx.controller.settings.quickAddPresets.first, initialFirst + 50);

      await tester.tap(find.byTooltip('Decrease preset 1'));
      await pumpUntil(
        tester,
        () => ctx.controller.settings.quickAddPresets.first == initialFirst,
      );
      expect(ctx.controller.settings.quickAddPresets.first, initialFirst);

      await tester.runAsync(() => ctx.db.close());
    });
  });
}
