import 'dart:math' as math;

import 'package:asteria_app/app/data/models/anakra_chat/anakra_chat_message_model.dart';
import 'package:asteria_app/core/localization/generated/l10n.dart';
import 'package:asteria_app/core/ui_kit/app_colors/app_colors.dart';
import 'package:asteria_app/features/anakra_chat/presentation/widgets/anakra_chat_message.dart';
import 'package:asteria_app/features/home/presentation/widgets/daily_symbol_of_the_day_widget.dart';
import 'package:asteria_app/features/taro_cards/widgets/tarot_sphere_chip.dart';
import 'package:flutter/material.dart';

/// A localized, read-only example of a tarot spread and an Anakra reply.
class OnboardingTarotVisual extends StatelessWidget {
  const OnboardingTarotVisual({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final sampleTimestamp = DateTime.utc(2000);

    return Column(
      children: [
        const ExcludeSemantics(child: _PreviewSpread()),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            TarotSphereChip(
              title: l10n.tarotSphereLove,
              iconName: 'ic_heart',
              selected: true,
            ),
            TarotSphereChip(
              title: l10n.tarotSphereSpirituality,
              iconName: 'ic_education',
              selected: false,
            ),
            TarotSphereChip(
              title: l10n.tarotSphereFamily,
              iconName: 'ic_map',
              selected: false,
            ),
          ],
        ),
        const SizedBox(height: 12),
        AnakraChatMessage(
          message: AnakraChatMessageModel(
            text: l10n.onboardPreviewAnakraQuestion,
            isUser: true,
            timestamp: sampleTimestamp,
            locale: locale,
          ),
        ),
        AnakraChatMessage(
          message: AnakraChatMessageModel(
            text: l10n.onboardPreviewAnakraReply,
            isUser: false,
            timestamp: sampleTimestamp,
            locale: locale,
          ),
        ),
      ],
    );
  }
}

class _PreviewSpread extends StatelessWidget {
  const _PreviewSpread();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final spreadWidth = math.min(constraints.maxWidth, 245.0);
        final cardWidth = spreadWidth * .375;
        final cardHeight = cardWidth * 1.5;
        final sideInset = spreadWidth * .065;
        final tilt = math.pi / 15;

        Widget card(String imageName) => DailyTarotCardFace.artwork(
          imageName: imageName,
          width: cardWidth,
          height: cardHeight,
        );

        Widget sideCard(String imageName, double angle) => Transform.rotate(
          angle: angle,
          child: ColorFiltered(
            colorFilter: ColorFilter.mode(
              AppColorsDark.background.withValues(alpha: .35),
              BlendMode.srcATop,
            ),
            child: card(imageName),
          ),
        );

        return SizedBox(
          width: spreadWidth,
          height: cardHeight + 26,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                top: 13,
                left: sideInset,
                child: sideCard('temperance', -tilt),
              ),
              Positioned(
                top: 13,
                right: sideInset,
                child: sideCard('the_lovers', tilt),
              ),
              Positioned(top: 26, child: card('the_fool')),
            ],
          ),
        );
      },
    );
  }
}
