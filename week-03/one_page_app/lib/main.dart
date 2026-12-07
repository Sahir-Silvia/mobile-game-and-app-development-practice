// MGD401 — Week 3, Lessons 49-53: One Page App case study.
// Practices: screen switching with Navigator.push + data passing (L49),
// AlertDialog & SnackBar (L50), One Page App case study (L51-52),
// TextField + TextEditingController (L53).

import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const OnePageApp());
}

class OnePageApp extends StatelessWidget {
  const OnePageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'One Page App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // Lesson 50: shows an AlertDialog with the typed name.
  void _showNameDialog() {
    final String name = _nameController.text.trim();
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Your name'),
          content: Text(
            name.isEmpty ? 'You did not type a name yet.' : 'Hello, $name!',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  // Lesson 50: shows a SnackBar confirming the input.
  void _showWelcomeSnackBar() {
    final String name = _nameController.text.trim();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          name.isEmpty
              ? 'Please type your name first.'
              : 'Welcome, $name!',
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Lesson 49: switches screens and sends the typed name to the next page.
  void _openDetailsPage() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            DetailsPage(name: _nameController.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('One Page App'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'Type your name, then try the buttons below.',
              style: TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Your name',
                hintText: 'e.g. Emmanueil',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _openDetailsPage,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Open Details Page'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _showNameDialog,
              icon: const Icon(Icons.info_outline),
              label: const Text('Show Alert Dialog'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _showWelcomeSnackBar,
              icon: const Icon(Icons.message),
              label: const Text('Show SnackBar'),
            ),
          ],
        ),
      ),
    );
  }
}

// Second screen (Lesson 49): receives the name from the home page.
class DetailsPage extends StatelessWidget {
  const DetailsPage({required this.name, super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Details Page'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.person, size: 64),
            const SizedBox(height: 16),
            Text(
              name.isEmpty ? 'No name was sent.' : 'Hello, $name!',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'This page received the name from the home page.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}
