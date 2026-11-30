import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/cover_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'light moves through the crystal while its silhouette stays fixed',
    (tester) async {
      const asset =
          'assets/images/affirmation/motion/subjects/cover-SjgtsPxXKEponVBlYiD6.webp';
      final key = GlobalKey();
      Future<Uint8List> frame(double seconds, {bool reduced = false}) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: Center(
              child: SizedBox.square(
                dimension: 350,
                child: RepaintBoundary(
                  key: key,
                  child: CoverMotionArtwork(
                    asset: asset,
                    scene: coverMotions['SjgtsPxXKEponVBlYiD6']!,
                    seconds: seconds,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.runAsync(
          () => precacheImage(const AssetImage(asset), key.currentContext!),
        );
        await tester.pump();
        return (await tester.runAsync(() async {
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
        }))!;
      }

      final rest = await frame(0);
      for (final time in [1.4, 3.2, 4.4]) {
        final lit = await frame(time);
        var changed = 0;
        var alphaChanges = 0;
        for (var y = 0; y < 350; y++) {
          for (var x = 0; x < 350; x++) {
            final i = (y * 350 + x) * 4;
            if ((lit[i + 3] - rest[i + 3]).abs() > 1) alphaChanges++;
            if (x >= 136 &&
                x < 210 &&
                y >= 76 &&
                y < 257 &&
                (lit[i] - rest[i]).abs() > 10)
              changed++;
          }
        }
        expect(alphaChanges, 0);
        expect(changed, greaterThan(145));
      }
      expect(await frame(7.5), orderedEquals(rest));
      expect(
        await frame(3.2, reduced: true),
        orderedEquals(await frame(0, reduced: true)),
      );
    },
  );
}
