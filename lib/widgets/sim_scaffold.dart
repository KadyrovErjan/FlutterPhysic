import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../sim/sim_base.dart';
import '../theme.dart';
import 'controls.dart';
import 'explain.dart';
import 'hud.dart';
import 'sim_canvas.dart';

/// Общий каркас экрана опыта: шапка, канвас, приборная панель (HUD),
/// управление и объяснение. Тикает [sim] через Ticker — 60 кадров в секунду.
class SimScreen extends StatefulWidget {
  const SimScreen({
    super.key,
    required this.title,
    required this.lead,
    required this.icon,
    required this.sim,
    required this.canvasLabel,
    required this.legend,
    required this.hudBuilder,
    required this.controlsBuilder,
    required this.explainTitle,
    required this.explainPoints,
    this.examples = const [],
    this.takeaway,
  });

  final String title;
  final String lead;
  final IconData icon;
  final Sim sim;
  final String canvasLabel;
  final List<(Color, String)> legend;
  final Widget Function(BuildContext context, Sim sim) hudBuilder;
  final List<Widget> Function(BuildContext context, Sim sim) controlsBuilder;
  final String explainTitle;
  final List<ExplainPoint> explainPoints;
  final List<String> examples;
  final String? takeaway;

  @override
  State<SimScreen> createState() => _SimScreenState();
}

class _SimScreenState extends State<SimScreen> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (dt > 0) widget.sim.advance(dt);
  }

  @override
  void dispose() {
    _ticker.dispose();
    widget.sim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sim = widget.sim;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Назад в меню',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          'ОПЫТ · ${sim.timeScale < 0.99 ? 'ЗАМЕДЛЕНИЕ ×${(1 / sim.timeScale).round()}' : 'РЕАЛЬНОЕ ВРЕМЯ'}',
          style: text.labelSmall,
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Gaps.lg, Gaps.sm, Gaps.lg, Gaps.xxxl),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Заголовок опыта.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.ink,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(widget.icon, color: AppColors.surface, size: 26),
                      ),
                      const SizedBox(width: Gaps.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.title, style: text.displayMedium),
                            const SizedBox(height: Gaps.xs),
                            Text(widget.lead, style: text.bodyMedium?.copyWith(color: AppColors.muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Gaps.lg),

                  // Канвас.
                  SimCanvas(sim: sim, semanticLabel: widget.canvasLabel),
                  const SizedBox(height: Gaps.md),

                  // Легенда.
                  Wrap(
                    spacing: Gaps.lg,
                    runSpacing: Gaps.sm,
                    children: [
                      for (final (color, label) in widget.legend) _LegendItem(color: color, label: label),
                    ],
                  ),
                  const SizedBox(height: Gaps.lg),

                  // Приборная панель.
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(Gaps.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(Radii.card),
                      border: Border.all(color: AppColors.border),
                      boxShadow: Shadows.low,
                    ),
                    child: AnimatedBuilder(
                      animation: sim,
                      builder: (context, _) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            widget.hudBuilder(context, sim),
                            if (sim.finished && sim.outcome != null) ...[
                              const SizedBox(height: Gaps.lg),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(Gaps.md),
                                decoration: BoxDecoration(
                                  color: AppColors.ok.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.ok.withValues(alpha: 0.3)),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.check_circle_rounded, color: AppColors.ok, size: 20),
                                    const SizedBox(width: Gaps.sm),
                                    Expanded(
                                      child: Text(
                                        sim.outcome!,
                                        style: text.bodyMedium?.copyWith(
                                          color: AppColors.ink,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: Gaps.lg),

                  // Управление.
                  SimButtons(sim: sim),
                  const SizedBox(height: Gaps.sm),
                  for (final c in widget.controlsBuilder(context, sim)) c,
                  const SizedBox(height: Gaps.xl),

                  // Объяснение.
                  ExplainCard(
                    title: widget.explainTitle,
                    points: widget.explainPoints,
                    examples: widget.examples,
                    takeaway: widget.takeaway,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 4,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
