import 'package:asteria_app/core/ui_kit/ui_kit.dart';
import 'package:asteria_app/features/compatibility/presentation/widgets/zodiac_compatibility_hero.dart';
import 'package:asteria_app/features/natal_card/widgets/natal_wheel.dart';
import 'package:flutter/material.dart';

import '../intro/intro_natal_story.dart';

class OnboardingPersonalVisual extends StatelessWidget {
  const OnboardingPersonalVisual({super.key});

  static final _firstDate = DateTime(1995, 5, 13);
  static final _secondDate = DateTime(1994, 5, 22);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final heading = context.textTheme.inversePlayfairSemiBold24;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.natalChartTitle, style: heading),
        ),
        const SizedBox(height: 6),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 226),
            child: NatalWheel(
              data: introNatalExampleChart,
              hasKnownBirthTime: false,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: Text(l10n.compatibilityTitle, style: heading),
        ),
        const SizedBox(height: 8),
        ZodiacCompatibilityHero(
          firstDate: _firstDate,
          secondDate: _secondDate,
          percentage: 69,
          portraitSize: 64,
        ),
      ],
    );
  }
}
