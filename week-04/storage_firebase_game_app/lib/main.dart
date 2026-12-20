// MGD401 — Week 4, Lessons 79-83.
// L79: How to Parsing the Data? (nested JSON -> models, Parse tab)
// L80: Introduction to the Shared Preferences (player name + high score)
// L81: Introduction to the Firebase (concepts in firebase_like.dart)
// L82: Firebase Authentication & Database (Firebase tab, in-memory mirror)
// L83: Introduction to the Game Development (Tap Target game, Game tab)
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'game/game_engine.dart';
import 'models/user_profile.dart';
import 'services/firebase_like.dart';
import 'services/parsing_service.dart';
import 'services/prefs_service.dart';

void main() => runApp(const StorageFirebaseGameApp());

class StorageFirebaseGameApp extends StatelessWidget {
  const StorageFirebaseGameApp({super.key, this.prefs, this.auth, this.db});

  final PrefsService? prefs;
  final FakeFirebaseAuth? auth;
  final FakeFirestore? db;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Parsing, Prefs, Firebase & Game',
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple, useMaterial3: true),
      home: HomePage(
        prefs: prefs,
        auth: auth ?? FakeFirebaseAuth(),
        db: db ?? FakeFirestore(),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage(
      {super.key, this.prefs, required this.auth, required this.db});

  final PrefsService? prefs;
  final FakeFirebaseAuth auth;
  final FakeFirestore db;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  PrefsService? _prefs;

  @override
  void initState() {
    super.initState();
    _prefs = widget.prefs;
    if (_prefs == null) {
      PrefsService.load().then((prefs) {
        if (mounted) setState(() => _prefs = prefs);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = _prefs;
    return Scaffold(
      appBar: AppBar(title: const Text('Week 4 — Lessons 79-83')),
      body: prefs == null
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(
              index: _tab,
              children: [
                const ParsePage(),
                PrefsPage(prefs: prefs),
                AuthPage(auth: widget.auth, db: widget.db, prefs: prefs),
                GamePage(prefs: prefs, db: widget.db),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.data_object), label: 'Parse'),
          NavigationDestination(icon: Icon(Icons.save), label: 'Prefs'),
          NavigationDestination(icon: Icon(Icons.cloud), label: 'Firebase'),
          NavigationDestination(
              icon: Icon(Icons.sports_esports), label: 'Game'),
        ],
      ),
    );
  }
}

/// L79 — parse the sample nested JSON and show the model fields.
class ParsePage extends StatelessWidget {
  const ParsePage({super.key});

  @override
  Widget build(BuildContext context) {
    final UserProfile user = parseUserProfile(sampleUserJson);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Parsed user (Lesson 79)',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('Name: ${user.name}'),
        Text('Email: ${user.email}'),
        Text('City: ${user.address.city}, ${user.address.country}'),
        Text('Total likes: ${user.totalLikes}'),
        const Divider(),
        for (final post in user.posts)
          ListTile(
            leading: const Icon(Icons.article),
            title: Text(post.title),
            trailing: Text('${post.likes} likes'),
          ),
      ],
    );
  }
}

/// L80 — Shared Preferences: player name + dark-mode flag.
class PrefsPage extends StatefulWidget {
  const PrefsPage({super.key, required this.prefs});

  final PrefsService prefs;

  @override
  State<PrefsPage> createState() => _PrefsPageState();
}

class _PrefsPageState extends State<PrefsPage> {
  late final TextEditingController _nameController =
      TextEditingController(text: widget.prefs.playerName);
  String _status = '';

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await widget.prefs.setPlayerName(_nameController.text.trim());
    setState(() => _status = 'Saved: ${widget.prefs.playerName}');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Shared Preferences (Lesson 80)',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Player name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _save, child: const Text('Save name')),
          const SizedBox(height: 8),
          Text('Stored high score: ${widget.prefs.highScore}'),
          SwitchListTile(
            title: const Text('Dark mode flag'),
            value: widget.prefs.darkMode,
            onChanged: (value) async {
              await widget.prefs.setDarkMode(value);
              setState(() {});
            },
          ),
          if (_status.isNotEmpty) Text(_status),
        ],
      ),
    );
  }
}

/// L81/L82 — Firebase Authentication + Database (in-memory mirror).
class AuthPage extends StatefulWidget {
  const AuthPage(
      {super.key, required this.auth, required this.db, required this.prefs});

  final FakeFirebaseAuth auth;
  final FakeFirestore db;
  final PrefsService prefs;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _status = 'Not signed in';
  List<DocumentSnapshot> _scores = [];

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on AuthException catch (e) {
      setState(() => _status = 'Error (${e.code}): ${e.message}');
    }
  }

  Future<void> _refreshScores() async {
    final scores = await widget.db.collection('scores').get();
    setState(() => _scores = scores);
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.auth.currentUser;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Firebase Auth & Database (Lessons 81-82)',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(user == null ? _status : 'Signed in as ${user.email}'),
        const SizedBox(height: 12),
        TextField(
          controller: _emailController,
          decoration: const InputDecoration(
              labelText: 'Email', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _passwordController,
          obscureText: true,
          decoration: const InputDecoration(
              labelText: 'Password', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            ElevatedButton(
              onPressed: () => _run(() async {
                await widget.auth.createUserWithEmailAndPassword(
                  email: _emailController.text.trim(),
                  password: _passwordController.text,
                );
                setState(() {});
              }),
              child: const Text('Sign up'),
            ),
            ElevatedButton(
              onPressed: () => _run(() async {
                await widget.auth.signInWithEmailAndPassword(
                  email: _emailController.text.trim(),
                  password: _passwordController.text,
                );
                setState(() {});
              }),
              child: const Text('Sign in'),
            ),
            OutlinedButton(
              onPressed: () => _run(() async {
                await widget.auth.signOut();
                setState(() => _status = 'Signed out');
              }),
              child: const Text('Sign out'),
            ),
          ],
        ),
        const Divider(height: 32),
        Text('Scores collection (Firestore-style)',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: () async {
            await widget.db.collection('scores').add({
              'player': widget.prefs.playerName.isEmpty
                  ? 'Guest'
                  : widget.prefs.playerName,
              'score': widget.prefs.highScore,
            });
            await _refreshScores();
          },
          child: const Text('Save high score to database'),
        ),
        for (final doc in _scores)
          ListTile(
            leading: const Icon(Icons.emoji_events),
            title: Text('${doc.data['player']} — ${doc.data['score']}'),
            subtitle: Text(doc.id),
          ),
      ],
    );
  }
}

/// L83 — Tap Target mini game driven by a Ticker game loop.
class GamePage extends StatefulWidget {
  const GamePage({super.key, required this.prefs, required this.db});

  final PrefsService prefs;
  final FakeFirestore db;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage>
    with SingleTickerProviderStateMixin {
  final TapTargetEngine _engine = TapTargetEngine();
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  String _message = 'Tap Start, then tap the target as fast as you can!';

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (!_engine.isRunning) return;
    setState(() => _engine.update(dt));
    if (!_engine.isRunning) {
      _ticker.stop();
      _finishRound();
    }
  }

  Future<void> _finishRound() async {
    final isHigh = await widget.prefs.saveScoreIfHigh(_engine.score);
    setState(() {
      _message = isHigh
          ? 'Game over! New high score: ${_engine.score}'
          : 'Game over! Score: ${_engine.score} '
              '(high: ${widget.prefs.highScore})';
    });
  }

  void _start() {
    setState(() {
      _engine.start();
      _message = 'Go!';
    });
    _lastTick = Duration.zero;
    if (!_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tap Target game (Lesson 83)',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('Score: ${_engine.score}   Misses: ${_engine.misses}   '
              'Time: ${_engine.timeLeft.ceil()}s   '
              'High: ${widget.prefs.highScore}'),
          const SizedBox(height: 8),
          Text(_message),
          const SizedBox(height: 12),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = constraints.biggest;
                final radius = _engine.targetRadius * size.width;
                return GestureDetector(
                  key: const Key('playArea'),
                  onTapDown: (details) {
                    final x = details.localPosition.dx / size.width;
                    final y = details.localPosition.dy / size.height;
                    setState(() => _engine.tap(x, y));
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.shade50,
                      border: Border.all(color: Colors.deepPurple),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          left: _engine.targetX * size.width - radius,
                          top: _engine.targetY * size.height - radius,
                          child: Container(
                            key: const Key('target'),
                            width: radius * 2,
                            height: radius * 2,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.my_location,
                                color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _engine.isRunning ? null : _start,
            child: const Text('Start game'),
          ),
        ],
      ),
    );
  }
}
