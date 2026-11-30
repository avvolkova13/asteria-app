import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/affirmation_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the casting separates to the right and the mold stays still', (
    tester,
  ) async {
    const asset =
        'assets/images/affirmation/motion/subjects/cover-3qnA0Pc1xSUyJ4FieLzR.webp';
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
                child: CastingMotionArtwork(asset: asset, seconds: seconds),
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
    final separated = await frame(3.2);
    double rightEdge(Uint8List pixels) {
      for (var x = 349; x >= 260; x--) {
        for (var y = 115; y < 312; y++) {
          if (pixels[(350 * y + x) * 4 + 3] > 150) return x.toDouble();
        }
      }
      return 0;
    }

    int alphaAt(Uint8List pixels, int x, int y) =>
        pixels[(350 * y + x) * 4 + 3];
    for (final (x, y) in [(229, 211), (222, 225), (214, 240), (204, 252)]) {
      expect(alphaAt(separated, x, y), greaterThan(245), reason: '$x, $y');
    }
    expect(alphaAt(separated, 210, 260), lessThan(15));

    expect(rightEdge(separated) - rightEdge(rest), inInclusiveRange(10, 24));
    // Pixels to the left of the reconstructed rim do not move.
    for (var y = 40; y < 290; y++) {
      final row = 350 * y * 4;
      expect(
        separated.sublist(row, row + 180 * 4),
        orderedEquals(rest.sublist(row, row + 180 * 4)),
      );
    }
    expect(await frame(6.4), orderedEquals(rest));
    expect(
      await frame(3.2, reduced: true),
      orderedEquals(await frame(0, reduced: true)),
    );
  });
}
