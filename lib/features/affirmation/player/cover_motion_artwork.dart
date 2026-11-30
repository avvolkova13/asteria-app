import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'cover_motion_love_abundance.dart';
import 'cover_motion_lunar_calm.dart';
import 'cover_motion_spec.dart';
import 'cover_motion_strength_creativity.dart';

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
  void didUpdateWidget(CoverMotionArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scene != widget.scene) {
      _layers = _CoverLayers(widget.scene);
    }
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
    final texture = _texture;
    if (texture == null) return const SizedBox.expand();
    return RepaintBoundary(
      child: CustomPaint(
        painter: _CoverPainter(
          texture.image,
          _layers,
          widget.scene.effects,
          widget.scene.hingedCase,
          widget.scene.deformation,
          widget.scene.tiltDegrees,
          widget.scene.tiltPivot,
          (widget.seconds % widget.scene.period) * _tau / widget.scene.period,
          MediaQuery.disableAnimationsOf(context),
        ),
      ),
    );
  }
}

class _CoverLayers {
  _CoverLayers(CoverScene scene)
    : rotaryDial = scene.rotaryDial,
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
      if (layer.part.fixedClip) continue;
      remainder = Path.combine(PathOperation.difference, remainder, layer.clip);
    }
    stationary = remainder;
  }

  final bool rotaryDial;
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
    this.layers,
    this.effects,
    this.hingedCase,
    this.deformation,
    this.tiltDegrees,
    this.tiltPivot,
    this.phase,
    this.reduced,
  );

  final ui.Image texture;
  final _CoverLayers layers;
  final List<CoverEffect> effects;
  final bool hingedCase;
  final CoverDeformation? deformation;
  final double tiltDegrees;
  final Offset? tiltPivot;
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
      final center = tiltPivot ?? _source.center;
      canvas
        ..translate(center.dx, center.dy)
        ..rotate(tiltDegrees * math.pi / 180 * math.sin(phase))
        ..translate(-center.dx, -center.dy);
    }

    final maskEffects = layers.effectsOnSubject && !reduced;
    if (maskEffects) canvas.saveLayer(_source, Paint());

    if (layers.rotaryDial && !reduced && phase != 0) {
      _drawRotaryPhone(canvas, bitmap, destination, paint);
    } else if (layers.draftPencil && !reduced && phase != 0) {
      _drawDraft(canvas, bitmap, destination, paint);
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
    } else if (deformation != null && !reduced) {
      _drawDeformedTexture(canvas, destination);
    } else if (hingedCase && !reduced && phase != 0) {
      _drawHingedCase(canvas, bitmap, destination, paint);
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
        canvas.save();
        if (part.fixedClip) canvas.clipPath(layer.clip);
        canvas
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
          ..translate(-part.pivot.dx, -part.pivot.dy);
        if (!part.fixedClip) canvas.clipPath(layer.clip);
        canvas..drawImageRect(texture, bitmap, destination, paint);
        for (final effect in part.effects) {
          _drawEffect(canvas, effect, phase + effect.phase);
        }
        canvas.restore();
      }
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

  // Trace the upper brass lip, including the scalloped clasp attached to it.
  static final _caseLid = Path()
    ..moveTo(42, 123)
    ..lineTo(308, 123)
    ..lineTo(308, 210)
    ..quadraticBezierTo(299, 223, 280, 223)
    ..lineTo(202, 223)
    ..quadraticBezierTo(198, 230, 185, 230)
    ..quadraticBezierTo(180, 237, 175, 231)
    ..quadraticBezierTo(161, 230, 158, 223)
    ..lineTo(74, 223)
    ..quadraticBezierTo(57, 223, 43, 213)
    ..close();

  static final _caseBase = Path.combine(
    PathOperation.difference,
    Path()..addRect(_source),
    _caseLid,
  );

  void _drawHingedCase(
    Canvas canvas,
    Rect bitmap,
    Rect destination,
    Paint paint,
  ) {
    final opening = (.5 - .5 * math.cos(phase));
    final lift = 32 * opening;
    // The velvet lining bridges the raised front lip and the stationary base.
    final lining = Path()
      ..moveTo(54, 213)
      ..quadraticBezierTo(56, 195 - lift * .52, 68, 208 - lift)
      ..quadraticBezierTo(175, 197 - lift, 284, 208 - lift)
      ..quadraticBezierTo(297, 199 - lift * .52, 298, 213)
      ..lineTo(295, 228)
      ..quadraticBezierTo(175, 240, 55, 228)
      ..close();
    canvas.drawPath(
      lining,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xff311527), Color(0xff140c16), Color(0xff663347)],
        ).createShader(Rect.fromLTRB(54, 212 - lift, 298, 230)),
    );
    // Continue the lower rim behind the clasp when the clasp lifts away.
    canvas.save();
    canvas.clipRect(const Rect.fromLTRB(153, 223, 205, 238));
    canvas.translate(60, 0);
    canvas.drawImageRect(texture, bitmap, destination, paint);
    canvas.restore();
    canvas.save();
    canvas.clipPath(_caseBase);
    canvas.drawImageRect(texture, bitmap, destination, paint);
    canvas.restore();
    canvas.save();
    canvas.translate(175, 221 - lift);
    canvas.scale(1 - .018 * opening, 1 - .14 * opening);
    canvas.translate(-175, -221);
    canvas.clipPath(_caseLid);
    canvas.drawImageRect(texture, bitmap, destination, paint);
    canvas.restore();
  }

  Offset _canopyPoint(double x, double y) {
    final drop = ((y - 58) / 246).clamp(0.0, 1.0);
    final side = (x - 180).abs();
    // The cushion widens towards its base. Keep its seam and the rear
    // panel still, with a gradual transition into the free side folds.
    final cushionWidth = 50 + ((y - 213) * .75).clamp(0.0, 62.0);
    final freeEdge = ((side - cushionWidth) / 23).clamp(0.0, 1.0);
    final protection = ((y - 178) / 38).clamp(0.0, 1.0);
    final weight = drop * (1 - protection * (1 - freeEdge));
    final wave = math.sin(phase - 2.4 * drop + (x - 180) / 130);
    return Offset(x + 12 * weight * wave, y - 3 * weight * wave * wave);
  }

  void _drawDeformedTexture(Canvas canvas, Rect destination) {
    const divisions = 28;
    final positions = <Offset>[];
    final coordinates = <Offset>[];
    final stride = divisions + 1;
    final indices = <int>[];
    final travel = math.sin(phase);
    for (var row = 0; row <= divisions; row++) {
      for (var column = 0; column <= divisions; column++) {
        final u = column / divisions;
        final v = row / divisions;
        final x = destination.left + u * destination.width;
        final y = destination.top + v * destination.height;
        if (deformation == CoverDeformation.canopy) {
          positions.add(_canopyPoint(x, y));
        } else {
          final dx = (x - 173) / 117;
          final dy = (y - 173) / 91;
          final weight = (1 - dx * dx - dy * dy).clamp(0.0, 1.0);
          final depth = ((y - 125) / 80).clamp(0.0, 1.0);
          positions.add(Offset(x + (26 * depth - 11) * weight * travel, y));
        }
        coordinates.add(Offset(u * texture.width, v * texture.height));
        if (column < divisions && row < divisions) {
          final i = row * stride + column;
          indices.addAll([
            i,
            i + 1,
            i + stride,
            i + 1,
            i + stride + 1,
            i + stride,
          ]);
        }
      }
    }
    final mesh = ui.Vertices(
      ui.VertexMode.triangles,
      positions,
      textureCoordinates: coordinates,
      indices: indices,
    );
    final shader = ui.ImageShader(
      texture,
      TileMode.clamp,
      TileMode.clamp,
      Matrix4.identity().storage,
      filterQuality: FilterQuality.medium,
    );
    canvas.drawVertices(mesh, BlendMode.srcOver, Paint()..shader = shader);
    mesh.dispose();
    shader.dispose();
  }

  static Rect fittedTextureRect(int width, int height) {
    final sourceSize = Size(width.toDouble(), height.toDouble());
    final fitted = applyBoxFit(BoxFit.contain, sourceSize, _source.size);
    return Alignment.center.inscribe(fitted.destination, _source);
  }

  // Follow the lip of the original shell from its central whorl outwards.
  static final _shellRidge =
      (Path()
            ..moveTo(0, 0)
            ..cubicTo(3, -6, 12, 3, 5, 10)
            ..cubicTo(-4, 20, -22, 10, -19, -4)
            ..cubicTo(-14, -29, 17, -22, 21, 1)
            ..cubicTo(27, 39, -18, 48, -37, 20)
            ..cubicTo(-61, -18, -27, -55, 10, -41)
            ..cubicTo(69, -23, 78, 46, 37, 71))
          .computeMetrics()
          .first;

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
        ..color = const Color(
          0xff6a4051,
        ).withValues(alpha: .88 * (1 - returning))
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

  static void _drawEffect(Canvas canvas, CoverEffect effect, double t) {
    final progress = (t / _tau) % 1;
    final pulse = .5 - .5 * math.cos(t);
    final position = effect.at;
    final color = effect.color;
    final radius = effect.size;
    final opacity = effect.strength;

    switch (effect.kind) {
      case CoverEffectKind.shellLustre:
        final distance = _shellRidge.length * progress;
        final tangent = _shellRidge.getTangentForOffset(distance)!;
        final spot = position + tangent.position;
        final shine = math.sin(math.pi * progress) * opacity;
        canvas.save();
        canvas.translate(spot.dx, spot.dy);
        canvas.rotate(tangent.angle);
        canvas.scale(1.45, .55);
        _halo(canvas, Offset.zero, radius, color, shine * .72);
        _halo(canvas, Offset.zero, radius * .5, color, shine * .6);
        canvas.restore();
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
      case CoverEffectKind.kettleSteam:
        final end = effect.to!;
        for (var strand = 0; strand < 3; strand++) {
          final left = Path();
          final right = <Offset>[];
          for (var step = 0; step <= 36; step++) {
            final height = step / 36;
            final center = Offset.lerp(position, end, height)!;
            final wave = _tau * height * 1.4 - t + strand * .85;
            final drift =
                radius * height * (math.sin(wave) + .35 * math.sin(2 * wave));
            final x = center.dx + drift + 7 * math.sin(math.pi * height);
            final width = 1.5 + radius * height * (.48 + .26 * math.cos(wave));
            if (step == 0) {
              left.moveTo(x - width, center.dy);
            } else {
              left.lineTo(x - width, center.dy);
            }
            right.add(Offset(x + width, center.dy));
          }
          for (final point in right.reversed) {
            left.lineTo(point.dx, point.dy);
          }
          left.close();
          final density = opacity * (strand == 0 ? .68 : .32);
          canvas.drawPath(
            left,
            Paint()
              ..shader = ui.Gradient.linear(
                position,
                end,
                [
                  color.withValues(alpha: density * .55),
                  color.withValues(alpha: density),
                  color.withValues(alpha: density * .55),
                  color.withValues(alpha: 0),
                ],
                const [0, .16, .60, 1],
              )
              ..maskFilter = MaskFilter.blur(
                BlurStyle.normal,
                strand == 0 ? 1.8 : 3.8,
              ),
          );
        }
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
      oldDelegate.layers != layers ||
      oldDelegate.effects != effects ||
      oldDelegate.hingedCase != hingedCase ||
      oldDelegate.deformation != deformation ||
      oldDelegate.tiltDegrees != tiltDegrees ||
      oldDelegate.tiltPivot != tiltPivot ||
      oldDelegate.phase != phase ||
      oldDelegate.reduced != reduced;
}
