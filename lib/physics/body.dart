import 'vec2.dart';

enum BodyKind { disc, cart, rocket, exhaust }

/// Тело в симуляции. Масса в кг, скорости в м/с, координаты в метрах.
class SimBody {
  SimBody({
    required this.id,
    required this.mass,
    required this.pos,
    required this.radius,
    this.vel = Vec2.zero,
    this.fixed = false,
    this.kind = BodyKind.disc,
    this.label = '',
    this.collides = true,
  });

  final int id;
  double mass;
  Vec2 pos;
  Vec2 vel;
  double radius;
  final bool fixed;
  final BodyKind kind;
  String label;
  bool collides;

  /// Силы, накопленные в текущем подшаге интегрирования.
  Vec2 stepForce = Vec2.zero;

  double get invMass => fixed ? 0 : 1 / mass;

  Vec2 get momentum => vel * mass;

  double get kineticEnergy => 0.5 * mass * vel.lengthSquared;

  void addForce(Vec2 f) {
    stepForce = stepForce + f;
  }

  /// Полушаг симплектического Эйлера: сначала скорость от силы, потом позиция.
  /// Такой интегратор сохраняет импульс пары «действие — противодействие»
  /// с точностью до машинной погрешности.
  void integrate(double dt) {
    if (fixed) {
      stepForce = Vec2.zero;
      return;
    }
    vel = vel + stepForce * (invMass * dt);
    pos = pos + vel * dt;
    stepForce = Vec2.zero;
  }
}
