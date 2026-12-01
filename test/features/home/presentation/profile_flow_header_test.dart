import 'package:asteria_app/core/localization/localization.dart';
import 'package:asteria_app/core/ui_kit/ui_kit.dart';
import 'package:asteria_app/features/profile_flow/profile_flow_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const title = 'Настройки уведомлений и геолокации';

  for (final (width, scale) in [(320.0, 1.0), (240.0, 2.0), (1000.0, 1.3)]) {
    testWidgets('profile header fits at $width dp and text scale $scale', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 820);
      addTearDown(tester.view.reset);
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
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Scaffold(
              body: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: width - 32,
                  child: const ProfileFlowHeader(title: title, canPop: true),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text(title), findsOneWidget);
      final titleWidget = tester.widget<Text>(find.text(title));
      final titleRect = tester.getRect(find.text(title));
      final actionRect = tester.getRect(find.byType(ProfileProPill));
      if (width < 400) {
        expect(titleWidget.maxLines, isNull);
        expect(titleRect.top, greaterThanOrEqualTo(actionRect.bottom));
      } else {
        expect(titleRect.center.dy, closeTo(actionRect.center.dy, 1));
      }
    });
  }
}
