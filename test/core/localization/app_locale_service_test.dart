import 'dart:io';

import 'package:asteria_app/core/localization/app_locale_service.dart';
import 'package:asteria_app/core/localization/generated/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('resolves Russian devices to the Russian policy', () {
    expect(
      AppLocaleService.resolveLocales(const [Locale('ru', 'RU')]),
      const Locale('ru'),
    );
  });

  test('preserves supported English regions', () {
    for (final country in const ['US', 'CA', 'GB', 'AU']) {
      expect(
        AppLocaleService.resolveLocales([Locale('en', country)]),
        Locale('en', country),
      );
    }
  });

  test('uses US English for unknown languages and English regions', () {
    expect(
      AppLocaleService.resolveLocales(const [Locale('de', 'DE')]),
      const Locale('en', 'US'),
    );
    expect(
      AppLocaleService.resolveLocales(const [Locale('en', 'NZ')]),
      const Locale('en', 'US'),
    );
  });

  test('notifies when the effective system locale changes', () {
    final service = AppLocaleService(
      platformLocales: const [Locale('en', 'US')],
    );
    var notifications = 0;
    service.addListener(() => notifications++);

    service.updatePlatformLocales(const [Locale('en', 'GB')]);

    expect(service.effectiveLocale, const Locale('en', 'GB'));
    expect(service.languageTag, 'en-GB');
    expect(service.contentLanguage, 'en');
    expect(notifications, 1);
    service.dispose();
  });

  test('manual language persists and system mode follows the device', () async {
    final directory = await Directory.systemTemp.createTemp('asteria_locale_');
    Hive.init(directory.path);
    addTearDown(() async {
      await Hive.close();
      await directory.delete(recursive: true);
    });
    var settings = await Hive.openBox<Map>('test_settings');
    final service = AppLocaleService(platformLocales: const [Locale('ru')]);
    addTearDown(service.dispose);
    service.restoreLanguage(settings);
    expect(service.language, AppLanguage.system);

    await service.selectLanguage(AppLanguage.english);
    expect(service.contentLanguage, 'en');
    service.updatePlatformLocales(const [Locale('ru'), Locale('en', 'GB')]);
    expect(service.languageTag, 'en-GB');

    await settings.close();
    settings = await Hive.openBox<Map>('test_settings');
    final restarted = AppLocaleService(platformLocales: const [Locale('ru')]);
    addTearDown(restarted.dispose);
    restarted.restoreLanguage(settings);
    expect(restarted.language, AppLanguage.english);
    expect(restarted.contentLanguage, 'en');

    await restarted.selectLanguage(AppLanguage.system);
    expect(restarted.contentLanguage, 'ru');
    service.restoreLanguage(settings);
    expect(service.language, AppLanguage.system);
    expect(service.contentLanguage, 'ru');

    await service.selectLanguage(AppLanguage.russian);
    service.updatePlatformLocales(const [Locale('en', 'CA')]);
    expect(service.contentLanguage, 'ru');
  });

  test('regional English ARB overrides use local spelling', () async {
    final us = (await AppLocalizations.load(
      const Locale('en', 'US'),
    )).moonStatusFavorableShort;
    final gb = (await AppLocalizations.load(
      const Locale('en', 'GB'),
    )).moonStatusFavorableShort;
    final au = (await AppLocalizations.load(
      const Locale('en', 'AU'),
    )).moonStatusFavorableShort;
    final ca = (await AppLocalizations.load(
      const Locale('en', 'CA'),
    )).moonStatusFavorableShort;

    expect(us, contains('favorable'));
    expect(gb, contains('favourable'));
    expect(au, contains('favourable'));
    expect(ca, contains('favourable'));
  });

  test('plural messages interpolate the count', () async {
    final en = await AppLocalizations.load(const Locale('en', 'US'));

    expect(en.requestsLeftCount(1), '1 request left');
    expect(en.requestsLeftCount(5), '5 requests left');
    expect(en.freeLimitResetsIn(2), 'Your free requests reset in 2 days.');
    expect(en.requestPackageForCoins(1, 15), '1 request for 15 Star Coins');
    expect(en.requestPackageForCoins(3, 30), '3 requests for 30 Star Coins');

    final ru = await AppLocalizations.load(const Locale('ru'));
    expect(ru.requestsLeftCount(1), 'Остался 1 запрос');
    expect(ru.requestsLeftCount(5), 'Осталось 5 запросов');
    expect(ru.requestPackageForCoins(3, 30), '3 запроса за 30 звёзд');
  });
}
