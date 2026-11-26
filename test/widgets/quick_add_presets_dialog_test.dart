import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/hydra_settings.dart';
import 'package:hydra/widgets/quick_add_presets_dialog.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('QuickAddPresetsDialog', () {
    testWidgets('validates invalid preset and saves updated 5 volumes', (tester) async {
      List<int>? saved;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  saved = await showQuickAddPresetsDialog(
                    context,
                    currentPresets: HydraSettings.defaultQuickAddPresets,
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump();

      await tester.enterText(find.byType(TextFormField).first, '0');
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.textContaining('Enter between'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, '150');
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump();

      expect(saved, [150, 200, 250, 330, 500]);
    });

    testWidgets('Defaults button restores standard presets', (tester) async {
      List<int>? saved;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  saved = await showQuickAddPresetsDialog(
                    context,
                    currentPresets: const [120, 220, 320, 420, 520],
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump();

      await tester.tap(find.text('Defaults'));
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump();

      expect(saved, HydraSettings.defaultQuickAddPresets);
    });
  });
}
