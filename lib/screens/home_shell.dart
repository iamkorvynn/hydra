import 'package:hydra/screens/dashboard_screen.dart';
import 'package:hydra/screens/history_screen.dart';
import 'package:hydra/screens/patterns_screen.dart';
import 'package:hydra/screens/settings_screen.dart';
import 'package:hydra/services/hydra_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Top-level 4-tab Material 3 navigation shell for Hydra.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.controller,
    this.animateWave = true,
  });

  final HydraController controller;
  final bool animateWave;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  static const List<String> _titles = [
    'Hydra',
    'History',
    'Patterns',
    'Settings',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final colorScheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final screens = [
          DashboardScreen(
            controller: controller,
            animateWave: widget.animateWave,
          ),
          HistoryScreen(controller: controller),
          PatternsScreen(controller: controller),
          SettingsScreen(controller: controller),
        ];

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Icon(
                  Icons.water_drop_rounded,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  _titles[_currentIndex],
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            actions: [
              if (_currentIndex == 0 && controller.canUndo)
                IconButton(
                  tooltip: 'Undo last action',
                  onPressed: () => controller.undoLastAction(),
                  icon: const Icon(Icons.undo_rounded),
                ),
            ],
          ),
          body: controller.isLoading && !controller.isInitialized
              ? const Center(child: CircularProgressIndicator())
              : IndexedStack(
                  index: _currentIndex,
                  children: screens,
                ),
          bottomNavigationBar: NavigationBar(
            key: const Key('hydra_nav_bar'),
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() => _currentIndex = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.water_drop_outlined),
                selectedIcon: Icon(Icons.water_drop_rounded),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month_rounded),
                label: 'History',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart_rounded),
                label: 'Patterns',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings_rounded),
                label: 'Settings',
              ),
            ],
          ),
        );
      },
    );
  }
}
