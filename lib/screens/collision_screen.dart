import 'package:flutter/material.dart';

import '../sim/collision_sim.dart';
import '../theme.dart';
import '../widgets/controls.dart';
import '../widgets/explain.dart';
import '../widgets/hud.dart';
import '../widgets/sim_scaffold.dart';

class CollisionScreen extends StatefulWidget {
  const CollisionScreen({super.key});

  @override
  State<CollisionScreen> createState() => _CollisionScreenState();
}

class _CollisionScreenState extends State<CollisionScreen> {
  late final CollisionSim _sim = CollisionSim();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SimScreen(
      title: 'Столкновение',
      lead:
          'Два диска на гладком рельсе сближаются. В момент касания они давят друг на друга: F₁₂ и F₂₁ равны по длине и смотрят в противоположные стороны.',
      icon: Icons.compare_arrows_rounded,
      sim: _sim,
      canvasLabel:
          'Анимация: два диска сталкиваются на рельсе. В момент удара на канвасе появляются противоположные стрелки сил F12 и F21 одинаковой длины.',
      legend: const [
        (AppColors.action, 'F₁₂ — сила на тело B'),
        (AppColors.reaction, 'F₂₁ — сила на тело A'),
        (AppColors.ink, 'v — скорость'),
      ],
      hudBuilder: (context, sim) {
        final c = sim as CollisionSim;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MomentumBar(
              p1: c.left.momentum.x,
              p2: c.right.momentum.x,
              scale: c.momentumBefore,
            ),
            const SizedBox(height: Gaps.lg),
            ForceScales(fOnB: c.forceOnB, fOnA: c.forceOnA, scale: c.forceFull),
            const SizedBox(height: Gaps.lg),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    label: 'СКОРОСТЬ A СЕЙЧАС',
                    value: fmtNum(c.left.vel.x),
                    unit: 'м/с',
                    color: AppColors.reaction,
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'СКОРОСТЬ B СЕЙЧАС',
                    value: fmtNum(c.right.vel.x),
                    unit: 'м/с',
                    color: AppColors.action,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gaps.md),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    label: 'ФОРМУЛА: v₁′ ПОСЛЕ УДАРА',
                    value: fmtNum(c.predictedV1),
                    unit: 'м/с',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'ФОРМУЛА: v₂′ ПОСЛЕ УДАРА',
                    value: fmtNum(c.predictedV2),
                    unit: 'м/с',
                  ),
                ),
              ],
            ),
            if (c.measuredV1 != null) ...[
              const SizedBox(height: Gaps.md),
              Text(
                'Замер симуляции после удара: v₁ = ${fmtNum(c.measuredV1!)} м/с, v₂ = ${fmtNum(c.measuredV2!)} м/с.',
                style: text.bodyMedium,
              ),
            ],
          ],
        );
      },
      controlsBuilder: (context, sim) {
        final c = sim as CollisionSim;
        return [
          ParamSlider(
            label: 'Масса диска A, m₁',
            value: c.massLeft,
            min: 1,
            max: 10,
            display: (v) => '${v.toStringAsFixed(1)} кг',
            onChanged: (v) => setState(() {
              c.massLeft = v;
              c.reset();
            }),
          ),
          ParamSlider(
            label: 'Масса диска B, m₂',
            value: c.massRight,
            min: 1,
            max: 10,
            display: (v) => '${v.toStringAsFixed(1)} кг',
            onChanged: (v) => setState(() {
              c.massRight = v;
              c.reset();
            }),
          ),
          ParamSlider(
            label: 'Скорость диска A, v₁',
            value: c.speedLeft,
            min: 1,
            max: 7,
            display: (v) => '${v.toStringAsFixed(1)} м/с',
            onChanged: (v) => setState(() {
              c.speedLeft = v;
              c.reset();
            }),
          ),
          ParamSlider(
            label: 'Упругость удара, e',
            value: c.restitution,
            min: 0.3,
            max: 1,
            display: (v) => v >= 0.995 ? '1.00 · упругий' : v.toStringAsFixed(2),
            onChanged: (v) => setState(() {
              c.restitution = v;
              c.reset();
            }),
          ),
        ];
      },
      explainTitle: 'Почему это работает',
      explainPoints: const [
        ExplainPoint(
          'Сила рождается только в паре',
          'Диск A давит на B — и в ту же миллисекунду B давит на A. В движке это одна величина F = k·Δ − c·v, приложенная к двум телам с противоположными знаками.',
        ),
        ExplainPoint(
          'Что видно на приборах',
          'Стрелки F₁₂ и F₂₁ всегда одной длины, «весы сил» сходятся, а сумма импульсов Σp не меняется ни до, ни во время, ни после удара.',
        ),
        ExplainPoint(
          'Почему импульс сохраняется',
          'Из F₁₂ = −F₂₁ следует m₁·a₁ = −m₂·a₂: сколько импульса получил B, столько же потерял A. Поэтому p₁ + p₂ = const, а при упругом ударе сохраняется и энергия.',
        ),
      ],
      examples: [
        'молоток и гвоздь',
        'бильярдные шары',
        'лодка и брошенный камень',
        'шаг человека по земле',
        'конькобежец у борта',
      ],
      takeaway:
          'Импульс не берётся из ниоткуда: он только переходит от одного тела к другому — поровну и в противоположные стороны.',
    );
  }
}
