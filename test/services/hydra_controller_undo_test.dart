import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/water_entry.dart';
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
      clock: () => DateTime(2026, 11, 26, 12, 0),
    );
    await controller.initialize();
  });

  tearDown(() async {
    await db.close();
  });

  group('HydraController undo & validation edge cases', () {
    test('undoLastAction returns false when stack is empty', () async {
      expect(await controller.undoLastAction(), isFalse);
    });

    test('addWater trims whitespace notes and clears empty notes', () async {
      final entry = await controller.addWater(250, note: '   ');
      expect(entry.note, isNull);

      final withSpaces = await controller.addWater(300, note: '  Tea  ');
      expect(withSpaces.note, 'Tea');
    });

    test('updateEntry rejects entries without id', () async {
      expect(
        () => controller.updateEntry(
          WaterEntry(amountMl: 200, timestamp: DateTime(2026, 11, 26)),
        ),
        throwsArgumentError,
      );
    });

    test('deleteEntry ignores entries without id', () async {
      await controller.deleteEntry(
        WaterEntry(amountMl: 200, timestamp: DateTime(2026, 11, 26)),
      );
      expect(controller.canUndo, isFalse);
    });
  });
}
