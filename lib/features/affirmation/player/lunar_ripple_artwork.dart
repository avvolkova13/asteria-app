import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

class LunarRippleArtwork extends StatelessWidget {
  const LunarRippleArtwork({
    super.key,
    required this.asset,
    required this.seconds,
  });

  final String asset;
  final double seconds;

  @override
  Widget build(BuildContext context) {
    final time = MediaQuery.disableAnimationsOf(context) ? 0.0 : seconds % 4.8;
    return RepaintBoundary(
      child: CustomPaint(
        foregroundPainter: _WaterDropPainter(time),
        child: Image.asset(
          asset,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

class _WaterDropPainter extends CustomPainter {
  const _WaterDropPainter(this.time);

  final double time;
  static const _surface = Rect.fromLTRB(33, 137, 317, 201);
  static const _dropStart = 74.0;
  static const _impact = .84;
  static final _drop = Path()
    ..moveTo(0, -34)
    ..cubicTo(-1, -26, -11, -18, -11, -11)
    ..cubicTo(-11, -4, -6, 0, 0, 0)
    ..cubicTo(6, 0, 11, -4, 11, -11)
    ..cubicTo(11, -18, 1, -26, 0, -34)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width, size.height) / 350;
    final center = _surface.center;
    canvas
      ..save()
      ..translate(
        (size.width - 350 * scale) / 2,
        (size.height - 350 * scale) / 2,
      )
      ..scale(scale);

    canvas
      ..save()
      ..clipPath(Path()..addOval(_surface));
    final ring = Paint()..style = PaintingStyle.stroke;
    for (var index = 0; index < 3; index++) {
      final age = (time - _impact - index * .21) / 1.8;
      if (age <= 0 || age >= 1) continue;
      final growth = Curves.easeOutCubic.transform(age);
      final opacity = math.min(age * 11, 1.0) * (1 - age) * (1 - age);
      final oval = Rect.fromCenter(
        center: center,
        width: 10 + _surface.width * .91 * growth,
        height: 3 + _surface.height * .82 * growth,
      );
      ring
        ..strokeWidth = 4
        ..color = const Color(0xffaa82f3).withValues(alpha: .82 * opacity);
      canvas.drawOval(oval, ring);
      ring
        ..strokeWidth = 1.7
        ..color = const Color(0xffffefff).withValues(alpha: .98 * opacity);
      canvas.drawOval(oval, ring);
    }
    canvas.restore();

    if (time < _impact) {
      final falling = time / _impact;
      final y = ui.lerpDouble(_dropStart, center.dy, falling * falling)!;
      _paintDrop(canvas, Offset(center.dx, y), 1, 1 + .16 * falling);
    } else if (time > 4.03) {
      final returning = Curves.easeInOut.transform((time - 4.03) / .77);
      _paintDrop(canvas, Offset(center.dx, _dropStart), returning, 1);
    }
    canvas.restore();
  }

  void _paintDrop(Canvas canvas, Offset tip, double opacity, double stretch) {
    canvas
      ..save()
      ..translate(tip.dx, tip.dy)
      ..scale(1, stretch)
      ..drawPath(
        _drop,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(-9, -24),
            const Offset(9, -5),
            [
              const Color(0xfffdf7ff).withValues(alpha: .96 * opacity),
              const Color(0xff9c8af4).withValues(alpha: .64 * opacity),
              const Color(0xffedc8ff).withValues(alpha: .93 * opacity),
            ],
            const [0, .55, 1],
          ),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_WaterDropPainter oldDelegate) => time != oldDelegate.time;
}
