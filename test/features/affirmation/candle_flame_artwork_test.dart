import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/cover_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('candle flame drifts over the wick at a calm pace', (
    tester,
  ) async {
    const asset =
        'assets/images/affirmation/motion/subjects/cover-azOXLrtk8gjq01xr5oox.webp';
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
                  scene: coverMotions['azOXLrtk8gjq01xr5oox']!,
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

    int tipX(Uint8List pixels) {
      for (var y = 10; y < 48; y++) {
        for (var x = 150; x < 202; x++) {
          if (pixels[(350 * y + x) * 4 + 3] > 155) return x;
        }
      }
      throw StateError('Flame tip is missing');
    }

    final rest = await frame(0);
    final tip = tipX(rest);
    var farthest = 0;
    var previous = tip;
    for (var index = 1; index <= 24; index++) {
      final pixels = await frame(index * .55);
      final x = tipX(pixels);
      expect((x - previous).abs(), lessThanOrEqualTo(3));
      final distance = (x - tip).abs();
      if (distance > farthest) farthest = distance;
      previous = x;
      expect(pixels[(350 * 66 + 177) * 4 + 3], greaterThan(150));
      const holderStart = 90 * 350 * 4;
      expect(
        pixels.sublist(holderStart),
        orderedEquals(rest.sublist(holderStart)),
      );
    }
    expect(farthest, inInclusiveRange(2, 6));
    expect(await frame(13.2), orderedEquals(rest));
    expect(
      await frame(3.3, reduced: true),
      orderedEquals(await frame(0, reduced: true)),
    );
  });
}
