import 'dart:ui';

import 'cover_motion_spec.dart';

const loveAbundanceMotions = <String, CoverScene>{
  // The quotation marks are separate ceramic pieces with a staggered drift.
  'MOgdL3XZWW6ZLIDUCmfH': CoverScene(
    period: 5,
    parts: [
      CoverPart(
        shape: CoverShape.polygon([
          Offset(79, 113),
          Offset(181, 113),
          Offset(181, 277),
          Offset(79, 277),
        ]),
        pivot: Offset(130, 175),
        shift: Offset(-1, -14),
        degrees: 6,
      ),
      CoverPart(
        shape: CoverShape.polygon([
          Offset(181, 113),
          Offset(283, 113),
          Offset(283, 277),
          Offset(181, 277),
        ]),
        pivot: Offset(232, 175),
        shift: Offset(1, 12),
        degrees: 5,
        phase: -.35,
      ),
    ],
  ),
  'jW65YJ6XjzSvfnTJowcT': CoverScene(
    period: 6,
    effects: [
      CoverEffect(
        CoverEffectKind.risingSteam,
        at: Offset(115, 128),
        to: Offset(100, 16),
        size: 26,
        strength: .89,
        color: Color(0xffffecd8),
      ),
      CoverEffect(
        CoverEffectKind.risingSteam,
        at: Offset(238, 125),
        to: Offset(233, 20),
        size: 24,
        strength: .85,
        color: Color(0xffffe0f0),
        phase: 1.65,
      ),
    ],
  ),
  'd09HZSKvdtMrmJ9TrsbZ': CoverScene(
    period: 20,
    effects: [
      CoverEffect(
        CoverEffectKind.sound,
        at: Offset(94, 118),
        to: Offset(60, 97),
        size: 37,
        strength: .32,
        color: Color(0xffffd394),
      ),
      CoverEffect(
        CoverEffectKind.glint,
        at: Offset(74, 176),
        to: Offset(110, 197),
        size: 13,
        strength: .32,
        color: Color(0xffffd5a0),
        phase: .9,
      ),
    ],
  ),
  // Let the tip drift while the flame stays anchored at the wick.
  'azOXLrtk8gjq01xr5oox': CoverScene(
    period: 13.2,
    parts: [
      CoverPart(
        shape: CoverShape.polygon([
          Offset(166, 12),
          Offset(192, 12),
          Offset(188, 56),
          Offset(184, 60),
          Offset(179, 64),
          Offset(170, 64),
        ]),
        pivot: Offset(177, 64),
        degrees: 5.4,
        travel: CoverTravel.drift,
      ),
    ],
    effects: [
      CoverEffect(
        CoverEffectKind.glow,
        at: Offset(179, 47),
        size: 25,
        strength: .19,
        color: Color(0xffffbd71),
      ),
    ],
  ),
  'KvjWWJfzOtGBXzi0VCzv': CoverScene(
    period: 21,
    effects: [
      CoverEffect(
        CoverEffectKind.glint,
        at: Offset(57, 242),
        to: Offset(106, 262),
        size: 13,
        strength: .31,
        color: Color(0xffffd7a5),
      ),
    ],
  ),
  'itqgt8x2gCPskF3Dv19h': CoverScene(
    period: 19,
    effects: [
      CoverEffect(
        CoverEffectKind.glint,
        at: Offset(142, 116),
        to: Offset(190, 116),
        size: 9,
        strength: .33,
        color: Color(0xfffee3a0),
      ),
    ],
  ),
  'upZVgJKPRtRONy5BLpIA': CoverScene(
    period: 2.4,
    translucentOpacity: .43,
    translucent: [
      CoverShape.polygon([
        Offset(144, 131),
        Offset(168, 131),
        Offset(161, 140),
        Offset(156, 158),
        Offset(152, 178),
        Offset(148, 201),
        Offset(134, 201),
        Offset(135, 170),
        Offset(139, 145),
      ]),
    ],
    effects: [
      CoverEffect(
        CoverEffectKind.pour,
        at: Offset(155, 131),
        to: Offset(141, 217),
        size: 4.4,
        strength: .72,
        color: Color(0xffffead8),
      ),
      CoverEffect(
        CoverEffectKind.wave,
        at: Offset(141, 218),
        size: 23,
        strength: .84,
        color: Color(0xfff8cfaa),
        phase: .5,
      ),
    ],
  ),
  'fxI8f3BFIHA2L13zsdRP': CoverScene(
    period: 4.8,
    tiltDegrees: 3,
    parts: [
      CoverPart(
        shape: CoverShape.polygon([
          Offset(174, 292),
          Offset(181, 292),
          Offset(192, 304),
          Offset(187, 309),
          Offset(171, 307),
        ]),
        pivot: Offset(177, 292),
        degrees: -17,
      ),
    ],
    effects: [
      CoverEffect(
        CoverEffectKind.glint,
        at: Offset(147, 191),
        to: Offset(176, 193),
        size: 12,
        strength: .32,
        color: Color(0xffffbb85),
      ),
    ],
  ),
  'V3hQDZpjPVqDVEPedsNb': CoverScene(
    period: 4.8,
    parts: [
      CoverPart(
        shape: CoverShape.polygon([
          Offset(40, 54),
          Offset(310, 54),
          Offset(310, 201),
          Offset(40, 201),
        ]),
        pivot: Offset(176, 201),
        verticalScale: -.14,
      ),
    ],
    effects: [
      CoverEffect(
        CoverEffectKind.glint,
        at: Offset(160, 252),
        to: Offset(195, 258),
        size: 11,
        strength: .38,
        color: Color(0xffffd3a0),
        phase: 1.7,
      ),
    ],
  ),
};
