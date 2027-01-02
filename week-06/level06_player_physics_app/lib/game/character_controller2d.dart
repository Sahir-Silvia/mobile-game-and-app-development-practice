import 'vec2.dart';

/// Lesson 94 — Character Controller.
///
/// Unlike a Rigidbody, a character controller is NOT pushed around by
/// physics forces. Code asks it to [move] by a delta each frame and the
/// controller slides along colliders, reports whether it is grounded,
/// and can climb small steps up to [stepOffset] (Unity's Character
/// Controller "Step Offset" and "Slope Limit" ideas, simplified to
/// axis-aligned boxes).
class Rect2D {
  const Rect2D(this.left, this.top, this.width, this.height);

  final double left;
  final double top;
  final double width;
  final double height;

  double get right => left + width;
  double get bottom => top + height;

  bool overlaps(Rect2D other) =>
      left < other.right &&
      right > other.left &&
      top < other.bottom &&
      bottom > other.top;
}

class CharacterController2D {
  CharacterController2D({
    required this.position,
    this.width = 28,
    this.height = 44,
    this.stepOffset = 12,
  });

  /// Top-left corner of the character capsule (treated as a box here).
  Vec2 position;

  final double width;
  final double height;

  /// Highest ledge the controller climbs automatically while walking.
  final double stepOffset;

  bool _isGrounded = false;

  /// True when the last [move] ended standing on a collider below.
  bool get isGrounded => _isGrounded;

  Rect2D get bounds => Rect2D(position.x, position.y, width, height);

  /// Move by [delta], colliding with [colliders]. Horizontal movement
  /// is resolved first (with step-up), then vertical movement, which
  /// sets [isGrounded]. Returns the delta actually travelled.
  Vec2 move(Vec2 delta, List<Rect2D> colliders) {
    final start = position;

    // --- Horizontal ---
    position = Vec2(position.x + delta.x, position.y);
    for (final collider in colliders) {
      if (!bounds.overlaps(collider)) continue;
      // Try stepping up onto a low ledge instead of being blocked.
      final stepped = Rect2D(position.x, collider.top - height, width, height);
      final stepHeight = bounds.bottom - collider.top;
      if (delta.x != 0 &&
          stepHeight > 0 &&
          stepHeight <= stepOffset &&
          !colliders.any((c) => c != collider && stepped.overlaps(c))) {
        position = Vec2(position.x, collider.top - height);
        continue;
      }
      // Blocked by a wall: clamp against its side.
      if (delta.x > 0) {
        position = Vec2(collider.left - width, position.y);
      } else if (delta.x < 0) {
        position = Vec2(collider.right, position.y);
      }
    }

    // --- Vertical ---
    _isGrounded = false;
    position = Vec2(position.x, position.y + delta.y);
    for (final collider in colliders) {
      if (!bounds.overlaps(collider)) continue;
      if (delta.y > 0) {
        // Falling onto a floor.
        position = Vec2(position.x, collider.top - height);
        _isGrounded = true;
      } else if (delta.y < 0) {
        // Bumping the head on a ceiling.
        position = Vec2(position.x, collider.bottom);
      }
    }
    // Standing exactly on a surface counts as grounded even with no
    // vertical delta this frame (gravity keeps pressing down).
    if (!_isGrounded && delta.y >= 0) {
      for (final collider in colliders) {
        final feetOnTop =
            (bounds.bottom - collider.top).abs() < 0.001 &&
            bounds.left < collider.right &&
            bounds.right > collider.left;
        if (feetOnTop) {
          _isGrounded = true;
          break;
        }
      }
    }

    return Vec2(position.x - start.x, position.y - start.y);
  }
}
