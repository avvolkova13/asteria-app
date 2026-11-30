import 'package:flutter/material.dart';

import 'cover_motion_spec.dart';

const strengthCreativityMotions = <String, CoverScene>{
  'SjgtsPxXKEponVBlYiD6': CoverScene(
    period: 7.5,
    effectsOnSubject: true,
    effects: [
      CoverEffect(
        CoverEffectKind.sheen,
        at: Offset(159, 98),
        to: Offset(191, 223),
        size: 29,
        strength: .76,
        color: Color(0xffd68cff),
        phase: .55,
      ),
      CoverEffect(
        CoverEffectKind.sheen,
        at: Offset(173, 85),
        to: Offset(181, 229),
        size: 16,
        strength: .62,
        color: Color(0xffffd4f6),
        phase: .2,
      ),
      CoverEffect(
        CoverEffectKind.sheen,
        at: Offset(147, 272),
        to: Offset(197, 280),
        size: 11,
        strength: .44,
        color: Color(0xffffd49a),
        phase: -.7,
      ),
    ],
  ),
  'DWuLPUAlzUUXyCPulH13': CoverScene(
    period: 6.4,
    effectsOnSubject: true,
    effects: [
      CoverEffect(
        CoverEffectKind.sheen,
        at: Offset(146, 66),
        to: Offset(205, 163),
        size: 23,
        strength: .88,
        color: Color(0xffd57af6),
        phase: 1.15,
      ),
      CoverEffect(
        CoverEffectKind.sheen,
        at: Offset(143, 88),
        to: Offset(209, 74),
        size: 13,
        strength: .67,
        color: Color(0xffffdda8),
        phase: 1.65,
      ),
      CoverEffect(
        CoverEffectKind.sheen,
        at: Offset(135, 310),
        to: Offset(212, 307),
        size: 14,
        strength: .71,
        color: Color(0xffffc693),
        phase: 1.0,
      ),
    ],
  ),
  '2zZzl9CweTucZB8sNvcP': CoverScene(
    period: 8.8,
    parts: [
      CoverPart(
        shape: CoverShape.polygon([
          Offset(60, 14),
          Offset(275, 14),
          Offset(275, 330),
          Offset(60, 330),
        ]),
        pivot: Offset(178, 279),
        shift: Offset(0, -2.5),
        degrees: .95,
        effects: [
          CoverEffect(
            CoverEffectKind.crescentLustre,
            at: Offset(178, 171),
            size: 14,
            strength: .84,
            color: Color(0xffffe5ab),
          ),
          CoverEffect(
            CoverEffectKind.glint,
            at: Offset(183, 157),
            to: Offset(209, 182),
            size: 7,
            strength: .23,
            color: Color(0xffffe1ae),
          ),
        ],
      ),
    ],
  ),
  'RRgftUVHncxKmSVdWWvw': CoverScene(period: 6.8, rotaryDial: true),
  'take-a-pause': CoverScene(
    period: 1.6,
    translucent: [
      // The upper bulb stops at the curved surface of the sand.
      CoverShape.polygon([
        Offset(130, 58),
        Offset(216, 58),
        Offset(222, 67),
        Offset(225, 79),
        Offset(223, 91),
        Offset(218, 102),
        Offset(204, 100),
        Offset(190, 98),
        Offset(174, 96),
        Offset(151, 96),
        Offset(137, 97),
        Offset(129, 100),
        Offset(124, 90),
        Offset(123, 78),
        Offset(125, 67),
      ]),
      // The lower bulb follows the two sides of the pile.
      CoverShape.polygon([
        Offset(169, 157),
        Offset(178, 157),
        Offset(179, 168),
        Offset(189, 179),
        Offset(209, 201),
        Offset(219, 218),
        Offset(224, 234),
        Offset(225, 246),
        Offset(219, 259),
        Offset(194, 244),
        Offset(174, 232),
        Offset(151, 246),
        Offset(128, 260),
        Offset(122, 248),
        Offset(121, 236),
        Offset(126, 217),
        Offset(138, 198),
        Offset(155, 181),
        Offset(166, 168),
      ]),
    ],
    effects: [
      CoverEffect(
        CoverEffectKind.sand,
        at: Offset(174, 158),
        to: Offset(174.5, 232),
        color: Color(0xffffcf80),
      ),
    ],
  ),
  'tncBUKrnILVRSvOOMhbC': CoverScene(
    period: 7.4,
    draftPencil: true,
    effects: [
      CoverEffect(
        CoverEffectKind.glow,
        at: Offset(251, 81),
        size: 39,
        strength: .86,
        color: Color(0xffffc995),
      ),
    ],
  ),
  'mfLqiNf0SiuFxys9mIFc': CoverScene(
    period: 8,
    parts: [
      CoverPart(
        shape: CoverShape.polygon([
          Offset(12, 105),
          Offset(338, 105),
          Offset(338, 253),
          Offset(12, 253),
        ]),
        pivot: Offset(174, 227),
        shift: Offset(9, -6),
        degrees: 2.8,
      ),
    ],
    effects: [
      CoverEffect(
        CoverEffectKind.wave,
        at: Offset(174, 248),
        size: 134,
        strength: .96,
        color: Color(0xff9af5e5),
        phase: .4,
      ),
    ],
  ),
  'Ey0QKmkIfVmuNWjqhKKy': CoverScene(
    period: 7.2,
    parts: [
      CoverPart(
        shape: CoverShape.polygon([
          Offset(14, 97),
          Offset(270, 97),
          Offset(270, 290),
          Offset(14, 290),
        ]),
        pivot: Offset(148, 207),
        shift: Offset(9, -6),
        degrees: 3.2,
      ),
    ],
    effects: [
      CoverEffect(
        CoverEffectKind.shellEcho,
        at: Offset(208, 181),
        to: Offset(313, 158),
        size: 126,
        strength: .68,
        color: Color(0xffffdfcd),
        phase: .45,
      ),
    ],
  ),
  '3EdRmElus4VdoFmQ7a31': CoverScene(
    period: 7.2,
    tiltDegrees: 3.5,
    parts: [
      CoverPart(
        shape: CoverShape.polygon([
          Offset(152, 299),
          Offset(177, 299),
          Offset(177, 317),
          Offset(152, 317),
        ]),
        pivot: Offset(168, 299),
        degrees: 18,
        phase: -.7,
      ),
      CoverPart(
        shape: CoverShape.polygon([
          Offset(178, 299),
          Offset(198, 299),
          Offset(198, 317),
          Offset(178, 317),
        ]),
        pivot: Offset(188, 299),
        degrees: 13,
        phase: -1.1,
      ),
    ],
    effects: [
      CoverEffect(
        CoverEffectKind.glint,
        at: Offset(165, 147),
        to: Offset(193, 178),
        size: 17,
        strength: .69,
        color: Color(0xffffd497),
        phase: .5,
      ),
    ],
  ),
  'OgIzBevTnltDCDJeeVgO': CoverScene(
    period: 42,
    parts: [
      CoverPart(
        shape: CoverShape.oval(Rect.fromLTWH(91, 79, 165, 166)),
        pivot: Offset(174, 163),
        travel: CoverTravel.spin,
      ),
    ],
    effects: [
      CoverEffect(
        CoverEffectKind.glint,
        at: Offset(131, 105),
        to: Offset(217, 130),
        size: 12,
        strength: .31,
        color: Color(0xfff4cf8f),
      ),
    ],
  ),
  'lN1JUJGz9ngbLpS2eMgV': CoverScene(
    period: 7.6,
    tiltDegrees: 4.2,
    effects: [
      CoverEffect(
        CoverEffectKind.glint,
        at: Offset(163, 59),
        to: Offset(198, 87),
        size: 26,
        strength: .66,
        color: Color(0xfff0e4ff),
      ),
      CoverEffect(
        CoverEffectKind.glint,
        at: Offset(122, 142),
        to: Offset(106, 183),
        size: 18,
        strength: .90,
        color: Color(0xffbaffed),
        phase: .9,
      ),
      CoverEffect(
        CoverEffectKind.glint,
        at: Offset(152, 141),
        to: Offset(152, 191),
        size: 19,
        strength: .95,
        color: Color(0xfff4b9ff),
        phase: 2.8,
      ),
    ],
  ),
  'yApNZRoNizeuxJnQx3aJ': CoverScene(
    period: 7.2,
    parts: [
      CoverPart(
        // The dragon and the ceramic platter move as one piece.
        shape: CoverShape.polygon([
          Offset(25, 10),
          Offset(315, 10),
          Offset(315, 267),
          Offset(25, 267),
        ]),
        pivot: Offset(173, 267),
        degrees: 2.8,
      ),
    ],
    effects: [
      CoverEffect(
        CoverEffectKind.glint,
        at: Offset(103, 226),
        to: Offset(255, 230),
        size: 24,
        strength: .54,
        color: Color(0xffffdab7),
      ),
      CoverEffect(
        CoverEffectKind.glint,
        at: Offset(206, 77),
        to: Offset(150, 177),
        size: 19,
        strength: .48,
        color: Color(0xffffc982),
        phase: 1.1,
      ),
    ],
  ),
};
