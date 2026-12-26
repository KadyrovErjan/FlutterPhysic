import 'package:flutter/material.dart';

import '../sim/recoil_sim.dart';
import '../theme.dart';
import '../widgets/controls.dart';
import '../widgets/explain.dart';
import '../widgets/hud.dart';
import '../widgets/sim_scaffold.dart';

class RecoilScreen extends StatefulWidget {
  const RecoilScreen({super.key});

  @override
  State<RecoilScreen> createState() => _RecoilScreenState();
}

class _RecoilScreenState extends State<RecoilScreen> {
  late final RecoilSim _sim = RecoilSim();

  @override
  Widget build(BuildContext context) {
    return SimScreen(
      title: 'Отдача',
      lead:
          'Сжатая пружина расталкивает две тележки. Она действует на каждую с одной и той же силой, только в разные стороны, — тележки разлетаются с равными по модулю импульсами.',
      icon: Icons.swap_horiz_rounded,
      sim: _sim,
      canvasLabel:
          'Анимация: две тележки на рельсе, между ними сжатая пружина. Пока пружина действует, на канвасе видны противоположные стрелки сил F12 и F21 одинаковой длины; затем тележки разъезжаются в разные стороны.',
      legend: const [
        (AppColors.action, 'F₁₂ — сила на правую тележку B'),
        (AppColors.reaction, 'F₂₁ — сила на левую тележку A'),
        (AppColors.ink, 'v — скорость'),
      ],
      hudBuilder: (context, sim) {
        final c = sim as RecoilSim;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MomentumBar(
              p1: c.left.momentum.x,
              p2: c.right.momentum.x,
              scale: c.massLeft * c.predictedV1,
              label1: 'p₁',
              label2: 'p₂',
            ),
            const SizedBox(height: Gaps.lg),
            ForceScales(fOnB: c.forceOnB, fOnA: c.forceOnA, scale: c.forceFull),
            const SizedBox(height: Gaps.lg),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    label: 'СКОРОСТЬ ТЕЛЕЖКИ A',
                    value: fmtNum(c.left.vel.x),
                    unit: 'м/с',
                    color: AppColors.reaction,
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'СКОРОСТЬ ТЕЛЕЖКИ B',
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
                    label: 'ИЗ ЗАКОНА ЭНЕРГИИ: v₁′',
                    value: fmtNum(c.predictedV1),
                    unit: 'м/с',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'ИЗ ЗАКОНА ЭНЕРГИИ: v₂′',
                    value: fmtNum(c.predictedV2),
                    unit: 'м/с',
                  ),
                ),
              ],
            ),
          ],
        );
      },
      controlsBuilder: (context, sim) {
        final c = sim as RecoilSim;
        return [
          ParamSlider(
            label: 'Масса левой тележки, m₁',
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
            label: 'Масса правой тележки, m₂',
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
            label: 'Жёсткость пружины, k',
            value: c.springK,
            min: 40,
            max: 320,
            display: (v) => '${v.toStringAsFixed(0)} Н/м',
            onChanged: (v) => setState(() {
              c.springK = v;
              c.reset();
            }),
          ),
        ];
      },
      explainTitle: 'Почему это работает',
      explainPoints: const [
        ExplainPoint(
          'Одна пружина — две силы',
          'Пружина сжата на Δ и действует на обе тележки силой k·Δ: на левую влево, на правую вправо. Это и есть пара сил третьего закона.',
        ),
        ExplainPoint(
          'Лёгкая разгоняется быстрее',
          'Ускорения обратны массам: a₁/a₂ = m₂/m₁. Импульсы же всегда равны по модулю: m₁·v₁ = −m₂·v₂.',
        ),
        ExplainPoint(
          'Сумма остаётся нулём',
          'До старта система покоится, Σp = 0. Что бы ни делала пружина, импульс правой тележки в каждый момент уравновешен импульсом левой.',
        ),
      ],
      examples: [
        'отдача ружья',
        'прыжок с лодки на берег',
        'пружинные весы между двумя людьми',
        'разлёт осколков при взрыве',
      ],
      takeaway:
          'Чем легче тело, тем большую скорость оно получит от той же силы — но произведение массы на скорость у обоих тел будет одинаковым по модулю.',
    );
  }
}
