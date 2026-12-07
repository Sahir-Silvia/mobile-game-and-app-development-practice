// Widget test for the Randomizer App (MGD401 Week 2, Lessons 46-47).
// Verifies the app builds, shows 0 at start, and generates a new
// random number when the Generate button is tapped.

import 'package:flutter_test/flutter_test.dart';

import 'package:randomizer_app/main.dart';

void main() {
  testWidgets('Randomizer generates a number on button press',
      (WidgetTester tester) async {
    await tester.pumpWidget(const RandomizerApp());

    // Starts at 0 with an empty history.
    expect(find.text('Your random number is:'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('No rolls yet. Press Generate!'), findsOneWidget);

    // Tap Generate and trigger a frame.
    await tester.tap(find.text('Generate'));
    await tester.pump();

    // The number changed (1..100) and one roll is in the history.
    expect(find.text('0'), findsNothing);
    expect(find.textContaining('Roll:'), findsOneWidget);
  });
}
