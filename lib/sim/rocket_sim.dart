import 'dart:math' as math;

import '../physics/body.dart';
import '../physics/vec2.dart';
import '../physics/world.dart';
import 'sim_base.dart';

/// Опыт 3. Ракета в пустоте: ракета отбрасывает газ назад, газ толкает
/// ракету вперёд с той же по модулю силой.
///
/// Тяга F = u·μ (скорость истечения × расход) приложена к ракете,
/// а к выброшенному газу — ровно −F. Масса ракеты уменьшается на массу
/// выброшенного газа, поэтому суммарный импульс «ракета + газ» остаётся нулём.
class RocketSim extends Sim {
  RocketSim() {
    reset();
  }

  double dryMass = 1.2;
  double fuelStart = 1.5;
  double exhaustSpeed = 8.0;
  double massFlow = 0.4;

  /// Пакет массы, который вылетает одним сгустком (для наглядности).
  static const double packet = 0.05;

  /// Виртуальный id струи для пары сил «ракета ↔ газ».
  static const int exhaustStreamId = -3;

  late SimBody rocket;

  double fuel = 0;
  double pendingMass = 0;

  /// Суммарный импульс газа, накопленного в пакете: копится в те подшаги,
  /// когда масса реально выброшена, и переносится в частицу при вылете.
  double pendingMomentumX = 0;
  Vec2 goneMomentum = Vec2.zero;
  int _nextId = 100;
  int _packetCounter = 0;

  @override
  void reset() {
    worldWidth = 12;
    timeScale = 1.0;
    simTime = 0;
    finished = false;
    running = true;
    outcome = null;
    fuel = fuelStart;
    pendingMass = 0;
    pendingMomentumX = 0;
    goneMomentum = Vec2.zero;
    _packetCounter = 0;

    final w = World();
    rocket = SimBody(
      id: 1,
      mass: dryMass + fuel,
      pos: const Vec2(2.6, 0),
      radius: 0.55,
      kind: BodyKind.rocket,
      collides: false,
    );
    w.add(rocket);

    w.onSubstep = (world, dt) {
      if (fuel <= 0) return;
      // Сжигаем массу прямо в подшаге: тяга строго равна u·(dm/dt) даже
      // в последнем неполном подшаге, поэтому импульс пары «ракета + газ»
      // сходится в ноль, а не накапливает ошибку.
      final dm = math.min(fuel, massFlow * dt);
      fuel -= dm;
      rocket.mass = dryMass + fuel;
      pendingMass += dm;
      pendingMomentumX += dm * (rocket.vel.x - exhaustSpeed);

      final thrust = exhaustSpeed * dm / dt;
      rocket.addForce(Vec2(thrust, 0));
      world.recordPair(
        rocket.id,
        exhaustStreamId,
        Vec2(-thrust, 0),
        Vec2(rocket.pos.x - rocket.radius * 0.9, rocket.pos.y),
        contact: false,
      );
    };

    forceFull = exhaustSpeed * massFlow * 1.15;
    world = w;
  }

  /// Тяга сейчас: после выработки топлива двигатель уже не работает.
  double get thrust => fuel > 0 ? exhaustSpeed * massFlow : 0;

  /// Импульс ракеты (по X).
  double get pRocketX => rocket.momentum.x;

  /// Суммарный импульс всего выброшенного газа — уже улетевшего за край,
  /// ещё летящего на экране и накопленного в очередном пакете (он уже
  /// покинул ракету, просто рисуется группой раз в несколько кадров).
  double get pExhaustX {
    var p = goneMomentum.x + pendingMomentumX;
    for (final b in world.bodies) {
      if (b.kind == BodyKind.exhaust) p += b.momentum.x;
    }
    return p;
  }

  double get pTotalX => pRocketX + pExhaustX;

  @override
  ForcePair? get mainPair {
    // Пока топливо не кончилось, в мире остаётся пара последнего подшага
    // горения; после выработки двигатель выключен и силы нет.
    if (fuel <= 0) return null;
    for (final p in world.pairs) {
      if (p.b == exhaustStreamId) return p;
    }
    return null;
  }

  @override
  void afterFrame(double dt) {
    if (pendingMass >= packet || (fuel <= 0 && pendingMass > 1e-9)) {
      _emitPacket();
    }

    _reapExhaust();

    if (!finished && fuel <= 0 && rocket.pos.x > worldWidth - 0.9) {
      finished = true;
      running = false;
      outcome =
          'Топливо кончилось. Ракета ушла вперёд, газ — назад, а сумма импульсов так и осталась нулевой.';
    }
  }

  void _emitPacket() {
    final m = pendingMass;
    final vx = pendingMomentumX / m;
    pendingMass = 0;
    pendingMomentumX = 0;
    rocket.mass = dryMass + fuel;

    // Чередуем вертикальный сдвиг только у позиции — на импульс он не влияет.
    final yOffset = (_packetCounter.isEven ? 1 : -1) * (0.06 + 0.04 * (_packetCounter % 3));
    _packetCounter++;

    final particle = SimBody(
      id: _nextId++,
      mass: m,
      pos: Vec2(rocket.pos.x - rocket.radius * 0.95, rocket.pos.y + yOffset),
      vel: Vec2(vx, 0),
      radius: 0.12 + 2.5 * m,
      kind: BodyKind.exhaust,
      collides: false,
    );
    world.add(particle);
  }

  void _reapExhaust() {
    for (var i = world.bodies.length - 1; i >= 0; i--) {
      final b = world.bodies[i];
      if (b.kind != BodyKind.exhaust) continue;
      if (b.pos.x < -1.0) {
        goneMomentum = goneMomentum + b.momentum;
        world.bodies.removeAt(i);
      }
    }
  }
}
