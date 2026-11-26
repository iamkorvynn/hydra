import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/widgets/quick_add_bar.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('QuickAddBar preset callback matrix', () {
    testWidgets('every preset button passes its exact ml value', (tester) async {
      final tapped = <int>[];
      const presets = [100, 200, 250, 330, 500];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuickAddBar(
              presets: presets,
              onQuickAdd: tapped.add,
              onCustomAdd: () {},
            ),
          ),
        ),
      );

      for (final ml in presets) {
        await tester.tap(find.text('+$ml ml'));
        await tester.pump();
      }
      expect(tapped, presets);
    });
  });
}
