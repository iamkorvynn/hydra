import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/widgets/quick_add_bar.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('QuickAddBar', () {
    testWidgets('renders presets, custom button, and invokes callbacks', (tester) async {
      int? addedAmount;
      var customTapped = false;
      var undoTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuickAddBar(
              presets: const [100, 200, 250, 330, 500],
              onQuickAdd: (ml) => addedAmount = ml,
              onCustomAdd: () => customTapped = true,
              canUndo: true,
              undoLabel: 'Undo +250 ml',
              onUndo: () => undoTapped = true,
            ),
          ),
        ),
      );

      expect(find.text('+100 ml'), findsOneWidget);
      expect(find.text('+250 ml'), findsOneWidget);
      expect(find.text('+500 ml'), findsOneWidget);
      expect(find.text('Custom'), findsOneWidget);
      expect(find.text('Undo +250 ml'), findsOneWidget);

      await tester.tap(find.text('+250 ml'));
      await tester.pump();
      expect(addedAmount, 250);

      await tester.tap(find.text('Custom'));
      await tester.pump();
      expect(customTapped, isTrue);

      await tester.tap(find.text('Undo +250 ml'));
      await tester.pump();
      expect(undoTapped, isTrue);
    });
  });
}
