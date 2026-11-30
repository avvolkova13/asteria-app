import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/cover_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'hourglass transmits the backdrop and grains move through its neck',
    (tester) async {
      const asset =
          'assets/images/affirmation/motion/subjects/cover-take-a-pause.webp';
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
                    scene: coverMotions['take-a-pause']!,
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

      int alpha(Uint8List image, int x, int y) => image[(y * 350 + x) * 4 + 3];

      final still = await frame(0, reduced: true);
      expect(alpha(still, 175, 80), inInclusiveRange(5, 130));
      expect(alpha(still, 194, 212), inInclusiveRange(5, 130));
      expect(alpha(still, 171, 119), 255);
      expect(alpha(still, 175, 249), 255);
      expect(alpha(still, 175, 35), 255);
      final start = await frame(0);
      final later = await frame(.12);
      var changed = 0;
      for (var y = 164; y < 228; y++) {
        for (var x = 171; x < 178; x++) {
          if ((alpha(start, x, y) - alpha(later, x, y)).abs() > 45) {
            changed++;
          }
        }
      }
      expect(changed, greaterThan(25));
      expect(await frame(1.6), orderedEquals(start));
      expect(await frame(.12, reduced: true), orderedEquals(still));
    },
  );
}
