import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my2026/core/ui/widgets/torn_paper_card.dart';

void main() {
  testWidgets('TornPaperCard renders correctly with child', (
    WidgetTester tester,
  ) async {
    const testKey = Key('test_child');

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TornPaperCard(
            color: Colors.red,
            child: SizedBox(
              key: testKey,
              width: 100,
              height: 100,
              child: Text('Test Content'),
            ),
          ),
        ),
      ),
    );

    // Verify child is present
    expect(find.byKey(testKey), findsOneWidget);
    expect(find.text('Test Content'), findsOneWidget);

    // Verify PhysicalShape is used (which contains the clipper)
    expect(find.byType(PhysicalShape), findsOneWidget);
  });
}
