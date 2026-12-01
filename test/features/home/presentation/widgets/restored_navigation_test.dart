import 'dart:io';

import 'package:asteria_app/core/localization/generated/l10n.dart';
import 'package:asteria_app/features/home/presentation/widgets/bottom_tab_bar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:asteria_app/core/ui_kit/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  testWidgets(
    'today, calendar, practices and readings select their expected indexes',
    (tester) async {
      var selected = -1;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: const [Locale('en')],
          home: Builder(
            builder: (context) => Theme(
              data: AppThemeDark.instance.getThemeData(context),
              child: Scaffold(
                bottomNavigationBar: BottomTabBarWidget(
                  currentIndex: 0,
                  aiAstrologerAsset: 'assets/images/year_animals/horse.webp',
                  onTabChanged: (index) => selected = index,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(BottomTabBarWidget));
      final l10n = AppLocalizations.of(context);
      final labels = [
        l10n.navigationToday,
        l10n.navigationCalendar,
        l10n.navPractices,
        l10n.navigationReadings,
      ];
      for (var index = 0; index < labels.length; index++) {
        await tester.tap(find.text(labels[index]));
        expect(selected, index);
      }
    },
  );

  for (final reduced in [false, true]) {
    testWidgets(
      'lens follows, cancels, and commits a scrub (reduced: $reduced)',
      (tester) async {
        var index = 0;
        final changes = <int>[];
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: const [AppLocalizations.delegate],
            supportedLocales: const [Locale('en')],
            home: StatefulBuilder(
              builder: (context, setState) {
                return MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(disableAnimations: reduced),
                  child: Scaffold(
                    bottomNavigationBar: BottomTabBarWidget(
                      currentIndex: index,
                      aiAstrologerAsset:
                          'assets/images/year_animals/horse.webp',
                      onTabChanged: (value) {
                        changes.add(value);
                        setState(() => index = value);
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(BottomTabBarWidget)),
        );
        final lens = find.byType(RawMagnifier);
        final start = tester.getCenter(lens);
        final end = Offset(
          tester.getCenter(find.text(l10n.navigationReadings)).dx,
          start.dy,
        );
        final finger = await tester.startGesture(start);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          tester.widget<RawMagnifier>(lens).magnificationScale,
          reduced ? 1 : closeTo(1.11, .001),
        );
        await finger.moveTo(Offset.lerp(start, end, .24)!);
        await tester.pump();
        await finger.moveTo(Offset.lerp(start, end, .68)!);
        await tester.pump();
        expect(
          tester.getCenter(lens).dx,
          closeTo(Offset.lerp(start, end, reduced ? 2 / 3 : .68)!.dx, 1.5),
        );
        expect(changes, isEmpty);
        await finger.cancel();
        await tester.pumpAndSettle();
        expect(tester.getCenter(lens).dx, closeTo(start.dx, 1));
        expect(changes, isEmpty);
        final drag = await tester.startGesture(start);
        await drag.moveTo(Offset.lerp(start, end, .3)!);
        await drag.moveTo(end);
        await drag.up();
        await tester.pumpAndSettle();
        expect(changes, [3]);
        expect(tester.getCenter(lens).dx, closeTo(end.dx, 1));
      },
    );
  }

  for (final width in [320.0, 393.0]) {
    testWidgets(
      'Russian labels fit the settled lens at ${width}pt; rapid taps interrupt travel',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 812);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var index = 0;
        final changes = <int>[];
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ru'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.delegate.supportedLocales,
            home: StatefulBuilder(
              builder: (context, update) => Scaffold(
                bottomNavigationBar: BottomTabBarWidget(
                  currentIndex: index,
                  aiAstrologerAsset: 'assets/images/year_animals/horse.webp',
                  onTabChanged: (value) {
                    changes.add(value);
                    update(() => index = value);
                  },
                  onAiAstrologerPressed: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final lens = find.byType(RawMagnifier);
        final practice = find.text('Практики');
        final personal = find.text('Разборы');
        final initialX = tester.getCenter(lens).dx;
        await tester.tap(practice);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 70));
        final midX = tester.getCenter(lens).dx;
        expect(midX, inExclusiveRange(initialX, tester.getCenter(practice).dx));
        await tester.tap(personal);
        await tester.pump();
        expect(tester.getCenter(lens).dx, closeTo(midX, 1));
        await tester.pumpAndSettle();
        expect(
          tester.getCenter(lens).dx,
          closeTo(tester.getCenter(personal).dx, 1),
        );
        await tester.tap(practice);
        await tester.pumpAndSettle();
        expect(changes, [2, 3, 2]);
        final frame = tester.getRect(lens);
        final caption = tester.getRect(practice);
        expect(caption.left - frame.left, greaterThanOrEqualTo(3));
        expect(frame.right - caption.right, greaterThanOrEqualTo(3));
        expect(frame.bottom - caption.bottom, greaterThanOrEqualTo(3));
        expect(frame.height, greaterThanOrEqualTo(50));
        final horse = find.bySemanticsLabel(
          AppLocalizations.of(tester.element(lens)).anakraTitle,
        );
        expect(
          tester.getRect(horse).left - frame.right,
          greaterThanOrEqualTo(5),
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets('compact navigation preserves enlarged labels and actions', (
    tester,
  ) async {
    final loader = FontLoader('Onest')
      ..addFont(
        rootBundle.load('assets/fonts/onest/Onest-VariableFont_wght.ttf'),
      );
    await loader.load();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 720);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final changes = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.3),
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: Scaffold(
          bottomNavigationBar: BottomTabBarWidget(
            currentIndex: 0,
            aiAstrologerAsset: 'assets/images/year_animals/horse.webp',
            onTabChanged: changes.add,
            onAiAstrologerPressed: () => changes.add(4),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(BottomTabBarWidget)),
    );
    final labels = [
      l10n.navigationToday,
      l10n.navigationCalendar,
      l10n.navPractices,
      l10n.navigationReadings,
    ];
    expect(find.byType(RawMagnifier), findsNothing);
    expect(
      tester.getTopLeft(find.text(labels[0])).dy,
      lessThan(tester.getTopLeft(find.text(labels[2])).dy),
    );
    final bar = tester.getRect(find.byType(BottomTabBarWidget));
    for (final label in labels) {
      final text = find.text(label);
      final rect = tester.getRect(text);
      final paragraph = tester.renderObject<RenderParagraph>(text);
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: label.length),
      );
      expect(boxes.map((box) => box.top).toSet(), hasLength(1), reason: label);
      expect(paragraph.didExceedMaxLines, isFalse, reason: label);
      expect(rect.height, greaterThanOrEqualTo(13), reason: label);
      expect(rect.top, greaterThanOrEqualTo(bar.top), reason: label);
      expect(rect.bottom, lessThanOrEqualTo(bar.bottom), reason: label);
      await tester.tap(find.bySemanticsLabel(label));
    }
    await tester.tap(find.bySemanticsLabel(l10n.anakraTitle));
    expect(changes, [0, 1, 2, 3, 4]);

    tester.view.physicalSize = const Size(1200, 800);
    await tester.pumpAndSettle();
    expect(find.byType(RawMagnifier), findsOneWidget);
    expect(
      tester.getCenter(find.text(labels[0])).dy,
      closeTo(tester.getCenter(find.text(labels[2])).dy, 1),
    );
    expect(tester.getTopLeft(find.text(labels[0])).dx, greaterThan(280));
    expect(
      tester.getTopRight(find.bySemanticsLabel(l10n.anakraTitle)).dx,
      lessThan(920),
    );
    expect(tester.takeException(), isNull);
  });

  test('retired feature implementations and entry points are absent', () {
    expect(Directory('lib/features/social').existsSync(), isFalse);
    expect(Directory('lib/features/star_fair').existsSync(), isFalse);
    final home = File(
      'lib/features/home/presentation/screens/home_screen.dart',
    ).readAsStringSync();
    expect(home, contains('const MainScreen()'));
    expect(home, contains('const PersonalScreen()'));
    for (final path in [
      'lib/core/di/di.dart',
      'lib/core/routing/app_route.dart',
      'lib/core/routing/routing_scheme.dart',
    ]) {
      expect(File(path).readAsStringSync(), isNot(contains('features/social')));
      expect(File(path).readAsStringSync(), isNot(contains('StarFair')));
    }
  });
}
