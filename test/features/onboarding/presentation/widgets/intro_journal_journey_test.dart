import 'package:asteria_app/core/ui_kit/widgets/practice_pencil.dart';
import 'package:asteria_app/features/onboarding/presentation/widgets/intro/intro_journal_story.dart';
import 'package:asteria_app/features/onboarding/presentation/widgets/intro/intro_lighthouse.dart';
import 'package:asteria_app/features/onboarding/presentation/widgets/intro/intro_practice_fan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'intro_stories_test.dart' as fixture;

Finder stage(String name) => find.byKey(ValueKey(name));

void main() {
  testWidgets(
    'the saved dream leads to a reading and then a personal decision',
    (tester) async {
      await fixture.host(tester, const IntroJournalStory.dream(active: true));
      final painting = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is IntroLighthouse,
      );
      expect(painting, findsOneWidget);
      expect(stage('intro-dream-dictation'), findsOneWidget);
      expect(stage('intro-dream-result'), findsNothing);
      final start =
          tester.widget<CustomPaint>(painting).painter as IntroLighthouse;
      await tester.pump(const Duration(seconds: 2));
      final advancing =
          tester.widget<CustomPaint>(painting).painter as IntroLighthouse;
      expect(advancing.shouldRepaint(start), isTrue);
      await tester.pump(const Duration(milliseconds: 2100));
      expect(stage('intro-dream-dictation'), findsNothing);
      expect(stage('intro-dream-saved'), findsOneWidget);
      expect(stage('intro-dream-result'), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      expect(stage('intro-dream-reading'), findsOneWidget);
      expect(stage('intro-dream-result'), findsNothing);
      await tester.pump(const Duration(seconds: 3));
      expect(stage('intro-dream-result'), findsOneWidget);
      expect(stage('intro-dream-transcript'), findsNothing);
      expect(find.textContaining('на чай'), findsOneWidget);
      expect(stage('intro-dream-wish'), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      expect(stage('intro-dream-wish'), findsOneWidget);
      expect(stage('intro-dream-reading'), findsNothing);
      expect(stage('intro-dream-saved'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('reduced motion opens on the complete dream story', (
    tester,
  ) async {
    await fixture.host(
      tester,
      const IntroJournalStory.dream(active: true),
      reduced: true,
    );
    expect(stage('intro-dream-saved'), findsOneWidget);
    expect(stage('intro-dream-reading'), findsOneWidget);
    expect(stage('intro-dream-result'), findsOneWidget);
    expect(find.textContaining('на чай'), findsOneWidget);
    expect(stage('intro-dream-wish'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'the deck selects a recording and carries the written thought into My notes',
    (tester) async {
      await fixture.host(
        tester,
        const IntroJournalStory.practice(active: true),
      );
      for (var i = 0; i < 3; i++) {
        expect(stage('intro-practice-cover-$i'), findsOneWidget);
      }
      String frontArt() {
        final fan = tester.widget<IntroPracticeFan>(
          find.byType(IntroPracticeFan),
        );
        return fan.covers[fan.cursor.round()].art;
      }

      expect(find.text('Утро без спешки'), findsOneWidget);
      expect(frontArt(), endsWith('hand_with_star.webp'));
      expect(stage('intro-practice-notes-guide'), findsNothing);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Рабочий день закончился'), findsOneWidget);
      expect(frontArt(), endsWith('workday-is-over.webp'));
      expect(find.text('Практики → Медитации'), findsOneWidget);
      expect(find.textContaining('Начать практику'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      expect(find.byType(PracticePencil), findsOneWidget);
      expect(find.textContaining('запиши, что чувствуешь'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      expect(frontArt(), IntroPracticeFan.paperArt);
      expect(find.text('Новая заметка'), findsOneWidget);
      const thought = 'Плечи расслабились. Почту проверю завтра.';
      expect(find.textContaining('Плечи'), findsOneWidget);
      expect(find.text(thought), findsNothing);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text(thought), findsOneWidget);
      expect(find.text('Сохранить заметку'), findsOneWidget);
      final mark = stage('intro-note-save-mark');
      double markOpacity() => tester
          .widget<Opacity>(
            find.descendant(of: mark, matching: find.byType(Opacity)),
          )
          .opacity;
      expect(markOpacity(), 0);
      await tester.pump(const Duration(milliseconds: 1110));
      expect(markOpacity(), inExclusiveRange(0.0, 1.0));
      await tester.pump(const Duration(milliseconds: 890));
      expect(markOpacity(), 1);
      expect(find.text('Практики → Мои заметки'), findsOneWidget);
      expect(find.text(thought), findsOneWidget);
      expect(find.textContaining('перечитай заметку'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('reduced motion shows the illustrated outcome and pencil hint', (
    tester,
  ) async {
    await fixture.host(
      tester,
      const IntroJournalStory.practice(active: true),
      reduced: true,
      textScale: 2,
    );
    expect(find.text('Рабочий день закончился'), findsOneWidget);
    expect(find.textContaining('Нажми на карандаш'), findsOneWidget);
    expect(find.text('Практики → Мои заметки'), findsOneWidget);
    expect(
      find.text('Плечи расслабились. Почту проверю завтра.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
