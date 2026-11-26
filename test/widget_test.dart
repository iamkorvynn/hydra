import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/app.dart';
import 'package:hydra/services/database_helper.dart';
import 'package:hydra/services/hydra_controller.dart';
import 'package:hydra/services/notification_service.dart';
import 'package:hydra/services/settings_repository.dart';
import 'package:hydra/services/water_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  testWidgets('HydraApp boots empty with 4 navigation tabs', (tester) async {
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
        clock: () => DateTime(2026, 11, 26, 10, 0),
      );
      await controller.initialize();
    });

    await tester.pumpWidget(HydraApp(controller: controller, animateWave: false));
    await tester.pump();

    expect(find.text('Hydra'), findsOneWidget);
    expect(find.text('0 ml'), findsNWidgets(2));
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Patterns'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.runAsync(() => db.close());
  });
}
