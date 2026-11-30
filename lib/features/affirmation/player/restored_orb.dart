part of 'affirmation_motion_artwork.dart';

class RestoredOrbArtwork extends StatelessWidget {
  const RestoredOrbArtwork({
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
        : (seconds % 22) * 2 * math.pi / 22,
    painter: _RestoredOrbPainter.new,
  );
}

class _RestoredOrbPainter extends CustomPainter {
  const _RestoredOrbPainter(this.texture, this.angle);

  final ui.Image texture;
  final double angle;

  static const _bounds = Rect.fromLTWH(0, 0, 350, 350);
  static const _center = Offset(174.5, 177);
  static const _radius = Size(113, 117);

  static final _points = [
    for (final point in _SubjectMesh.points) point * (350 / _SubjectMesh.side),
  ];

  // At each latitude the visible hemisphere projects to a horizontal chord.
  // Sample the same illustrated surface in reverse as it turns to the back.
  static final _chords = [for (final point in _points) _chord(point)];

  static ({double side, double front}) _chord(Offset point) {
    final latitude = (point.dy - _center.dy) / _radius.height;
    final width =
        _radius.width * math.sqrt(math.max(0, 1 - latitude * latitude));
    if (width == 0) return (side: 0, front: 0);
    final longitude = ((point.dx - _center.dx) / width).clamp(-1.0, 1.0);
    return (
      side: width * longitude,
      front: width * math.sqrt(1 - longitude * longitude),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final turnX = math.cos(angle);
    final turnZ = math.sin(angle);
    final samples = [
      for (final (index, chord) in _chords.indexed)
        Offset(
          _center.dx + chord.side * turnX - chord.front * turnZ,
          _points[index].dy,
        ),
    ];
    canvas
      ..save()
      ..scale(size.width / 350, size.height / 350)
      ..saveLayer(_bounds, Paint())
      ..drawImageRect(
        texture,
        Rect.fromLTWH(
          0,
          0,
          texture.width.toDouble(),
          texture.height.toDouble(),
        ),
        _bounds,
        Paint()..filterQuality = FilterQuality.medium,
      );
    // The original alpha keeps the exact silhouette through the entire turn.
    _SubjectMesh.draw(
      canvas,
      texture,
      _points,
      textureCoordinates: samples,
      blendMode: BlendMode.srcATop,
    );
    canvas
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(_RestoredOrbPainter oldDelegate) =>
      oldDelegate.texture != texture || oldDelegate.angle != angle;
}
