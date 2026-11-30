import 'package:flutter/material.dart';

import 'cover_motion_spec.dart';

const lunarCalmMotions = <String, CoverScene>{
  // The crescent, chain and star share the hinge just below the frame.
  'VjpyuyP2LiSbPotxcPjW': CoverScene(
    period: 7.2,
    effectsOnSubject: true,
    parts: [
      CoverPart(
        shape: CoverShape.polygon([
          Offset(186, 69),
          Offset(196, 69),
          Offset(197, 99),
          Offset(222, 109),
          Offset(247, 134),
          Offset(256, 146),
          Offset(261, 158),
          Offset(263, 169),
          Offset(265, 182),
          Offset(266, 207),
          Offset(257, 239),
          Offset(235, 267),
          Offset(205, 284),
          Offset(164, 287),
          Offset(129, 278),
          Offset(106, 262),
          Offset(91, 245),
          Offset(86, 223),
          Offset(169, 175),
          Offset(185, 122),
        ]),
        pivot: Offset(192, 69),
        degrees: 1.45,
      ),
    ],
    effects: [
      CoverEffect(
        CoverEffectKind.glow,
        at: Offset(237, 153),
        to: Offset(190, 257),
        size: 37,
        strength: .82,
        color: Color(0xfff3ddff),
      ),
      CoverEffect(
        CoverEffectKind.glow,
        at: Offset(226, 232),
        to: Offset(153, 260),
        size: 24,
        strength: .66,
        color: Color(0xffffe4ab),
        phase: 1.6,
      ),
    ],
  ),

  // The quartz cluster rocks while amber light travels down its facets.
  'JkdxrsDTLLC3PcvxkmJs': CoverScene(
    period: 7.2,
    tiltDegrees: 5,
    effectsOnSubject: true,
    effects: [
      CoverEffect(
        CoverEffectKind.sheen,
        at: Offset(213, 64),
        to: Offset(177, 246),
        size: 36,
        strength: .94,
        color: Color(0xffffd299),
      ),
      CoverEffect(
        CoverEffectKind.glint,
        at: Offset(90, 151),
        to: Offset(113, 209),
        size: 21,
        strength: .80,
        color: Color(0xffffdaca),
      ),
    ],
  ),

  // The paper boat drifts and rocks beneath the still new moon.
  'en49nDLEdETuFD2AE4kA': CoverScene(
    period: 6.4,
    effectsOnSubject: true,
    parts: [
      CoverPart(
        shape: CoverShape.polygon([
          Offset(78, 221),
          Offset(273, 221),
          Offset(273, 329),
          Offset(78, 329),
        ]),
        pivot: Offset(175, 285),
        shift: Offset(13, -8),
        degrees: 8,
      ),
    ],
    effects: [
      CoverEffect(
        CoverEffectKind.sheen,
        at: Offset(127, 56),
        to: Offset(209, 51),
        size: 25,
        strength: .77,
        color: Color(0xffffc29e),
        phase: 1.3,
      ),
    ],
  ),

  // The moon drifts above a still cottage, with chimney smoke and warm glass.
  'AHICl7F381lItjTdo0JX': CoverScene(
    period: 9.6,
    parts: [
      CoverPart(
        shape: CoverShape.oval(Rect.fromLTRB(207, 24, 305, 119)),
        pivot: Offset(256, 72),
        shift: Offset(-12, -7),
        degrees: 1.5,
      ),
    ],
    effects: [
      CoverEffect(
        CoverEffectKind.steam,
        at: Offset(98, 91),
        to: Offset(132, 28),
        size: 25,
        strength: .91,
        color: Color(0xffdfcbef),
        phase: .65,
      ),
      CoverEffect(
        CoverEffectKind.windowLight,
        at: Offset(146, 246),
        to: Offset(159, 231),
        size: 29,
        strength: .78,
        color: Color(0xffffbc73),
      ),
      CoverEffect(
        CoverEffectKind.glow,
        at: Offset(208, 241),
        size: 12,
        strength: .56,
        color: Color(0xffffc388),
        phase: 1.8,
      ),
    ],
  ),

  // The feather catches a light draft; the velvet cushion is still.
  'gkgBQSSVsX8KG74xHDHx': CoverScene(
    period: 5.8,
    parts: [
      CoverPart(
        shape: CoverShape.polygon([
          Offset(0, 0),
          Offset(350, 0),
          Offset(350, 192),
          Offset(0, 192),
        ]),
        pivot: Offset(92, 173),
        shift: Offset(5, -5),
        degrees: 5.6,
        travel: CoverTravel.drift,
      ),
    ],
  ),

  // One moving reflection crosses the separate panes of the evening window.
  'Q2hvhy5ACR3qTUWRqXiN': CoverScene(
    period: 6.8,
    effects: [
      CoverEffect(
        CoverEffectKind.eveningWindowReflection,
        at: Offset(104, 171),
        to: Offset(224, 157),
        size: 39,
        strength: .68,
        color: Color(0xffffe0b8),
        phase: -.95,
      ),
    ],
  ),

  // Warmth on the lantern glass follows the candle inside it.
  'end-the-day': CoverScene(
    period: 7.2,
    flameBounds: Rect.fromLTRB(140, 177, 205, 237),
    effects: [
      CoverEffect(
        CoverEffectKind.glow,
        at: Offset(173, 216),
        size: 52,
        strength: .70,
        color: Color(0xffffad54),
      ),
    ],
  ),

  // Подальше от шума — the lid opens over the still velvet base.
  'u6CbAmMlH0wBWDV7IPit': CoverScene(period: 6.8, velvetCase: true),

  // Тепло в ладонях — steam curls up from the tea.
  'jm8SxlyHPrcWnxeDzapR': CoverScene(
    period: 5.8,
    effects: [
      CoverEffect(
        CoverEffectKind.risingSteam,
        at: Offset(174, 137),
        to: Offset(159, 23),
        size: 29,
        strength: .96,
        color: Color(0xffffebf6),
      ),
    ],
  ),

  // Пока греется чайник — steam emerges directly from the spout.
  'lbf64Djr0E6Ea3KLBqRa': CoverScene(
    period: 5.4,
    effects: [
      CoverEffect(
        CoverEffectKind.risingSteam,
        at: Offset(285, 174),
        to: Offset(274, 28),
        size: 29,
        strength: .94,
        color: Color(0xffffe9f8),
      ),
    ],
  ),

  // Вечер между страниц — one sheet turns above the swaying bookmark.
  'RMU7rfxrXT8WgXvcb4l7': CoverScene(period: 7.2, turnPage: true),

  // Взгляд вдаль — two wisps drift over the hills inside the glass.
  '5kgmKpVpsoFUO6RRiO4n': CoverScene(
    period: 7.2,
    effectsOnSubject: true,

    effects: [
      CoverEffect(
        CoverEffectKind.horizonMist,
        at: Offset(116, 94),
        to: Offset(221, 90),
        size: 52,
        strength: .51,
        color: Color(0xffffd9ce),
      ),
      CoverEffect(
        CoverEffectKind.horizonMist,
        at: Offset(142, 119),
        to: Offset(206, 116),
        size: 43,
        strength: .37,
        color: Color(0xffffe7cc),
        phase: 2.35,
      ),
      CoverEffect(
        CoverEffectKind.sheen,
        at: Offset(208, 64),
        to: Offset(249, 103),
        size: 18,
        strength: .57,
        color: Color(0xffffe2db),
        phase: 1.25,
      ),
    ],
  ),

  // Тихий край дня — the pendant settles into a slow swing from its loop.
  'yliaOclUECyQlRnFec77': CoverScene(
    period: 7.6,
    parts: [
      CoverPart(
        shape: CoverShape.polygon([
          Offset(0, 0),
          Offset(350, 0),
          Offset(350, 350),
          Offset(0, 350),
        ]),
        pivot: Offset(175, 63),
        degrees: 5,
      ),
    ],
  ),

  // Warm light from the side window crosses the velvet back and seat.
  'allow-rest': CoverScene(
    period: 6.8,
    effectsOnSubject: true,
    effects: [
      CoverEffect(
        CoverEffectKind.velvetLight,
        at: Offset(82, 125),
        to: Offset(206, 140),
        size: 48,
        strength: .33,
        color: Color(0xffffc89d),
      ),
    ],
  ),

  // В своём темпе — the shell rocks while light follows its spiral.
  'own-pace': CoverScene(
    period: 6.8,
    parts: [
      CoverPart(
        shape: CoverShape.polygon([
          Offset(0, 0),
          Offset(350, 0),
          Offset(350, 350),
          Offset(0, 350),
        ]),
        pivot: Offset(170, 278),
        degrees: 6.5,
        effects: [
          CoverEffect(
            CoverEffectKind.shellLustre,
            at: Offset.zero,
            size: 20,
            strength: .82,
            color: Color(0xffffe8d2),
          ),
        ],
      ),
    ],
  ),
};
