// MGD401 — Week 2, Lessons 45-47: Randomizer App (StatefulWidget)
// Practices: StatefulWidget + setState, random number generation,
// Button onPressed, Column/Row layout, history list.
// Place in randomizer_app/lib/main.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const RandomizerApp());
}

class RandomizerApp extends StatelessWidget {
  const RandomizerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Randomizer App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const RandomizerPage(),
    );
  }
}

class RandomizerPage extends StatefulWidget {
  const RandomizerPage({super.key});

  @override
  State<RandomizerPage> createState() => _RandomizerPageState();
}

class _RandomizerPageState extends State<RandomizerPage> {
  final Random _random = Random();
  int _currentNumber = 0;
  final List<int> _history = [];

  // Generates a new random number and refreshes the page (setState).
  void _generateNumber() {
    setState(() {
      _currentNumber = 1 + _random.nextInt(100); // 1..100
      _history.add(_currentNumber);
    });
  }

  void _reset() {
    setState(() {
      _currentNumber = 0;
      _history.clear();
    });
  }

  int get _total => _history.fold(0, (sum, n) => sum + n);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Randomizer App'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'Your random number is:',
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 16),
            Text(
              '$_currentNumber',
              style: const TextStyle(
                fontSize: 72,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Total of all rolls: $_total',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                ElevatedButton.icon(
                  onPressed: _generateNumber,
                  icon: const Icon(Icons.casino),
                  label: const Text('Generate'),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'History',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _history.isEmpty
                  ? const Text('No rolls yet. Press Generate!')
                  : ListView.builder(
                      itemCount: _history.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          leading: CircleAvatar(
                            child: Text('${index + 1}'),
                          ),
                          title: Text('Roll: ${_history[index]}'),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
