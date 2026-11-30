import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/affirmation_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ribbon sways while its fastenings and weights stay in place', (
    tester,
  ) async {
    const asset =
        'assets/images/affirmation/motion/subjects/cover-2RIYK845VuQLc9nY5BRI.webp';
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
                child: WeightedRibbonArtwork(asset: asset, seconds: seconds),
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
    for (final time in [.75, 1.7, 5.1]) {
      final moved = await frame(time);
      var movingContour = 0;
      var stationaryChanges = 0;
      for (var y = 0; y < 350; y++) {
        for (var x = 0; x < 350; x++) {
          final pixel = (y * 350 + x) * 4;
          final delta = (moved[pixel + 3] - rest[pixel + 3]).abs();
          if (delta > 30 && x > 125 && x < 225) movingContour++;
          if ((x < 98 || x > 253) && (moved[pixel] - rest[pixel]).abs() > 1) {
            stationaryChanges++;
          }
        }
      }
      expect(movingContour, greaterThan(150));
      expect(stationaryChanges, 0);
    }
    expect(await frame(6.8), orderedEquals(rest));
    expect(await frame(1.7, reduced: true), orderedEquals(rest));
  });
}
