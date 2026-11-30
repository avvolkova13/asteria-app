import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/affirmation_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('abacus keeps its lower beam whole while the top bead slides', (
    tester,
  ) async {
    const asset =
        'assets/images/affirmation/motion/subjects/cover-itqgt8x2gCPskF3Dv19h.webp';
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
                child: AbacusArtwork(asset: asset, seconds: seconds),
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
    final middle = await frame(1.25);
    final end = await frame(2.5);
    for (final image in [start, middle, end]) {
      expect(alpha(image, 190, 258), greaterThan(240));
      expect(alpha(image, 190, 245), greaterThan(240));
      expect(alpha(image, 190, 220), 0);
      expect(alpha(image, 300, 124), 0);
    }
    expect(alpha(start, 156, 123), lessThan(16));
    expect(alpha(middle, 156, 123), greaterThan(225));
    expect(alpha(end, 175, 123), greaterThan(225));
    expect(alpha(end, 141, 121), lessThan(16));
    expect(alpha(end, 142, 109), lessThan(16));
    expect(await frame(5), orderedEquals(start));
    expect(await frame(1.25, reduced: true), orderedEquals(start));
  });
}
