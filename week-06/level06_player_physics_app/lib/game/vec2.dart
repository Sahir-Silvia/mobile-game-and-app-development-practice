/// A tiny 2D vector, the equivalent of Unity's `Vector2`.
///
/// Screen coordinates are used throughout this practice: x grows to the
/// right and y grows downwards, so gravity is a positive y acceleration.
class Vec2 {
  const Vec2(this.x, this.y);

  static const Vec2 zero = Vec2(0, 0);

  final double x;
  final double y;

  Vec2 operator +(Vec2 other) => Vec2(x + other.x, y + other.y);

  Vec2 operator -(Vec2 other) => Vec2(x - other.x, y - other.y);

  Vec2 operator *(double scale) => Vec2(x * scale, y * scale);

  @override
  String toString() => 'Vec2($x, $y)';
}
