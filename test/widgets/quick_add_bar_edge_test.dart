import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/widgets/quick_add_bar.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('QuickAddBar edge cases', () {
    testWidgets('hides undo button when canUndo is false', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuickAddBar(
              presets: const [100, 200, 250, 330, 500],
              onQuickAdd: (_) {},
              onCustomAdd: () {},
              canUndo: false,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.undo_rounded), findsNothing);
      expect(find.text('+330 ml'), findsOneWidget);
    });

    testWidgets('renders custom preset list dynamically', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuickAddBar(
              presets: const [150, 350, 600],
              onQuickAdd: (_) {},
              onCustomAdd: () {},
            ),
          ),
        ),
      );

      expect(find.text('+150 ml'), findsOneWidget);
      expect(find.text('+350 ml'), findsOneWidget);
      expect(find.text('+600 ml'), findsOneWidget);
      expect(find.text('+250 ml'), findsNothing);
    });
  });
}
