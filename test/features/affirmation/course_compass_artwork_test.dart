import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/compass_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('compass needle turns inside a fixed case and settles', (
    tester,
  ) async {
    const asset =
        'assets/images/affirmation/motion/subjects/cover-Uy6niGFiHzHBHFQWORlQ.webp';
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
                child: CourseCompassArtwork(asset: asset, seconds: seconds),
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
    final turning = await frame(1.6);
    final settled = await frame(4);
    var movedPixels = 0;
    for (var y = 0; y < 350; y++) {
      for (var x = 0; x < 350; x++) {
        final index = (y * 350 + x) * 4;
        final moved =
            (Offset(x.toDouble(), y.toDouble()) - const Offset(174, 175))
                .distance <
            80;
        if (moved) {
          if (rest[index] != settled[index]) movedPixels++;
        } else {
          for (var channel = 0; channel < 4; channel++) {
            expect(settled[index + channel], rest[index + channel]);
          }
        }
      }
    }
    expect(movedPixels, greaterThan(600));
    expect(turning, isNot(orderedEquals(rest)));
    expect(await frame(5), orderedEquals(settled));
    expect(await frame(10), orderedEquals(rest));
    expect(await frame(4, reduced: true), orderedEquals(rest));
  });
}
