import 'package:hydra/screens/home_shell.dart';
import 'package:hydra/services/hydra_controller.dart';
import 'package:hydra/theme/hydra_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Root Material 3 application widget for Hydra.
class HydraApp extends StatelessWidget {
  const HydraApp({
    super.key,
    required this.controller,
    this.animateWave = true,
  });

  final HydraController controller;
  final bool animateWave;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Hydra',
          debugShowCheckedModeBanner: false,
          theme: HydraTheme.light(),
          darkTheme: HydraTheme.dark(),
          themeMode: controller.settings.themeMode,
          home: HomeShell(
            controller: controller,
            animateWave: animateWave,
          ),
        );
      },
    );
  }
}
