import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/screens/patterns_screen.dart';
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

  group('PatternsScreen', () {
    testWidgets('shows zeroed stats and empty notice before any logs', (tester) async {
      final ctx = await createController(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: ctx.controller,
              builder: (_, _) => PatternsScreen(controller: ctx.controller),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('7-day summary'), findsOneWidget);
      expect(find.text('30-day summary'), findsOneWidget);
      expect(find.text('Last 7 days vs goal'), findsOneWidget);
      expect(find.text('Average intake by hour'), findsOneWidget);
      expect(find.text('No hydration patterns yet'), findsOneWidget);

      await tester.runAsync(() => ctx.db.close());
    });

    testWidgets('displays best day and hourly peak after entries exist', (tester) async {
      final ctx = await createController(tester);
      await tester.runAsync(() async {
        await ctx.controller.addWater(
          2400,
          timestamp: DateTime(2026, 11, 26, 10, 0),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: ctx.controller,
              builder: (_, _) => PatternsScreen(controller: ctx.controller),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('No hydration patterns yet'), findsNothing);
      expect(find.text('2,400 ml'), findsWidgets);
      expect(find.textContaining('Peak 10 AM'), findsOneWidget);

      await tester.runAsync(() => ctx.db.close());
    });

    testWidgets('renders Stitch heatmap, averages, and Best Day highlight card', (tester) async {
      final ctx = await createController(tester);
      await tester.runAsync(() async {
        await ctx.controller.addWater(
          2600,
          timestamp: DateTime(2026, 11, 18, 11, 0),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: ctx.controller,
              builder: (_, _) => PatternsScreen(controller: ctx.controller),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Hydration Patterns'), findsOneWidget);
      expect(find.text('Monthly consistency & intake trends'), findsOneWidget);
      expect(find.text('Tap any day to inspect intake'), findsOneWidget);
      expect(find.text('7-Day Average'), findsOneWidget);
      expect(find.text('30-Day Average'), findsOneWidget);
      expect(find.text('Best Day'), findsOneWidget);
      expect(find.text('Nov 18 · 2,600 ml'), findsOneWidget);

      await tester.tap(find.text('18').first);
      await tester.pump();
      expect(find.textContaining('Nov 18 · 2,600 ml (130% of goal)'), findsOneWidget);

      await tester.runAsync(() => ctx.db.close());
    });
  });
}
