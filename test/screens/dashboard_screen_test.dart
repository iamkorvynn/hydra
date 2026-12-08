import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/screens/dashboard_screen.dart';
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
        clock: () => DateTime(2026, 11, 26, 11, 0),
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

  group('DashboardScreen', () {
    testWidgets('starts empty with 0 ml and empty recent state', (tester) async {
      final ctx = await createController(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: ctx.controller,
              builder: (_, _) => DashboardScreen(
                controller: ctx.controller,
                animateWave: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('0 ml'), findsNWidgets(2));
      expect(find.text('2,000 ml to go'), findsOneWidget);
      expect(find.text('No water logged yet'), findsOneWidget);

      await tester.runAsync(() => ctx.db.close());
    });

    testWidgets('quick-add logs water, updates ring, and undo reverts it', (tester) async {
      final ctx = await createController(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: ctx.controller,
              builder: (_, _) => DashboardScreen(
                controller: ctx.controller,
                animateWave: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('+250 ml'));
      await pumpUntil(tester, () => ctx.controller.todaySummary.totalMl == 250);
      await tester.pump();

      expect(ctx.controller.todaySummary.totalMl, 250);
      expect(find.text('1,750 ml to go'), findsOneWidget);
      expect(find.text('250 ml'), findsWidgets);
      expect(find.text('Undo last'), findsOneWidget);

      await tester.tap(find.text('Undo last'));
      await pumpUntil(tester, () => ctx.controller.todaySummary.totalMl == 0);
      await tester.pump();

      expect(ctx.controller.todaySummary.totalMl, 0);
      expect(find.text('No water logged yet'), findsOneWidget);

      await tester.runAsync(() => ctx.db.close());
    });

    testWidgets('renders Stitch hydration header and updates status on goal met', (tester) async {
      final ctx = await createController(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: ctx.controller,
              builder: (_, _) => DashboardScreen(
                controller: ctx.controller,
                animateWave: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text("Today's Hydration"), findsOneWidget);
      expect(find.text('Stay Refreshed'), findsOneWidget);
      expect(find.text('Goal: 2,000 ml'), findsOneWidget);
      expect(find.text('Quick add'), findsOneWidget);
      expect(find.text('Tap to log'), findsOneWidget);

      await tester.runAsync(() => ctx.controller.addWater(2000));
      await tester.pump();

      expect(find.text('Goal Reached'), findsOneWidget);

      await tester.runAsync(() => ctx.db.close());
    });
  });
}
