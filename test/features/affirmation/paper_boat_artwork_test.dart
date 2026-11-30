import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/cover_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the paper boat rocks and makes ripples before playback', (
    tester,
  ) async {
    const asset =
        'assets/images/affirmation/motion/subjects/cover-mfLqiNf0SiuFxys9mIFc.webp';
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
                  scene: coverMotions['mfLqiNf0SiuFxys9mIFc']!,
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
    final floating = await frame(.85);
    var hullChanges = 0;
    var rippleChanges = 0;
    for (var y = 0; y < 350; y++) {
      for (var x = 0; x < 350; x++) {
        final alpha = (350 * y + x) * 4 + 3;
        final difference = (start[alpha] - floating[alpha]).abs();
        if (y >= 92 && y < 240 && difference > 40) hullChanges++;
        if (y >= 240 && y < 302 && difference > 4) rippleChanges++;
      }
    }
    expect(hullChanges, greaterThan(220));
    expect(rippleChanges, greaterThan(80));
    expect(await frame(8), orderedEquals(start));
    expect(
      await frame(.85, reduced: true),
      orderedEquals(await frame(0, reduced: true)),
    );
  });
}
