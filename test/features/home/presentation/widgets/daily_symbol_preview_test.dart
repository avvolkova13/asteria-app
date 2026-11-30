import 'package:asteria_app/core/ui_kit/widgets/asteria_entrance.dart';
import 'package:asteria_app/core/ui_kit/widgets/card_turn.dart';
import 'package:asteria_app/features/runes/widgets/runes_block.dart';
import 'package:asteria_app/app/data/models/rune_of_day/rune_of_day_model.dart';
import 'package:asteria_app/app/data/models/tarot_card/tarot_card_model.dart';
import 'package:asteria_app/app/data/models/user/user_model.dart';
import 'package:asteria_app/app/providers/content_provider.dart';
import 'package:asteria_app/app/providers/user_provider.dart';
import 'package:asteria_app/core/analytics/analytics_facade.dart';
import 'package:asteria_app/core/analytics/dictionaries/entry_surface.dart';
import 'package:asteria_app/core/analytics/product_analytics_service.dart';
import 'package:asteria_app/core/di/di.dart';
import 'package:asteria_app/core/localization/localization.dart';
import 'package:asteria_app/core/routing/app_route.dart';
import 'package:asteria_app/core/ui_kit/theme/theme.dart';
import 'package:asteria_app/features/home/presentation/widgets/daily_symbol_of_the_day_widget.dart';
import 'package:asteria_app/features/home/presentation/widgets/rune_of_the_day_widget.dart';
import 'package:asteria_app/features/home/presentation/widgets/tarot_card_of_the_day_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('daily symbol makes one forward turn and stays open on rebuild', (
    tester,
  ) async {
    final animation = ValueNotifier<double>(0);
    addTearDown(animation.dispose);
    Widget preview() => MaterialApp(
      home: DailySymbolFlip(
        animation: AlwaysStoppedAnimation(animation.value),
        back: const Text('closed rune'),
        front: const Text('opened rune'),
      ),
    );
    for (var frame = 0; frame <= 60; frame++) {
      animation.value = frame / 60;
      await tester.pumpWidget(preview());
      final turn = tester.widget<CardTurn>(find.byType(CardTurn));
      expect(turn.progress, closeTo(frame / 60, .00001));
      expect(
        find.text(frame < 30 ? 'closed rune' : 'opened rune'),
        findsOneWidget,
      );
    }
    await tester.pumpWidget(preview());
    expect(tester.widget<CardTurn>(find.byType(CardTurn)).progress, 1);
    expect(find.text('opened rune'), findsOneWidget);
    expect(find.text('closed rune'), findsNothing);
  });

  testWidgets(
    'the daily tarot starts face down and reveals the selected card on tap',
    (tester) async {
      final user = _User();
      final content = _Content();
      final starts = _Analytics();
      await di.reset();
      di
        ..registerSingleton<UserProvider>(user)
        ..registerSingleton<ContentProvider>(content)
        ..registerSingleton<AnalyticsFacade>(_Facade())
        ..registerSingleton<ProductAnalyticsService>(starts);
      addTearDown(() async {
        await di.reset();
        user.dispose();
        content.dispose();
      });
      var tarotTaps = 0;
      var tarotOpened = false;
      var runeTaps = 0;
      var runeOpened = false;
      var refreshes = 0;
      var runeTabSelections = 0;
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: SingleChildScrollView(
                child: StatefulBuilder(
                  builder: (context, setState) => DailySymbolOfTheDayWidget(
                    tarotCard: _tarot,
                    rune: _rune,
                    onTarotRefresh: () => refreshes++,
                    onRuneRefresh: () => refreshes++,
                    isTarotOpened: tarotOpened,
                    isRuneOpened: runeOpened,
                    onCardTap: () {
                      tarotTaps++;
                      setState(() => tarotOpened = true);
                    },
                    onRuneTap: () {
                      runeTaps++;
                      setState(() => runeOpened = true);
                    },
                    onRuneTabSelected: () => runeTabSelections++,
                  ),
                ),
              ),
            ),
          ),
          TaroCardsRoute(),
          RunesRoute(),
        ],
      );
      addTearDown(router.dispose);
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          locale: const Locale('ru'),
          supportedLocales: AppLocaleService.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          builder: (context, child) =>
              ChangeNotifierProvider<UserProvider>.value(
                value: user,
                child: Theme(
                  data: AppThemeDark.instance.getThemeData(context),
                  child: child!,
                ),
              ),
        ),
      );
      await tester.pumpAndSettle();

      final tarotImage = find.image(
        const AssetImage('assets/images/cards/the_star.webp'),
      );
      final back = find.image(
        const AssetImage('assets/images/home/daily_symbol_tarot_back.webp'),
      );
      expect(tester.getSize(back), const Size(219, 328));
      expect(tarotImage, findsNothing);
      expect(find.text(_tarot.cardOfDayDescription), findsNothing);
      expect(
        find.bySemanticsLabel('Перевернуть карту Таро дня'),
        findsOneWidget,
      );
      expect(find.text('Нажми на карту, чтобы перевернуть'), findsOneWidget);
      await tester.tap(find.text('Сделать расклад'));
      await tester.pumpAndSettle();
      expect(find.text('Расклад Таро'), findsOneWidget);
      expect(starts.tarot, 1);
      expect(tarotTaps, 0);
      router.pop();
      await tester.pumpAndSettle();
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(tarotTaps, 1);
      expect(tarotImage, findsOneWidget);
      expect(back, findsNothing);
      expect(find.text(_tarot.cardOfDayDescription), findsOneWidget);
      expect(find.bySemanticsLabel('Карта Таро дня: Звезда'), findsOneWidget);
      await tester.tap(tarotImage);
      expect(tarotTaps, 1);
      await tester.tap(find.text('Руна'));
      await tester.pumpAndSettle();
      expect(runeTabSelections, 1);
      final runeImage = find.image(
        const AssetImage('assets/images/runes/algiz.webp'),
      );
      expect(runeImage, findsNothing);
      expect(find.text(_rune.cardOfDayDescription), findsNothing);
      await tester.tap(find.bySemanticsLabel('Перевернуть руну дня'));
      await tester.pump();
      expect(runeImage, findsNothing);
      await tester.pump(const Duration(milliseconds: 300));
      expect(runeImage, findsNothing);
      await tester.pump(const Duration(milliseconds: 300));
      expect(runeImage, findsOneWidget);
      await tester.pumpAndSettle();
      expect(runeImage, findsOneWidget);
      await tester.tap(runeImage);
      expect(runeTaps, 1);
      expect(find.text(_rune.title), findsOneWidget);
      expect(find.text(_rune.cardOfDayDescription), findsOneWidget);
      await tester.tap(find.text('Разложить руны'));
      await tester.pumpAndSettle();
      expect(find.text('Расклад рун'), findsOneWidget);
      expect(starts.runes, 1);
      final turns = find.descendant(
        of: find.byType(RunesBlock),
        matching: find.byType(CardTurn),
      );
      expect(turns, findsNWidgets(3));
      for (final turn in turns.evaluate()) {
        expect(
          find.ancestor(
            of: find.byWidget(turn.widget),
            matching: find.byType(AsteriaEntrance),
          ),
          findsNothing,
        );
      }
      expect(runeTaps, 1);
      expect(refreshes, 0);
      router.go(TaroCardsRoute.routeName);
      await tester.pumpAndSettle();
      expect(find.text('Расклад Таро'), findsNothing);
      expect(find.byType(TarotCardOfTheDayWidget), findsOneWidget);
      router.go(RunesRoute.routeName);
      await tester.pumpAndSettle();
      expect(find.text('Расклад рун'), findsNothing);
      expect(find.byType(RuneOfTheDayWidget), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  for (final tarot in [true, false]) {
    testWidgets(
      'refresh hides the new ${tarot ? 'tarot' : 'rune'} face immediately',
      (tester) async {
        var opened = true;
        var refreshed = false;
        late StateSetter update;
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ru'),
            supportedLocales: AppLocaleService.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: Builder(
              builder: (context) => Theme(
                data: AppThemeDark.instance.getThemeData(context),
                child: Scaffold(
                  body: SingleChildScrollView(
                    child: StatefulBuilder(
                      builder: (context, setState) {
                        update = setState;
                        return tarot
                            ? TarotCardOfTheDayWidget(
                                tarotCard: refreshed
                                    ? _tarot.copyWith(
                                        id: 'moon',
                                        imageName: 'the_moon',
                                      )
                                    : _tarot,
                                isOpened: opened,
                                isDarkLayout: true,
                                showMoreButton: false,
                              )
                            : RuneOfTheDayWidget(
                                rune: refreshed
                                    ? _rune.copyWith(
                                        id: 'fehu',
                                        imageName: 'fehu',
                                      )
                                    : _rune,
                                isOpened: opened,
                                isDarkLayout: true,
                                showMoreButton: false,
                                onRefresh: () {},
                              );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final newFace = find.image(
          AssetImage(
            tarot
                ? 'assets/images/cards/the_moon.webp'
                : 'assets/images/runes/fehu.webp',
          ),
        );
        update(() {
          opened = false;
          refreshed = true;
        });
        await tester.pump();
        expect(newFace, findsNothing);
        await tester.pump(const Duration(milliseconds: 300));
        expect(newFace, findsNothing);
        update(() => opened = true);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(newFace, findsNothing);
        await tester.pumpAndSettle();
        expect(newFace, findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
  for (final reduced in [false, true]) {
    testWidgets('rune faces retain position with reduced motion $reduced', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var opened = false;
      late StateSetter update;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ru'),
          supportedLocales: AppLocaleService.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: Builder(
            builder: (context) => Theme(
              data: AppThemeDark.instance.getThemeData(context),
              child: MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(disableAnimations: reduced),
                child: Scaffold(
                  body: StatefulBuilder(
                    builder: (context, setState) {
                      update = setState;
                      return RunesBlock(
                        rune1: _rune,
                        rune2: _rune,
                        rune3: _rune,
                        isRuneLeftOpened: opened,
                        isRuneCenterOpened: opened,
                        isRuneRightOpened: opened,
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final backRects = [
        for (var i = 0; i < 3; i++)
          tester.getRect(find.byKey(ValueKey('rune_layout_back_visual_$i'))),
      ];
      update(() => opened = true);
      await tester.pump();
      if (!reduced) {
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text(_rune.title), findsNothing);
      }
      await tester.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        expect(
          tester.getRect(find.byKey(ValueKey('rune_layout_front_visual_$i'))),
          backRects[i],
        );
      }
      expect(find.text(_rune.title), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    });
  }
}

const _tarot = TarotCardModel(
  id: 'star',
  title: 'Звезда',
  imageName: 'the_star',
  sort: 17,
  keywords: [],
  cardOfDayDescription: 'Трактовка выбранной карты.',
  generalDescription: '',
  shortDescription: '',
  textInDecks: [],
  keltDeck: [],
  keltDeckImpact: [],
  loveDeck: [],
);
const _rune = RuneOfDayModel(
  id: 'algiz',
  title: 'Альгиз',
  imageName: 'algiz',
  sort: 15,
  cardOfDayDescription: 'Трактовка выбранной руны.',
  generalDescription: '',
  pastDeck: '',
  presentDeck: '',
  futureDeck: '',
  keywords: [],
  definitions: [],
);

class _User extends ChangeNotifier implements UserProvider {
  @override
  UserModel? get currentUser => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Content extends ChangeNotifier implements ContentProvider {
  final _revealedTarotScreens = <DailyTarotScreen>{};

  @override
  bool isTarotRevealedOn(DailyTarotScreen screen) =>
      _revealedTarotScreens.contains(screen);

  @override
  Future<void> revealTarotOn(DailyTarotScreen screen) async {
    if (_revealedTarotScreens.add(screen)) notifyListeners();
  }


  @override
  TarotCardModel getTodayTarotCard() => _tarot;
  @override
  RuneOfDayModel getTodayRune() => _rune;
  @override
  RuneOfDayModel? getRuneInDeck(String key) => null;
  @override
  bool isRuneInDeckOpened(String key) => false;
  @override
  bool isTarotCardInDeckOpened(String key) => false;
  @override
  bool isTodayRuneOpened() => false;
  @override
  bool isTodayTarotCardOpened() => false;
  @override
  void resetTarotOpenState() {}
  @override
  void resetRuneOpenState() {}
  @override
  Future<void> ensureRuneDeckLayoutReady() async {}
  @override
  Future<void> ensureTarotDeckLayoutReady() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Facade extends Fake implements AnalyticsFacade {
  @override
  Future<void> trackEvent(String name, {Map<String, dynamic>? params}) async {}
}

class _Analytics extends Fake implements ProductAnalyticsService {
  var tarot = 0;
  var runes = 0;
  @override
  Future<void> trackTarotStart({
    EntrySurface entrySurface = EntrySurface.unknown,
  }) async => tarot++;
  @override
  Future<void> trackRunesStart({
    EntrySurface entrySurface = EntrySurface.unknown,
  }) async => runes++;
}
