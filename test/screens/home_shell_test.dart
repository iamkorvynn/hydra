import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/app.dart';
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

  Future<({HydraDatabase db, HydraController controller})> createAppController(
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
        clock: () => DateTime(2026, 11, 26, 14, 0),
      );
      await controller.initialize();
    });
    return (db: db, controller: controller);
  }

  group('HomeShell navigation', () {
    testWidgets('switches across all 4 tabs and updates AppBar title', (tester) async {
      final ctx = await createAppController(tester);
      await tester.pumpWidget(
        HydraApp(controller: ctx.controller, animateWave: false),
      );
      await tester.pump();

      expect(find.text('Hydra'), findsOneWidget);

      await tester.tap(find.text('History'));
      await tester.pump();
      expect(find.text('History'), findsNWidgets(2)); // AppBar + nav bar

      await tester.tap(find.text('Patterns'));
      await tester.pump();
      expect(find.text('Patterns'), findsNWidgets(2));

      await tester.tap(find.text('Settings'));
      await tester.pump();
      expect(find.text('Settings'), findsNWidgets(3)); // AppBar + nav bar + page title
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Settings'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Dashboard'));
      await tester.pump();
      expect(find.text('Hydra'), findsOneWidget);

      await tester.runAsync(() => ctx.db.close());
    });

    testWidgets('shows AppBar undo icon only on Dashboard when undo is available', (tester) async {
      final ctx = await createAppController(tester);
      await tester.runAsync(() => ctx.controller.addWater(250));

      await tester.pumpWidget(
        HydraApp(controller: ctx.controller, animateWave: false),
      );
      await tester.pump();

      expect(find.byTooltip('Undo last action'), findsOneWidget);

      await tester.tap(find.text('History'));
      await tester.pump();
      expect(find.byTooltip('Undo last action'), findsNothing);

      await tester.runAsync(() => ctx.db.close());
    });
  });
}
