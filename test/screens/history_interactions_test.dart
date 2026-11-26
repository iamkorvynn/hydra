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
        clock: () => DateTime(2026, 11, 26, 12, 0),
      );
      await controller.initialize();
    });
    return (db: db, controller: controller);
  }

  group('HistoryScreen interactions', () {
    testWidgets('navigates between previous and next months', (tester) async {
      final ctx = await createController(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: ctx.controller,
              builder: (_, _) => HistoryScreen(controller: ctx.controller),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('November 2026'), findsOneWidget);

      await tester.tap(find.byTooltip('Previous month'));
      await tester.pump();
      expect(find.text('October 2026'), findsOneWidget);

      await tester.tap(find.byTooltip('Next month'));
      await tester.pump();
      await tester.tap(find.byTooltip('Next month'));
      await tester.pump();
      expect(find.text('December 2026'), findsOneWidget);

      await tester.runAsync(() => ctx.db.close());
    });

    testWidgets('shows linear progress bar and multi-day streak counts', (tester) async {
      final ctx = await createController(tester);
      await tester.runAsync(() async {
        await ctx.controller.addWater(2000, timestamp: DateTime(2026, 11, 24, 12));
        await ctx.controller.addWater(2000, timestamp: DateTime(2026, 11, 25, 12));
        await ctx.controller.addWater(2000, timestamp: DateTime(2026, 11, 26, 12));
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: ctx.controller,
              builder: (_, _) => HistoryScreen(controller: ctx.controller),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('3 days'), findsNWidgets(2)); // current & longest
      expect(find.text('3'), findsAtLeastNWidgets(1)); // days met + day 3
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      await tester.runAsync(() => ctx.db.close());
    });
  });
}
