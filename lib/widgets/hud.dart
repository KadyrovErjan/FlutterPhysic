import 'package:flutter/material.dart';

import '../theme.dart';

String fmtNum(double v, {int digits = 2}) {
  final s = v.toStringAsFixed(digits);
  return s == '-0.00' || s == '-0.0' ? s.substring(1) : s;
}

/// Полоса импульса: p₁, p₂ по отдельности и их сумма.
/// Сумма должна оставаться неизменной — это и есть проверка третьего закона.
class MomentumBar extends StatelessWidget {
  const MomentumBar({
    super.key,
    required this.p1,
    required this.p2,
    required this.scale,
    this.label1 = 'p₁',
    this.label2 = 'p₂',
    this.unit = 'кг·м/с',
  });

  final double p1;
  final double p2;
  final double scale;
  final String label1;
  final String label2;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final total = p1 + p2;
    final safeScale = scale < 1e-6 ? 1.0 : scale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('ИМПУЛЬС СИСТЕМЫ', style: text.labelSmall),
            const Spacer(),
            Text(
              'Σp = ${fmtNum(total)} $unit',
              style: text.titleMedium?.copyWith(
                color: AppColors.ok,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: Gaps.sm),
        SizedBox(
          height: 58,
          child: CustomPaint(
            size: Size.infinite,
            painter: _MomentumPainter(
              p1: p1,
              p2: p2,
              total: total,
              scale: safeScale,
              label1: label1,
              label2: label2,
              unit: unit,
            ),
          ),
        ),
      ],
    );
  }
}

class _MomentumPainter extends CustomPainter {
  _MomentumPainter({
    required this.p1,
    required this.p2,
    required this.total,
    required this.scale,
    required this.label1,
    required this.label2,
    required this.unit,
  });

  final double p1;
  final double p2;
  final double total;
  final double scale;
  final String label1;
  final String label2;
  final String unit;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 30.0;
    const rightPad = 74.0;
    const rowH = 12.0;
    const gap = 11.0;
    final zoneL = leftPad;
    final zoneR = size.width - rightPad;
    final cx = (zoneL + zoneR) / 2;
    final half = (zoneR - zoneL) / 2;

    final rows = <(String, double, Color)>[
      (label1, p1, AppColors.reaction),
      (label2, p2, AppColors.action),
      ('Σp', total, AppColors.ok),
    ];

    final trackPaint = Paint()..color = AppColors.track.withValues(alpha: 0.6);
    final zeroPaint = Paint()
      ..color = AppColors.ink.withValues(alpha: 0.45)
      ..strokeWidth = 1.2;

    for (var i = 0; i < rows.length; i++) {
      final top = i * (rowH + gap);
      final (label, value, color) = rows[i];

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(zoneL, top, zoneR, top + rowH),
          const Radius.circular(4),
        ),
        trackPaint,
      );

      final dx = (value / scale).clamp(-1.0, 1.0) * half;
      if (dx.abs() > 0.5) {
        final rect = Rect.fromLTRB(
          dx >= 0 ? cx : cx + dx,
          top,
          dx >= 0 ? cx + dx : cx,
          top + rowH,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(4)),
          Paint()..color = color,
        );
      }

      canvas.drawLine(Offset(cx, top - 2), Offset(cx, top + rowH + 2), zeroPaint);

      _text(
        canvas,
        label,
        Offset(0, top + rowH / 2),
        TextStyle(
          fontFamily: AppTheme.textFamily,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: i == 2 ? AppColors.ok : color,
        ),
      );
      _textRight(
        canvas,
        '${value >= 0 ? '+' : '−'}${fmtNum(value.abs())}',
        Offset(size.width, top + rowH / 2),
        TextStyle(
          fontFamily: AppTheme.textFamily,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
    }

    // Подпись нуля под первой строкой.
    _textCenter(
      canvas,
      '0',
      Offset(cx, 2 * (rowH + gap) + rowH + 4),
      const TextStyle(
        fontFamily: AppTheme.textFamily,
        fontSize: 10,
        color: AppColors.muted,
      ),
    );
  }

  void _text(Canvas canvas, String s, Offset leftCenter, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, leftCenter - Offset(0, tp.height / 2));
  }

  void _textRight(Canvas canvas, String s, Offset rightCenter, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, rightCenter - Offset(tp.width, tp.height / 2));
  }

  void _textCenter(Canvas canvas, String s, Offset center, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _MomentumPainter old) =>
      old.p1 != p1 || old.p2 != p2 || old.total != total || old.scale != scale;
}

/// «Весы сил»: две полосы в противоположные стороны от общей оси.
/// Длины пропорциональны модулям сил, приложенных к разным телам пары.
class ForceScales extends StatelessWidget {
  const ForceScales({
    super.key,
    required this.fOnB,
    required this.fOnA,
    required this.scale,
    this.caption = 'F₁₂ = F₂₁ в каждый момент',
  });

  /// Модуль силы, действующей на тело B (F₁₂).
  final double fOnB;

  /// Модуль силы, действующей на тело A (F₂₁).
  final double fOnA;

  final double scale;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final safe = scale < 1e-6 ? 1.0 : scale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('ВЕСЫ СИЛ', style: text.labelSmall),
            const Spacer(),
            Text(
              'F₁₂ = ${fmtNum(fOnB, digits: 0)} Н · F₂₁ = ${fmtNum(fOnA, digits: 0)} Н',
              style: text.labelLarge?.copyWith(
                color: AppColors.ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: Gaps.sm),
        SizedBox(
          height: 16,
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FractionallySizedBox(
                    widthFactor: (fOnA / safe).clamp(0.0, 1.0),
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.reaction,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                width: 2,
                height: 16,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                color: AppColors.ink,
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: (fOnB / safe).clamp(0.0, 1.0),
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.action,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, constraints) {
            // На узком экране подписям стрелок нужна вся ширина строки:
            // пояснение по центру не помещается и уступает место.
            final showCaption = constraints.maxWidth >= 480;
            return Row(
              children: [
                Expanded(
                  child: Text('← F₂₁ на тело A', style: text.bodySmall?.copyWith(color: AppColors.reaction)),
                ),
                if (showCaption) Text(caption, style: text.bodySmall),
                Expanded(
                  child: Text(
                    'F₁₂ на тело B →',
                    textAlign: TextAlign.right,
                    style: text.bodySmall?.copyWith(color: AppColors.action),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Показание прибора: подпись, значение с единицей.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.unit = '',
    this.color = AppColors.ink,
  });

  final String label;
  final String value;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: text.labelSmall),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: text.titleLarge?.copyWith(
                    color: color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (unit.isNotEmpty)
                  TextSpan(
                    text: ' $unit',
                    style: text.bodySmall?.copyWith(color: AppColors.muted),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Небольшая плашка-бейдж (например, «замедление ×4»).
class Badge extends StatelessWidget {
  const Badge(this.text, {super.key, this.color = AppColors.ink});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color),
      ),
    );
  }
}
