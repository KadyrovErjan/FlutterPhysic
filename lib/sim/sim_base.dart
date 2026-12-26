import 'package:flutter/foundation.dart';

import '../physics/world.dart';

/// Общая основа сценария: мир, часы и управление воспроизведением.
/// Наследники создают мир в [reset] и могут добавлять свои параметры.
abstract class Sim extends ChangeNotifier {
  World world = World();

  bool running = false;
  bool finished = false;

  /// Модельное время сценария в секундах.
  double simTime = 0;

  /// Замедление времени: 0.25 — в четыре раза медленнее реального.
  double timeScale = 1.0;

  /// Сила (Н), которой соответствует стрелка во всю длину на канвасе.
  double forceFull = 500;

  /// Короткий итог опыта, появляется когда [finished] == true.
  String? outcome;

  /// Ширина лаборатории в метрах (мир x ∈ [0, worldWidth]).
  double worldWidth = 12;

  /// Главная пара сил сценария в текущем кадре (если взаимодействие идёт).
  ForcePair? get mainPair => null;

  /// Модуль силы, действующей на тело B (F₁₂).
  double get forceOnB => mainPair?.magnitude ?? 0;

  /// Модуль силы, действующей на тело A (F₂₁).
  double get forceOnA => mainPair?.magnitude ?? 0;

  void advance(double dt) {
    if (!running || finished) return;
    final clamped = dt.clamp(0.0, 0.034) * timeScale;
    world.step(clamped);
    simTime += clamped;
    afterFrame(clamped);
    notifyListeners();
  }

  /// Вызывается после каждого шага мира.
  @protected
  void afterFrame(double dt) {}

  /// Полный перезапуск сценария с текущими параметрами.
  void reset();

  void setRunning(bool value) {
    if (running == value) return;
    running = value;
    notifyListeners();
  }

  void toggleRun() {
    if (finished) return;
    running = !running;
    notifyListeners();
  }

  void restart() {
    reset();
    notifyListeners();
  }
}
