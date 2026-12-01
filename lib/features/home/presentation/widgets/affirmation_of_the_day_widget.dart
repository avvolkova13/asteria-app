import 'package:asteria_app/features/affirmation/player/affirmation_player_screen.dart';
import 'package:asteria_app/core/ui_kit/widgets/asteria_activity_indicator.dart';
import 'package:asteria_app/core/ui_kit/widgets/card_lens_decoration.dart';
import 'package:asteria_app/core/ui_kit/card_radii.dart';
import 'package:asteria_app/core/ui_kit/ui_kit.dart';
import 'package:asteria_app/core/ui_kit/widgets/lotus_feedback.dart';
import 'package:asteria_app/features/affirmation/player/player_artwork.dart';
import 'package:asteria_app/features/affirmation/player/player_pebble.dart';
import 'package:asteria_app/features/affirmation/player/practice_playback_controller.dart';
import 'package:asteria_app/features/scenarios/scenario_sky.dart';
import 'package:flutter/material.dart';

class AffirmationOfTheDayWidget extends StatefulWidget {
  const AffirmationOfTheDayWidget({
    super.key,
    required this.onOpenCollection,
    this.onPlay,
    this.practice,
  });

  const AffirmationOfTheDayWidget.preview({
    super.key,
    required PracticePlayerSession this.practice,
  }) : onOpenCollection = null,
       onPlay = null;

  final Future<void> Function()? onOpenCollection;
  final VoidCallback? onPlay;
  final PracticePlayerSession? practice;

  @override
  State<AffirmationOfTheDayWidget> createState() => _AffirmationOfTheDayState();
}

class _AffirmationOfTheDayState extends State<AffirmationOfTheDayWidget> {
  PracticePlaybackController? _player;
  Duration _resumeAt = Duration.zero;
  bool _visible = false;
  bool _opening = false;
  bool _commandPending = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = ModalRoute.isCurrentOf(context) ?? true;
    _visible = current && TickerMode.valuesOf(context).enabled;
    if (!_visible) _release();
  }

  void _release() {
    final player = _player;
    if (player == null) return;
    _resumeAt = player.isComplete ? Duration.zero : player.position;
    player.removeListener(_sync);
    player.dispose();
    _player = null;
  }

  void _sync() => setState(() {});

  Future<void> _toggle() async {
    if (_commandPending || !_visible) return;
    _commandPending = true;
    final fresh = _player == null;
    final player = _player ??= (PracticePlaybackController(
      audioAsset: widget.practice?.audioAsset,
    )..addListener(_sync));
    final starting = !player.isPlaying;
    try {
      if (fresh && _resumeAt > Duration.zero) await player.seek(_resumeAt);
      await player.toggle();
      if (identical(_player, player) && starting && player.isPlaying) {
        widget.onPlay?.call();
      }
    } catch (_) {
      if (mounted && _visible) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.playerPlayError)));
      }
    } finally {
      _commandPending = false;
    }
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  Future<void> _openCollection() async {
    final open = widget.onOpenCollection;
    if (_opening || open == null) return;
    setState(() => _opening = true);
    try {
      await open();
    } catch (_) {
      if (mounted && _visible) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.practice == null
                  ? context.l10n.affirmationLoadError
                  : context.l10n.commonError,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final player = _player;
    final playing = player?.isPlaying ?? false;
    final strings = context.l10n;
    final practice = widget.practice;
    final preview = widget.onOpenCollection == null;
    const linkColor = AppColorsDark.linkGold;
    const radius = BorderRadius.all(Radius.circular(AsteriaCardRadii.card));
    Widget artwork({bool showBackground = true, bool showSubject = true}) =>
        PlayerArtwork(
          position: player?.position ?? _resumeAt,
          duration:
              player?.duration ??
              practice?.duration ??
              const Duration(seconds: 75),
          scene: practice?.scene ?? PracticeScene.lotus,
          subjectAsset: practice?.subjectAsset,
          playing: playing,
          showBackground: showBackground,
          showSubject: showSubject,
        );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: preview ? 0 : 16),
      child: ClipRRect(
        borderRadius: radius,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: CardLensDecoration(borderRadius: radius),
          child: Stack(
            alignment: Alignment.center,
            fit: StackFit.passthrough,
            children: [
              Positioned.fill(
                child: ExcludeSemantics(
                  child: ExcludeFocus(
                    child: LotusTap(
                      behavior: HitTestBehavior.opaque,
                      onTap: preview ? null : _toggle,
                      child: RepaintBoundary(
                        child: ScenarioSkyScope(
                          child: artwork(showSubject: !preview),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IgnorePointer(
                      child: Text(
                        practice == null
                            ? strings.affirmationOfDay
                            : strings.practiceOfDay,
                        style: AppTypography.h3.copyWith(
                          color: AppColors.textInverse,
                          shadows: const [
                            Shadow(color: Color(0x88402A55), blurRadius: 5),
                          ],
                        ),
                      ),
                    ),
                    if (practice != null) ...[
                      const SizedBox(height: 4),
                      IgnorePointer(
                        child: Text(
                          practice.title,
                          style: context.textTheme.inverseUrbanistRegular14,
                        ),
                      ),
                    ],
                    if (preview) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        key: const ValueKey(
                          'daily-practice-preview-illustration',
                        ),
                        width: double.infinity,
                        height: 64,
                        child: ClipRect(
                          child: Transform.scale(
                            scale: 1.3,
                            child: artwork(showBackground: false),
                          ),
                        ),
                      ),
                    ] else
                      const SizedBox(height: 94),
                    if (!preview)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          PlayerPebble(
                            primary: true,
                            compact: true,
                            glyph: playing ? ClayGlyph.pause : ClayGlyph.play,
                            label: playing
                                ? strings.playerPause
                                : player?.isComplete == true
                                ? strings.playerReplay
                                : strings.playerPlay,
                            onTap: _toggle,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomRight,
                              child: LotusButtons.text(
                                onPressed: _openCollection,
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(44, 44),
                                  visualDensity: VisualDensity.standard,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  alignment: Alignment.bottomRight,
                                  foregroundColor: linkColor,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                ),
                                child: _opening
                                    ? const SizedBox.square(
                                        dimension: 20,
                                        child: AsteriaActivityIndicator(
                                          color: linkColor,
                                        ),
                                      )
                                    : Text(
                                        practice == null
                                            ? strings.allAffirmations
                                            : strings.allPractices,
                                        textAlign: TextAlign.end,
                                        style: AppTypography.text1SemiBold
                                            .copyWith(color: linkColor),
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
