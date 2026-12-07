// MGD401 — Week 2, Lessons 46-47: Randomizer App (console version)
// Practices: random number generation, state (a value that changes),
// functions with parameters, loops, conditionals.
// The Flutter app version (StatefulWidget) is in randomizer_app/.
// Run: dart randomizer.dart

import 'dart:math';

// Holds the app "state": the current number and the history of rolls.
class Randomizer {
  final Random _random;
  int current = 0;
  final List<int> history = [];

  Randomizer({int? seed}) : _random = Random(seed);

  // Generates a new random number in [min, max] and updates the state.
  int generate({int min = 1, int max = 100}) {
    current = min + _random.nextInt(max - min + 1);
    history.add(current);
    return current;
  }

  int get total => history.fold(0, (sum, n) => sum + n);

  void showHistory() {
    print('Rolls so far (${history.length}): $history | Total: $total');
  }
}

void main() {
  // Fixed seed so the demo output is reproducible.
  final randomizer = Randomizer(seed: 42);

  print('--- Randomizer App (console) ---');
  print('Starting number: ${randomizer.current}');

  // Simulate 5 button presses: generate a number, add it, refresh state.
  for (var i = 1; i <= 5; i++) {
    final n = randomizer.generate(min: 1, max: 100);
    print('Press $i -> new random number: $n (running total: ${randomizer.total})');
  }

  randomizer.showHistory();

  // Dice mode: 1-6
  print('\n--- Dice mode (1-6) ---');
  for (var i = 1; i <= 3; i++) {
    print('Roll $i: ${randomizer.generate(min: 1, max: 6)}');
  }

  print('\nFinal number: ${randomizer.current}');
  print('Done.');
}
