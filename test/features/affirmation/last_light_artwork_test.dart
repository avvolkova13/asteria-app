import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/cover_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('lantern flame moves early, loops and honors Reduce Motion', (
    tester,
  ) async {
    const asset =
        'assets/images/affirmation/motion/subjects/cover-end-the-day.webp';
    const side = 280;
    final key = GlobalKey();

    Future<Uint8List> frame(double seconds, {bool reduced = false}) async {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Center(
            child: SizedBox.square(
              dimension: side.toDouble(),
              child: RepaintBoundary(
                key: key,
                child: CoverMotionArtwork(
                  asset: asset,
                  scene: coverMotions['end-the-day']!,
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
    final firstSecond = await frame(.8);
    expect(firstSecond, isNot(orderedEquals(start)));
    // The handle and base remain pixel-identical while the glass lights up.
    final topEnd = 110 * side * 4;
    final bottomStart = 222 * side * 4;
    expect(
      firstSecond.sublist(0, topEnd),
      orderedEquals(start.sublist(0, topEnd)),
    );
    expect(
      firstSecond.sublist(bottomStart),
      orderedEquals(start.sublist(bottomStart)),
    );
    expect(await frame(7.2), orderedEquals(start));
    expect(
      await frame(2.4, reduced: true),
      orderedEquals(await frame(0, reduced: true)),
    );
  });
}
