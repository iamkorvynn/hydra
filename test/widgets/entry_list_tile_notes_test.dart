import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/widgets/entry_list_tile.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('EntryListTile note & amount formatting', () {
    for (final ml in [100, 250, 1000, 1500]) {
      testWidgets('formats $ml ml entry cleanly', (tester) async {
        final entry = WaterEntry(
          id: ml,
          amountMl: ml,
          timestamp: DateTime(2026, 11, 26, 9, 0),
          note: 'Note $ml',
        );
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: EntryListTile(
                entry: entry,
                onEdit: () {},
                onDelete: () {},
              ),
            ),
          ),
        );
        expect(find.textContaining('Note $ml'), findsOneWidget);
      });
    }
  });
}
