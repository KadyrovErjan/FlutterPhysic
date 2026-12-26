import 'dart:math' as math;

import '../physics/body.dart';
import '../physics/vec2.dart';
import '../physics/world.dart';
import 'sim_base.dart';

/// Опыт 2. Сжатая пружина расталкивает две тележки на гладком рельсе.
///
/// Пружина действует на тележки одной и той же силой в противоположные
/// стороны (закон Гука и третий закон Ньютона разом). Тележки разлетаются
/// с импульсами, равными по модулю и противоположными по знаку.
class RecoilSim extends Sim {
  RecoilSim() {
    reset();
  }

  double massLeft = 2.0;
  double massRight = 4.0;
  double springK = 120.0;

  static const double naturalLength = 1.7;
  static const double compressionStart = 0.5;
  static const double cartRadius = 0.5;

  late SimBody left;
  late SimBody right;

  bool released = false;
  double postRelease = 0;

  double? v1After;
  double? v2After;

  @override
  void reset() {
    worldWidth = 12;
    timeScale = 0.2;
    simTime = 0;
    finished = false;
    running = true;
    outcome = null;
    released = false;
    postRelease = 0;
    v1After = null;
    v2After = null;

    final w = World();
    final half = (naturalLength - compressionStart) / 2;
    left = SimBody(
      id: 1,
      mass: massLeft,
      pos: Vec2(5.5 - half, 0),
      radius: cartRadius,
      kind: BodyKind.cart,
    );
    right = SimBody(
      id: 2,
      mass: massRight,
      pos: Vec2(5.5 + half, 0),
      radius: cartRadius,
      kind: BodyKind.cart,
    );
    w
      ..add(left)
      ..add(right);

    w.onSubstep = (world, dt) {
      if (released) return;
      final distance = right.pos.x - left.pos.x;
      final compression = naturalLength - distance;
      if (compression > 0) {
        final f = springK * compression;
        left.addForce(Vec2(-f, 0));
        right.addForce(Vec2(f, 0));
        world.recordPair(
          left.id,
          right.id,
          Vec2(f, 0),
          Vec2((left.pos.x + right.pos.x) / 2, 0),
          contact: false,
        );
      } else {
        released = true;
        v1After = left.vel.x;
        v2After = right.vel.x;
        outcome =
            'Пружина отпущена. m₁·v₁ + m₂·v₂ = 0: импульсы равны по модулю и противоположны.';
      }
    };

    forceFull = springK * compressionStart * 1.05;
    world = w;
  }

  @override
  ForcePair? get mainPair {
    for (final p in world.pairs) {
      if (!p.contact && p.a == left.id && p.b == right.id) return p;
    }
    return null;
  }

  /// Скорости из закона сохранения энергии: E = k·x₀² / 2.
  double get predictedV1 {
    final energy = 0.5 * springK * compressionStart * compressionStart;
    return math.sqrt(2 * energy * massRight / (massLeft * (massLeft + massRight)));
  }

  double get predictedV2 {
    final energy = 0.5 * springK * compressionStart * compressionStart;
    return math.sqrt(2 * energy * massLeft / (massRight * (massLeft + massRight)));
  }

  @override
  void afterFrame(double dt) {
    if (!released || finished) return;
    postRelease += dt;
    final offScreen = left.pos.x < 0.4 || right.pos.x > worldWidth - 0.4;
    if (postRelease > 0.45 || offScreen) {
      finished = true;
      running = false;
    }
  }
}
