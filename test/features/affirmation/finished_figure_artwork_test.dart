import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/cover_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the ceramic dragon moves while the gold foot stays anchored', (
    tester,
  ) async {
    const asset =
        'assets/images/affirmation/motion/subjects/cover-yApNZRoNizeuxJnQx3aJ.webp';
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
                  scene: coverMotions['yApNZRoNizeuxJnQx3aJ']!,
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

    final rest = await frame(0);
    final leaning = await frame(.85);
    final scene = coverMotions['yApNZRoNizeuxJnQx3aJ']!;
    expect(scene.parts.single.degrees, greaterThan(2));

    int crestEdge(Uint8List pixels) {
      for (var x = 80; x < 250; x++) {
        for (var y = 27; y < 45; y++) {
          if (pixels[(350 * y + x) * 4 + 3] > 150) return x;
        }
      }
      throw StateError('Dragon crest is missing');
    }

    expect(
      (crestEdge(leaning) - crestEdge(rest)).abs(),
      greaterThanOrEqualTo(4),
    );

    const footStart = 280 * 350 * 4;
    expect(leaning.sublist(footStart), orderedEquals(rest.sublist(footStart)));
    for (final seconds in [scene.period / 4, scene.period * 3 / 4]) {
      final extreme = await frame(seconds);
      for (var y = 259; y <= 276; y++) {
        expect(extreme[(350 * y + 173) * 4 + 3], greaterThan(150));
      }
    }

    expect(await frame(scene.period), orderedEquals(rest));
    expect(
      await frame(.85, reduced: true),
      orderedEquals(await frame(0, reduced: true)),
    );
  });
}
