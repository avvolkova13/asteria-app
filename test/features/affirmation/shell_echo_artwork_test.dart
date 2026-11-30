import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/cover_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the shell moves and sends an echo beyond its opening', (
    tester,
  ) async {
    const asset =
        'assets/images/affirmation/motion/subjects/cover-Ey0QKmkIfVmuNWjqhKKy.webp';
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
                  scene: coverMotions['Ey0QKmkIfVmuNWjqhKKy']!,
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
    final echo = await frame(.85);
    var contourChanges = 0;
    var echoChanges = 0;
    for (var y = 110; y < 275; y++) {
      for (var x = 25; x < 345; x++) {
        final i = (350 * y + x) * 4 + 3;
        final difference = (start[i] - echo[i]).abs();
        if (x < 219 && difference > 70) contourChanges++;
        if (x > 248 && difference > 12) echoChanges++;
      }
    }
    expect(contourChanges, greaterThan(180));
    expect(echoChanges, greaterThan(80));
    expect(await frame(7.2), orderedEquals(start));
    expect(
      await frame(.85, reduced: true),
      orderedEquals(await frame(0, reduced: true)),
    );
  });
}
