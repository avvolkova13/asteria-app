part of 'affirmation_motion_artwork.dart';

class CastingMotionArtwork extends StatelessWidget {
  const CastingMotionArtwork({
    super.key,
    required this.asset,
    required this.seconds,
  });

  final String asset;
  final double seconds;
  static const period = 6.4;

  @override
  Widget build(BuildContext context) => _TexturedPlate(
    asset: asset,
    phase: MediaQuery.disableAnimationsOf(context)
        ? 0
        : (seconds % period) * 2 * math.pi / period,
    painter: _CastingPainter.new,
  );
}

class _CastingPainter extends CustomPainter {
  const _CastingPainter(this.texture, this.phase);

  final ui.Image texture;
  final double phase;

  static const _bounds = Rect.fromLTWH(0, 0, 350, 350);
  static const _pivot = Offset(265, 270);

  // Only the joint needs tracing. Outside it the texture supplies the alpha.
  static final _casting = Path()
    ..moveTo(239, 107)
    ..lineTo(350, 107)
    ..lineTo(350, 310)
    ..lineTo(193, 310)
    ..cubicTo(194, 287, 195, 267, 200, 254)
    ..cubicTo(203, 240, 203.5, 229, 210, 220)
    ..cubicTo(214, 212, 223, 206, 231, 205.4)
    ..cubicTo(238, 204.6, 243, 205, 250, 207)
    ..lineTo(239, 192)
    ..close();

  static final _mold = Path.combine(
    PathOperation.difference,
    Path()..addRect(_bounds),
    _casting,
  );

  // Continue the curve behind the casting using texture from the same rim.
  static final _hiddenRim = Path()
    ..moveTo(231.6, 199)
    ..cubicTo(230.7, 233, 217, 255.8, 197, 264.7)
    ..cubicTo(192, 268, 186, 271.4, 180, 272.4)
    ..lineTo(180, 260)
    ..cubicTo(200, 249, 202, 218, 217, 201)
    ..close();

  static final _rimTextureTransform =
      (Matrix4.identity()
            ..setEntry(0, 1, -.60)
            ..setTranslationRaw(91, 78, 0))
          .storage;

  void _drawPlate(Canvas canvas) {
    canvas.drawImageRect(
      texture,
      Rect.fromLTWH(0, 0, texture.width.toDouble(), texture.height.toDouble()),
      _bounds,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final separation = (1 - math.cos(phase)) / 2;
    canvas
      ..save()
      ..scale(size.width / _bounds.width, size.height / _bounds.height);

    if (separation < .00001) {
      _drawPlate(canvas);
      canvas.restore();
      return;
    }

    canvas
      ..save()
      ..clipPath(_hiddenRim)
      ..transform(_rimTextureTransform);
    _drawPlate(canvas);
    canvas
      ..restore()
      ..save()
      ..clipPath(_mold);
    _drawPlate(canvas);
    canvas
      ..restore()
      ..save()
      ..translate(_pivot.dx + 16 * separation, _pivot.dy - 8 * separation)
      ..rotate(math.pi / 75 * separation)
      ..translate(-_pivot.dx, -_pivot.dy)
      ..clipPath(_casting);
    _drawPlate(canvas);
    canvas
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(_CastingPainter old) =>
      old.texture != texture || old.phase != phase;
}
