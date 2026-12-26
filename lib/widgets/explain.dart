import 'package:flutter/material.dart';

import '../theme.dart';

class ExplainPoint {
  const ExplainPoint(this.heading, this.text);

  final String heading;
  final String text;
}

/// Карточка «Почему это работает»: нумерованные тезисы и вывод.
class ExplainCard extends StatelessWidget {
  const ExplainCard({
    super.key,
    required this.title,
    required this.points,
    this.examplesTitle,
    this.examples = const [],
    this.takeaway,
  });

  final String title;
  final List<ExplainPoint> points;
  final String? examplesTitle;
  final List<String> examples;
  final String? takeaway;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Gaps.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: AppColors.border),
        boxShadow: Shadows.low,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.headlineSmall),
          const SizedBox(height: Gaps.lg),
          for (var i = 0; i < points.length; i++) ...[
            if (i > 0) const SizedBox(height: Gaps.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: text.labelLarge?.copyWith(color: AppColors.surface),
                  ),
                ),
                const SizedBox(width: Gaps.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(points[i].heading, style: text.titleMedium),
                      const SizedBox(height: 2),
                      Text(points[i].text, style: text.bodyMedium?.copyWith(color: AppColors.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ],
          if (examples.isNotEmpty) ...[
            const SizedBox(height: Gaps.xl),
            Text((examplesTitle ?? 'ГДЕ ЭТО ВСТРЕЧАЕТСЯ').toUpperCase(), style: text.labelSmall),
            const SizedBox(height: Gaps.sm),
            Wrap(
              spacing: Gaps.sm,
              runSpacing: Gaps.sm,
              children: [
                for (final e in examples)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.bg,
                      borderRadius: BorderRadius.circular(Radii.pill),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(e, style: text.bodyMedium?.copyWith(color: AppColors.ink)),
                  ),
              ],
            ),
          ],
          if (takeaway != null) ...[
            const SizedBox(height: Gaps.xl),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Gaps.lg),
              decoration: BoxDecoration(
                color: AppColors.ink.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(Radii.card),
                border: Border(
                  left: BorderSide(color: AppColors.ink, width: 3),
                ),
              ),
              child: Text(
                takeaway!,
                style: text.bodyLarge?.copyWith(
                  fontFamily: AppTheme.displayFamily,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
