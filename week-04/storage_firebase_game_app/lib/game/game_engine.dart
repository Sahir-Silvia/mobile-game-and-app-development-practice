// MGD401 — Week 4, Lesson 83: Introduction to the Game Development.
// Core game ideas: a game loop (update -> render, many times per second),
// game state (score, time left, target position), input (tap), and
// win/lose rules. This engine is pure Dart so the rules are testable
// without widgets; the UI drives it with a Ticker (the game loop).
import 'dart:math';

class TapTargetEngine {
  TapTargetEngine({
    Random? random,
    this.roundSeconds = 30,
    this.targetRadius = 0.09,
  }) : _random = random ?? Random() {
    _moveTarget();
  }

  final Random _random;

  /// Round length in seconds.
  final int roundSeconds;

  /// Target radius as a fraction of the play-area width (0..1 coords).
  final double targetRadius;

  int score = 0;
  int misses = 0;
  double timeLeft = 0;
  bool isRunning = false;

  /// Target centre in normalized coordinates (0..1, 0..1).
  double targetX = 0.5;
  double targetY = 0.5;

  bool get isGameOver => !isRunning && timeLeft <= 0 && score + misses > 0;

  void start() {
    score = 0;
    misses = 0;
    timeLeft = roundSeconds.toDouble();
    isRunning = true;
    _moveTarget();
  }

  /// One game-loop step. [dtSeconds] is the time since the last frame.
  void update(double dtSeconds) {
    if (!isRunning) return;
    timeLeft -= dtSeconds;
    if (timeLeft <= 0) {
      timeLeft = 0;
      isRunning = false;
    }
  }

  /// Player tapped at normalized ([x], [y]). Returns true on a hit.
  bool tap(double x, double y) {
    if (!isRunning) return false;
    final dx = x - targetX;
    final dy = y - targetY;
    final hit = sqrt(dx * dx + dy * dy) <= targetRadius;
    if (hit) {
      score++;
      _moveTarget();
    } else {
      misses++;
    }
    return hit;
  }

  void _moveTarget() {
    // Keep the whole target inside the play area.
    final margin = targetRadius;
    targetX = margin + _random.nextDouble() * (1 - 2 * margin);
    targetY = margin + _random.nextDouble() * (1 - 2 * margin);
  }
}
