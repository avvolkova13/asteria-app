import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/cover_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the sealed draft moves while the cord ends follow separately', (
    tester,
  ) async {
    const asset =
        'assets/images/affirmation/motion/subjects/cover-3EdRmElus4VdoFmQ7a31.webp';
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
                  scene: coverMotions['3EdRmElus4VdoFmQ7a31']!,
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
    final moving = await frame(.85);
    final scene = coverMotions['3EdRmElus4VdoFmQ7a31']!;
    expect(scene.parts, hasLength(2));
    expect(scene.parts.first.phase, isNot(scene.parts.last.phase));
    var movement = 0;
    for (var y = 35; y < 310; y++) {
      for (var x = 46; x < 300; x++) {
        final i = (350 * y + x) * 4 + 3;
        if ((start[i] - moving[i]).abs() > 70) movement++;
      }
    }
    expect(movement, greaterThan(350));
    expect(await frame(7.2), orderedEquals(start));
    expect(
      await frame(.85, reduced: true),
      orderedEquals(await frame(0, reduced: true)),
    );
  });
}
