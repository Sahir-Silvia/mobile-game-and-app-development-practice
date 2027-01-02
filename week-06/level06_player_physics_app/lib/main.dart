import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';

import 'game/character_controller2d.dart';
import 'game/player_controller2d.dart';
import 'game/rigidbody2d.dart';
import 'game/vec2.dart';

/// Week 6 Batch 1 practice (Lessons 92-94):
/// 92 2D Player Controller, 93 Rigidbody physics, 94 Character Controller.
/// The player is moved by code through a character controller, while the
/// balls are rigidbodies pushed around by gravity and bounciness — the
/// two movement models from the lessons, side by side.
void main() => runApp(const Level06App());

class Level06App extends StatelessWidget {
  const Level06App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Level 06 Player Physics',
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
      home: const GamePage(),
    );
  }
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage>
    with SingleTickerProviderStateMixin {
  static const double worldWidth = 400;
  static const double worldHeight = 300;
  static const double groundY = 260;

  final List<Rect2D> colliders = const [
    Rect2D(0, groundY, worldWidth, worldHeight - groundY), // ground
    Rect2D(235, 182, 115, 14), // floating platform
    Rect2D(120, groundY - 10, 60, 10), // low step (stepOffset climbs it)
  ];

  late final PlayerController2D player;
  final List<RigidBody2D> balls = [];
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  int _ballCount = 0;

  @override
  void initState() {
    super.initState();
    player = PlayerController2D(
      controller: CharacterController2D(position: const Vec2(40, 180)),
    );
    _dropBall();
    _ticker = createTicker(_onTick)..start();
  }

  void _dropBall() {
    _ballCount++;
    balls.add(
      RigidBody2D(
        position: Vec2(60.0 + (_ballCount * 53) % 280, 40),
        velocity: const Vec2(70, 0),
        mass: 1,
        bounciness: 0.72,
      ),
    );
    if (balls.length > 6) balls.removeAt(0);
  }

  void _onTick(Duration elapsed) {
    final dt = _lastTick == Duration.zero
        ? 1 / 60
        : (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    final step = dt.clamp(0, 1 / 30).toDouble();
    player.update(step, colliders);
    for (final ball in balls) {
      ball.step(step, gravity: 900, groundY: groundY);
      if (ball.position.x < ball.radius ||
          ball.position.x > worldWidth - ball.radius) {
        ball.velocity = Vec2(-ball.velocity.x, ball.velocity.y);
        ball.position = Vec2(
          ball.position.x.clamp(ball.radius, worldWidth - ball.radius),
          ball.position.y,
        );
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  Widget _holdButton(String label, double axis) {
    return GestureDetector(
      onTapDown: (_) => player.setInput(axis),
      onTapUp: (_) => player.setInput(0),
      onTapCancel: () => player.setInput(0),
      child: ElevatedButton(onPressed: () {}, child: Text(label)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Level 06 — Player & Physics')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Player (character controller): '
                '${player.isGrounded ? 'grounded' : 'airborne'} · '
                'Balls (rigidbodies): ${balls.length}',
                key: const Key('statusText'),
              ),
            ),
            AspectRatio(
              aspectRatio: worldWidth / worldHeight,
              child: CustomPaint(
                painter: _ScenePainter(
                  colliders: colliders,
                  player: player,
                  balls: balls,
                ),
                child: const SizedBox.expand(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _holdButton('◀ Left', -1),
                const SizedBox(width: 8),
                _holdButton('Right ▶', 1),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => player.jump(),
                  child: const Text('Jump'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => setState(_dropBall),
                  child: const Text('Drop Ball'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter({
    required this.colliders,
    required this.player,
    required this.balls,
  });

  final List<Rect2D> colliders;
  final PlayerController2D player;
  final List<RigidBody2D> balls;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / _GamePageState.worldWidth;
    final scaleY = size.height / _GamePageState.worldHeight;
    canvas.scale(scaleX, scaleY);

    canvas.drawRect(
      const Rect.fromLTWH(
        0,
        0,
        _GamePageState.worldWidth,
        _GamePageState.worldHeight,
      ),
      Paint()..color = const Color(0xFFE8EAF6),
    );
    final groundPaint = Paint()..color = const Color(0xFF5D4037);
    final platformPaint = Paint()..color = const Color(0xFF8D6E63);
    for (var i = 0; i < colliders.length; i++) {
      final c = colliders[i];
      canvas.drawRect(
        Rect.fromLTWH(c.left, c.top, c.width, c.height),
        i == 0 ? groundPaint : platformPaint,
      );
    }

    final ballPaint = Paint()..color = Colors.orange;
    for (final ball in balls) {
      canvas.drawCircle(
        Offset(ball.position.x, ball.position.y),
        ball.radius,
        ballPaint,
      );
    }

    final bounds = player.controller.bounds;
    canvas.drawRect(
      Rect.fromLTWH(bounds.left, bounds.top, bounds.width, bounds.height),
      Paint()..color = Colors.deepPurple,
    );
    // Eye on the facing side (sprite flip from Lesson 92).
    final eyeX = player.facing > 0 ? bounds.right - 8 : bounds.left + 8;
    canvas.drawCircle(
      Offset(eyeX, bounds.top + 12),
      3.5,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_ScenePainter oldDelegate) => true;
}
