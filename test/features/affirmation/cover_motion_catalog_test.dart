import 'dart:ui' as ui;

import 'package:asteria_app/features/affirmation/player/cover_motion_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _assetFolder = 'assets/images/affirmation/motion/subjects';
const _specialized = {
  'vhbT71sWOrtPb09BCGJf', // Walking shoes
  '3qnA0Pc1xSUyJ4FieLzR', // Clay mold and casting
  '2RIYK845VuQLc9nY5BRI', // Weighted ribbon
  'i5x8b2lu1nOvj0VPF8zi', // Linked stones
  'be-kinder', // Rose in the mirror
  'Xe0Urlp7kqRChzBxz5Ym', // Pencil and paper
  'km6gqT17HfO35Q4t0WQo', // Water bowl
  '5UgabJFV5M2TiptnhZMm', // Door
  '9Mvd1yeBUDmiLPRdJ1mv', // Ribbon
  'EG8DuZL1V6idVvW0jp4B', // Crane
  'aivVFq7TD00qsfLg4VzX', // Plate
  'choose-yourself', // Compass
  'Uy6niGFiHzHBHFQWORlQ', // Course compass
  'NyNDyj8u1W9FPs9mqEJh', // Restored orb
};

String _asset(String id) => '$_assetFolder/cover-$id.webp';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every transparent cover has a rendering path', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    const prefix = '$_assetFolder/cover-';
    final subjects = {
      for (final asset in manifest.listAssets())
        if (asset.startsWith(prefix) && asset.endsWith('.webp'))
          asset.substring(prefix.length, asset.length - '.webp'.length),
    };
    expect(subjects, unorderedEquals({..._specialized, ...coverMotions.keys}));
    expect(coverMotions, hasLength(36));
  });

  testWidgets(
    'every cover changes over time and stays still with Reduce Motion',
    (tester) async {
      const width = 800;
      const height = 600;
      const tile = 100;
      tester.view.physicalSize = Size(width.toDouble(), height.toDouble());
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final key = GlobalKey();
      final entries = coverMotions.entries.toList();
      Future<void> show(double progress, {bool reduced = false}) =>
          tester.pumpWidget(
            MaterialApp(
              home: MediaQuery(
                data: MediaQueryData(disableAnimations: reduced),
                child: RepaintBoundary(
                  key: key,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Wrap(
                      children: [
                        for (final scene in entries)
                          SizedBox.square(
                            dimension: tile.toDouble(),
                            child: CoverMotionArtwork(
                              asset: _asset(scene.key),
                              scene: scene.value,
                              seconds: progress * scene.value.period,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );

      Future<List<int>> capture() async {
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
      }

      await show(0);
      await tester.runAsync(
        () => Future.wait([
          for (final scene in entries)
            precacheImage(AssetImage(_asset(scene.key)), key.currentContext!),
        ]),
      );
      await tester.pump();

      final first = (await tester.runAsync(capture))!;
      final changedAcrossPhases = List.filled(entries.length, 0);
      for (final progress in [.25, .43, .63]) {
        await show(progress);
        final later = (await tester.runAsync(capture))!;
        for (var index = 0; index < entries.length; index++) {
          final originX = index % 8 * tile;
          final originY = index ~/ 8 * tile;
          var changed = 0;
          for (var y = originY; y < originY + tile; y++) {
            for (var x = originX; x < originX + tile; x++) {
              final offset = (y * width + x) * 4;
              for (var c = 0; c < 4; c++) {
                if ((first[offset + c] - later[offset + c]).abs() > 2) {
                  changed++;
                  break;
                }
              }
            }
          }
          changedAcrossPhases[index] += changed;
        }
      }

      for (final (index, scene) in entries.indexed) {
        expect(
          changedAcrossPhases[index],
          greaterThanOrEqualTo(4),
          reason: scene.key,
        );
      }

      final window = entries.indexWhere(
        (entry) => entry.key == 'Q2hvhy5ACR3qTUWRqXiN',
      );
      final scene = entries[window].value;
      final tileX = window % 8 * tile;
      final tileY = window ~/ 8 * tile;
      // The middle-left pane changes during the first second, even without
      // the atmospheric background. The frame itself stays pixel-identical.
      await show(.75 / scene.period);
      final early = (await tester.runAsync(capture))!;
      int tileDifference(int x, int y) {
        final index = ((tileY + y) * width + tileX + x) * 4;
        return [
          for (var c = 0; c < 3; c++) (early[index + c] - first[index + c]).abs(),
        ].reduce((a, b) => a > b ? a : b);
      }
      var changingPixels = 0;
      for (var y = 32; y < 52; y++) {
        for (var x = 29; x < 45; x++) {
          if (tileDifference(x, y) > 8) changingPixels++;
        }
      }
      expect(changingPixels, greaterThan(30));
      expect(tileDifference(22, 43), 0);

      await show(0, reduced: true);
      final still = (await tester.runAsync(capture))!;

      await show(.43, reduced: true);
      final later = (await tester.runAsync(capture))!;
      expect(later, orderedEquals(still));
    },
  );
}
