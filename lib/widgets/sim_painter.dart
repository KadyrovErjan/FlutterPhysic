import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../physics/body.dart';
import '../physics/vec2.dart';
import '../physics/world.dart';
import '../sim/sim_base.dart';
import '../theme.dart';

/// Канвас симуляции: сетка лаборатории в метрах, тела, стрелки скоростей
/// и — главное — пара стрелок сил F₁₂ и F₂₁, равных по длине в каждый кадр.
///
/// Перерисовывается по уведомлению [Sim] (repaint: sim), без пересборки
/// виджетов на каждом кадре.
class SimPainter extends CustomPainter {
  SimPainter({required this.sim}) : super(repaint: sim);

  final Sim sim;

  /// Длина стрелки скорости: метров на 1 м/с.
  static const double velocityMetersPerUnit = 0.22;

  @override
  void paint(Canvas canvas, Size size) {
    final world = sim.world;
    final scale = size.width / sim.worldWidth;
    final centerY = size.height / 2;

    Offset toScreen(Vec2 p) => Offset(p.x * scale, centerY + p.y * scale);

    _paintBackground(canvas, size, scale, centerY);

    // Тела: сначала газ, потом всё остальное.
    for (final b in world.bodies) {
      if (b.kind == BodyKind.exhaust) _paintExhaust(canvas, b, toScreen, scale);
    }
    for (final b in world.bodies) {
      switch (b.kind) {
        case BodyKind.disc:
          _paintDisc(canvas, b, toScreen, scale);
        case BodyKind.cart:
          _paintCart(canvas, b, toScreen, scale);
        case BodyKind.rocket:
          _paintRocket(canvas, b, toScreen, scale);
        case BodyKind.exhaust:
          break;
      }
    }

    // Стрелки скоростей и подписи масс.
    for (final b in world.bodies) {
      if (b.kind == BodyKind.exhaust) continue;
      _paintVelocity(canvas, size, b, toScreen, scale);
    }
    _paintMassLabels(canvas, size, world.bodies, toScreen, scale);

    // Пары сил — поверх всего.
    for (final pair in world.pairs) {
      _paintForcePair(canvas, size, pair, toScreen);
    }
  }

  void _paintBackground(Canvas canvas, Size size, double scale, double centerY) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.surface);

    final grid = Paint()
      ..color = AppColors.border.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    for (var x = 1.0; x < sim.worldWidth; x += 1.0) {
      final px = x * scale;
      canvas.drawLine(Offset(px, 0), Offset(px, size.height), grid);
    }
    for (var y = centerY % scale; y < size.height; y += scale) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    // Ось рельса.
    final rail = Paint()
      ..color = AppColors.ink.withValues(alpha: 0.16)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(0, centerY), Offset(size.width, centerY), rail);
  }

  Color _tintFor(SimBody b) {
    if (b.fixed) return AppColors.ink;
    if (b.id.isOdd) return AppColors.reaction;
    return AppColors.action;
  }

  void _paintDisc(Canvas canvas, SimBody b, Offset Function(Vec2) toScreen, double scale) {
    final c = toScreen(b.pos);
    final r = b.radius * scale;
    final tint = _tintFor(b);

    canvas.drawCircle(c + const Offset(0, 3), r, Paint()..color = const Color(0x141D1C19));
    canvas.drawCircle(c, r, Paint()..color = Color.alphaBlend(tint.withValues(alpha: 0.16), AppColors.surface));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = tint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(c, math.max(2.5, r * 0.12), Paint()..color = tint);
  }

  void _paintCart(Canvas canvas, SimBody b, Offset Function(Vec2) toScreen, double scale) {
    final c = toScreen(b.pos);
    final r = b.radius * scale;
    final tint = _tintFor(b);
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c + Offset(0, -r * 0.35), width: r * 2.0, height: r * 1.15),
      Radius.circular(r * 0.28),
    );
    canvas.drawRRect(
      bodyRect.shift(const Offset(0, 3)),
      Paint()..color = const Color(0x141D1C19),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()..color = Color.alphaBlend(tint.withValues(alpha: 0.16), AppColors.surface),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..color = tint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    final wheelPaint = Paint()..color = AppColors.ink;
    final wheelY = c.dy + r * 0.52;
    canvas.drawCircle(Offset(c.dx - r * 0.55, wheelY), r * 0.24, wheelPaint);
    canvas.drawCircle(Offset(c.dx + r * 0.55, wheelY), r * 0.24, wheelPaint);
  }

  void _paintRocket(Canvas canvas, SimBody b, Offset Function(Vec2) toScreen, double scale) {
    final c = toScreen(b.pos);
    final r = b.radius * scale;
    final tint = _tintFor(b);

    // Сопло.
    final nozzle = Path()
      ..moveTo(c.dx - r * 0.95, c.dy - r * 0.26)
      ..lineTo(c.dx - r * 1.32, c.dy - r * 0.42)
      ..lineTo(c.dx - r * 1.32, c.dy + r * 0.42)
      ..lineTo(c.dx - r * 0.95, c.dy + r * 0.26)
      ..close();
    canvas.drawPath(nozzle, Paint()..color = AppColors.ink.withValues(alpha: 0.75));

    // Корпус с носом.
    final body = Path()
      ..moveTo(c.dx + r * 1.55, c.dy)
      ..quadraticBezierTo(c.dx + r * 0.95, c.dy - r * 0.62, c.dx + r * 0.45, c.dy - r * 0.62)
      ..lineTo(c.dx - r * 0.95, c.dy - r * 0.62)
      ..lineTo(c.dx - r * 0.95, c.dy + r * 0.62)
      ..lineTo(c.dx + r * 0.45, c.dy + r * 0.62)
      ..quadraticBezierTo(c.dx + r * 0.95, c.dy + r * 0.62, c.dx + r * 1.55, c.dy)
      ..close();
    canvas.drawPath(
      body.shift(const Offset(0, 3)),
      Paint()..color = const Color(0x141D1C19),
    );
    canvas.drawPath(
      body,
      Paint()..color = Color.alphaBlend(tint.withValues(alpha: 0.2), AppColors.surface),
    );
    canvas.drawPath(
      body,
      Paint()
        ..color = tint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Иллюминатор.
    final windowCenter = Offset(c.dx + r * 0.15, c.dy);
    canvas.drawCircle(windowCenter, r * 0.24, Paint()..color = AppColors.surface);
    canvas.drawCircle(
      windowCenter,
      r * 0.24,
      Paint()
        ..color = tint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _paintExhaust(Canvas canvas, SimBody b, Offset Function(Vec2) toScreen, double scale) {
    final c = toScreen(b.pos);
    final r = b.radius * scale;
    // Чем дальше от ракеты, тем бледнее сгусток газа.
    final fade = (1.0 - (b.pos.x / 5.5)).clamp(0.15, 1.0);
    canvas.drawCircle(
      c,
      r,
      Paint()..color = AppColors.action.withValues(alpha: 0.55 * fade),
    );
  }

  void _paintMassLabels(
    Canvas canvas,
    Size size,
    List<SimBody> bodies,
    Offset Function(Vec2) toScreen,
    double scale,
  ) {
    final labels = <_MassLabel>[];
    for (final b in bodies) {
      if (b.kind == BodyKind.exhaust) continue;
      final c = toScreen(b.pos);
      final fontPx = (scale * 0.24).clamp(11.0, 15.0);
      final String text;
      if (b.kind == BodyKind.rocket) {
        text = 'ракета ${b.mass.toStringAsFixed(1)} кг';
      } else {
        final sub = b.id == 1 ? '₁' : '₂';
        text = 'm$sub = ${b.mass.toStringAsFixed(1)} кг';
      }
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: AppTheme.textFamily,
            fontSize: fontPx,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      final top = c.dy - b.radius * scale - fontPx - 10;
      labels.add(_MassLabel(tp, Offset(c.dx, top)));
    }

    // Подписи близких тел не должны наезжать друг на друга: разводим их
    // по горизонтали в стороны от середины перекрытия и держим в границах канваса.
    for (var i = 0; i < labels.length; i++) {
      for (var j = i + 1; j < labels.length; j++) {
        final a = labels[i];
        final b = labels[j];
        if ((a.center.dy - b.center.dy).abs() > a.height) continue;
        final overlap = (a.width + b.width) / 2 + 8 - (a.center.dx - b.center.dx).abs();
        if (overlap <= 0) continue;
        final left = a.center.dx <= b.center.dx ? a : b;
        final right = left == a ? b : a;
        left.center = Offset(left.center.dx - overlap / 2, left.center.dy);
        right.center = Offset(right.center.dx + overlap / 2, right.center.dy);
      }
    }
    for (final l in labels) {
      final half = l.width / 2;
      final x = l.center.dx.clamp(half + 4, size.width - half - 4);
      l.tp.paint(canvas, Offset(x - half, l.center.dy - l.height / 2));
    }
  }

  void _paintVelocity(
    Canvas canvas,
    Size size,
    SimBody b,
    Offset Function(Vec2) toScreen,
    double scale,
  ) {
    final speed = b.vel.x;
    if (speed.abs() < 0.04) return;
    final c = toScreen(b.pos);
    final rPx = b.radius * scale;
    final yOffset = switch (b.kind) {
      BodyKind.rocket => 0.0,
      BodyKind.cart => rPx * 1.05,
      _ => rPx + 14,
    };
    final start = Offset(c.dx, c.dy + yOffset);
    final len = speed.abs() * velocityMetersPerUnit * scale;
    final end = Offset(start.dx + (speed > 0 ? len : -len), start.dy);
    _arrow(canvas, start, end, AppColors.ink, width: 2.5, head: 9);
  }

  void _paintForcePair(
    Canvas canvas,
    Size size,
    ForcePair pair,
    Offset Function(Vec2) toScreen,
  ) {
    final full = sim.forceFull;
    if (full <= 0) return;
    final mag = pair.magnitude;
    if (mag < full * 0.004) return;

    final origin = toScreen(pair.point);
    final maxLen = math.min(size.width * 0.30, 132.0);
    final len = (mag / full).clamp(0.06, 1.0) * maxLen;
    final dirVec = pair.forceOnB.length < 1e-9 ? const Vec2(1, 0) : pair.forceOnB.normalizedU;
    final dir = Offset(dirVec.x, dirVec.y);

    // Мягкое свечение в точке контакта — «момент взаимодействия».
    final glowR = 10 + 18 * (mag / full).clamp(0.0, 1.0);
    canvas.drawCircle(
      origin,
      glowR,
      Paint()
        ..color = AppColors.ink.withValues(alpha: 0.08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // F₁₂ — сила со стороны A на B (тело B, цвет «действие»).
    final tipB = origin + dir * len;
    _arrow(canvas, origin, tipB, AppColors.action, width: 3.5, head: 12);
    // F₂₁ — сила со стороны B на A (противоположная, цвет «противодействие»).
    final tipA = origin - dir * len;
    _arrow(canvas, origin, tipA, AppColors.reaction, width: 3.5, head: 12);

    final labelStyle = TextStyle(
      fontFamily: AppTheme.textFamily,
      fontSize: (size.width * 0.028).clamp(12.0, 15.0),
      fontWeight: FontWeight.w700,
    );
    _pillLabel(canvas, 'F₁₂', tipB + dir * 16, labelStyle.copyWith(color: AppColors.action));
    _pillLabel(canvas, 'F₂₁', tipA - dir * 16, labelStyle.copyWith(color: AppColors.reaction));
  }

  void _pillLabel(Canvas canvas, String text, Offset center, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: tp.width + 12, height: tp.height + 6),
      const Radius.circular(6),
    );
    canvas.drawRRect(rect, Paint()..color = AppColors.surface.withValues(alpha: 0.92));
    canvas.drawRRect(
      rect,
      Paint()
        ..color = style.color!.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  void _arrow(
    Canvas canvas,
    Offset from,
    Offset to,
    Color color, {
    double width = 3,
    double head = 10,
  }) {
    final d = to - from;
    final len = d.distance;
    if (len < 1e-3) return;
    final dir = d / len;
    final headLen = math.min(head, len * 0.6);
    final base = to - dir * headLen;
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(from, base, paint);

    final normal = Offset(-dir.dy, dir.dx);
    final headPath = Path()
      ..moveTo(to.dx, to.dy)
      ..lineTo(base.dx + normal.dx * headLen * 0.55, base.dy + normal.dy * headLen * 0.55)
      ..lineTo(base.dx - normal.dx * headLen * 0.55, base.dy - normal.dy * headLen * 0.55)
      ..close();
    canvas.drawPath(headPath, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant SimPainter oldDelegate) => oldDelegate.sim != sim;
}

extension on Vec2 {
  Vec2 get normalizedU => length < 1e-12 ? const Vec2(1, 0) : this * (1 / length);
}

class _MassLabel {
  _MassLabel(this.tp, this.center);

  final TextPainter tp;
  Offset center;

  double get width => tp.width;
  double get height => tp.height;
}
