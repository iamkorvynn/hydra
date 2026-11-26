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

  group('SettingsScreen & dark mode interactions', () {
    testWidgets('switches themeMode to dark and updates MaterialApp theme', (tester) async {
      final ctx = await createController(tester);
      await tester.pumpWidget(
        HydraApp(controller: ctx.controller, animateWave: false),
      );
      await tester.pump();

      await tester.tap(find.text('Settings'));
      await tester.pump();

      await tester.scrollUntilVisible(
        find.text('Dark'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Dark'));
      await pumpUntil(
        tester,
        () => ctx.controller.settings.themeMode == ThemeMode.dark,
      );

      expect(ctx.controller.settings.themeMode, ThemeMode.dark);
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);

      await tester.runAsync(() => ctx.db.close());
    });

    testWidgets('opens Preview reminder times sheet from Settings', (tester) async {
      final ctx = await createController(tester);
      await tester.pumpWidget(
        HydraApp(controller: ctx.controller, animateWave: false),
      );
      await tester.pump();

      await tester.tap(find.text('Settings'));
      await tester.pump();

      await tester.scrollUntilVisible(
        find.text('Preview reminder times'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Preview reminder times'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Scheduled reminders'), findsOneWidget);

      await tester.runAsync(() => ctx.db.close());
    });
  });
}
