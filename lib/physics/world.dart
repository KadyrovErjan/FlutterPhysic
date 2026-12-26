import 'dart:math' as math;

import 'body.dart';
import 'vec2.dart';

/// Идентификаторы стен для записи пар сил «тело — стена».
const int leftWallId = -1;
const int rightWallId = -2;

/// Пара сил действия и противодействия за текущий кадр.
///
/// [forceOnB] — сила, с которой тело [a] действует на тело [b].
/// На тело [a] в этот же момент действует ровно противоположная сила -[forceOnB].
class ForcePair {
  const ForcePair({
    required this.a,
    required this.b,
    required this.forceOnB,
    required this.point,
    required this.contact,
  });

  final int a;
  final int b;
  final Vec2 forceOnB;
  final Vec2 point;
  final bool contact;

  Vec2 get forceOnA => -forceOnB;
  double get magnitude => forceOnB.length;
}

/// Мир с мягкими (упруго-диссипативными) контактами.
///
/// Третий закон Ньютона здесь не декорация, а конструкция:
/// в каждом подшаге контакт вычисляется один раз как одна величина
/// F = k·Δ − c·v_n, после чего она прикладывается к двум телам
/// с противоположными знаками. Поэтому |F₁₂| == |F₂₁| в каждый момент
/// по построению, а суммарный импульс замкнутой системы сохраняется.
class World {
  World({
    this.contactOmega = 150,
    this.contactZeta = 0.02,
    this.maxSpeed = 80,
  });

  final List<SimBody> bodies = [];

  /// Пары сил последнего кадра (для стрелок и весов сил).
  final List<ForcePair> pairs = [];

  /// Жёсткость контакта задаётся через собственную частоту ω: k = m_прив·ω².
  /// Так контакт одинаково устойчив для любых масс.
  double contactOmega;

  /// Безразмерное затухание контакта ζ. 0 — абсолютно упругий удар.
  double contactZeta;

  double maxSpeed;

  /// Границы лаборатории по X (в метрах). Включены, если [wallsEnabled].
  bool wallsEnabled = false;
  double xMin = 0;
  double xMax = 10;

  /// Пользовательский источник сил (например, тяга ракеты).
  /// Вызывается на каждом подшаге ДО интегрирования.
  void Function(World world, double dt)? onSubstep;

  /// Вызывается на каждом подшаге ПОСЛЕ интегрирования
  /// (удобно для выброса массы с уже обновлённой скоростью).
  void Function(World world, double dt)? onAfterSubstep;

  final Map<int, ForcePair> _framePairs = {};

  void add(SimBody body) => bodies.add(body);

  SimBody? byId(int id) {
    for (final b in bodies) {
      if (b.id == id) return b;
    }
    return null;
  }

  /// Коэффициент восстановления для контакта «пружина + демпфер», который
  /// работает только на сжатие (сила F = max(0, k·Δ − c·v) обрывается на нуле).
  /// Контакт заканчивается раньше половины периода, поэтому связь отличается
  /// от классической exp(−πζ/√(1−ζ²)):
  /// e = exp(−(ζ/√(1−ζ²)) · (π − atan(2ζ/√(1−ζ²)))).
  static double restitutionForZeta(double z) {
    if (z <= 1e-9) return 1;
    final s = math.sqrt(1 - z * z);
    final k = z / s;
    return math.exp(-k * (math.pi - math.atan(2 * k)));
  }

  /// Перевести коэффициент восстановления e ∈ (0, 1] в затухание ζ
  /// обращением [restitutionForZeta] (бисекция, функция монотонна).
  void setRestitution(double e) {
    final clamped = e.clamp(0.05, 1.0);
    if (clamped >= 0.999) {
      contactZeta = 0;
      return;
    }
    var lo = 0.0;
    var hi = 0.9999;
    for (var i = 0; i < 60; i++) {
      final mid = (lo + hi) / 2;
      if (restitutionForZeta(mid) > clamped) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    contactZeta = (lo + hi) / 2;
  }

  double get restitution {
    if (contactZeta <= 1e-9) return 1;
    return restitutionForZeta(contactZeta);
  }

  /// Суммарный импульс всех подвижных тел системы.
  Vec2 totalMomentum() {
    var p = Vec2.zero;
    for (final b in bodies) {
      if (!b.fixed) p = p + b.momentum;
    }
    return p;
  }

  double totalKineticEnergy() {
    var e = 0.0;
    for (final b in bodies) {
      if (!b.fixed) e += b.kineticEnergy;
    }
    return e;
  }

  /// Записать пару сил кадра (если за кадр пара возникла несколько раз,
  /// остаётся вариант с наибольшим модулем — пик удара).
  void recordPair(int a, int b, Vec2 forceOnB, Vec2 point, {bool contact = true}) {
    final key = (a + 8) * 1000003 + (b + 8);
    final existing = _framePairs[key];
    if (existing != null && existing.magnitude >= forceOnB.length) return;
    _framePairs[key] = ForcePair(
      a: a,
      b: b,
      forceOnB: forceOnB,
      point: point,
      contact: contact,
    );
  }

  /// Один кадр симуляции: [frameDt] секунд реального времени,
  /// разбитых на [substeps] подшагов.
  void step(double frameDt, {int substeps = 16}) {
    final dt = frameDt / substeps;
    for (var i = 0; i < substeps; i++) {
      _substep(dt);
    }
    pairs
      ..clear()
      ..addAll(_framePairs.values);
    _framePairs.clear();
  }

  void _substep(double dt) {
    _applyContacts();
    onSubstep?.call(this, dt);
    for (final b in bodies) {
      b.integrate(dt);
      if (!b.fixed) {
        final sp = b.vel.length;
        if (sp > maxSpeed) b.vel = b.vel * (maxSpeed / sp);
      }
    }
    onAfterSubstep?.call(this, dt);
  }

  void _applyContacts() {
    for (var i = 0; i < bodies.length; i++) {
      final a = bodies[i];
      for (var j = i + 1; j < bodies.length; j++) {
        final b = bodies[j];
        if (!a.collides || !b.collides) continue;
        if (a.fixed && b.fixed) continue;
        _contact(a, b);
      }
    }
    if (wallsEnabled) {
      for (final b in bodies) {
        if (b.fixed || !b.collides) continue;
        _wallContact(b, leftWallId, Vec2(1, 0), xMin - (b.pos.x - b.radius));
        _wallContact(b, rightWallId, Vec2(-1, 0), (b.pos.x + b.radius) - xMax);
      }
    }
  }

  void _contact(SimBody a, SimBody b) {
    final delta = b.pos - a.pos;
    final distSq = delta.lengthSquared;
    final sumR = a.radius + b.radius;
    if (distSq >= sumR * sumR) return;

    final dist = math.sqrt(distSq);
    final n = dist < 1e-9 ? const Vec2(1, 0) : delta * (1 / dist);
    final penetration = sumR - dist;

    final invSum = a.invMass + b.invMass;
    if (invSum <= 0) return;
    final mReduced = 1 / invSum;

    final vRel = b.vel - a.vel;
    final vn = vRel.dot(n);
    final k = mReduced * contactOmega * contactOmega;
    final c = 2 * contactZeta * mReduced * contactOmega;
    final fMag = math.max(0.0, k * penetration - c * vn);
    if (fMag <= 0) return;

    final fOnB = n * fMag;
    a.addForce(-fOnB);
    b.addForce(fOnB);
    recordPair(a.id, b.id, fOnB, a.pos + n * (a.radius + penetration * 0.5));
  }

  void _wallContact(SimBody b, int wallId, Vec2 inward, double penetration) {
    if (penetration <= 0) return;
    final vn = b.vel.dot(inward);
    final k = b.mass * contactOmega * contactOmega;
    final c = 2 * contactZeta * b.mass * contactOmega;
    final fMag = math.max(0.0, k * penetration - c * vn);
    if (fMag <= 0) return;

    final fOnBody = inward * fMag;
    b.addForce(fOnBody);
    final contactPoint = Vec2(
      wallId == leftWallId ? xMin : xMax,
      b.pos.y,
    );
    recordPair(wallId, b.id, fOnBody, contactPoint);
  }
}
