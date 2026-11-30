part of 'affirmation_motion_artwork.dart';

class RoseReflectionArtwork extends StatelessWidget {
  const RoseReflectionArtwork({
    super.key,
    required this.asset,
    required this.seconds,
  });
  final String asset;
  final double seconds;

  @override
  Widget build(BuildContext context) => _TexturedPlate(
    asset: asset,
    phase: MediaQuery.disableAnimationsOf(context)
        ? 0
        : (seconds % 6) * math.pi / 3,
    painter: _RoseReflection.new,
  );
}

// Positions are registered to the original 350-point cover.
class _RoseReflection extends CustomPainter {
  _RoseReflection(this.texture, this.phase);
  final ui.Image texture;
  final double phase;

  static final _points = [
    for (final point in _SubjectMesh.points) point * (350 / _SubjectMesh.side),
  ];
  static const _stemBase = Offset(239, 267);
  static const _bounds = Rect.fromLTWH(0, 0, 350, 350);

  // The glass rim and brass stay in the base image. Only the lower-right portion
  // of the glass contains the reflection that moves.
  static final _reflection = Path()
    ..addPolygon(const [
      Offset(105, 79),
      Offset(243, 79),
      Offset(248, 96),
      Offset(248, 269),
      Offset(105, 269),
    ], true);

  static double _smoothStep(double value) {
    final t = value.clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 350, size.height / 350);
    canvas.drawImageRect(
      texture,
      Rect.fromLTWH(0, 0, texture.width.toDouble(), texture.height.toDouble()),
      _bounds,
      Paint()..filterQuality = FilterQuality.medium,
    );

    final angle = .03 * math.sin(phase);
    if (angle != 0) {
      final cosine = math.cos(angle);
      final sine = math.sin(angle);
      final coordinates = [
        for (final point in _points) _sample(point, cosine, sine),
      ];
      canvas.clipPath(_reflection);
      _SubjectMesh.draw(
        canvas,
        texture,
        _points,
        textureCoordinates: coordinates,
      );
    }
    canvas.restore();
  }

  static Offset _sample(Offset point, double cosine, double sine) {
    final relative = point - _stemBase;
    final rotated =
        _stemBase +
        Offset(
          relative.dx * cosine + relative.dy * sine,
          relative.dy * cosine - relative.dx * sine,
        );
    // Keep the petals and leaves under one rigid transform. The blend falls
    // on bare glass at the left and above the flower and below the stem.
    final blend =
        _smoothStep((point.dx - 110) / 24) *
        _smoothStep((point.dy - 79) / 9) *
        _smoothStep((269 - point.dy) / 7);
    // Extend the final column of glass behind the brass when it is exposed.
    final sample = Offset.lerp(point, rotated, blend)!;
    final glassEdge = math.min(248.0, 243 + (sample.dy - 79) * 5 / 17);
    return Offset(math.min(sample.dx, glassEdge), sample.dy);
  }

  @override
  bool shouldRepaint(_RoseReflection old) =>
      texture != old.texture || phase != old.phase;
}
