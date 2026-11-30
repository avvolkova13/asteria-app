part of 'cover_motion_artwork.dart';

const _canopyVoile =
    'assets/images/affirmation/motion/subjects/canopy-voile.webp';
const _clothRows = 32;
const _clothColumns = 12;
const _clothStride = _clothColumns + 1;
final _clothIndices = [
  for (var row = 0; row < _clothRows; row++)
    for (var column = 0; column < _clothColumns; column++)
      ..._CoverPainter._quadIndices(row * _clothStride + column, _clothStride),
];

final _canopyBack = Path()
  ..moveTo(118, 0)
  ..lineTo(245, 0)
  ..lineTo(242, 68)
  ..cubicTo(245, 124, 249, 178, 274, 245)
  ..lineTo(267, 297)
  ..lineTo(86, 293)
  ..lineTo(95, 245)
  ..cubicTo(116, 185, 121, 125, 121, 68)
  ..close();

final _canopyCushion = Path()
  ..moveTo(76, 308)
  ..cubicTo(82, 294, 87, 270, 99, 253)
  ..cubicTo(117, 218, 242, 220, 259, 253)
  ..cubicTo(271, 274, 275, 296, 287, 307)
  ..cubicTo(267, 315, 99, 315, 76, 308)
  ..close();

void _paintCanopyCloth(
  Canvas canvas,
  ui.Image base,
  Rect bitmap,
  Rect destination,
  Paint paint,
  ui.Image voile,
  double phase,
) {
  void originalLayer(Path outline) {
    canvas
      ..save()
      ..clipPath(outline)
      ..drawImageRect(base, bitmap, destination, paint)
      ..restore();
  }

  originalLayer(_canopyBack);
  final shader = ui.ImageShader(
    voile,
    TileMode.clamp,
    TileMode.clamp,
    Matrix4.identity().storage,
    filterQuality: FilterQuality.medium,
  );
  for (final right in [false, true]) {
    final vertices = <Offset>[];
    final samples = <Offset>[];
    final direction = right ? 1.0 : -1.0;
    for (var row = 0; row <= _clothRows; row++) {
      final drop = row / _clothRows;
      final hangingLength = 286 * drop;
      final lag = 1.62 * drop + (right ? .47 : 0);
      final breeze =
          .67 * math.sin(phase - lag) +
          .33 * math.sin(2 * phase - 2.3 * drop + (right ? .45 : -.45));
      final angle = .107 * breeze * drop;
      final hemLift = 8 * breeze * breeze * drop * drop;
      final insideEdge = 182 - 99 * math.pow(drop, 1.6);
      final width = 78 + 32 * math.sin(math.pi * drop);
      for (var column = 0; column <= _clothColumns; column++) {
        final across = column / _clothColumns;
        final neutralX = insideEdge - width * (1 - across);
        final flare = 6 * breeze * drop * across * (1 - across);
        final arc = hangingLength * math.sin(angle);
        vertices.add(
          Offset(
            182 + direction * (182 - neutralX + flare) + arc,
            22 + hangingLength * math.cos(angle) - hemLift,
          ),
        );
        samples.add(Offset(across * voile.width, drop * voile.height));
      }
    }
    final mesh = ui.Vertices(
      ui.VertexMode.triangles,
      vertices,
      textureCoordinates: samples,
      indices: _clothIndices,
    );
    canvas.drawVertices(
      mesh,
      BlendMode.src,
      Paint()
        ..shader = shader
        ..colorFilter = const ColorFilter.mode(
          Color(0xffddbbb4),
          BlendMode.modulate,
        ),
    );
    mesh.dispose();
  }
  shader.dispose();
  originalLayer(_canopyCushion);
}
