import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/models/water_entry.dart';
import 'package:hydra/widgets/add_edit_entry_sheet.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AddEditEntrySheet', () {
    testWidgets('validates empty amount and returns EntryFormResult on save', (tester) async {
      EntryFormResult? poppedResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Navigator(
                onGenerateRoute: (_) => MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    body: AddEditEntrySheet(
                      initialDate: DateTime(2026, 11, 26),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      // Test validation on empty amount.
      await tester.ensureVisible(find.text('Log water'));
      await tester.tap(find.text('Log water'));
      await tester.pump();
      expect(find.text('Enter an amount in ml'), findsOneWidget);

      // Enter valid custom amount and note, and verify Navigator.pop receives result.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  poppedResult = await Navigator.of(context).push<EntryFormResult>(
                    PageRouteBuilder(
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                      pageBuilder: (_, _, _) => Scaffold(
                        body: AddEditEntrySheet(
                          initialDate: DateTime(2026, 11, 26),
                        ),
                      ),
                    ),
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

      await tester.enterText(find.byType(TextFormField).first, '420');
      await tester.enterText(find.byType(TextFormField).last, 'Afternoon tea');
      await tester.ensureVisible(find.text('Log water'));
      await tester.tap(find.text('Log water'));
      await tester.pump();
      await tester.pump();

      expect(poppedResult, isNotNull);
      expect(poppedResult!.amountMl, 420);
      expect(poppedResult!.note, 'Afternoon tea');
    });

    testWidgets('pre-fills existing entry values and updates on save', (tester) async {
      EntryFormResult? poppedResult;
      final existing = WaterEntry(
        id: 4,
        amountMl: 250,
        timestamp: DateTime(2026, 11, 26, 10, 0),
        note: 'Desk glass',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  poppedResult = await Navigator.of(context).push<EntryFormResult>(
                    PageRouteBuilder(
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                      pageBuilder: (_, _, _) => Scaffold(
                        body: AddEditEntrySheet(existing: existing),
                      ),
                    ),
                  );
                },
                child: const Text('Edit'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Edit'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Edit water entry'), findsOneWidget);
      expect(find.text('250'), findsOneWidget);
      expect(find.text('Desk glass'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, '300');
      await tester.ensureVisible(find.text('Save changes'));
      await tester.tap(find.text('Save changes'));
      await tester.pump();
      await tester.pump();

      expect(poppedResult?.amountMl, 300);
    });
  });
}
