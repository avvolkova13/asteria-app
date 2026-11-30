import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/cover_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'the phone stays fixed while the rotary wheel travels and returns',
    (tester) async {
      const asset =
          'assets/images/affirmation/motion/subjects/cover-RRgftUVHncxKmSVdWWvw.webp';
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
                    scene: coverMotions['RRgftUVHncxKmSVdWWvw']!,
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

      final start = await frame(0);
      final turned = await frame(3.4);
      var alphaChanges = 0;
      var dialChanges = 0;
      var receiverChanges = 0;
      for (var y = 0; y < 350; y++) {
        for (var x = 0; x < 350; x++) {
          final i = (y * 350 + x) * 4;
          if ((turned[i + 3] - start[i + 3]).abs() > 3) alphaChanges++;
          if ((turned[i] - start[i]).abs() < 8) continue;
          if (y < 122) receiverChanges++;
          if (y >= 136 && y < 270) dialChanges++;
        }
      }
      expect(alphaChanges, 0);
      expect(receiverChanges, 0);
      expect(dialChanges, greaterThan(100));
      const stop = (220 * 350 + 225) * 4;
      for (var channel = 0; channel < 3; channel++) {
        expect(
          (turned[stop + channel] - start[stop + channel]).abs(),
          lessThan(3),
        );
      }
      expect(await frame(6.8), orderedEquals(start));
      expect(
        await frame(3.4, reduced: true),
        orderedEquals(await frame(0, reduced: true)),
      );
    },
  );
}
