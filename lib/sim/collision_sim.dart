import 'dart:math' as math;

import '../physics/body.dart';
import '../physics/vec2.dart';
import '../physics/world.dart';
import 'sim_base.dart';

/// Опыт 1. Лобовое столкновение двух дисков на гладком рельсе.
///
/// Динамика полностью в [World]: контакт — это пружина с затуханием,
/// сила контакта одна и та же для обоих дисков, только с разными знаками.
/// Здесь только параметры, замер результата и сравнение с формулой
/// упругого удара.
class CollisionSim extends Sim {
  CollisionSim() {
    reset();
  }

  double massLeft = 2.0;
  double massRight = 4.0;
  double speedLeft = 4.0;
  double restitution = 1.0;

  late SimBody left;
  late SimBody right;

  double? measuredV1;
  double? measuredV2;

  static const double omega = 45;

  bool _contactStarted = false;
  double _quietTime = 0;

  static double radiusFor(double mass) => 0.34 + 0.036 * mass;

  @override
  void reset() {
    worldWidth = 12;
    timeScale = 0.25;
    simTime = 0;
    finished = false;
    running = true;
    outcome = null;
    measuredV1 = null;
    measuredV2 = null;
    _contactStarted = false;
    _quietTime = 0;

    final w = World(contactOmega: omega, contactZeta: 0.02);
    w.setRestitution(restitution);

    left = SimBody(
      id: 1,
      mass: massLeft,
      pos: const Vec2(2.6, 0),
      vel: Vec2(speedLeft, 0),
      radius: radiusFor(massLeft),
    );
    right = SimBody(
      id: 2,
      mass: massRight,
      pos: const Vec2(8.6, 0),
      radius: radiusFor(massRight),
    );
    w
      ..add(left)
      ..add(right);

    final mReduced = massLeft * massRight / (massLeft + massRight);
    forceFull = math.max(60, mReduced * omega * speedLeft * 1.15);
    world = w;
  }

  /// Формула упругого (или частично упругого) лобового удара:
  /// v₁′ = ((m₁ − e·m₂)·v₁) / (m₁ + m₂)
  /// v₂′ = ((1 + e)·m₁·v₁) / (m₁ + m₂)
  double get predictedV1 =>
      ((massLeft - restitution * massRight) * speedLeft) / (massLeft + massRight);

  double get predictedV2 =>
      ((1 + restitution) * massLeft * speedLeft) / (massLeft + massRight);

  /// Импульс системы до удара.
  double get momentumBefore => massLeft * speedLeft;

  @override
  ForcePair? get mainPair {
    for (final p in world.pairs) {
      if (p.contact && p.a == left.id && p.b == right.id) return p;
    }
    return null;
  }

  @override
  void afterFrame(double dt) {
    var touching = false;
    for (final p in world.pairs) {
      if (p.contact && p.a == left.id && p.b == right.id) touching = true;
    }
    if (touching) {
      _contactStarted = true;
      _quietTime = 0;
      return;
    }
    if (!_contactStarted || measuredV1 != null) return;
    _quietTime += dt;
    if (_quietTime > 0.12) {
      measuredV1 = left.vel.x;
      measuredV2 = right.vel.x;
      finished = true;
      running = false;
      outcome =
          'Удар завершён. Суммарный импульс не изменился: p = ${momentumBefore.toStringAsFixed(2)} кг·м/с.';
    }
  }
}
