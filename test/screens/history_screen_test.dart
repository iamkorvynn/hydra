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
        clock: () => DateTime(2026, 11, 26, 11, 0),
      );
      await controller.initialize();
    });
    return (db: db, controller: controller);
  }

  group('HistoryScreen', () {
    testWidgets('shows streaks, November 2026 calendar, and empty selected day', (tester) async {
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

      expect(find.text('Current streak'), findsOneWidget);
      expect(find.text('Longest ever'), findsOneWidget);
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('No logs for this day'), findsOneWidget);

      await tester.runAsync(() => ctx.db.close());
    });

    testWidgets('displays logged entries when day is populated and switches days', (tester) async {
      final ctx = await createController(tester);
      await tester.runAsync(() async {
        await ctx.controller.addWater(
          2000,
          timestamp: DateTime(2026, 11, 25, 14, 0),
          note: 'Yesterday goal',
        );
        await ctx.controller.addWater(
          500,
          timestamp: DateTime(2026, 11, 26, 9, 0),
          note: 'Morning bottle',
        );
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

      expect(find.text('1 day'), findsNWidgets(2));
      expect(find.textContaining('Morning bottle'), findsOneWidget);

      await tester.ensureVisible(find.text('25').first);
      await tester.tap(find.text('25').first);
      await tester.pump();

      expect(find.text('Yesterday'), findsOneWidget);
      expect(find.textContaining('Yesterday goal'), findsOneWidget);

      await tester.runAsync(() => ctx.db.close());
    });

    testWidgets('renders Stitch history header and expands recent daily log card', (tester) async {
      final ctx = await createController(tester);
      await tester.runAsync(() async {
        await ctx.controller.addWater(
          1500,
          timestamp: DateTime(2026, 11, 24, 9, 30),
          note: 'Green tea',
        );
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

      expect(find.text('Hydration History'), findsOneWidget);
      expect(find.text('Daily intake & drink logs'), findsOneWidget);
      expect(find.text('Recent daily logs'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Tue, Nov 24'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Tue, Nov 24'));
      await tester.pump();

      expect(find.textContaining('Green tea'), findsOneWidget);

      await tester.runAsync(() => ctx.db.close());
    });
  });
}
