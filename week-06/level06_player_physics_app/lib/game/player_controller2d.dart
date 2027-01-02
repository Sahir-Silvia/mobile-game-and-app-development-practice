import 'character_controller2d.dart';
import 'vec2.dart';

/// Lesson 92 — 2D Player Controller.
///
/// The classic Unity 2D setup from the lesson: read horizontal input
/// (-1 left, 0 idle, 1 right), set the horizontal velocity from
/// [moveSpeed], apply gravity to the vertical velocity, and jump only
/// while grounded. Movement itself is delegated to the
/// [CharacterController2D] (Lesson 94) so the player slides along
/// walls and steps instead of being pushed by physics forces.
class PlayerController2D {
  PlayerController2D({
    required this.controller,
    this.moveSpeed = 220,
    this.jumpSpeed = 520,
    this.gravity = 1400,
  });

  final CharacterController2D controller;

  /// Horizontal speed in units per second.
  final double moveSpeed;

  /// Upward speed given by a jump (y grows downwards, so it is applied
  /// as a negative vertical velocity).
  final double jumpSpeed;

  /// Downward acceleration in units per second squared.
  final double gravity;

  double _verticalVelocity = 0;
  double _input = 0;

  /// -1 facing left, 1 facing right; drives sprite flipping in Unity.
  int facing = 1;

  double get verticalVelocity => _verticalVelocity;

  bool get isGrounded => controller.isGrounded;

  /// Unity's `Input.GetAxisRaw("Horizontal")`, clamped to -1..1.
  void setInput(double axis) {
    _input = axis.clamp(-1, 1).toDouble();
    if (_input > 0) facing = 1;
    if (_input < 0) facing = -1;
  }

  /// Jump button pressed. Only works while grounded, exactly like the
  /// lesson's ground check before applying the jump force.
  bool jump() {
    if (!controller.isGrounded) return false;
    _verticalVelocity = -jumpSpeed;
    return true;
  }

  /// One frame: build the move delta from input + gravity and hand it
  /// to the character controller.
  void update(double dt, List<Rect2D> colliders) {
    _verticalVelocity += gravity * dt;
    final delta = Vec2(_input * moveSpeed * dt, _verticalVelocity * dt);
    controller.move(delta, colliders);
    if (controller.isGrounded && _verticalVelocity > 0) {
      // Landed: stop accumulating fall speed while standing.
      _verticalVelocity = 0;
    }
  }
}
