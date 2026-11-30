import 'package:asteria_app/app/startup_tracking_prompt.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('onboarding waits even if the visitor pauses or backgrounds', (
    tester,
  ) async {
    var requests = 0;
    final prompt = StartupTrackingPrompt(request: () async => requests++);
    addTearDown(prompt.dispose);
    for (final foreground in [true, false, true]) {
      prompt.update(
        destinationRevealed: true,
        route: '/onboarding',
        foreground: foreground,
      );
      await tester.pump(const Duration(minutes: 2));
      expect(requests, 0);
    }
    prompt.update(
      destinationRevealed: true,
      route: '/auth/login',
      foreground: true,
    );
    await tester.pump(const Duration(milliseconds: 700));
    expect(requests, 1);
    prompt.update(destinationRevealed: true, route: '/home', foreground: true);
    await tester.pump(const Duration(seconds: 2));
    expect(requests, 1);
  });

  testWidgets('waits for splash reveal and cancels if the app backgrounds', (
    tester,
  ) async {
    var requests = 0;
    final prompt = StartupTrackingPrompt(request: () async => requests++);
    addTearDown(prompt.dispose);
    void update({required bool revealed, required bool foreground}) =>
        prompt.update(
          destinationRevealed: revealed,
          route: '/home',
          foreground: foreground,
        );
    update(revealed: false, foreground: true);
    await tester.pump(const Duration(seconds: 2));
    expect(requests, 0);

    update(revealed: true, foreground: true);
    await tester.pump(const Duration(milliseconds: 400));
    update(revealed: true, foreground: false);
    await tester.pump(const Duration(seconds: 2));
    expect(requests, 0);
    update(revealed: true, foreground: true);
    await tester.pump(const Duration(milliseconds: 700));
    expect(requests, 1);
  });
}
