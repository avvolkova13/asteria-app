import 'package:asteria_app/features/affirmation/recorded_affirmations.dart';
import 'package:asteria_app/features/affirmation/widgets/affirmation_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('each recorded affirmation has a distinct bundled cover', () async {
    final assets = <String>{};
    for (final recording in longAffirmationRecordings.values) {
      final id = recording.catalogId ?? recording.libraryId;
      final cover = AffirmationCardWidget.artworkFor(
        recording.categoryId,
        0,
        affirmationId: id,
      );
      expect(assets.add(cover), isTrue, reason: recording.title);
      expect(
        AffirmationCardWidget.artworkFor(
          recording.categoryId,
          1,
          affirmationId: id,
        ),
        cover,
        reason: recording.title,
      );
      expect((await rootBundle.load(cover)).lengthInBytes, greaterThan(0));
    }
    expect(assets, hasLength(longAffirmationRecordings.length));
  });

  testWidgets(
    'lunar subjects use a full-width backdrop and preserve the player assets',
    (tester) async {
      final cottage = AffirmationCardWidget.artworkFor(
        'lunar',
        0,
        affirmationId: 'AHICl7F381lItjTdo0JX',
      );

      Future<void> show(String asset, Size size) => tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: size.width,
              height: size.height,
              child: PracticeCardArtwork(asset: asset),
            ),
          ),
        ),
      );

      final lastLight = AffirmationCardWidget.artworkFor(
        'lunar',
        0,
        affirmationId: 'end-the-day',
      );
      final crystal = AffirmationCardWidget.artworkFor(
        'lunar',
        0,
        affirmationId: 'JkdxrsDTLLC3PcvxkmJs',
      );
      final bowl = AffirmationCardWidget.artworkFor(
        'lunar',
        0,
        affirmationId: 'km6gqT17HfO35Q4t0WQo',
      );
      final walk = AffirmationCardWidget.artworkFor(
        'lunar',
        0,
        affirmationId: 'vhbT71sWOrtPb09BCGJf',
      );
      final dusk = AffirmationCardWidget.artworkFor(
        'calm',
        0,
        affirmationId: 'yliaOclUECyQlRnFec77',
      );
      final warmMug = AffirmationCardWidget.artworkFor(
        'calm',
        0,
        affirmationId: 'jm8SxlyHPrcWnxeDzapR',
      );
      for (final asset in [
        cottage,
        lastLight,
        crystal,
        bowl,
        walk,
        dusk,
        warmMug,
      ]) {
        for (final size in const [Size(320, 216), Size(540, 324)]) {
          await show(asset, size);
          final artwork = find.byType(Image);
          final image = tester.widget<Image>(artwork);
          expect(image.fit, BoxFit.contain);
          final filename = asset.split('/').last;
          expect(
            (image.image as AssetImage).assetName,
            'assets/images/affirmation/motion/subjects/$filename',
          );
          expect(tester.getSize(find.byType(PracticeCardArtwork)), size);
          expect(
            tester.getSize(artwork).height,
            closeTo(size.height * .82, .1),
          );
          expect(find.byType(FittedBox), findsNothing);
        }
      }

      final portrait = AffirmationCardWidget.artworkFor('lunar', 0);
      await show(portrait, const Size(320, 216));
      expect(tester.widget<Image>(find.byType(Image)).fit, BoxFit.contain);
      expect(find.byType(FittedBox), findsNWidgets(2));
    },
  );
}
