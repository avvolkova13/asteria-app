import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/cover_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'pour transmits the backdrop and keeps the copper and bowl opaque',
    (tester) async {
      const asset =
          'assets/images/affirmation/motion/subjects/cover-upZVgJKPRtRONy5BLpIA.webp';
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
                    scene: coverMotions['upZVgJKPRtRONy5BLpIA']!,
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

      final start = await frame(0);
      final flowing = await frame(.6);
      final middle = await frame(1.2);
      final reduced = await frame(.6, reduced: true);
      for (final image in [start, flowing, middle, reduced]) {
        expect(alpha(image, 141, 186), inInclusiveRange(5, 90));
        expect(alpha(image, 140, 192), inInclusiveRange(5, 90));
        expect(alpha(image, 151, 146), inInclusiveRange(10, 95));
        expect(alpha(image, 146, 197), inInclusiveRange(10, 65));
        expect(alpha(image, 260, 140), 255);
        expect(alpha(image, 145, 250), 255);
        expect(alpha(image, 127, 171), 0);
      }
      final early = await frame(.2);
      int changedPixels(Rect region, int channel, int threshold) {
        var count = 0;
        for (var y = region.top.toInt(); y < region.bottom; y++) {
          for (var x = region.left.toInt(); x < region.right; x++) {
            final i = (350 * y + x) * 4 + channel;
            if ((start[i] - early[i]).abs() > threshold) count++;
          }
        }
        return count;
      }

      expect(
        changedPixels(const Rect.fromLTRB(141, 143, 158, 162), 3, 25),
        greaterThan(24),
      );
      expect(
        changedPixels(const Rect.fromLTRB(136, 168, 151, 194), 3, 25),
        greaterThan(24),
      );
      expect(
        changedPixels(const Rect.fromLTRB(127, 202, 136, 213), 0, 8),
        greaterThan(0),
      );
      expect(await frame(2.4), orderedEquals(start));
      expect(await frame(1.2, reduced: true), orderedEquals(reduced));
    },
  );
}
