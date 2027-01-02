import 'vec2.dart';

/// Lesson 93 — Game Objects with Physics using Rigidbody.
///
/// A simplified stand-in for Unity's `Rigidbody2D`: the body owns a
/// position and velocity, gravity accelerates it every physics step,
/// forces/impulses change its velocity, and it bounces off the ground
/// according to its [bounciness] (Unity's physics-material restitution).
class RigidBody2D {
  RigidBody2D({
    required this.position,
    this.velocity = Vec2.zero,
    this.mass = 1,
    this.gravityScale = 1,
    this.bounciness = 0,
    this.isKinematic = false,
    this.radius = 14,
  });

  /// Centre of the body, in world units.
  Vec2 position;

  /// Current velocity in units per second.
  Vec2 velocity;

  /// Heavier bodies need a bigger force for the same acceleration.
  final double mass;

  /// Multiplier on world gravity (0 = floats, 1 = normal, 2 = heavy).
  final double gravityScale;

  /// Restitution: 0 = no bounce, 1 = perfectly elastic bounce.
  final double bounciness;

  /// Kinematic bodies are moved by code only; physics never moves them.
  final bool isKinematic;

  /// Collision radius used for the ground check.
  final double radius;

  Vec2 _pendingForce = Vec2.zero;

  /// Unity's `AddForce`: a continuous push, applied over the next step.
  void addForce(Vec2 force) {
    _pendingForce = _pendingForce + force;
  }

  /// Unity's `AddForce(..., ForceMode2D.Impulse)`: an instant velocity
  /// change, divided by mass — like a jump pad or an explosion kick.
  void addImpulse(Vec2 impulse) {
    if (isKinematic) return;
    velocity = velocity + Vec2(impulse.x / mass, impulse.y / mass);
  }

  /// One physics step: integrate forces, gravity and position, then
  /// resolve the ground collision at [groundY] (top surface of ground).
  void step(double dt, {required double gravity, required double groundY}) {
    if (isKinematic) return;

    // F = m * a  ->  a = F / m
    final acceleration = Vec2(
      _pendingForce.x / mass,
      _pendingForce.y / mass + gravity * gravityScale,
    );
    _pendingForce = Vec2.zero;

    velocity = velocity + acceleration * dt;
    position = position + velocity * dt;

    final floorContactY = groundY - radius;
    if (position.y > floorContactY) {
      position = Vec2(position.x, floorContactY);
      if (velocity.y > 0) {
        // Reflect the fall speed, scaled by bounciness. Tiny bounces are
        // treated as rest so the body settles instead of jittering.
        final bounceSpeed = -velocity.y * bounciness;
        velocity = Vec2(velocity.x, bounceSpeed.abs() < 30 ? 0 : bounceSpeed);
      }
    }
  }

  bool get isRestingOnGround => velocity.y == 0;
}
