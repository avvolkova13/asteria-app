import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/cover_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the magnifier tilts and light travels across both wings', (
    tester,
  ) async {
    const asset =
        'assets/images/affirmation/motion/subjects/cover-lN1JUJGz9ngbLpS2eMgV.webp';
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
                  scene: coverMotions['lN1JUJGz9ngbLpS2eMgV']!,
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

    final scene = coverMotions['lN1JUJGz9ngbLpS2eMgV']!;
    expect(scene.effects.where((effect) => effect.at.dy > 130), hasLength(2));
    final start = await frame(0);
    final moving = await frame(.85);
    var movedEdge = 0;
    for (var y = 23; y < 320; y++) {
      for (var x = 24; x < 340; x++) {
        final i = (350 * y + x) * 4 + 3;
        if ((start[i] - moving[i]).abs() > 70) movedEdge++;
      }
    }
    expect(movedEdge, greaterThan(350));
    expect(await frame(7.6), orderedEquals(start));
    expect(
      await frame(.85, reduced: true),
      orderedEquals(await frame(0, reduced: true)),
    );
  });
}
