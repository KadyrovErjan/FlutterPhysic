import 'dart:math' as math;

/// Простой неизменяемый 2D-вектор. Чистый Dart — без Flutter, чтобы
/// физику можно было проверять юнит-тестами без запуска приложения.
class Vec2 {
  final double x;
  final double y;

  const Vec2(this.x, this.y);
  static const Vec2 zero = Vec2(0, 0);

  Vec2 operator +(Vec2 other) => Vec2(x + other.x, y + other.y);
  Vec2 operator -(Vec2 other) => Vec2(x - other.x, y - other.y);
  Vec2 operator -() => Vec2(-x, -y);
  Vec2 operator *(double k) => Vec2(x * k, y * k);

  double dot(Vec2 other) => x * other.x + y * other.y;
  double get length => math.sqrt(x * x + y * y);
  double get lengthSquared => x * x + y * y;

  Vec2 get normalized {
    final l = length;
    return l < 1e-12 ? Vec2.zero : Vec2(x / l, y / l);
  }

  @override
  String toString() => 'Vec2(${x.toStringAsFixed(3)}, ${y.toStringAsFixed(3)})';
}
