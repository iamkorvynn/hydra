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

  group('DashboardScreen goal states', () {
    testWidgets('displays Goal achieved banner and Goal met ring status at 2000 ml', (tester) async {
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
          clock: () => DateTime(2026, 11, 26, 14),
        );
        await controller.initialize();
        await controller.addWater(2000, note: 'Full bottle');
      });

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

      expect(find.text('Daily goal met!'), findsOneWidget);
      expect(find.text('Goal achieved for today'), findsOneWidget);
      expect(find.text('1 log today • Goal 2,000 ml'), findsOneWidget);

      await tester.runAsync(() => db.close());
    });
  });
}
