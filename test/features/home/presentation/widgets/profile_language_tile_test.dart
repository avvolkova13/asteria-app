import 'package:asteria_app/core/di/di.dart';
import 'package:asteria_app/core/localization/localization.dart';
import 'package:asteria_app/features/home/presentation/widgets/profile_language_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  testWidgets('chooses a language and returns to the device setting', (
    tester,
  ) async {
    final service = AppLocaleService(platformLocales: const [Locale('ru')]);
    service.restoreLanguage(_LanguageSettings());
    di.registerSingleton<AppLocaleService>(service);
    addTearDown(() async {
      await di.reset();
      service.dispose();
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ListenableBuilder(
        listenable: service,
        builder: (context, child) => MaterialApp(
          locale: service.effectiveLocale,
          supportedLocales: AppLocaleService.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: 2,
            maxScaleFactor: 2,
            child: child!,
          ),
          home: const Scaffold(body: ProfileLanguageTile()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> choose(String label) async {
      final option = find.text(label).last;
      await tester.ensureVisible(option);
      await tester.pumpAndSettle();
      await tester.tap(option);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Язык приложения'));
    await tester.pumpAndSettle();
    expect(find.text('Русский'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await choose('English');
    expect(find.text('App language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);

    await tester.tap(find.text('App language'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(service.language, AppLanguage.english);

    await tester.tap(find.text('App language'));
    await tester.pumpAndSettle();
    await choose('Device language');
    expect(find.text('Язык устройства'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _LanguageSettings extends Fake implements Box<Map> {
  final _values = <Object?, Map>{};

  @override
  Map? get(dynamic key, {Map? defaultValue}) => _values[key] ?? defaultValue;

  @override
  Future<void> put(dynamic key, Map value) async {
    _values[key] = value;
  }

  @override
  Future<void> delete(dynamic key) async {
    _values.remove(key);
  }
}
