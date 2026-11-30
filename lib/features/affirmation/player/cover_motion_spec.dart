import 'package:flutter/material.dart';

enum CoverTravel { swing, ease, spin, drift }

enum CoverEffectKind {
  glow,
  glint,
  sheen,
  crescentLustre,
  steam,
  risingSteam,
  flow,
  sand,
  pour,
  sound,
  shellEcho,
  shellLustre,
  flicker,
  wave,
  windowLight,
  velvetLight,
  eveningWindowReflection,
  horizonMist,
}

class CoverScene {
  const CoverScene({
    required this.period,
    this.effectsOnSubject = false,
    this.translucent = const [],
    this.translucentOpacity = 1,
    this.rotaryDial = false,
    this.velvetCase = false,
    this.turnPage = false,
    this.canopy = false,
    this.draftPencil = false,
    this.tiltDegrees = 0,
    this.flameBounds,
    this.parts = const [],
    this.effects = const [],
  });

  final double period;
  final bool effectsOnSubject;
  final List<CoverShape> translucent;
  final double translucentOpacity;
  final bool rotaryDial;
  final bool velvetCase;
  final bool turnPage;
  final bool canopy;
  final bool draftPencil;
  final double tiltDegrees;
  final Rect? flameBounds;
  final List<CoverPart> parts;
  final List<CoverEffect> effects;
}

class CoverShape {
  const CoverShape.polygon(this.points) : oval = null;
  const CoverShape.oval(this.oval) : points = const [];

  final List<Offset> points;
  final Rect? oval;

  Path path() => oval == null
      ? (Path()..addPolygon(points, true))
      : (Path()..addOval(oval!));
}

class CoverPart {
  const CoverPart({
    required this.shape,
    this.effects = const [],
    required this.pivot,
    this.shift = Offset.zero,
    this.degrees = 0,
    this.phase = 0,
    this.travel = CoverTravel.swing,
    this.scale = 0,
    this.verticalScale = 0,
    this.horizontalShear = 0,
  });

  final CoverShape shape;
  final List<CoverEffect> effects;
  final Offset pivot;
  final Offset shift;
  final double degrees, phase, scale, verticalScale, horizontalShear;
  final CoverTravel travel;
}

class CoverEffect {
  const CoverEffect(
    this.kind, {
    required this.at,
    this.to,
    this.clip,
    this.size = 30,
    this.strength = .6,
    this.color = const Color(0xffffddc5),
    this.phase = 0,
  });

  final CoverEffectKind kind;
  final Offset at;
  final Offset? to;
  final CoverShape? clip;
  final double size, strength, phase;
  final Color color;
}
