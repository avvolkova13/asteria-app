import 'dart:async';

import 'package:asteria_app/core/routing/app_route.dart';

/// Schedules the first system prompt after the destination has been revealed.
class StartupTrackingPrompt {
  StartupTrackingPrompt({required Future<void> Function() request})
    : _request = request;

  final Future<void> Function() _request;
  Timer? _timer;
  bool _requested = false;

  void update({
    required bool destinationRevealed,
    required String route,
    required bool foreground,
  }) {
    if (!destinationRevealed ||
        !foreground ||
        route.isEmpty ||
        route == OnboardingRoute.routeName) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    if (_requested || _timer != null) return;
    // Let the destination finish its route transition before asking.
    _timer = Timer(const Duration(milliseconds: 700), () {
      _timer = null;
      _requested = true;
      unawaited(_request());
    });
  }

  void dispose() => _timer?.cancel();
}
