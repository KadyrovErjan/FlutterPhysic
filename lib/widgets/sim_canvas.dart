import 'package:flutter/material.dart';

import '../sim/sim_base.dart';
import '../theme.dart';
import 'sim_painter.dart';

/// Карточка канваса с адаптивными пропорциями: на телефоне повыше,
/// на широком экране — широкий «стол лаборатории».
class SimCanvas extends StatelessWidget {
  const SimCanvas({super.key, required this.sim, required this.semanticLabel});

  final Sim sim;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final ratio = width < 600 ? 1.5 : 2.35;
    return Semantics(
      image: true,
      label: semanticLabel,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(Radii.card),
          border: Border.all(color: AppColors.border),
          boxShadow: Shadows.low,
        ),
        clipBehavior: Clip.antiAlias,
        child: AspectRatio(
          aspectRatio: ratio,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: SimPainter(sim: sim),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}
