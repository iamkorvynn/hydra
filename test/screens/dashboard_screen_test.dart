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
      clock: () => DateTime(2026, 11, 26, 11, 0),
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

  group('DashboardScreen', () {
    testWidgets('starts empty with 0 ml and empty recent state', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: controller,
              builder: (_, _) => DashboardScreen(
                controller: controller,
                animateWave: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('0 ml'), findsNWidgets(2)); // ring + 7-day avg
      expect(find.text('2,000 ml to go'), findsOneWidget);
      expect(find.text('No water logged yet'), findsOneWidget);
    });

    testWidgets('quick-add logs water, updates ring, and undo reverts it', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: controller,
              builder: (_, _) => DashboardScreen(
                controller: controller,
                animateWave: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('+250 ml'));
      await pumpAsyncStep(tester);
      await pumpAsyncStep(tester);

      expect(controller.todaySummary.totalMl, 250);
      expect(find.text('1,750 ml to go'), findsOneWidget);
      expect(find.text('250 ml'), findsWidgets);
      expect(find.text('Undo last'), findsOneWidget);

      await tester.tap(find.text('Undo last'));
      await pumpAsyncStep(tester);
      await pumpAsyncStep(tester);

      expect(controller.todaySummary.totalMl, 0);
      expect(find.text('No water logged yet'), findsOneWidget);
    });
  });
}
