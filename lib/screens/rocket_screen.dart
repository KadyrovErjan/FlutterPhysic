import 'package:flutter/material.dart';

import '../sim/rocket_sim.dart';
import '../theme.dart';
import '../widgets/controls.dart';
import '../widgets/explain.dart';
import '../widgets/hud.dart';
import '../widgets/sim_scaffold.dart';

class RocketScreen extends StatefulWidget {
  const RocketScreen({super.key});

  @override
  State<RocketScreen> createState() => _RocketScreenState();
}

class _RocketScreenState extends State<RocketScreen> {
  late final RocketSim _sim = RocketSim();

  @override
  Widget build(BuildContext context) {
    return SimScreen(
      title: 'Ракета',
      lead:
          'Ракета отбрасывает газ назад, а газ толкает ракету вперёд. В пустоте ей не от чего отталкиваться, кроме собственного топлива, — и всё равно она разгоняется.',
      icon: Icons.rocket_launch_rounded,
      sim: _sim,
      canvasLabel:
          'Анимация: ракета летит вправо, из сопла вылетают сгустки газа. У сопла видны две противоположные стрелки: сила на газ F12 направлена назад, сила на ракету F21 — вперёд.',
      legend: const [
        (AppColors.action, 'F₁₂ — сила на выброшенный газ (назад)'),
        (AppColors.reaction, 'F₂₁ — сила на ракету (вперёд)'),
        (AppColors.ink, 'v — скорость ракеты'),
      ],
      hudBuilder: (context, sim) {
        final c = sim as RocketSim;
        final scale = [
          c.pRocketX.abs(),
          c.pExhaustX.abs(),
          1.0,
        ].reduce((a, b) => a > b ? a : b);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MomentumBar(
              p1: c.pRocketX,
              p2: c.pExhaustX,
              scale: scale,
              label1: 'p ракеты',
              label2: 'p газа',
            ),
            const SizedBox(height: Gaps.lg),
            ForceScales(fOnB: c.forceOnB, fOnA: c.forceOnA, scale: c.forceFull),
            const SizedBox(height: Gaps.lg),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    label: 'СКОРОСТЬ РАКЕТЫ',
                    value: fmtNum(c.rocket.vel.x),
                    unit: 'м/с',
                    color: AppColors.reaction,
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'МАССА РАКЕТЫ',
                    value: fmtNum(c.rocket.mass, digits: 1),
                    unit: 'кг',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'ТЯГА, F = u·μ',
                    value: fmtNum(c.thrust, digits: 1),
                    unit: 'Н',
                  ),
                ),
              ],
            ),
          ],
        );
      },
      controlsBuilder: (context, sim) {
        final c = sim as RocketSim;
        return [
          ParamSlider(
            label: 'Сухая масса ракеты',
            value: c.dryMass,
            min: 0.5,
            max: 3,
            display: (v) => '${v.toStringAsFixed(1)} кг',
            onChanged: (v) => setState(() {
              c.dryMass = v;
              c.reset();
            }),
          ),
          ParamSlider(
            label: 'Скорость истечения газа, u',
            value: c.exhaustSpeed,
            min: 4,
            max: 12,
            display: (v) => '${v.toStringAsFixed(1)} м/с',
            onChanged: (v) => setState(() {
              c.exhaustSpeed = v;
              c.reset();
            }),
          ),
          ParamSlider(
            label: 'Расход топлива, μ',
            value: c.massFlow,
            min: 0.15,
            max: 0.8,
            display: (v) => '${v.toStringAsFixed(2)} кг/с',
            onChanged: (v) => setState(() {
              c.massFlow = v;
              c.reset();
            }),
          ),
        ];
      },
      explainTitle: 'Почему это работает',
      explainPoints: const [
        ExplainPoint(
          'Ракета толкает газ — газ толкает ракету',
          'В камере сгорания топливо превращается в газ и с силой выбрасывается назад. По третьему закону газ с той же силой давит на камеру и толкает ракету вперёд.',
        ),
        ExplainPoint(
          'Тяга — это скорость истечения × расход',
          'F = u·μ. Чем быстрее и обильнее выбрасывается газ, тем больше сила. Топливо при этом уносит свою массу, поэтому масса ракеты падает, а скорость растёт.',
        ),
        ExplainPoint(
          'Даже в пустоте импульс не теряется',
          'Ракета и газ — замкнутая система: сколько импульса ушло назад с газом, столько же получила ракета вперёд. На полосе импульса Σp остаётся нулём.',
        ),
      ],
      examples: [
        'запуск ракеты в вакууме',
        'полив из шланга: струя отталкивает шланг',
        'фейерверк',
        'реактивная лодка: вода назад — лодка вперёд',
      ],
      takeaway:
          'Реактивное движение — это третий закон Ньютона в чистом виде: отбросил массу назад — получил импульс вперёд.',
    );
  }
}
