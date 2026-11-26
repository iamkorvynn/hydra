import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/widgets/empty_state_view.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('EmptyStateView variants', () {
    testWidgets('hides button when actionLabel or onAction is omitted', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyStateView(
              icon: Icons.insights,
              title: 'Nothing here',
              subtitle: 'Start logging water',
            ),
          ),
        ),
      );
      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });
  });
}
