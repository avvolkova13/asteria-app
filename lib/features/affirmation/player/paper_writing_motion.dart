import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

class PaperWritingArtwork extends StatelessWidget {
  const PaperWritingArtwork({
    super.key,
    required this.asset,
    required this.seconds,
  });

  final String asset;
  final double seconds;

  static const _restTip = Offset(79, 215);
  static final _firstLine =
      (Path()
            ..moveTo(63, 194)
            ..relativeCubicTo(4, 0, 8, -14, 11, -12)
            ..relativeCubicTo(3, 3, -6, 13, -1, 10)
            ..relativeCubicTo(5, -4, 8, -10, 10, -7)
            ..relativeCubicTo(1, 5, 5, 1, 11, -2)
            ..relativeCubicTo(5, -2, 6, -9, 9, -9)
            ..relativeCubicTo(4, 2, -4, 10, 1, 8)
            ..relativeCubicTo(7, -3, 8, -7, 11, -6)
            ..relativeCubicTo(6, 4, 8, -6, 20, -8))
          .computeMetrics()
          .single;
  static final _secondLine =
      (Path()
            ..moveTo(77, 224)
            ..relativeCubicTo(4, -1, 8, -12, 10, -10)
            ..relativeCubicTo(4, 4, -5, 12, 0, 9)
            ..relativeCubicTo(6, -4, 7, -9, 10, -8)
            ..relativeCubicTo(4, 6, 6, -4, 13, -6)
            ..relativeCubicTo(4, -2, 4, -7, 7, -6)
            ..relativeCubicTo(2, 2, -3, 9, 2, 6)
            ..relativeCubicTo(7, -4, 15, -6, 23, -9))
          .computeMetrics()
          .single;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Image.asset(
        asset,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      );
    }
    final directory = asset.substring(0, asset.lastIndexOf('/'));
    final time = seconds % 6.4;
    // Approach, write both lines with a short lift between them, then rest.
    double ease(double start, double end) => Curves.easeInOutSine.transform(
      ((time - start) / (end - start)).clamp(0, 1),
    );
    Offset lineTip(PathMetric line, double progress) =>
        line.getTangentForOffset(line.length * progress)!.position;

    final first = ease(.54, 2.26);
    final second = ease(2.79, 4.43);
    final approach = ease(0, .54);
    final between = ease(2.26, 2.79);
    final returning = ease(5.1, 6.18);
    final firstTip = lineTip(_firstLine, first);
    final secondTip = lineTip(_secondLine, second);

    final tip = time < .54
        ? Offset.lerp(
            _restTip,
            firstTip,
            approach,
          )!.translate(0, -11 * math.sin(math.pi * approach))
        : time < 2.26
        ? firstTip
        : time < 2.79
        ? Offset.lerp(
            firstTip,
            secondTip,
            between,
          )!.translate(0, -13 * math.sin(math.pi * between))
        : Offset.lerp(
            secondTip,
            _restTip,
            returning,
          )!.translate(0, -13 * math.sin(math.pi * returning));
    final angle =
        -.24 * approach * (1 - returning) +
        .018 * (math.sin(first * 5 * math.pi) + math.sin(second * 5 * math.pi));

    return RepaintBoundary(
      child: FittedBox(
        child: SizedBox.square(
          dimension: 350,
          child: Stack(
            alignment: Alignment.center,
            fit: StackFit.expand,
            children: [
              Image.asset(
                '$directory/thoughts-paper.webp',
                excludeFromSemantics: true,
              ),
              CustomPaint(
                painter: _Graphite(
                  _firstLine.extractPath(0, _firstLine.length * first)..addPath(
                    _secondLine.extractPath(0, _secondLine.length * second),
                    Offset.zero,
                  ),
                  1 - ease(5, 6.2),
                ),
              ),
              Transform.translate(
                offset: tip - _restTip,
                child: Transform.rotate(
                  alignment: const Alignment(
                    2 * 79 / 350 - 1,
                    2 * 215 / 350 - 1,
                  ),
                  angle: angle,
                  child: Image.asset(
                    '$directory/thoughts-pencil.webp',
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Graphite extends CustomPainter {
  const _Graphite(this.strokes, this.opacity);

  final Path strokes;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      strokes,
      Paint()
        ..color = const Color(0xff543d44).withValues(alpha: .88 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.65,
    );
  }

  @override
  bool shouldRepaint(_Graphite previous) =>
      strokes != previous.strokes || opacity != previous.opacity;
}
