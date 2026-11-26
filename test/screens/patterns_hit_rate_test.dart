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

  group('PatternsScreen 30-day hit rate & sessions', () {
    testWidgets('displays 10% hit rate for 3 met days out of 30', (tester) async {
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
          clock: () => DateTime(2026, 11, 26, 16),
        );
        await controller.initialize();
        await controller.addWater(2000, timestamp: DateTime(2026, 11, 24, 10));
        await controller.addWater(2000, timestamp: DateTime(2026, 11, 25, 10));
        await controller.addWater(2000, timestamp: DateTime(2026, 11, 26, 10));
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: controller,
              builder: (_, _) => PatternsScreen(controller: controller),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('30-day hit rate'), findsOneWidget);
      expect(find.text('10%'), findsOneWidget);
      expect(find.text('3 of 30 days met'), findsOneWidget);
      expect(find.text('Logged entries'), findsOneWidget);
      expect(find.text('Total sessions recorded'), findsOneWidget);
      expect(find.text('3'), findsAtLeastNWidgets(1));

      await tester.runAsync(() => db.close());
    });
  });
}
