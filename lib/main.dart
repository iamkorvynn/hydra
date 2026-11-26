import 'package:hydra/app.dart';
import 'package:hydra/services/database_helper.dart';
import 'package:hydra/services/hydra_controller.dart';
import 'package:hydra/services/notification_service.dart';
import 'package:hydra/services/settings_repository.dart';
import 'package:hydra/services/water_repository.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = HydraDatabase();
  final controller = HydraController(
    waterRepository: WaterRepository(database),
    settingsRepository: SettingsRepository(database),
    notificationClient: LocalNotificationService(),
  );
  await controller.initialize();

  runApp(HydraApp(controller: controller));
}
