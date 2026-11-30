import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/player_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (id, scene, cycleMs) in const [
    ('allow-rest', PracticeScene.dusk, 6800),
    ('own-pace', PracticeScene.dusk, 6800),
    ('yliaOclUECyQlRnFec77', PracticeScene.dusk, 7600),
    ('5kgmKpVpsoFUO6RRiO4n', PracticeScene.dusk, 7200),
    ('vhbT71sWOrtPb09BCGJf', PracticeScene.dusk, 2800),
    ('MOgdL3XZWW6ZLIDUCmfH', PracticeScene.dusk, 20000),
    ('5UgabJFV5M2TiptnhZMm', PracticeScene.dusk, 24000),
    ('EG8DuZL1V6idVvW0jp4B', PracticeScene.dusk, 16000),
    ('9Mvd1yeBUDmiLPRdJ1mv', PracticeScene.dusk, 36000),
    ('aivVFq7TD00qsfLg4VzX', PracticeScene.dusk, 24000),
    ('choose-yourself', PracticeScene.dusk, 20000),
    ('JkdxrsDTLLC3PcvxkmJs', PracticeScene.dusk, 7200),
    ('km6gqT17HfO35Q4t0WQo', PracticeScene.moon, 4800),
    ('u6CbAmMlH0wBWDV7IPit', PracticeScene.dusk, 6800),
    ('jm8SxlyHPrcWnxeDzapR', PracticeScene.dusk, 5800),
    ('Xe0Urlp7kqRChzBxz5Ym', PracticeScene.dusk, 6400),
    ('lbf64Djr0E6Ea3KLBqRa', PracticeScene.dusk, 5400),
    ('RMU7rfxrXT8WgXvcb4l7', PracticeScene.dusk, 7200),
    ('jW65YJ6XjzSvfnTJowcT', PracticeScene.dusk, 6000),
  ]) {
    testWidgets('$id renders on a transparent layer across playback', (tester) async {
      final key = GlobalKey();
      const cover = '$playerArtDirectory/cover-';
      Future<void> show(int milliseconds, {bool reduced = false}) {
        return tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: Center(
                child: RepaintBoundary(
                  key: key,
                  child: SizedBox.square(
                    dimension: 300,
                    child: PlayerArtwork(
                      scene: scene,
                      portraitAsset: '$cover$id.webp',
                      duration: const Duration(seconds: 30),
                      position: Duration(milliseconds: milliseconds),
                      playing: false,
                      showBackground: false,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }

      Future<List<int>> capture() async {
        final boundary =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final image = await boundary.toImage();
        try {
          final data = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          return data!.buffer.asUint8List();
        } finally {
          image.dispose();
        }
      }

      await show(0);
      await tester.runAsync(
        () => precacheImage(
          AssetImage('$playerArtDirectory/motion/subjects/cover-$id.webp'),
          key.currentContext!,
        ),
      );
      if (id == 'vhbT71sWOrtPb09BCGJf') {
        await tester.runAsync(
          () => Future.wait([
            for (final side in ['left', 'right'])
              precacheImage(
                AssetImage(
                  '$playerArtDirectory/motion/subjects/walk-shoe-$side.webp',
                ),
                key.currentContext!,
              ),
          ]),
        );
      }
      if (id == 'Xe0Urlp7kqRChzBxz5Ym') {
        await tester.runAsync(
          () => Future.wait([
            for (final part in ['paper', 'pencil'])
              precacheImage(
                AssetImage(
                  '$playerArtDirectory/motion/subjects/thoughts-$part.webp',
                ),
                key.currentContext!,
              ),
          ]),
        );
      }
      await tester.pump();
      final first = (await tester.runAsync(capture))!;
      final width = 300;
      for (final corner in [
        0,
        width - 1,
        width * (width - 1),
        width * width - 1,
      ]) {
        expect(first[corner * 4 + 3], 0);
      }
      expect(
        Iterable<int>.generate(width * width)
            .where((p) => first[p * 4 + 3] > 20),
        isNotEmpty,
      );

      if (const {'JkdxrsDTLLC3PcvxkmJs', 'km6gqT17HfO35Q4t0WQo'}.contains(id)) {
        await show(750);
        expect(await tester.runAsync(capture), isNot(orderedEquals(first)));
      }
      if (id == 'vhbT71sWOrtPb09BCGJf') {
        await show(700);
        final leftStep = (await tester.runAsync(capture))!;
        await show(2100);
        final rightStep = (await tester.runAsync(capture))!;
        expect(leftStep, isNot(orderedEquals(first)));
        expect(rightStep, isNot(orderedEquals(leftStep)));
      }
      if (id == '5kgmKpVpsoFUO6RRiO4n') {
        await show(750);
        final early = (await tester.runAsync(capture))!;
        var changedSkyPixels = 0;
        for (var y = 55; y < 110; y++) {
          for (var x = 75; x < 210; x++) {
            final pixel = (y * width + x) * 4;
            if ((early[pixel] - first[pixel]).abs() > 5) changedSkyPixels++;
          }
        }
        expect(changedSkyPixels, greaterThan(100));
        final base = width * 187 * 4;
        expect(early.sublist(base), orderedEquals(first.sublist(base)));
        for (var pixel = 3; pixel < early.length; pixel += 4) {
          expect(
            early[pixel],
            first[pixel],
            reason: 'the silhouette stays fixed',
          );
        }
      }
      if (id == 'yliaOclUECyQlRnFec77') {
        await show(750);
        final early = (await tester.runAsync(capture))!;
        final pendantBody = 105 * width * 4;
        expect(
          early.sublist(pendantBody),
          isNot(orderedEquals(first.sublist(pendantBody))),
        );
      }
      if (id == 'own-pace') {
        await show(750);
        final early = (await tester.runAsync(capture))!;
        var movedEdgePixels = 0;
        for (var alpha = 3; alpha < early.length; alpha += 4) {
          if ((early[alpha] - first[alpha]).abs() > 120) movedEdgePixels++;
        }
        expect(movedEdgePixels, greaterThan(100));
      }
      await show(cycleMs ~/ 3);
      final later = (await tester.runAsync(capture))!;
      expect(later, isNot(orderedEquals(first)));
      if (id == 'allow-rest') {
        await show(750);
        final early = (await tester.runAsync(capture))!;
        var litPixels = 0;
        for (var i = 0; i < first.length; i += 4) {
          expect(early[i + 3], first[i + 3], reason: 'fixed silhouette');
          if ((early[i] - first[i]).abs() > 5) litPixels++;
        }
        expect(litPixels, greaterThan(200));
        expect(early.sublist(width * 235 * 4), first.sublist(width * 235 * 4));
      }
      if (id == 'EG8DuZL1V6idVvW0jp4B') {
        final cranePixels = <int>[];
        for (var y = 0; y < width; y++) {
          for (var x = 0; x < width ~/ 2; x++) {
            final offset = (y * width + x) * 4;
            if (first[offset + 3] > 20) cranePixels.add(offset);
          }
        }
        expect(cranePixels, isNotEmpty);
        expect(
          cranePixels.every(
            (p) => List.generate(
              4,
              (c) => first[p + c] == later[p + c],
            ).every((equal) => equal),
          ),
          isTrue,
          reason: 'the crane stays still while the gift moves',
        );
      }

      if (id == 'u6CbAmMlH0wBWDV7IPit') {
        // The pedestal must stay fixed while the lid and clasp move.
        // The stationary fabric under the clasp stays opaque during the lift.
        for (var y = 181; y < 187; y++) {
          expect(later[(y * width + 150) * 4 + 3], greaterThan(220));
        }
        final pedestalStart = 231 * width * 4;
        expect(
          later.sublist(pedestalStart),
          orderedEquals(first.sublist(pedestalStart)),
        );
      }

      if (id == 'jm8SxlyHPrcWnxeDzapR') {
        await show(750);
        final early = (await tester.runAsync(capture))!;
        final aboveMug = 107 * width * 4;
        final steadyHands = 140 * width * 4;
        final steamPixels = Iterable<int>.generate(aboveMug ~/ 4)
            .where((pixel) => first[pixel * 4 + 3] > 40);
        expect(steamPixels.length, greaterThan(60));
        expect(
          early.sublist(0, aboveMug),
          isNot(orderedEquals(first.sublist(0, aboveMug))),
        );
        expect(
          early.sublist(steadyHands),
          orderedEquals(first.sublist(steadyHands)),
        );
      }

      if (id == 'lbf64Djr0E6Ea3KLBqRa' || id == 'jW65YJ6XjzSvfnTJowcT') {
        // In this band there are only wisps, above the handle or cup rims.
        final visibleSteam = Iterable<int>.generate(width * 36)
            .where((pixel) => first[((width * 60 + pixel) * 4) + 3] > 40);
        expect(visibleSteam.length, greaterThan(60));
      }

      if (id == 'RMU7rfxrXT8WgXvcb4l7') {
        final liftedPage = Iterable<int>.generate(width * 104).where(
          (pixel) => first[pixel * 4 + 3] < 15 && later[pixel * 4 + 3] > 150,
        );
        expect(liftedPage.length, greaterThan(20));
      }

      await show(cycleMs);
      final loop = (await tester.runAsync(capture))!;
      expect(loop, orderedEquals(first));

      await show(0, reduced: true);
      final still = (await tester.runAsync(capture))!;
      await show(cycleMs ~/ 3, reduced: true);
      final reduced = (await tester.runAsync(capture))!;
      expect(reduced, orderedEquals(still));
    });
  }
}
