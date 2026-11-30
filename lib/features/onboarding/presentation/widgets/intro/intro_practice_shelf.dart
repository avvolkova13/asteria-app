import 'package:asteria_app/core/ui_kit/ui_kit.dart';
import 'package:asteria_app/core/ui_kit/widgets/asteria_action_button.dart';
import 'package:asteria_app/core/ui_kit/widgets/practice_pencil.dart';
import 'package:asteria_app/features/home/presentation/widgets/home_glass_surface.dart';
import 'package:flutter/material.dart';

import 'intro_practice_fan.dart';
import 'intro_story.dart';

class IntroPracticeShelf extends StatelessWidget {
  const IntroPracticeShelf({
    super.key,
    required this.time,
    required this.still,
  });

  final double time;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final media = MediaQuery.of(context);
    final compact = media.size.height < 740;
    // The static summary shows both instructions at once and needs more room.
    final freeHeight = media.size.height - media.viewPadding.vertical - 675;
    final spacing = compact || still || media.textScaler.scale(16) > 18
        ? 0.0
        : freeHeight.clamp(0.0, 48.0);

    final workday = ru ? 'Рабочий день закончился' : 'The Workday Is Over';
    final covers = [
      (
        title: ru ? 'Утро без спешки' : 'An Unhurried Morning',
        art: 'assets/images/home/hand_with_star.webp',
      ),
      (title: workday, art: 'assets/images/practices/workday-is-over.webp'),
      (title: ru ? 'Мои заметки' : 'My notes', art: IntroPracticeFan.paperArt),
    ];
    double turn(double start) =>
        Curves.easeInOutCubic.transform(((time - start) / .85).clamp(0.0, 1.0));
    final cursor = still ? 2.0 : turn(1.1) + turn(9.15);
    final selected = cursor.round();
    final writing = still || time >= 9.6;
    final saved = still || time >= 15;
    final thought = ru
        ? 'Плечи расслабились. Почту проверю завтра.'
        : 'My shoulders feel softer. My inbox can wait until tomorrow.';
    final visible = still
        ? thought.length
        : (thought.length * ((time - 10) / 2.8).clamp(0.0, 1.0)).ceil();
    final listeningRoute = ru
        ? 'Практики → Медитации'
        : 'Practices → Meditations';
    final listen = ru
        ? 'После входа выбери эту медитацию и нажми «Начать практику».'
        : 'After signing in, choose this meditation and tap “Start practice”.';
    final noteRoute = ru ? 'Практики → Мои заметки' : 'Practices → My notes';
    final pencilHint = ru
        ? 'Нажми на карандаш в плеере и запиши, что чувствуешь.'
        : 'Tap the pencil in the player to write down how you feel.';
    final revisit = ru
        ? 'В другой вечер перечитай заметку и вспомни, что помогло переключиться.'
        : 'Come back another evening to remember what helped you unwind.';
    final gold = AppTypography.text2SemiBold.copyWith(
      color: AppColorsDark.linkGold,
    );
    final body = AppTypography.text1.copyWith(color: AppColors.textInverse);
    final hint = AppTypography.text2.copyWith(color: AppColors.textInverse);
    final pencilStage = time >= 6.4;
    return Semantics(
      label:
          '$workday. $listeningRoute. $listen $pencilHint $thought $noteRoute. $revisit',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: spacing * .14),
          IntroPracticeFan(
            extraHeight: spacing * .24,
            cursor: cursor,
            time: time,
            still: still,
            covers: covers,
            writingSeconds: still ? 0 : (time - 10).clamp(0.0, 4.8),
          ),
          SizedBox(height: compact ? 3 : 9 + spacing * .12),
          Text(
            selected == 2
                ? (ru ? 'Заметка к медитации' : 'Meditation note')
                : (ru ? 'Медитация' : 'Meditation'),
            textAlign: TextAlign.center,
            style: gold,
          ),
          SizedBox(height: spacing * .06),
          Text(
            selected == 0 ? covers.first.title : workday,
            key: const ValueKey('intro-practice-description'),
            textAlign: TextAlign.center,
            style: AppTypography.h3.copyWith(color: AppColors.textInverse),
          ),
          SizedBox(height: compact ? 3 : 16 + spacing * .18),
          if (still) ...[
            Text(listeningRoute, style: gold),
            Text(
              ru
                  ? 'После входа выбери «Начать практику».'
                  : 'After signing in, tap “Start practice”.',
              style: hint,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const PracticePencil(size: 20),
                const SizedBox(width: 6),
                Expanded(child: Text(pencilHint, style: hint)),
              ],
            ),
            const SizedBox(height: 6),
          ],
          if (writing)
            StoryEntrance(
              time: time,
              start: 9.6,
              rise: 12,
              child: HomeGlassSurface(
                key: const ValueKey('intro-practice-notes-guide'),
                animateEntrance: false,
                tint: AppColorsDark.modal.withValues(alpha: .94),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 12 : 18,
                    vertical: compact ? 6 : (still ? 10 : 15) + spacing * .06,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (!saved) ...[
                            const PracticePencil(size: 22),
                            const SizedBox(width: 6),
                          ],
                          Expanded(
                            child: Text(
                              saved
                                  ? noteRoute
                                  : (ru ? 'Новая заметка' : 'New note'),
                              style: gold,
                            ),
                          ),
                          if (still || time >= 13) ...[
                            const SizedBox(width: 8),
                            _NoteSaveMark(
                              elapsed: time - 15,
                              still: still,
                              size: compact ? 22 : 30,
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 5 + spacing * .06),
                      Text(thought.substring(0, visible), style: body),
                      if (!saved && time >= 13)
                        StoryEntrance(
                          time: time,
                          start: 13,
                          rise: 2,
                          child: Text(
                            ru ? 'Сохранить заметку' : 'Save note',
                            style: gold,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            )
          else if (selected == 1)
            StoryEntrance(
              time: time,
              start: pencilStage ? 6.4 : 1.8,
              child: HomeGlassSurface(
                key: const ValueKey('intro-practice-guide'),
                animateEntrance: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: compact ? 8 : 14 + spacing * .06,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (pencilStage)
                            const PracticePencil(size: 22)
                          else
                            const Icon(
                              Icons.headphones_rounded,
                              color: AppColorsDark.linkGold,
                              size: 22,
                            ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              pencilStage
                                  ? (ru
                                        ? 'Как ты после медитации?'
                                        : 'How do you feel now?')
                                  : listeningRoute,
                              style: gold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 5 + spacing * .06),
                      Text(pencilStage ? pencilHint : listen, style: body),
                    ],
                  ),
                ),
              ),
            ),
          if (saved) ...[
            SizedBox(height: compact ? 4 : 10 + spacing * .12),
            StoryEntrance(
              time: time,
              start: 15,
              child: Text(revisit, style: hint),
            ),
          ],
        ],
      ),
    );
  }
}

class _NoteSaveMark extends StatelessWidget {
  const _NoteSaveMark({
    required this.elapsed,
    required this.still,
    required this.size,
  });

  final double elapsed, size;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final progress = still ? 1.0 : (elapsed / .42).clamp(0.0, 1.0);
    final fill = Curves.easeOut.transform((progress / .55).clamp(0.0, 1.0));
    final pulse = progress < .45
        ? Curves.easeOut.transform(progress / .45)
        : 1 - Curves.easeInOut.transform((progress - .45) / .55);
    return Transform.scale(
      scale: 1 + pulse * .14,
      child: Container(
        key: const ValueKey('intro-note-save-mark'),
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColorsDark.secondary,
        ),
        child: Opacity(
          opacity: fill,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AsteriaActionButton.goldGradient,
            ),
            child: Center(
              child: Icon(
                Icons.check_rounded,
                size: size * .7,
                color: AppColors.deepPurple,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
