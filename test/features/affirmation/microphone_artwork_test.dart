import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/cover_motion_artwork.dart';
import 'package:asteria_app/features/affirmation/player/player_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('only reflections change on the microphone', (tester) async {
    const asset =
        'assets/images/affirmation/motion/subjects/cover-DWuLPUAlzUUXyCPulH13.webp';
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
                  scene: coverMotions['DWuLPUAlzUUXyCPulH13']!,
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
    final peak = await frame(3.3);
    var grilleChanges = 0;
    var metalChanges = 0;
    var alphaChanges = 0;
    for (var y = 0; y < 350; y++) {
      for (var x = 0; x < 350; x++) {
        final i = (y * 350 + x) * 4;
        if (peak[i + 3] != start[i + 3]) alphaChanges++;
        if ((peak[i] - start[i]).abs() < 3) continue;
        if (y >= 48 && y < 192) grilleChanges++;
        if (y >= 300 && y <= 318) metalChanges++;
      }
    }
    expect(alphaChanges, 0);
    expect(grilleChanges, greaterThan(40));
    expect(metalChanges, greaterThan(6));
    expect(await frame(6.4), orderedEquals(start));
    expect(
      await frame(3.3, reduced: true),
      orderedEquals(await frame(0, reduced: true)),
    );
  });

  testWidgets('microphone highlights move before Play and after Pause', (
    tester,
  ) async {
    const asset = 'assets/images/affirmation/cover-DWuLPUAlzUUXyCPulH13.webp';
    const plate =
        'assets/images/affirmation/motion/subjects/cover-DWuLPUAlzUUXyCPulH13.webp';
    final boundary = GlobalKey();
    Future<void> show({bool playing = false, bool reduced = false}) =>
        tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: SizedBox.square(
                  dimension: 390,
                  child: RepaintBoundary(
                    key: boundary,
                    child: PlayerArtwork(
                      scene: PracticeScene.ribbon,
                      subjectAsset: asset,
                      position: const Duration(seconds: 12),
                      duration: const Duration(minutes: 4),
                      playing: playing,
                      showBackground: false,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
    Future<Uint8List> capture() async {
      final frame =
          await (boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage();
      try {
        return (await frame.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!.buffer.asUint8List();
      } finally {
        frame.dispose();
      }
    }

    Future<int> changedAfterDelay() async {
      final before = (await tester.runAsync(capture))!;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1200)),
      );
      await tester.pump(const Duration(milliseconds: 1200));
      final after = (await tester.runAsync(capture))!;
      var changed = 0;
      for (var i = 0; i < before.length; i += 4) {
        if ((before[i] - after[i]).abs() > 9 ||
            (before[i + 2] - after[i + 2]).abs() > 9) {
          changed++;
        }
      }
      return changed;
    }

    await show();
    await tester.runAsync(
      () => precacheImage(const AssetImage(plate), boundary.currentContext!),
    );
    await tester.pump();
    expect(await changedAfterDelay(), greaterThan(150));

    await show(playing: true);
    await show();
    expect(await changedAfterDelay(), greaterThan(150));

    await show(reduced: true);
    expect(await changedAfterDelay(), 0);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
