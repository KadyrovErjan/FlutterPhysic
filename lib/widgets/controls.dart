import 'package:flutter/material.dart';

import '../sim/sim_base.dart';
import '../theme.dart';

/// Слайдер параметра: название слева, значение справа, сам слайдер на всю
/// ширину с зоной касания 48 px.
class ParamSlider extends StatelessWidget {
  const ParamSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.display,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String Function(double) display;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final v = value.clamp(min, max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: text.titleMedium)),
            Text(
              display(v),
              style: text.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        Slider(
          value: v,
          min: min,
          max: max,
          onChanged: onChanged,
          semanticFormatterCallback: (x) => '$label: ${display(x)}',
        ),
      ],
    );
  }
}

/// Кнопки запуска: пауза / продолжить / повторить.
class SimButtons extends StatelessWidget {
  const SimButtons({super.key, required this.sim});

  final Sim sim;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: sim,
      builder: (context, _) {
        if (sim.finished) {
          return Row(
            children: [
              FilledButton.icon(
                onPressed: sim.restart,
                icon: const Icon(Icons.replay_rounded, size: 20),
                label: const Text('Повторить опыт'),
              ),
            ],
          );
        }
        return Wrap(
          spacing: Gaps.sm,
          runSpacing: Gaps.sm,
          children: [
            FilledButton.icon(
              onPressed: sim.toggleRun,
              icon: Icon(
                sim.running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 20,
              ),
              label: Text(sim.running ? 'Пауза' : 'Продолжить'),
            ),
            OutlinedButton.icon(
              onPressed: sim.restart,
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: const Text('Заново'),
            ),
          ],
        );
      },
    );
  }
}
