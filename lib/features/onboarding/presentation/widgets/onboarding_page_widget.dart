import 'intro/intro_natal_tarot_story.dart';
import 'intro/intro_journal_story.dart';
import 'intro/intro_guide_story.dart';
import 'package:asteria_app/features/home/presentation/widgets/home_section_heading.dart';
import 'package:flutter/material.dart';
import 'package:asteria_app/core/ui_kit/app_typography.dart';
import 'package:asteria_app/core/ui_kit/app_colors/app_colors.dart';
import 'package:asteria_app/core/ui_kit/widgets/responsive_heading.dart';
import '../../data/models/onboarding_page_model.dart';
import '../../localization/onboarding_localization_contract.dart';
import 'visuals/onboarding_daily_visual.dart';
import 'visuals/onboarding_personal_visual.dart';
import 'visuals/onboarding_tarot_visual.dart';

class OnboardingPageWidget extends StatelessWidget {
  final OnboardingPageModel page;
  final OnboardingLocalizationContract localization;
  final bool embedded;
  final bool fullBleedWelcome;

  const OnboardingPageWidget({
    super.key,
    required this.page,
    required this.localization,
    this.embedded = false,
    this.fullBleedWelcome = false,
  });

  static const _heroAsset =
      'assets/images/onboarding/figma/onboarding_hero_1.webp';

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    const contentTop = 24.0;
    const contentBottom = 8.0;
    final isWelcome = page.visualKind == OnboardingVisualKind.hero;
    final (brand, title) = switch (page.title.split('\n')) {
      [final brand, ...final title] when isWelcome && title.isNotEmpty => (
        brand,
        title.join('\n'),
      ),
      _ => (null, page.title),
    };
    final copy = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (brand != null) ...[
            Text(
              brand,
              style: AppTypography.h3.copyWith(color: AppColorsDark.linkGold),
            ),
            const SizedBox(height: 6),
          ],
          if (embedded && !isWelcome)
            Semantics(
              header: true,
              child: ResponsiveHeading(
                title,
                style: AppTypography.h1.copyWith(
                  color: AppColors.textInverse,
                  fontSize: 28,
                ),
              ),
            )
          else
            HomeSectionHeading(title),
          const SizedBox(height: 10),
          Text(
            page.description,
            style: AppTypography.text1.copyWith(
              color: AppColorsDark.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
    if (isWelcome && fullBleedWelcome) {
      return CustomScrollView(
        key: ValueKey('onboarding-content-${page.pageIndex}'),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                top: contentTop,
                bottom: contentBottom,
              ),
              child: copy,
            ),
          ),
          const SliverFillRemaining(
            hasScrollBody: false,
            child: SizedBox(
              height: 270,
              child: _WelcomePortrait(fullBleed: true),
            ),
          ),
        ],
      );
    }
    final content = Padding(
      padding: EdgeInsets.only(
        top: embedded ? contentTop : safe.top + 40,
        bottom: embedded ? 4 : safe.bottom + 90,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          key: ValueKey('onboarding-content-${page.pageIndex}'),
          padding: EdgeInsets.only(
            top: embedded
                ? ((constraints.maxHeight - 555) * .48).clamp(0.0, 44.0)
                : 0,
            bottom: embedded ? contentBottom : 0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              copy,
              const SizedBox(height: 14),
              Padding(
                key: ValueKey('onboarding-visual-${page.pageIndex}'),
                padding: EdgeInsets.symmetric(
                  horizontal:
                      isWelcome || page.visualKind == OnboardingVisualKind.daily
                      ? 0
                      : 16,
                ),
                child: switch (page.visualKind) {
                  OnboardingVisualKind.hero => const _WelcomePortrait(),
                  OnboardingVisualKind.daily => const OnboardingDailyVisual(),
                  OnboardingVisualKind.tarot => const OnboardingTarotVisual(),
                  OnboardingVisualKind.personal || OnboardingVisualKind.natal =>
                    const OnboardingPersonalVisual(),
                  OnboardingVisualKind.natalTarot => const IntroNatalTarotStory(
                    active: true,
                  ),
                  OnboardingVisualKind.practice =>
                    const IntroJournalStory.practice(active: true),
                  OnboardingVisualKind.dream => const IntroJournalStory.dream(
                    active: true,
                  ),
                  OnboardingVisualKind.guide => const IntroGuideStory(
                    active: true,
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
    if (embedded) return content;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xFF0D0719),
        image: DecorationImage(
          image: AssetImage('assets/images/onboarding/figma/onboarding_bg.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: content,
    );
  }
}

class _WelcomePortrait extends StatelessWidget {
  const _WelcomePortrait({this.fullBleed = false});

  final bool fullBleed;

  @override
  Widget build(BuildContext context) {
    if (fullBleed) {
      return ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.white],
          stops: [0, .08],
        ).createShader(bounds),
        child: const Image(
          key: ValueKey('onboarding-welcome-portrait'),
          image: AssetImage(OnboardingPageWidget._heroAsset),
          fit: BoxFit.cover,
          alignment: Alignment(.15, -.4),
          excludeFromSemantics: true,
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
          stops: [0, .08, .87, 1],
        ).createShader(bounds),
        child: Image.asset(
          OnboardingPageWidget._heroAsset,
          height: (constraints.maxWidth * 1.02).clamp(220.0, 460.0),
          fit: BoxFit.cover,
          alignment: const Alignment(.15, -.55),
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
