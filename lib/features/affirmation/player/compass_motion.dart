import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

class CompassMotionArtwork extends StatefulWidget {
  const CompassMotionArtwork({
    super.key,
    required this.asset,
    required this.seconds,
  });

  final String asset;
  final double seconds;

  @override
  State<CompassMotionArtwork> createState() => _CompassMotionArtworkState();
}

class _CompassMotionArtworkState extends State<CompassMotionArtwork> {
  ImageStream? _stream;
  ImageInfo? _texture;
  late final _listener = ImageStreamListener(_onImage);

  void _onImage(ImageInfo texture, bool _) {
    _texture?.dispose();
    setState(() => _texture = texture);
  }

  void _resolveImage() {
    final stream = AssetImage(
      widget.asset,
    ).resolve(createLocalImageConfiguration(context));
    if (_stream?.key == stream.key) return;
    _stream?.removeListener(_listener);
    _stream = stream..addListener(_listener);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolveImage();
  }

  @override
  void didUpdateWidget(CompassMotionArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset) _resolveImage();
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _texture?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const period = 20;
    final phase = (widget.seconds % period) * 2 * math.pi / period;
    final texture = _texture;
    if (texture == null) return const SizedBox.expand();
    return CustomPaint(
      painter: _CompassPainter(texture.image, .29 * math.sin(phase)),
    );
  }
}

class _CompassPainter extends CustomPainter {
  const _CompassPainter(this.texture, this.angle);

  final ui.Image texture;
  final double angle;

  static const _canvas = Rect.fromLTWH(0, 0, 350, 350);
  static const _pivot = Offset(174.5, 184.5);

  static final _needle = Path()
    ..moveTo(230, 129.5)
    ..lineTo(187, 181)
    ..quadraticBezierTo(190, 191, 177, 195)
    ..lineTo(120.5, 240)
    ..lineTo(161, 184)
    ..quadraticBezierTo(160, 176, 170, 173)
    ..close();

  static final _repair = Path()
    ..moveTo(228, 122)
    ..quadraticBezierTo(236, 124, 240, 134)
    ..cubicTo(222, 166, 208, 183, 186, 200)
    ..lineTo(122, 249)
    ..quadraticBezierTo(113, 244, 114, 236)
    ..lineTo(154, 176)
    ..quadraticBezierTo(163, 168, 170, 165)
    ..close();

  static final _pin = Path()
    ..addOval(Rect.fromCircle(center: _pivot, radius: 12.5));

  void _rotate(Canvas canvas, double turn) {
    canvas.translate(_pivot.dx, _pivot.dy);
    canvas.rotate(turn);
    canvas.translate(-_pivot.dx, -_pivot.dy);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..filterQuality = FilterQuality.medium;
    final pixels = Rect.fromLTWH(
      0,
      0,
      texture.width.toDouble(),
      texture.height.toDouble(),
    );

    canvas
      ..save()
      ..scale(size.width / _canvas.width, size.height / _canvas.height)
      ..drawImageRect(texture, pixels, _canvas, paint)
      ..saveLayer(_canvas, Paint())
      ..save();

    // Rebuild the dial beneath the needle with the adjacent quadrants, using
    // a soft mask to preserve the continuous texture around the compass rose.
    _rotate(canvas, math.pi / 2);
    canvas
      ..drawImageRect(texture, pixels, _canvas, paint)
      ..restore()
      ..saveLayer(_canvas, Paint()..blendMode = BlendMode.dstIn)
      ..drawPath(
        _repair,
        Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      )
      ..restore()
      ..restore()
      ..save();

    _rotate(canvas, angle);
    canvas
      ..clipPath(_needle)
      ..drawImageRect(texture, pixels, _canvas, paint)
      ..restore()
      ..save()
      ..clipPath(_pin)
      ..drawImageRect(texture, pixels, _canvas, paint)
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(_CompassPainter oldDelegate) =>
      oldDelegate.texture != texture || oldDelegate.angle != angle;
}

class CourseCompassArtwork extends StatelessWidget {
  const CourseCompassArtwork({
    super.key,
    required this.asset,
    required this.seconds,
  });

  final String asset;
  final double seconds;

  @override
  Widget build(BuildContext context) {
    final phase = MediaQuery.disableAnimationsOf(context)
        ? 0.0
        : (seconds % 10) / 10;
    final turn =
        const Interval(
          .04,
          .38,
          curve: Curves.easeInOutCubic,
        ).transform(phase) -
        const Interval(.56, .94, curve: Curves.easeInOutCubic).transform(phase);
    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: CustomPaint(
          foregroundPainter: _CourseNeedle(-.48 + 1.14 * turn),
          child: Image.asset(
            asset,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}

class _CourseNeedle extends CustomPainter {
  const _CourseNeedle(this.angle);

  final double angle;
  static final _north = Path()
    ..moveTo(0, -70)
    ..lineTo(10, 0)
    ..lineTo(-10, 0)
    ..close();
  static final _south = Path()
    ..moveTo(0, 55)
    ..lineTo(10, 0)
    ..lineTo(-10, 0)
    ..close();
  static const _facets = [
    [Color(0xffffdf9e), Color(0xffbd7b48), Color(0xff7e482e)],
    [Color(0xff8a5b9b), Color(0xff492952), Color(0xff341e44)],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 350)
      ..translate(174, 175)
      ..rotate(angle);
    for (final (index, face) in [_north, _south].indexed) {
      canvas.drawShadow(face, const Color(0x77391b34), 2.5, true);
      canvas.drawPath(
        face,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(-10, 0),
            const Offset(10, 0),
            _facets[index],
            const [0, .5, 1],
          ),
      );
      canvas.drawPath(
        face,
        Paint()
          ..color = const Color(0xffaa764b)
          ..style = PaintingStyle.stroke
          ..strokeWidth = .7,
      );
    }
    canvas
      ..restore()
      ..save()
      ..scale(size.width / 350)
      ..drawCircle(
        const Offset(174, 175),
        5.7,
        Paint()..color = const Color(0xff815233),
      )
      ..drawCircle(
        const Offset(174, 175),
        4.7,
        Paint()
          ..shader = ui.Gradient.radial(const Offset(173, 173.7), 7, const [
            Color(0xffffe6b2),
            Color(0xffc88e54),
          ]),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_CourseNeedle oldDelegate) => oldDelegate.angle != angle;
}
