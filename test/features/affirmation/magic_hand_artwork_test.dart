import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/cover_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the palm moves as one and its fingertips stay within the canvas', (
    tester,
  ) async {
    const asset =
        'assets/images/affirmation/motion/subjects/cover-2zZzl9CweTucZB8sNvcP.webp';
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
                  scene: coverMotions['2zZzl9CweTucZB8sNvcP']!,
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
    final peak = await frame(2.2);
    int alpha(Uint8List image, int x, int y) => image[(y * 350 + x) * 4 + 3];
    var changedAbovePalm = 0;
    for (var y = 0; y < 110; y++) {
      for (var x = 0; x < 350; x++) {
        final before = alpha(start, x, y);
        final after = alpha(peak, x, y);
        if ((before - after).abs() > 50) changedAbovePalm++;
        if (y < 15) expect(after, 0);
      }
    }
    expect(changedAbovePalm, greaterThan(70));
    final moonlit = await frame(4.4);
    var brightened = 0;
    var outsidePalm = 0;
    for (var y = 0; y < 350; y++) {
      for (var x = 0; x < 350; x++) {
        final i = (350 * y + x) * 4;
        if (moonlit[i + 1] - start[i + 1] <= 8) continue;
        if (x >= 149 && x <= 208 && y >= 166 && y <= 227) {
          brightened++;
        } else if (y < 145 || y > 239) {
          outsidePalm++;
        }
      }
    }
    expect(brightened, greaterThan(90));
    expect(outsidePalm, 0);

    expect(await frame(8.8), orderedEquals(start));
    expect(
      await frame(2.2, reduced: true),
      orderedEquals(await frame(0, reduced: true)),
    );
  });
}
