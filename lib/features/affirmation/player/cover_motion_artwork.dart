import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'cover_motion_love_abundance.dart';
import 'cover_motion_lunar_calm.dart';
import 'cover_motion_spec.dart';
import 'cover_motion_strength_creativity.dart';

part 'canopy_cloth.dart';

const coverMotions = {
  ...loveAbundanceMotions,
  ...strengthCreativityMotions,
  ...lunarCalmMotions,
};

const _diameter = 350.0;
const _source = Rect.fromLTWH(0, 0, _diameter, _diameter);
const _tau = math.pi * 2;

class CoverMotionArtwork extends StatefulWidget {
  const CoverMotionArtwork({
    super.key,
    required this.asset,
    required this.scene,
    required this.seconds,
  });

  final String asset;
  final CoverScene scene;
  final double seconds;

  @override
  State<CoverMotionArtwork> createState() => _CoverMotionArtworkState();
}

class _CoverMotionArtworkState extends State<CoverMotionArtwork> {
  ImageStream? _stream;
  ImageInfo? _texture;
  ImageStream? _voileStream;
  ImageInfo? _voile;
  late final _voileListener = ImageStreamListener((image, _) {
    _voile?.dispose();
    setState(() => _voile = image);
  });
  late final _listener = ImageStreamListener(_onImage);
  late _CoverLayers _layers;

  @override
  void initState() {
    super.initState();
    _layers = _CoverLayers(widget.scene);
  }

  void _onImage(ImageInfo texture, bool _) {
    _texture?.dispose();
    setState(() => _texture = texture);
  }

  void _resolveImage() {
    final stream = AssetImage(widget.asset)
        .resolve(createLocalImageConfiguration(context));
    if (_stream?.key == stream.key) return;
    _stream?.removeListener(_listener);
    _stream = stream..addListener(_listener);
  }

  void _resolveVoile() {
    if (!widget.scene.canopy) {
      _voileStream?.removeListener(_voileListener);
      _voileStream = null;
      _voile?.dispose();
      _voile = null;
      return;
    }
    final stream = const AssetImage(_canopyVoile)
        .resolve(createLocalImageConfiguration(context));
    if (_voileStream?.key == stream.key) return;
    _voileStream?.removeListener(_voileListener);
    _voileStream = stream..addListener(_voileListener);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolveImage();
    _resolveVoile();
  }

  @override
  void didUpdateWidget(CoverMotionArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scene != widget.scene) {
      _layers = _CoverLayers(widget.scene);
      _resolveVoile();
    }
    if (oldWidget.asset != widget.asset) _resolveImage();
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _texture?.dispose();
    _voileStream?.removeListener(_voileListener);
    _voile?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texture = _texture;
    if (texture == null) return const SizedBox.expand();
    return RepaintBoundary(
      child: CustomPaint(
        painter: _CoverPainter(
          texture.image,
          _voile?.image,
          _layers,
          widget.scene.effects,
          widget.scene.tiltDegrees,
          (widget.seconds % widget.scene.period) * _tau / widget.scene.period,
          MediaQuery.disableAnimationsOf(context),
        ),
      ),
    );
  }
}

class _CoverLayers {
  _CoverLayers(CoverScene scene)
    : flameBounds = scene.flameBounds,
      rotaryDial = scene.rotaryDial,
      velvetCase = scene.velvetCase,
      turnPage = scene.turnPage,
      canopy = scene.canopy,
      draftPencil = scene.draftPencil,
      effectsOnSubject = scene.effectsOnSubject,
      moving = [
        for (final part in scene.parts) (part: part, clip: part.shape.path()),
      ] {
    var remainder = Path()..addRect(_source);
    if (scene.translucent.isNotEmpty) {
      final regions = Path();
      for (final region in scene.translucent) {
        regions.addPath(region.path(), Offset.zero);
      }
      translucency = (
        regions: regions,
        paint: _translucentPaint(scene.translucentOpacity),
        solid: Path.combine(PathOperation.difference, remainder, regions),
      );
    }
    for (final layer in moving) {
      remainder = Path.combine(PathOperation.difference, remainder, layer.clip);
    }
    stationary = remainder;
  }

  final Rect? flameBounds;
  final bool rotaryDial;
  final bool velvetCase;
  final bool turnPage;
  final bool canopy;
  final bool draftPencil;
  final bool effectsOnSubject;
  final List<({CoverPart part, Path clip})> moving;
  ({Path regions, Path solid, Paint paint})? translucency;
  late final Path stationary;

  // Keep bright reflections while the backdrop shows through dark glass and
  // water. Transparent pixels stay clear.
  static Paint _translucentPaint(double opacity) => Paint()
    ..filterQuality = FilterQuality.medium
    ..colorFilter = ColorFilter.matrix([
      0,
      0,
      0,
      0,
      255,
      0,
      0,
      0,
      0,
      239,
      0,
      0,
      0,
      0,
      224,
      .12 * opacity,
      .39 * opacity,
      .04 * opacity,
      .60 * opacity,
      -153 * opacity,
    ]);
}

class _CoverPainter extends CustomPainter {
  const _CoverPainter(
    this.texture,
    this.voile,
    this.layers,
    this.effects,
    this.tiltDegrees,
    this.phase,
    this.reduced,
  );

  final ui.Image texture;
  final ui.Image? voile;
  final _CoverLayers layers;
  final List<CoverEffect> effects;
  final double tiltDegrees;
  final double phase;
  final bool reduced;

  @override
  void paint(Canvas canvas, Size size) {
    final bitmap = Rect.fromLTWH(
      0,
      0,
      texture.width.toDouble(),
      texture.height.toDouble(),
    );
    final paint = Paint()..filterQuality = FilterQuality.medium;
    final destination = fittedTextureRect(texture.width, texture.height);
    final factor = math.min(size.width, size.height) / _diameter;
    canvas
      ..save()
      ..translate(
        (size.width - _diameter * factor) / 2,
        (size.height - _diameter * factor) / 2,
      )
      ..scale(factor);

    if (!reduced && tiltDegrees != 0) {
      final center = _source.center;
      canvas
        ..translate(center.dx, center.dy)
        ..rotate(tiltDegrees * math.pi / 180 * math.sin(phase))
        ..translate(-center.dx, -center.dy);
    }

    final maskEffects = layers.effectsOnSubject && !reduced;
    if (maskEffects) canvas.saveLayer(_source, Paint());

    if (layers.rotaryDial && !reduced && phase != 0) {
      _drawRotaryPhone(canvas, bitmap, destination, paint);
    } else if (layers.velvetCase && !reduced && phase != 0) {
      _drawVelvetCase(canvas, bitmap, destination, paint);
    } else if (layers.draftPencil && !reduced && phase != 0) {
      _drawDraft(canvas, bitmap, destination, paint);
    } else if (voile case final cloth? when layers.canopy) {
      _paintCanopyCloth(
        canvas,
        texture,
        bitmap,
        destination,
        paint,
        cloth,
        reduced ? 0 : phase,
      );
    } else if (layers.turnPage && !reduced && phase != 0) {
      _drawBookWithBookmark(canvas, bitmap, destination, paint);
    } else if (layers.translucency case final layer?) {
      canvas
        ..save()
        ..clipPath(layer.solid)
        ..drawImageRect(texture, bitmap, destination, paint)
        ..restore()
        ..save()
        ..clipPath(layer.regions)
        ..drawImageRect(texture, bitmap, destination, layer.paint)
        ..restore();
    } else if (layers.moving.isEmpty || phase == 0 || reduced) {
      canvas.drawImageRect(texture, bitmap, destination, paint);
    } else {
      canvas
        ..save()
        ..clipPath(layers.stationary)
        ..drawImageRect(texture, bitmap, destination, paint)
        ..restore();

      for (final layer in layers.moving) {
        final part = layer.part;
        final shifted = phase + part.phase;
        final oscillation = switch (part.travel) {
          CoverTravel.swing => math.sin(shifted) - math.sin(part.phase),
          CoverTravel.ease => (math.cos(part.phase) - math.cos(shifted)) / 2,
          CoverTravel.spin => phase / _tau,
          CoverTravel.drift =>
            math.sin(shifted) -
                math.sin(part.phase) +
                .22 *
                    (math.sin(2 * shifted + .7) -
                        math.sin(2 * part.phase + .7)),
        };
        final rotation = part.travel == CoverTravel.spin
            ? phase
            : part.degrees * math.pi / 180 * oscillation;
        canvas
          ..save()
          ..translate(
            part.pivot.dx + part.shift.dx * oscillation,
            part.pivot.dy + part.shift.dy * oscillation,
          )
          ..rotate(rotation)
          ..skew(part.horizontalShear * oscillation, 0)
          ..scale(
            1 + part.scale * oscillation,
            1 + (part.scale + part.verticalScale) * oscillation,
          )
          ..translate(-part.pivot.dx, -part.pivot.dy)
          ..clipPath(layer.clip)
          ..drawImageRect(texture, bitmap, destination, paint);
        for (final effect in part.effects) {
          _drawEffect(canvas, effect, phase + effect.phase);
        }
        canvas.restore();
      }
    }

    if (layers.turnPage && !reduced) {
      _drawTurningPage(canvas, bitmap, destination);
    }

    if (layers.flameBounds case final Rect bounds when !reduced) {
      _drawFlame(canvas, bitmap, destination, bounds);
    }

    if (!reduced) {
      if (maskEffects) {
        canvas.saveLayer(_source, Paint()..blendMode = BlendMode.srcATop);
      }
      for (final effect in effects) {
        _drawEffect(canvas, effect, phase + effect.phase);
      }
      if (maskEffects) {
        canvas
          ..restore()
          ..restore();
      }
    }
    canvas.restore();
  }

  static const _bookmarkBounds = Rect.fromLTRB(198, 266, 282, 330);
  static final _bookWithoutBookmarkTail = Path.combine(
    PathOperation.difference,
    Path()..addRect(_source),
    Path()..addRect(_bookmarkBounds),
  );

  void _drawBookWithBookmark(
    Canvas canvas,
    Rect bitmap,
    Rect destination,
    Paint paint,
  ) {
    canvas
      ..save()
      ..clipPath(_bookWithoutBookmarkTail)
      ..drawImageRect(texture, bitmap, destination, paint)
      ..restore();
    final sway = 10 * math.sin(phase);
    _drawDistortedPatch(canvas, bitmap, destination, _bookmarkBounds, (x, y) {
      final bend = math.sin(math.pi * x) * math.sin(math.pi * y) * y;
      return Offset(sway * bend, -2 * math.sin(2 * phase) * bend);
    });
  }

  // The right sheet keeps its spine fixed while its free edge curls over.
  void _drawTurningPage(Canvas canvas, Rect bitmap, Rect destination) {
    final time = phase / _tau;
    final progress = Curves.easeInOutSine.transform(
      ((time - .03) / .64).clamp(0, 1),
    );
    if (progress == 0 || progress == 1) return;

    final angle = progress * math.pi;
    final upright = math.sin(angle);
    final spread = math.cos(angle);
    final opacity = math.min(progress * 12, (1 - progress) * 8).clamp(0.0, 1.0);
    final vertices = <Offset>[];
    final samples = <Offset>[];
    final colors = <Color>[];

    for (var row = 0; row <= _meshDivisions; row++) {
      final height = row / _meshDivisions;
      final spine = Offset.lerp(
        const Offset(185, 156),
        const Offset(218, 240),
        height,
      )!;
      final right = Offset.lerp(
        const Offset(80, -23),
        const Offset(97, -23),
        height,
      )!;
      final left = Offset.lerp(
        const Offset(-101, -40),
        const Offset(-105, -23),
        height,
      )!;
      final reach = Offset.lerp(right, left, progress)!;

      for (var column = 0; column <= _meshDivisions; column++) {
        final width = column / _meshDivisions;
        final curl = math.sin(width * math.pi);
        final sample = spine + right * width + Offset(0, -13 * curl);
        final x = (spread >= 0 ? right.dx : -left.dx) * spread * width;
        final y =
            reach.dy * width - 13 * curl - upright * (72 * width + 12 * curl);
        vertices.add(spine + Offset(x + 13 * upright * curl, y));
        samples.add(
          Offset(
            (sample.dx - destination.left) * bitmap.width / destination.width,
            (sample.dy - destination.top) * bitmap.height / destination.height,
          ),
        );
        final shade = (1 - .17 * upright * curl).clamp(0.0, 1.0);
        colors.add(
          Color.from(alpha: opacity, red: shade, green: shade, blue: shade),
        );
      }
    }
    final shader = ui.ImageShader(
      texture,
      TileMode.clamp,
      TileMode.clamp,
      Matrix4.identity().storage,
      filterQuality: FilterQuality.low,
    );
    final mesh = ui.Vertices(
      ui.VertexMode.triangles,
      vertices,
      textureCoordinates: samples,
      colors: colors,
      indices: _meshIndices,
    );
    canvas.drawVertices(mesh, BlendMode.modulate, Paint()..shader = shader);
    mesh.dispose();
    shader.dispose();
  }

  // The central clasp belongs to the lid and moves with it.
  static final _caseLid = Path()
    ..moveTo(0, 0)
    ..lineTo(350, 0)
    ..lineTo(350, 220)
    ..lineTo(301, 220)
    ..quadraticBezierTo(282, 226, 202, 226)
    ..quadraticBezierTo(194, 234, 175, 235)
    ..quadraticBezierTo(160, 235, 155, 226)
    ..quadraticBezierTo(75, 226, 49, 220)
    ..lineTo(0, 220)
    ..close();

  static final _caseBody = Path.combine(
    PathOperation.difference,
    Path()..addRect(_source),
    _caseLid,
  );

  void _drawVelvetCase(
    Canvas canvas,
    Rect bitmap,
    Rect destination,
    Paint paint,
  ) {
    final opened = .5 - .5 * math.cos(phase);
    final lift = 20 * opened;
    final frontEdge = 226 + 7 * opened;
    final mouth = Path()
      ..moveTo(53, 220)
      ..cubicTo(61, 202 - lift * .54, 291, 202 - lift * .54, 297, 220)
      ..quadraticBezierTo(298, frontEdge, 174, frontEdge)
      ..quadraticBezierTo(52, frontEdge, 53, 220)
      ..close();
    final interior = ui.Gradient.linear(
      const Offset(175, 194),
      const Offset(175, 234),
      const [Color(0xff210c1a), Color(0xff30111f), Color(0xff7a384a)],
      const [0, .67, 1],
    );
    canvas
      ..save()
      // Sample the velvet immediately beside the clasp under its original
      // position. Overlap the stationary panel to avoid a hairline seam.
      ..clipRect(const Rect.fromLTRB(150, 220, 207, 238))
      ..drawImageRect(
        texture,
        bitmap,
        destination.shift(const Offset(54, 0)),
        paint,
      )
      ..restore()
      ..save()
      ..clipPath(_caseBody)
      ..drawImageRect(texture, bitmap, destination, paint)
      ..restore()
      ..drawPath(mouth, Paint()..shader = interior)
      ..save()
      ..translate(0, 220 - lift)
      ..scale(1, 1 + .07 * opened)
      ..translate(0, -220)
      ..clipPath(_caseLid)
      ..drawImageRect(texture, bitmap, destination, paint);

    final glintX = 85 + 177 * opened;
    _halo(
      canvas,
      Offset(glintX, 221),
      11,
      const Color(0xffffce85),
      .50 * opened,
    );
    canvas.restore();
  }

  // Pin the border of the patch to the original glass and the wick.
  void _drawFlame(Canvas canvas, Rect bitmap, Rect destination, Rect bounds) {
    final sway = 8 * math.sin(phase) + 3 * math.sin(3 * phase);
    final rise = 5 * math.sin(2 * phase);
    _drawDistortedPatch(canvas, bitmap, destination, bounds, (x, y) {
      final weight = math.sin(math.pi * x) * math.sin(math.pi * y);
      return Offset(sway * weight, rise * weight);
    });
  }

  void _drawDistortedPatch(
    Canvas canvas,
    Rect bitmap,
    Rect destination,
    Rect bounds,
    Offset Function(double, double) displacement,
  ) {
    final vertices = <Offset>[];
    final samples = <Offset>[];
    for (var row = 0; row <= _meshDivisions; row++) {
      final y = row / _meshDivisions;
      for (var column = 0; column <= _meshDivisions; column++) {
        final x = column / _meshDivisions;
        final point = Offset(
          bounds.left + bounds.width * x,
          bounds.top + bounds.height * y,
        );
        vertices.add(point + displacement(x, y));
        samples.add(
          Offset(
            (point.dx - destination.left) * bitmap.width / destination.width,
            (point.dy - destination.top) * bitmap.height / destination.height,
          ),
        );
      }
    }
    final shader = ui.ImageShader(
      texture,
      TileMode.clamp,
      TileMode.clamp,
      Matrix4.identity().storage,
      filterQuality: FilterQuality.low,
    );
    final mesh = ui.Vertices(
      ui.VertexMode.triangles,
      vertices,
      textureCoordinates: samples,
      indices: _meshIndices,
    );
    canvas.drawVertices(mesh, BlendMode.src, Paint()..shader = shader);
    mesh.dispose();
    shader.dispose();
  }

  static const _meshDivisions = 8;
  static final _meshIndices = _meshIndicesFor(_meshDivisions);

  static List<int> _meshIndicesFor(int divisions) {
    final stride = divisions + 1;
    return [
      for (var row = 0; row < divisions; row++)
        for (var column = 0; column < divisions; column++)
          ..._quadIndices(row * stride + column, stride),
    ];
  }

  static List<int> _quadIndices(int index, int stride) => [
    index,
    index + 1,
    index + stride,
    index + 1,
    index + stride + 1,
    index + stride,
  ];

  static Rect fittedTextureRect(int width, int height) {
    final sourceSize = Size(width.toDouble(), height.toDouble());
    final fitted = applyBoxFit(BoxFit.contain, sourceSize, _source.size);
    return Alignment.center.inscribe(fitted.destination, _source);
  }

  static const _dialCenter = Offset(181, 186);
  static final _dialFace = Path()
    ..addOval(Rect.fromCircle(center: _dialCenter, radius: 60));
  static final _fingerStop = Path()
    ..moveTo(209, 205)
    ..cubicTo(212, 205, 219, 213, 226, 214)
    ..lineTo(240, 219)
    ..lineTo(232, 233)
    ..cubicTo(222, 230, 214, 220, 209, 213)
    ..quadraticBezierTo(206, 207, 209, 205)
    ..close();

  void _drawRotaryPhone(
    Canvas canvas,
    Rect bitmap,
    Rect destination,
    Paint paint,
  ) {
    canvas.drawImageRect(texture, bitmap, destination, paint);
    final angle = math.pi / 13 * (1 - math.cos(phase));
    canvas
      ..save()
      ..clipPath(_dialFace)
      ..translate(_dialCenter.dx, _dialCenter.dy)
      ..rotate(angle)
      ..translate(-_dialCenter.dx, -_dialCenter.dy)
      ..drawImageRect(texture, bitmap, destination, paint)
      // Replace the baked-in finger stop on the rotating layer with the
      // matching brass and finger recess from the opposite side of the dial.
      ..clipPath(_fingerStop)
      ..translate(_dialCenter.dx * 2, 0)
      ..scale(-1, 1)
      ..drawImageRect(texture, bitmap, destination, paint)
      ..restore()
      ..save()
      ..clipPath(_fingerStop)
      ..drawImageRect(texture, bitmap, destination, paint)
      ..restore();
  }

  static const _draftTip = Offset(197, 302);
  static final _draftPencil = Path()
    ..moveTo(195, 303)
    ..lineTo(213, 285)
    ..lineTo(303, 238)
    ..lineTo(315, 235)
    ..lineTo(314, 244)
    ..lineTo(304, 252)
    ..lineTo(224, 292)
    ..close();
  static final _draftPencilFootprint = Path()
    ..moveTo(191, 306)
    ..lineTo(208, 282)
    ..lineTo(303, 232)
    ..lineTo(318, 233)
    ..lineTo(318, 247)
    ..lineTo(307, 258)
    ..lineTo(226, 297)
    ..close();
  static final _draftWithoutPencil = Path.combine(
    PathOperation.difference,
    Path()..addRect(_source),
    _draftPencilFootprint,
  );
  static final _draftPaperUnderPencil = Path.combine(
    PathOperation.intersect,
    _draftPencilFootprint,
    Path()
      ..moveTo(40, 161)
      ..lineTo(225, 137)
      ..lineTo(327, 295)
      ..lineTo(84, 331)
      ..close(),
  );
  static final _draftPaperPaint = Paint()
    ..filterQuality = FilterQuality.medium
    ..colorFilter = const ColorFilter.matrix([
      .92,
      0,
      0,
      0,
      0,
      0,
      .92,
      0,
      0,
      0,
      0,
      0,
      .96,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]);
  static final _draftRepairMask = Paint()
    ..blendMode = BlendMode.dstIn
    ..shader = ui.Gradient.linear(
      const Offset(247, 260),
      const Offset(262, 286),
      const [
        Colors.transparent,
        Colors.white,
        Colors.white,
        Colors.transparent,
      ],
      const [0, .19, .76, 1],
    );
  static final _draftStroke =
      (Path()
            ..moveTo(176, 278)
            ..cubicTo(165, 271, 149, 261, 135, 258)
            ..quadraticBezierTo(146, 273, 163, 277))
          .computeMetrics()
          .first;

  void _drawDraft(Canvas canvas, Rect bitmap, Rect destination, Paint paint) {
    canvas
      ..save()
      ..clipPath(_draftWithoutPencil)
      ..drawImageRect(texture, bitmap, destination, paint)
      ..restore()
      ..save()
      ..clipPath(_draftPaperUnderPencil)
      ..drawImageRect(texture, bitmap, destination, paint)
      ..saveLayer(_draftPaperUnderPencil.getBounds(), Paint())
      ..save()
      // Sample nearby blank paper and feather the repair into the original.
      ..translate(24, 10)
      ..drawImageRect(texture, bitmap, destination, _draftPaperPaint)
      ..restore()
      ..drawRect(_source, _draftRepairMask)
      ..restore()
      ..restore();

    final progress = phase / _tau;
    final approach = Curves.easeInOut.transform(
      (progress / .22).clamp(0.0, 1.0),
    );
    final writing = Curves.easeInOut.transform(
      ((progress - .22) / .47).clamp(0.0, 1.0),
    );
    final returning = Curves.easeInOut.transform(
      ((progress - .76) / .24).clamp(0.0, 1.0),
    );
    final distance = writing * _draftStroke.length;
    final strokeStart = _draftStroke.getTangentForOffset(0)!.position;
    final strokeTip = _draftStroke.getTangentForOffset(distance)!.position;
    final drawTip =
        Offset.lerp(_draftTip, strokeStart, approach)! +
        (strokeTip - strokeStart);
    final tip = Offset.lerp(drawTip, _draftTip, returning)!;
    final lift = math.sin(math.pi * returning);
    canvas.drawPath(
      _draftStroke.extractPath(0, distance),
      Paint()
        ..color = const Color(0xff6a4051)
            .withValues(alpha: .88 * (1 - returning))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9
        ..strokeCap = StrokeCap.round,
    );
    canvas
      ..save()
      ..translate(tip.dx, tip.dy - 9 * lift)
      ..rotate(-.11 * math.sin(math.pi * writing) - .10 * lift)
      ..translate(-_draftTip.dx, -_draftTip.dy)
      ..clipPath(_draftPencil)
      ..drawImageRect(texture, bitmap, destination, paint)
      ..restore();
  }

  // Follow the engraved metal from the upper horn to the lower horn.
  static final _palmCrescent =
      (Path()
            ..moveTo(0, 0)
            ..cubicTo(-12, 5, -21, 17, -19, 29)
            ..cubicTo(-17, 45, 2, 60, 23, 51))
          .computeMetrics()
          .single;

  // Follow the mullions so the light does not wash over the wooden frame.
  static final _eveningWindowPanes = Path()
    ..addRect(const Rect.fromLTRB(96, 108, 163, 185))
    ..addRect(const Rect.fromLTRB(171, 108, 236, 185))
    ..addRect(const Rect.fromLTRB(96, 196, 163, 277));

  static void _drawEveningWindowReflection(
    Canvas canvas,
    CoverEffect effect,
    double phase,
  ) {
    final travel = .5 + .5 * math.sin(phase);
    final center = Offset.lerp(effect.at, effect.to ?? effect.at, travel)!;
    final width = Offset(effect.size, effect.size * .51);
    final intensity = effect.strength * (.78 + .22 * math.cos(phase));
    final glaze = ui.Gradient.linear(
      center - width,
      center + width,
      [
        effect.color.withValues(alpha: 0),
        effect.color.withValues(alpha: intensity * .27),
        effect.color.withValues(alpha: intensity),
        effect.color.withValues(alpha: intensity * .38),
        effect.color.withValues(alpha: 0),
      ],
      const [0, .26, .46, .62, 1],
    );
    canvas
      ..save()
      ..clipPath(_eveningWindowPanes)
      ..drawRect(_eveningWindowPanes.getBounds(), Paint()..shader = glaze)
      ..restore();
  }

  // Follow the ridge of the shell from its center toward the outer whorl.
  static final _shellWhorl =
      (Path()
            ..moveTo(172, 192)
            ..cubicTo(184, 190, 182, 178, 170, 179)
            ..cubicTo(149, 176, 144, 204, 159, 213)
            ..cubicTo(183, 228, 210, 208, 210, 185)
            ..cubicTo(211, 150, 172, 138, 142, 153)
            ..cubicTo(103, 172, 95, 218, 120, 242))
          .computeMetrics()
          .single;

  static void _drawEffect(Canvas canvas, CoverEffect effect, double t) {
    final progress = (t / _tau) % 1;
    final pulse = .5 - .5 * math.cos(t);
    final position = effect.at;
    final color = effect.color;
    final radius = effect.size;
    final opacity = effect.strength;

    final clip = effect.clip;
    if (clip != null) {
      canvas
        ..save()
        ..clipPath(clip.path());
    }
    switch (effect.kind) {
      case CoverEffectKind.eveningWindowReflection:
        _drawEveningWindowReflection(canvas, effect, t);
      case CoverEffectKind.glow:
      case CoverEffectKind.windowLight:
        _halo(
          canvas,
          Offset.lerp(position, effect.to ?? position, pulse)!,
          radius * (.92 + .12 * pulse),
          color,
          opacity * (.07 + .29 * pulse),
        );
      case CoverEffectKind.flicker:
        final flicker = .58 + .25 * math.sin(3 * t) + .12 * math.sin(7 * t);
        _halo(
          canvas,
          position.translate(math.sin(3 * t) * 1.6, 0),
          radius,
          color,
          .33 * opacity * flicker,
        );
      case CoverEffectKind.crescentLustre:
        final fade = math.sin(math.pi * progress);
        final glow = opacity * fade * fade;
        final crescent = _palmCrescent;
        final center =
            crescent.length * Curves.easeInOutSine.transform(progress);
        final light = crescent.extractPath(
          math.max(0.0, center - radius),
          math.min(crescent.length, center + radius),
        );
        canvas
          ..save()
          ..translate(position.dx, position.dy)
          ..drawPath(
            crescent.extractPath(0, crescent.length),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4.5
              ..color = color.withValues(alpha: .40 * glow)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
          )
          ..drawPath(
            light,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..strokeWidth = 2.0
              ..color = color.withValues(alpha: .78 * glow)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.15),
          )
          ..restore();
      case CoverEffectKind.velvetLight:
        // A diffuse shaft of light with a softer reflection on the seat.
        final travel = .5 + .5 * math.sin(t);
        final light = Offset.lerp(position, effect.to!, travel)!;
        canvas
          ..save()
          ..translate(light.dx, light.dy)
          ..rotate(-.36)
          ..scale(1, 2.9);
        _halo(canvas, Offset.zero, radius, color, opacity);
        canvas.restore();
        canvas
          ..save()
          ..translate(light.dx + 35, 199 + 6 * travel)
          ..rotate(-.12)
          ..scale(1.45, .42);
        _halo(canvas, Offset.zero, radius, color, opacity * .72);
        canvas.restore();
      case CoverEffectKind.horizonMist:
        final travel = .5 + .5 * math.sin(t);
        final center = Offset.lerp(position, effect.to ?? position, travel)!;
        canvas
          ..save()
          ..translate(center.dx, center.dy)
          ..rotate(-.07)
          ..scale(1, .18);
        _halo(canvas, Offset.zero, radius, color, opacity);
        _halo(
          canvas,
          Offset(-radius * .27, radius * .21),
          radius * .63,
          color,
          opacity * .55,
        );
        canvas.restore();
      case CoverEffectKind.sheen:
        final finish = effect.to!;
        final sweep = Curves.easeInOutSine.transform(progress);
        final spot = Offset.lerp(position, finish, sweep)!;
        final fade = math.sin(math.pi * progress);
        final shine = opacity * fade * fade;
        canvas
          ..save()
          ..translate(spot.dx, spot.dy)
          ..rotate((finish - position).direction)
          ..scale(1.44, .66);
        _halo(canvas, Offset.zero, radius, color, .82 * shine);
        _halo(canvas, Offset.zero, radius * .39, color, .54 * shine);
        canvas.restore();
      case CoverEffectKind.glint:
        final finish =
            effect.to ?? position.translate(radius * .9, -radius * .3);
        final active = math.sin(math.pi * progress);
        final spot = Offset.lerp(position, finish, progress)!;
        _halo(canvas, spot, radius * .53, color, .36 * opacity * active);
        _halo(canvas, spot, radius * .13, color, .59 * opacity * active);
      case CoverEffectKind.risingSteam:
        _drawRisingSteam(canvas, effect, t);
      case CoverEffectKind.steam:
        final tip =
            effect.to ?? position.translate(radius * .18, -radius * 1.5);
        final axis = tip - position;
        for (var strand = 0; strand < 3; strand++) {
          final travel = (progress + strand / 3) % 1;
          final lift = position + axis * travel;
          final sway = math.sin(travel * math.pi * 2 + strand) * radius * .19;
          final fade = math.sin(math.pi * travel);
          final path = Path()
            ..moveTo(lift.dx - sway * .45, lift.dy + radius * .18)
            ..quadraticBezierTo(
              lift.dx + sway,
              lift.dy,
              lift.dx - sway * .2,
              lift.dy - radius * .26,
            );
          canvas.drawPath(
            path,
            Paint()
              ..color = color.withValues(alpha: .26 * opacity * fade)
              ..strokeWidth = 1.4 + travel * 2.5
              ..strokeCap = StrokeCap.round
              ..style = PaintingStyle.stroke
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4),
          );
        }
      case CoverEffectKind.pour:
        final end = effect.to!;
        final time = 3 * progress;

        Offset stream(double depth, [double edge = 0]) {
          final turn = math.pow(1 - depth, 3).toDouble();
          final sway =
              1.5 *
              math.sin(math.pi * depth) *
              math.sin(_tau * (2 * depth - time));
          final width = radius * (1 - .54 * depth);
          return Offset(
            end.dx + (position.dx - end.dx) * turn + sway + edge * width,
            position.dy + (end.dy - position.dy) * depth,
          );
        }

        final water = Path();
        for (var step = 0; step <= 32; step++) {
          final p = stream(step / 32, -1);
          if (step == 0) {
            water.moveTo(p.dx, p.dy);
          } else {
            water.lineTo(p.dx, p.dy);
          }
        }
        for (var step = 32; step >= 0; step--) {
          final p = stream(step / 32, 1);
          water.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(
          water..close(),
          Paint()..color = color.withValues(alpha: .14 * opacity),
        );

        final highlight = Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        for (var ribbon = 0; ribbon < 4; ribbon++) {
          final fall = (time + ribbon / 4) % 1;
          final leading = fall * (.35 + .65 * fall);
          final length = .09 + .15 * leading;
          final trailing = math.max(0.0, leading - length);
          final lane = ribbon.isEven ? -.72 : .69;
          final start = stream(trailing, lane);
          final mid = stream((leading + trailing) / 2, lane);
          final tip = stream(leading, lane);
          final fade = math.sin(math.pi * fall);
          canvas.drawPath(
            Path()
              ..moveTo(start.dx, start.dy)
              ..quadraticBezierTo(mid.dx, mid.dy, tip.dx, tip.dy),
            highlight
              ..strokeWidth = ribbon.isEven ? 1.9 : 1.25
              ..shader = ui.Gradient.linear(start, tip, [
                color.withValues(alpha: 0),
                color.withValues(alpha: opacity * fade),
              ]),
          );
        }

        for (var drop = 0; drop < 3; drop++) {
          final age = ((time + drop / 3) % 1) * 2.2;
          if (age >= 1) continue;
          final side = drop.isEven ? -1 : 1;
          final point = end.translate(
            side * (2 + age * (8 + 2 * drop)),
            -14 * 4 * age * (1 - age),
          );
          canvas.drawCircle(
            point,
            drop == 1 ? 1.3 : 1.0,
            Paint()..color = color.withValues(alpha: opacity * .9 * (1 - age)),
          );
        }
      case CoverEffectKind.sand:
        final peak = effect.to!;
        final grainPaint = Paint();
        // Each grain accelerates through the neck and settles on the pile.
        const grainCount = 18;
        for (var grain = 0; grain < grainCount; grain++) {
          final fall = (progress * 2 + grain / grainCount) % 1;
          final distance = fall * (.45 + .55 * fall);
          final spread = math.sin(grain * 2.4) * (.5 + 1.4 * distance);
          final point = Offset.lerp(position, peak, distance)!;
          grainPaint.color = (grain % 3 == 1 ? const Color(0xffb66b35) : color)
              .withValues(alpha: .96 * math.min(1, fall * 16));
          canvas.drawOval(
            Rect.fromCenter(
              center: point.translate(spread, 0),
              width: grain.isEven ? 2.5 : 1.8,
              height: 2 + 1.8 * distance,
            ),
            grainPaint,
          );
        }
        for (var grain = 0; grain < 8; grain++) {
          final slide = (progress + grain / 8) % 1;
          final run = slide * (grain.isEven ? 12 : -12);
          grainPaint.color = color.withValues(alpha: .85 * (1 - slide));
          canvas.drawCircle(
            peak.translate(run, run.abs() * .57),
            1.05,
            grainPaint,
          );
        }
      case CoverEffectKind.flow:
        final finish = effect.to ?? position.translate(0, radius);
        final direction = finish - position;
        for (var drop = 0; drop < 4; drop++) {
          final fall = (progress * 2 + drop / 4) % 1;
          final fade = math.sin(math.pi * fall);
          final point =
              position +
              direction * fall +
              Offset(math.sin(math.pi * fall) * radius * .11, 0);
          canvas.drawOval(
            Rect.fromCenter(center: point, width: 1.5, height: 2.8),
            Paint()..color = color.withValues(alpha: .52 * opacity * fade),
          );
        }
      case CoverEffectKind.shellLustre:
        final distance = progress * _shellWhorl.length;
        final tip = _shellWhorl.getTangentForOffset(distance)!.position;
        final trail = _shellWhorl.extractPath(
          math.max(0.0, distance - radius * 1.6),
          distance,
        );
        final intensity = opacity * math.sin(math.pi * progress);
        _halo(canvas, tip, radius, color, intensity * .72);
        canvas.drawPath(
          trail,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 3
            ..color = color.withValues(alpha: intensity * .54)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.3),
        );
      case CoverEffectKind.shellEcho:
        final axis = effect.to! - position;
        const sweep = 1.44;
        canvas
          ..save()
          ..translate(position.dx, position.dy)
          ..rotate(axis.direction - sweep / 2);
        for (var ring = 0; ring < 3; ring++) {
          final travel = (progress + ring / 3) % 1;
          final light = color.withValues(
            alpha: opacity * math.sin(math.pi * travel) * (1 - .40 * travel),
          );
          final clear = color.withValues(alpha: 0);
          canvas.drawArc(
            Rect.fromCircle(
              center: Offset.zero,
              radius: radius * (.33 + .67 * travel),
            ),
            0,
            sweep,
            false,
            Paint()
              ..shader = ui.Gradient.sweep(
                Offset.zero,
                [clear, light, light, clear],
                const [0, .24, .72, 1],
                TileMode.clamp,
                0,
                sweep,
              )
              ..strokeWidth = 1.9 - .65 * travel
              ..style = PaintingStyle.stroke,
          );
        }
        canvas.restore();
      case CoverEffectKind.sound:
        final finish = effect.to ?? position.translate(radius, 0);
        final direction = math.atan2(
          finish.dy - position.dy,
          finish.dx - position.dx,
        );
        for (var ring = 0; ring < 3; ring++) {
          final distance = (progress + ring / 3) % 1;
          final r = radius * (.16 + .9 * distance);
          canvas.drawArc(
            Rect.fromCircle(center: position, radius: r),
            direction - .54,
            1.08,
            false,
            Paint()
              ..color = color.withValues(
                alpha: .32 * opacity * math.sin(math.pi * distance),
              )
              ..strokeWidth = 1
              ..strokeCap = StrokeCap.round
              ..style = PaintingStyle.stroke,
          );
        }
      case CoverEffectKind.wave:
        for (var ring = 0; ring < 3; ring++) {
          final distance = (progress + ring / 3) % 1;
          final r = radius * (.2 + .8 * distance);
          canvas.drawOval(
            Rect.fromCenter(center: position, width: r * 2, height: r * .31),
            Paint()
              ..color = color.withValues(
                alpha: .27 * opacity * math.sin(math.pi * distance),
              )
              ..strokeWidth = .95
              ..style = PaintingStyle.stroke,
          );
        }
    }
    if (clip != null) canvas.restore();
  }

  static void _drawRisingSteam(
    Canvas canvas,
    CoverEffect effect,
    double phase,
  ) {
    final source = effect.at;
    final tip = effect.to ?? source.translate(0, -effect.size * 4);
    final rise = tip - source;
    final strength = effect.strength;

    for (var strand = 0; strand < 2; strand++) {
      final t = phase + strand * 1.65;
      Offset sample(double height) {
        final sway = math.sin(t - height * _tau * .84) * effect.size * height;
        final spread = strand * effect.size * .38 * height;
        return source + rise * height + Offset(sway + spread, 0);
      }

      final ribbon = Path()..moveTo(source.dx, source.dy);
      for (var step = 1; step <= 12; step++) {
        final control = sample((step - .5) / 12);
        final point = sample(step / 12);
        ribbon.quadraticBezierTo(control.dx, control.dy, point.dx, point.dy);
      }
      final weight = strand == 0 ? strength : strength * .63;
      final tint = effect.color;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = effect.size * .44
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.3)
        ..shader = ui.Gradient.linear(
          source,
          tip,
          [
            tint.withValues(alpha: 0),
            tint.withValues(alpha: weight * .42),
            tint.withValues(alpha: weight * .59),
            tint.withValues(alpha: weight * .23),
            tint.withValues(alpha: 0),
          ],
          const [0, .12, .37, .73, 1],
        );
      canvas.drawPath(ribbon, paint);
      paint
        ..strokeWidth = effect.size * .17
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      canvas.drawPath(ribbon, paint);
    }
  }

  static void _halo(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    double opacity,
  ) {
    final bounds = Rect.fromCircle(center: center, radius: radius);
    canvas.drawOval(
      bounds,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: opacity),
            color.withValues(alpha: opacity * .25),
            color.withValues(alpha: 0),
          ],
          stops: const [0, .43, 1],
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(_CoverPainter oldDelegate) =>
      oldDelegate.texture != texture ||
      oldDelegate.voile != voile ||
      oldDelegate.layers != layers ||
      oldDelegate.effects != effects ||
      oldDelegate.tiltDegrees != tiltDegrees ||
      oldDelegate.phase != phase ||
      oldDelegate.reduced != reduced;
}
