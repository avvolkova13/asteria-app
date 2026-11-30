part of 'affirmation_motion_artwork.dart';

class AbacusArtwork extends StatelessWidget {
  const AbacusArtwork({super.key, required this.asset, required this.seconds});

  final String asset;
  final double seconds;

  @override
  Widget build(BuildContext context) => _TexturedPlate(
    asset: asset,
    phase: MediaQuery.disableAnimationsOf(context)
        ? 0
        : seconds * 2 * math.pi / 5,
    painter: _Abacus.new,
  );
}

class _Abacus extends CustomPainter {
  _Abacus(this.texture, this.phase);

  final ui.Image texture;
  final double phase;
  static const plate = Rect.fromLTWH(0, 0, 350, 350);
  static final bead = Path()
    ..moveTo(134, 102)
    ..cubicTo(140, 103, 143, 108, 141.5, 114)
    ..cubicTo(143, 121, 139, 130, 133, 130)
    ..cubicTo(120, 128, 120, 105, 134, 102)
    ..close();
  static final beadFootprint = Path()
    ..addOval(const Rect.fromLTRB(119, 100, 148, 133));
  static final rearBeam = Path()
    ..moveTo(161, 250)
    ..lineTo(224, 253)
    ..lineTo(221, 269)
    ..lineTo(161, 264)
    ..close();
  static final frame = Path.combine(
    PathOperation.difference,
    Path()..addRect(plate),
    beadFootprint,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..filterQuality = FilterQuality.medium;
    canvas.save();
    canvas.scale(size.width / 350, size.height / 350);
    // Continue the rear crossbar underneath the cutout in the original image.
    canvas.save();
    canvas.clipPath(rearBeam);
    canvas.drawImageRect(
      texture,
      const Rect.fromLTRB(148, 251, 166, 261),
      const Rect.fromLTRB(160, 250, 225, 270),
      paint,
    );
    canvas.restore();

    final travel = 21 * (1 - math.cos(phase));
    if (travel < .01) {
      canvas.drawImageRect(texture, plate, plate, paint);
    } else {
      canvas.save();
      canvas.clipPath(frame);
      canvas.drawImageRect(texture, plate, plate, paint);
      canvas.restore();

      // Fill the vacated area using the exposed rod next to it.
      canvas.save();
      canvas.clipPath(beadFootprint);
      canvas.drawImageRect(
        texture,
        const Rect.fromLTRB(150, 111, 170, 122),
        const Rect.fromLTRB(119, 110.25, 148, 121.25),
        paint,
      );
      // The stationary neighbor partially overlapped the moving bead.
      canvas.translate(-14.5, -.3);
      canvas.clipPath(bead);
      canvas.drawImageRect(texture, plate, plate, paint);
      canvas.restore();

      canvas.translate(travel, travel * .022);
      canvas.clipPath(bead);
      canvas.drawImageRect(texture, plate, plate, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Abacus old) =>
      texture != old.texture || phase != old.phase;
}
