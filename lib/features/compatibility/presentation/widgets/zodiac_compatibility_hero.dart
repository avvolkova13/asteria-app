import 'package:asteria_app/core/extensions/datetime_extensions.dart';
import 'package:asteria_app/core/ui_kit/ui_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ZodiacCompatibilityHero extends StatelessWidget {
  final DateTime firstDate;
  final DateTime secondDate;
  final int? percentage;
  final double portraitSize;

  const ZodiacCompatibilityHero({
    super.key,
    required this.firstDate,
    required this.secondDate,
    required this.percentage,
    this.portraitSize = 84,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    Widget caption(DateTime date) => Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              date.getZodiacSignName(languageCode: locale.languageCode),
              style: context.textTheme.playfairMedium18.copyWith(
                color: const Color(0xFFFFB45E),
                height: 1.15,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              date.toLocalizedShortDate(locale),
              style: context.textTheme.inverseUrbanistRegular14,
            ),
          ),
        ],
      ),
    );
    Widget portrait(DateTime date) => Expanded(
      child: Center(
        child: ClipOval(
          child: Image.asset(
            'assets/images/zodiacs/compatibility_round/${date.getZodiacSignAsset()}.webp',
            width: portraitSize,
            height: portraitSize,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
    final scoreStyle = context.textTheme.playfairSemiBold20.copyWith(
      color: const Color(0xFFFFB45E),
      height: 1.15,
    );
    final score = percentage == null ? null : '$percentage%';
    final scoreWidth = TextPainter(
      text: TextSpan(text: score, style: scoreStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final desiredCenterWidth = (scoreWidth.width + 16).clamp(
      52.0,
      double.infinity,
    );
    scoreWidth.dispose();

    return LayoutBuilder(
      builder: (context, constraints) {
        final centerWidth = desiredCenterWidth.clamp(
          0.0,
          constraints.maxWidth * .42,
        );
        return Column(
          children: [
            Row(
              children: [
                caption(firstDate),
                SizedBox(width: centerWidth),
                caption(secondDate),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                portrait(firstDate),
                SizedBox(
                  width: centerWidth,
                  child: Column(
                    children: [
                      SvgPicture.asset(
                        'assets/icons/compatibility_heart_right.svg',
                        width: 26,
                        excludeFromSemantics: true,
                      ),
                      if (score != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(score, style: scoreStyle),
                          ),
                        ),
                      SvgPicture.asset(
                        'assets/icons/compatibility_heart_left.svg',
                        width: 26,
                        excludeFromSemantics: true,
                      ),
                    ],
                  ),
                ),
                portrait(secondDate),
              ],
            ),
          ],
        );
      },
    );
  }
}
