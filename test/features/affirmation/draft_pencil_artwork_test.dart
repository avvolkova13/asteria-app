import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/cover_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the pencil starts drawing within the first second', (
    tester,
  ) async {
    const asset =
        'assets/images/affirmation/motion/subjects/cover-tncBUKrnILVRSvOOMhbC.webp';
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
                  scene: coverMotions['tncBUKrnILVRSvOOMhbC']!,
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
    var pencilChanges = 0;
    var outerChanges = 0;
    for (var y = 232; y < 313; y++) {
      for (var x = 165; x < 321; x++) {
        final i = (350 * y + x) * 4;
        if ((moving[i] - start[i]).abs() > 22) pencilChanges++;
        if ((moving[i + 3] - start[i + 3]).abs() > 45) outerChanges++;
      }
    }
    expect(pencilChanges, greaterThan(400));
    expect(outerChanges, greaterThan(25));
    expect(await frame(7.4), orderedEquals(start));
    expect(
      await frame(.85, reduced: true),
      orderedEquals(await frame(0, reduced: true)),
    );
  });
}
