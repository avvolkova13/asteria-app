import 'package:asteria_app/core/localization/localization.dart';
import 'package:asteria_app/core/ui_kit/ui_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('purchase sheet retains all actions in a short window', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 300);
    addTearDown(tester.view.reset);
    var purchases = 0;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        supportedLocales: AppLocaleService.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        builder: (context, child) => Theme(
          data: AppThemeDark.instance.getThemeData(context),
          child: child!,
        ),
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Scaffold(
            body: NotEnoughStarsPurchaseContent(
              balance: 5,
              requiredAmount: 10,
              onCancel: () {},
              onSubscribe: () {},
              onBuyStars: () => purchases++,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final context = tester.element(find.byType(NotEnoughStarsPurchaseContent));
    final buy = find.text(context.l10n.balanceBuy);
    await tester.ensureVisible(buy);
    await tester.pumpAndSettle();
    expect(buy.hitTestable(), findsOneWidget);
    await tester.tap(buy);
    expect(purchases, 1);
  });
}
