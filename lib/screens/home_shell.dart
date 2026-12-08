import 'package:hydra/screens/dashboard_screen.dart';
import 'package:hydra/screens/history_screen.dart';
import 'package:hydra/screens/patterns_screen.dart';
import 'package:hydra/screens/settings_screen.dart';
import 'package:hydra/services/hydra_controller.dart';
import 'package:hydra/theme/hydra_colors.dart';
import 'package:hydra/utils/reminder_calculator.dart';
import 'package:hydra/widgets/reminder_preview_sheet.dart';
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

        final isDark = colorScheme.brightness == Brightness.dark;
        final plan = ReminderCalculator.computePlan(
          settings: controller.settings,
          now: controller.now,
        );

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isDark
                        ? HydraColors.oceanBlue.withValues(alpha: 0.24)
                        : HydraColors.lightSecondaryContainer
                            .withValues(alpha: 0.7),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.water_drop_rounded,
                    size: 19,
                    color: isDark ? HydraColors.skyWater : HydraColors.deepOcean,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  _titles[_currentIndex],
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color:
                        isDark ? HydraColors.skyWater : HydraColors.deepOcean,
                  ),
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
              IconButton(
                tooltip: 'Scheduled reminders',
                onPressed: () => showReminderPreviewSheet(context, plan: plan),
                icon: Icon(
                  controller.settings.remindersEnabled
                      ? Icons.notifications_none_rounded
                      : Icons.notifications_off_outlined,
                ),
              ),
              const SizedBox(width: 4),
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
                icon: Icon(Icons.history_rounded),
                selectedIcon: Icon(Icons.history_rounded),
                label: 'History',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights_rounded),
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
