import 'package:asteria_app/app/data/models/moon_phase/moon_phase_day_image.dart';
import 'package:asteria_app/core/ui_kit/ui_kit.dart';
import 'package:asteria_app/features/home/presentation/models/day_status.dart';
import 'package:asteria_app/features/home/presentation/models/lunar_almanac.dart';
import 'package:asteria_app/features/home/presentation/widgets/affirmation_of_the_day_widget.dart';
import 'package:asteria_app/features/home/presentation/widgets/home_glass_surface.dart';
import 'package:asteria_app/features/home/presentation/widgets/moon_design_tokens.dart';
import 'package:asteria_app/features/home/presentation/widgets/moon_phase_widget.dart';
import 'package:asteria_app/features/practices/practice_catalog_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// An example of the day strip and lunar details, available before sign-in.
class OnboardingDailyVisual extends StatelessWidget {
  const OnboardingDailyVisual({super.key});

  static final _selectedDate = DateTime(2026, 4, 23);
  static const _statuses = [
    DayStatus.unfavorable,
    DayStatus.neutral,
    DayStatus.favorable,
    DayStatus.favorable,
    DayStatus.neutral,
  ];
  static const _selectedIndex = 2;
  static const _tileWidth = 58.0;
  static const _tileGap = 6.0;

  @override
  Widget build(BuildContext context) {
    final selected = LunarAlmanacDay.on(_selectedDate);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 448),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const fullStripWidth = 5 * _tileWidth + 4 * _tileGap;
                      final count = constraints.maxWidth >= fullStripWidth
                          ? 5
                          : 3;
                      final first = _selectedIndex - count ~/ 2;
                      return Row(
                        children: [
                          for (var i = first; i < first + count; i++) ...[
                            if (i > first) const SizedBox(width: _tileGap),
                            Expanded(child: _dayTile(i)),
                          ],
                        ],
                      );
                    },
                  ),
                  if (selected != null) ...[
                    const SizedBox(height: 12),
                    HomeGlassSurface(
                      key: const ValueKey('onboarding-lunar-day-context'),
                      animateEntrance: false,
                      tint: MoonDesignTokens.calendarSurface,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  MoonPhaseDayImage.resolve(
                                    selected.phase.illustrativeMoonAge,
                                  ),
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.contain,
                                  excludeFromSemantics: true,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        DateFormat.MMMMEEEEd(
                                          locale,
                                        ).format(_selectedDate),
                                        style: AppTypography.text2.copyWith(
                                          color: AppColorsDark.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        selected.phase.label(context),
                                        style: context
                                            .textTheme
                                            .playfairMedium20
                                            .copyWith(
                                              color: AppColors.textInverse,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              selected.describeNextEvent(context),
                              style: AppTypography.text2.copyWith(
                                color: AppColorsDark.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: AffirmationOfTheDayWidget.preview(
                practice: dailyPracticeSession(
                  ru: Localizations.localeOf(context).languageCode == 'ru',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _dayTile(int index) {
    final date = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day + index - _selectedIndex,
    );
    final phase = LunarAlmanacDay.on(date)?.phase;
    return MoonDayPreview(
      key: ValueKey('onboarding-lunar-day-$index'),
      date: date,
      phaseImagePath: phase == null
          ? null
          : MoonPhaseDayImage.resolve(phase.illustrativeMoonAge),
      status: _statuses[index],
      isSelected: index == _selectedIndex,
    );
  }
}
