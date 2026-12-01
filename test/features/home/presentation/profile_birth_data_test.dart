import 'package:asteria_app/core/localization/localization.dart';
import 'package:asteria_app/core/ui_kit/ui_kit.dart';
import 'package:asteria_app/features/profile_flow/profile_birth_data.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'production editor saves time repeatedly and keeps the date read-only',
    (tester) async {
      final birthDate = DateTime(1995, 6, 15);
      final savedTimes = <TimeOfDay>[];
      TimeOfDay? savedTime;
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
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => ProfileBirthDataScreen(
                    date: birthDate,
                    time: savedTime,
                    onSave: (time) async {
                      savedTime = time;
                      savedTimes.add(time);
                    },
                  ),
                ),
              ),
              child: const Text('Данные'),
            ),
          ),
        ),
      );
      for (final hour in [9, 10]) {
        await tester.tap(find.text('Данные'));
        await tester.pumpAndSettle();
        final dateField = find.ancestor(
          of: find.text('Дата рождения'),
          matching: find.byType(ListTile),
        );
        expect(tester.widget<ListTile>(dateField).onTap, isNull);
        expect(
          find.textContaining('Время рождения можно менять'),
          findsNothing,
        );
        for (final label in ['Дата рождения', 'Время рождения']) {
          final field = find.ancestor(
            of: find.text(label),
            matching: find.byType(ListTile),
          );
          final tile = tester.widget<ListTile>(field);
          for (final text in [tile.title, tile.subtitle]) {
            final style = DefaultTextStyle.of(
              tester.element(find.byWidget(text!)),
            );
            expect(style.style.color, AppColors.textInverse);
          }
        }
        await tester.tap(find.text('Время рождения'));
        await tester.pumpAndSettle();
        tester
            .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
            .onDateTimeChanged(DateTime(2000, 1, 1, hour, 15));
        await tester.tap(find.text('Выбрать'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Сохранить'));
        await tester.pumpAndSettle();
        expect(find.text('Сохранить исправление?'), findsNothing);
        expect(find.text('Данные'), findsOneWidget);
      }
      expect(savedTimes, const [
        TimeOfDay(hour: 9, minute: 15),
        TimeOfDay(hour: 10, minute: 15),
      ]);
    },
  );
}
