import 'dart:math' as math;

import 'package:flutter/material.dart';

class WalkingShoesArtwork extends StatelessWidget {
  const WalkingShoesArtwork({
    super.key,
    required this.asset,
    required this.seconds,
  });

  final String asset;
  final double seconds;

  static const _stepDuration = 1.4;
  static const _cycleDuration = 2 * _stepDuration;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Image.asset(
        asset,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      );
    }

    final directory = asset.substring(0, asset.lastIndexOf('/'));
    final time = seconds % _cycleDuration;
    return FittedBox(
      child: SizedBox.square(
        dimension: 350,
        child: Stack(
          children: [
            _shoe('$directory/walk-shoe-left.webp', 48, 140, time),
            _shoe(
              '$directory/walk-shoe-right.webp',
              133,
              172,
              time - _stepDuration,
            ),
          ],
        ),
      ),
    );
  }

  Widget _shoe(String image, double left, double top, double time) {
    final phase = (time / _stepDuration).clamp(0.0, 1.0);
    // Lift and settle with zero velocity while the other shoe stays planted.
    final swing = math.sin(math.pi * phase);
    final lift = swing * swing;
    final roll = lift * math.cos(math.pi * phase);
    return Positioned(
      left: left,
      top: top,
      width: 168,
      height: 168,
      child: Transform.translate(
        offset: Offset(-14 * lift, -27 * lift),
        child: Transform.rotate(
          alignment: const Alignment(-.24, .58),
          angle: .27 * roll,
          child: Image.asset(image, excludeFromSemantics: true),
        ),
      ),
    );
  }
}
