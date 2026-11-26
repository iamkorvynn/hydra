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

  group('PatternsScreen interactions', () {
    testWidgets('renders Top hydration days leaderboard with multi-day history', (tester) async {
      final ctx = await createController(tester);
      await tester.runAsync(() async {
        await ctx.controller.addWater(1800, timestamp: DateTime(2026, 11, 24, 9));
        await ctx.controller.addWater(2600, timestamp: DateTime(2026, 11, 25, 11));
        await ctx.controller.addWater(2200, timestamp: DateTime(2026, 11, 26, 14));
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

      await tester.scrollUntilVisible(
        find.text('Top hydration days'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Top hydration days'), findsOneWidget);
      expect(find.text('2,600 ml'), findsWidgets);

      await tester.runAsync(() => ctx.db.close());
    });
  });
}
