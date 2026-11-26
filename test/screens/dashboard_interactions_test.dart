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
        clock: () => DateTime(2026, 11, 26, 15, 0),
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

  group('DashboardScreen interactions', () {
    testWidgets('all 5 preset buttons add expected ml sequentially', (tester) async {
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

      for (final amount in [100, 200, 250, 330, 500]) {
        final prev = ctx.controller.todaySummary.totalMl;
        await tester.tap(find.text('+$amount ml'));
        await pumpUntil(
          tester,
          () => ctx.controller.todaySummary.totalMl == prev + amount,
        );
      }

      expect(ctx.controller.todaySummary.totalMl, 1380);
      expect(ctx.controller.todayEntries, hasLength(5));

      await tester.runAsync(() => ctx.db.close());
    });

    testWidgets('deletes a recent entry from list tile and restores via snackbar undo', (tester) async {
      final ctx = await createController(tester);
      await tester.runAsync(() => ctx.controller.addWater(500, note: 'Gym'));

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

      await tester.ensureVisible(find.byTooltip('Delete entry'));
      await tester.tap(find.byTooltip('Delete entry'));
      await pumpUntil(tester, () => ctx.controller.todayEntries.isEmpty);
      await tester.pump();

      expect(ctx.controller.todaySummary.totalMl, 0);
      expect(find.text('Deleted 500 ml'), findsOneWidget);

      await tester.ensureVisible(find.text('Undo last'));
      await tester.tap(find.text('Undo last'));
      await pumpUntil(tester, () => ctx.controller.todayEntries.length == 1);

      expect(ctx.controller.todaySummary.totalMl, 500);

      await tester.runAsync(() => ctx.db.close());
    });
  });
}
