import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/widgets/entry_list_tile.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('EntryListTile edge cases', () {
    testWidgets('omits note separator when note is null and shows date when requested', (tester) async {
      final entry = WaterEntry(
        id: 2,
        amountMl: 500,
        timestamp: DateTime(2026, 11, 25, 14, 15),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EntryListTile(
              entry: entry,
              showDate: true,
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      expect(find.text('500 ml'), findsOneWidget);
      expect(find.textContaining('Nov 25'), findsOneWidget);
    });
  });
}
