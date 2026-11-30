import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/affirmation_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('orb turns within a fixed silhouette and loops', (tester) async {
    const asset =
        'assets/images/affirmation/motion/subjects/cover-NyNDyj8u1W9FPs9mqEJh.webp';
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
                child: RestoredOrbArtwork(asset: asset, seconds: seconds),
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
    for (final seconds in [1.0, 5.5, 11.0, 16.5]) {
      final moved = await frame(seconds);
      var silhouetteChanges = 0;
      var surfaceChanges = 0;
      for (var index = 0; index < rest.length; index += 4) {
        if ((rest[index + 3] - moved[index + 3]).abs() > 1) {
          silhouetteChanges++;
        }
        if ((rest[index] - moved[index]).abs() > 12) surfaceChanges++;
      }
      expect(silhouetteChanges, 0);
      expect(surfaceChanges, greaterThan(400));
    }
    expect(await frame(22), orderedEquals(rest));
    expect(await frame(5.5, reduced: true), orderedEquals(rest));
  });
}
