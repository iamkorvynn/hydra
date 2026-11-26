import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/widgets/stat_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('StatCard variants', () {
    testWidgets('renders without subtitle when subtitle is null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatCard(
              icon: Icons.water_drop,
              label: 'Today',
              value: '1,250 ml',
            ),
          ),
        ),
      );
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('1,250 ml'), findsOneWidget);
    });

    testWidgets('renders custom accentColor and subtitle', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatCard(
              icon: Icons.star,
              label: 'Peak',
              value: '3,000 ml',
              subtitle: 'Nov 25',
              accentColor: Colors.teal,
            ),
          ),
        ),
      );
      expect(find.text('Nov 25'), findsOneWidget);
      final icon = tester.widget<Icon>(find.byIcon(Icons.star));
      expect(icon.color, Colors.teal);
    });
  });
}
