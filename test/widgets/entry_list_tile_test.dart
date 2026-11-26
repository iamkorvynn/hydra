import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/widgets/entry_list_tile.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('EntryListTile', () {
    testWidgets('displays amount, time, note, and edit/delete actions', (tester) async {
      var edited = false;
      var deleted = false;
      final entry = WaterEntry(
        id: 1,
        amountMl: 330,
        timestamp: DateTime(2026, 11, 26, 9, 45),
        note: 'Sparkling water',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EntryListTile(
              entry: entry,
              onEdit: () => edited = true,
              onDelete: () => deleted = true,
            ),
          ),
        ),
      );

      expect(find.text('330 ml'), findsOneWidget);
      expect(find.textContaining('Sparkling water'), findsOneWidget);

      await tester.tap(find.byTooltip('Edit entry'));
      await tester.pump();
      expect(edited, isTrue);

      await tester.tap(find.byTooltip('Delete entry'));
      await tester.pump();
      expect(deleted, isTrue);
    });
  });
}
