import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/affirmation_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('rose moves inside its fixed frame and respects Reduce Motion', (
    tester,
  ) async {
    const asset =
        'assets/images/affirmation/motion/subjects/cover-be-kinder.webp';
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
                child: RoseReflectionArtwork(asset: asset, seconds: seconds),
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
    double bloomCenterX(Uint8List pixels) {
      var total = 0.0;
      var sumX = 0.0;
      for (var y = 88; y < 190; y++) {
        for (var x = 145; x < 247; x++) {
          final i = (350 * y + x) * 4;
          final weight = (pixels[i] - 165).clamp(0, 255).toDouble();
          total += weight;
          sumX += x * weight;
        }
      }
      return sumX / total;
    }

    final center = bloomCenterX(start);
    expect(bloomCenterX(await frame(1.5)) - center, inInclusiveRange(1, 5));
    expect(center - bloomCenterX(await frame(4.5)), inInclusiveRange(1, 5));

    // Compare the painted petals at both extremes against the same
    // source patch after a single rigid rotation around the stem.
    for (final (seconds, angle) in [(1.5, .03), (4.5, -.03)]) {
      final moved = await frame(seconds);
      var error = 0.0;
      var count = 0;
      for (var y = 102; y < 168; y++) {
        for (var x = 172; x < 235; x++) {
          final dx = x + .5 - 239;
          final dy = y + .5 - 267;
          final sourceX = 238.5 + dx * math.cos(angle) + dy * math.sin(angle);
          final sourceY = 266.5 + dy * math.cos(angle) - dx * math.sin(angle);
          final left = sourceX.floor();
          final top = sourceY.floor();
          final sx = sourceX - left;
          final sy = sourceY - top;
          int red(int col, int row) => start[(350 * row + col) * 4];
          final upper = red(left, top) * (1 - sx) + red(left + 1, top) * sx;
          final lower =
              red(left, top + 1) * (1 - sx) + red(left + 1, top + 1) * sx;
          error += (moved[(350 * y + x) * 4] - (upper * (1 - sy) + lower * sy))
              .abs();
          count++;
        }
      }
      expect(error / count, lessThan(2));
    }

    for (final seconds in [.6, 1.5, 4.5]) {
      final moved = await frame(seconds);
      int changed = 0, outside = 0;
      for (var y = 0; y < 350; y++) {
        for (var x = 0; x < 350; x++) {
          final i = (350 * y + x) * 4;
          if ((moved[i] - start[i]).abs() > 8) {
            if (x >= 99 && x <= 250 && y >= 68 && y <= 268) {
              changed++;
            } else {
              outside++;
            }
          }
        }
      }
      expect(changed, greaterThan(200));
      expect(outside, 0);
      for (final (x, y) in [(245, 83), (247, 88), (249, 140), (249, 265)]) {
        final pixel = (350 * y + x) * 4;
        expect(
          moved.sublist(pixel, pixel + 4),
          start.sublist(pixel, pixel + 4),
        );
      }
    }
    expect(await frame(6), orderedEquals(start));
    expect(await frame(1.5, reduced: true), orderedEquals(start));
  });
}
