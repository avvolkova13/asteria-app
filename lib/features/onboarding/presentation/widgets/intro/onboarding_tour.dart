import 'intro_natal_tarot_story.dart';
import 'intro_journal_story.dart';
import 'intro_dream_journal_scene.dart';
import 'intro_guide_story.dart';
import 'package:flutter/material.dart';
import 'package:asteria_app/core/ui_kit/ui_kit.dart';
import 'package:asteria_app/core/ui_kit/widgets/top_bar_geometry.dart';
import 'package:asteria_app/core/ui_kit/widgets/lotus_feedback.dart';
import 'package:asteria_app/core/ui_kit/widgets/lotus_icon_surface.dart';
import 'package:asteria_app/features/auth/presentation/widgets/auth_flow_widgets.dart';
import 'package:asteria_app/features/home/presentation/widgets/home_section_heading.dart';
import 'package:asteria_app/features/onboarding/presentation/widgets/onboarding_pagination_widget.dart';
import 'package:asteria_app/features/scenarios/scenario_sky.dart';
import '../../../data/models/onboarding_page_model.dart';
import 'intro_stories.dart';
import 'intro_natal_story.dart';
import 'intro_story.dart';
import 'intro_next_button.dart';

class OnboardingTour extends StatefulWidget {
  const OnboardingTour({
    super.key,
    required this.pages,
    required this.onComplete,
    required this.onPageChanged,
    this.now = DateTime.now,
  });
  final List<OnboardingPageModel> pages;
  final DateTime Function() now;
  final VoidCallback onComplete;
  final ValueChanged<int> onPageChanged;
  @override
  State<OnboardingTour> createState() => _TourState();
}

class _TourState extends State<OnboardingTour> with WidgetsBindingObserver {
  int _index = 0;
  late final _pages = PageController(initialPage: _index);
  bool _choosing = false;
  bool _foreground = true;
  bool _moving = false;
  bool _advanceQueued = false;
  int? _finishedIndex;
  late final _playback = List.generate(
    widget.pages.length,
    (index) =>
        IntroPlaybackController()..addListener(() => _onPlaybackChanged(index)),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _onPlaybackChanged(int index) {
    if (index != _index) return;
    _finishedIndex = _playback[index].mode == IntroPlaybackMode.replay
        ? index
        : null;
    _scheduleAdvance();
  }

  void _scheduleAdvance() {
    if (_advanceQueued || _finishedIndex != _index) {
      return;
    }
    _advanceQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _advanceQueued = false;
      if (!mounted ||
          !_foreground ||
          _choosing ||
          _moving ||
          _finishedIndex != _index ||
          !_pages.hasClients) {
        return;
      }
      if (_pages.position.isScrollingNotifier.value ||
          ((_pages.page ?? _index.toDouble()) - _index).abs() > .01) {
        return;
      }
      if (_index == widget.pages.length - 1) {
        _finish();
      } else {
        _go(_index + 1);
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground) _scheduleAdvance();
  }

  Future<void> _go(int index) async {
    if (_choosing || !_pages.hasClients) return;
    _moving = true;
    try {
      if (MediaQuery.disableAnimationsOf(context) ||
          MediaQuery.accessibleNavigationOf(context)) {
        _pages.jumpToPage(index);
      } else {
        await _pages.animateToPage(
          index,
          duration: const Duration(milliseconds: 560),
          curve: Curves.easeInOutCubic,
        );
      }
    } finally {
      _moving = false;
    }
  }

  void _finish() {
    if (_choosing) return;
    setState(() => _choosing = true);
    widget.onComplete();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pages.dispose();
    for (final controller in _playback) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthFlowScaffold(
    background: const ScenarioSky(),
    maxContentWidth: double.infinity,
    child: DefaultTextStyle.merge(
      style: const TextStyle(color: AppColors.textInverse),
      child: Stack(
        fit: StackFit.expand,
        children: [
          SafeArea(
            child: Center(
              child: _TourFrame(
                child: Column(
                  children: [
                    AsteriaTopBarFrame(
                      child: Row(
                        children: [
                          if (_index > 0)
                            LotusButtons.icon(
                              icon: const LotusArrowBubble(back: true),
                              tooltip: MaterialLocalizations.of(
                                context,
                              ).backButtonTooltip,
                              onPressed: () => _go(_index - 1),
                            ),
                          const Spacer(),
                          LotusButtons.text(
                            onPressed: _finish,
                            child: Text(
                              context.l10n.introSkip,
                              style: AppTypography.text1.copyWith(
                                color: AppColors.textInverse,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                      child: Semantics(
                        label: context.l10n.introProgress(
                          _index + 1,
                          widget.pages.length,
                        ),
                        child: ExcludeSemantics(
                          child: AnimatedBuilder(
                            animation: Listenable.merge([
                              _pages,
                              ..._playback.map((item) => item.progress),
                            ]),
                            builder: (context, _) => OnboardingPaginationWidget(
                              totalPages: widget.pages.length,
                              currentPage: _index,
                              page: _pages.hasClients
                                  ? (_pages.page ?? _index.toDouble())
                                  : _index.toDouble(),
                              progress: _playback
                                  .map((item) => item.progress.value)
                                  .toList(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: NotificationListener<ScrollEndNotification>(
                        onNotification: (_) {
                          _scheduleAdvance();
                          return false;
                        },
                        child: PageView(
                          controller: _pages,
                          allowImplicitScrolling: false,
                          onPageChanged: (i) {
                            setState(() {
                              _index = i;
                              _finishedIndex = null;
                            });
                            widget.onPageChanged(i);
                          },
                          children: [
                            for (
                              var index = 0;
                              index < widget.pages.length;
                              index++
                            )
                              IntroPlaybackScope(
                                controller: _playback[index],
                                child: _Scene(
                                  controller: _pages,
                                  index: index,
                                  active: _index == index,
                                  title: widget.pages[index].title,
                                  body: widget.pages[index].description,
                                  child: switch (widget
                                      .pages[index]
                                      .visualKind) {
                                    OnboardingVisualKind.natalTarot =>
                                      IntroNatalTarotStory(
                                        active: _index == index && !_choosing,
                                      ),
                                    OnboardingVisualKind.practice =>
                                      IntroJournalStory.practice(
                                        active: _index == index && !_choosing,
                                      ),
                                    OnboardingVisualKind.dream =>
                                      IntroJournalStory.dream(
                                        active: _index == index && !_choosing,
                                      ),
                                    OnboardingVisualKind.guide =>
                                      IntroGuideStory(
                                        active: _index == index && !_choosing,
                                      ),
                                    OnboardingVisualKind.hero =>
                                      IntroCalendarStory(
                                        now: widget.now,
                                        active: _index == index && !_choosing,
                                      ),
                                    OnboardingVisualKind.natal =>
                                      IntroNatalStory(
                                        active: _index == index && !_choosing,
                                      ),
                                    OnboardingVisualKind.personal =>
                                      IntroPairStory(
                                        active: _index == index && !_choosing,
                                      ),
                                    OnboardingVisualKind.tarot =>
                                      IntroTarotStory(
                                        active: _index == index && !_choosing,
                                      ),
                                    OnboardingVisualKind.daily =>
                                      IntroMoodStory(
                                        active: _index == index && !_choosing,
                                      ),
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: AnimatedBuilder(
                        animation: _pages,
                        builder: (context, _) => IntroNextButton(
                          page: _pages.hasClients
                              ? (_pages.page ?? _index.toDouble())
                              : _index.toDouble(),
                          index: _index,
                          totalPages: widget.pages.length,
                          label: _index == widget.pages.length - 1
                              ? context.l10n.commonContinue
                              : context.l10n.next,
                          onPressed: _index == widget.pages.length - 1
                              ? _finish
                              : () => _go(_index + 1),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _TourFrame extends StatelessWidget {
  const _TourFrame({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, bounds) {
        if (bounds.biggest.shortestSide < 600) {
          return ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: child,
          );
        }
        final wide = bounds.maxWidth > bounds.maxHeight;
        return SizedBox.expand(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: wide ? 40 : 32,
              vertical: 20,
            ),
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: wide ? 850 : 480,
                height: wide ? 610 : 640,
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Scene extends StatefulWidget {
  const _Scene({
    required this.index,
    required this.controller,
    required this.active,
    required this.title,
    required this.body,
    required this.child,
  });
  final int index;
  final PageController controller;
  final bool active;
  final String title, body;
  final Widget child;

  @override
  State<_Scene> createState() => _SceneState();
}

class _SceneState extends State<_Scene> {
  final _scroll = ScrollController();
  IntroPlaybackController? _story;
  GlobalKey? _lastFocus;
  IntroPlaybackMode? _lastMode;
  double _lastProgress = 0;
  bool _queued = false;
  bool _dragging = false;
  bool _resumeAfterDrag = false;
  int get index => widget.index;
  PageController get controller => widget.controller;
  bool get active => widget.active;
  String get title => widget.title;
  String get body => widget.body;
  Widget get child => widget.child;
  bool get _isDream =>
      child is IntroJournalStory && (child as IntroJournalStory).dream;

  bool get _compactJournal =>
      child is IntroJournalStory && MediaQuery.sizeOf(context).height < 740;

  void _rewind() {
    _lastFocus = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  void _onProgress() {
    final progress = _story?.progress.value ?? 0;
    if (progress < _lastProgress - .05) _rewind();
    _lastProgress = progress;
    _follow();
  }

  void _onMode() {
    final mode = _story?.mode;
    if (mode == IntroPlaybackMode.pause && mode != _lastMode) _lastFocus = null;
    _lastMode = mode;
    _follow();
  }

  void _follow() {
    if (_queued || !active || _dragging) return;
    _queued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      if (!mounted || !active || _dragging || !_scroll.hasClients) return;
      final media = MediaQuery.of(context);
      if (media.disableAnimations ||
          media.accessibleNavigation ||
          media.textScaler.scale(16) > 22 ||
          _story?.mode != IntroPlaybackMode.pause) {
        return;
      }
      // Let the scene heading settle before the camera follows its example.
      if ((_story?.progress.value ?? 0) < .1) return;
      final anchor = _story?.focus.value;
      final target = anchor?.currentContext?.findRenderObject();
      if (anchor == null ||
          anchor == _lastFocus ||
          target == null ||
          !target.attached) {
        return;
      }
      _lastFocus = anchor;
      _scroll.position.ensureVisible(
        target,
        alignment: 1,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _dragging = true;
      _lastFocus = null;
      if (_story?.mode == IntroPlaybackMode.pause) {
        _resumeAfterDrag = true;
        _story?.toggle?.call();
      }
    } else if (notification is ScrollEndNotification) {
      _dragging = false;
      if (_resumeAfterDrag) {
        _resumeAfterDrag = false;
        if (_story?.mode == IntroPlaybackMode.resume) _story?.toggle?.call();
      }
    }
    return false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final story = IntroPlaybackScope.maybeOf(context);
    if (identical(story, _story)) return;
    _story?.progress.removeListener(_onProgress);
    _story?.focus.removeListener(_follow);
    _story?.removeListener(_onMode);
    _story = story;
    story?.progress.addListener(_onProgress);
    story?.focus.addListener(_follow);
    story?.addListener(_onMode);
  }

  @override
  void didUpdateWidget(_Scene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.active && active) _rewind();
  }

  @override
  void dispose() {
    _story?.progress.removeListener(_onProgress);
    _story?.focus.removeListener(_follow);
    _story?.removeListener(_onMode);
    _scroll.dispose();
    super.dispose();
  }

  String _description(BuildContext context) {
    if (!_isDream) return body;
    final media = MediaQuery.of(context);
    if (media.disableAnimations ||
        media.accessibleNavigation ||
        media.textScaler.scale(16) > 22) {
      return IntroDreamJournalScene.transcript(context);
    }
    return _compactJournal
        ? context.l10n.onboardingDreamDescriptionCompact
        : body;
  }

  Widget _opening(double start, Widget content) {
    final clock = _story;
    final media = MediaQuery.of(context);
    if (clock == null ||
        media.disableAnimations ||
        media.accessibleNavigation ||
        media.textScaler.scale(16) > 22) {
      return content;
    }
    return ValueListenableBuilder<double>(
      valueListenable: clock.openingSeconds,
      child: content,
      builder: (context, seconds, child) =>
          StoryEntrance(time: seconds, start: start, child: child!),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, child) {
      final reduced =
          MediaQuery.disableAnimationsOf(context) ||
          MediaQuery.accessibleNavigationOf(context);
      final page = controller.hasClients
          ? (controller.page ?? index.toDouble())
          : index.toDouble();
      final distance = reduced ? 0.0 : (page - index).abs().clamp(0.0, 1.0);
      return Transform.translate(
        offset: Offset(0, 12 * distance),
        child: Transform.scale(
          scale: 1 - .035 * distance,
          child: Opacity(opacity: 1 - .22 * distance, child: child),
        ),
      );
    },
    child: ExcludeSemantics(
      excluding: !active,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: _content(context),
      ),
    ),
  );

  Widget _content(BuildContext context) {
    final content = _buildScrollView(context);
    if (!IntroNextButton.usesCompactLayout(context)) return content;
    return RawScrollbar(
      controller: _scroll,
      thumbVisibility: true,
      thumbColor: AppColorsDark.linkGold.withValues(alpha: .66),
      thickness: 3,
      radius: const Radius.circular(2),
      padding: const EdgeInsets.only(right: 5),
      child: content,
    );
  }

  Widget _buildScrollView(BuildContext context) {
    final compact =
        (child is IntroCalendarStory || child is IntroJournalStory) &&
        MediaQuery.sizeOf(context).height < 740;
    final padding = EdgeInsets.fromLTRB(
      16,
      compact ? 8 : 20,
      16,
      compact ? 4 : 12,
    );
    final header = <Widget>[
      _opening(
        0,
        _compactJournal
            ? Semantics(
                header: true,
                child: Text(
                  title,
                  style: AppTypography.h2.copyWith(
                    color: AppColors.textInverse,
                  ),
                ),
              )
            : HomeSectionHeading(title),
      ),
      SizedBox(height: _compactJournal ? 4 : 10),
      _opening(
        .09,
        Text(
          _description(context),
          style: AppTypography.text1.copyWith(color: AppColors.textInverse),
        ),
      ),
      SizedBox(height: _compactJournal ? 7 : 14),
    ];
    final visual = KeyedSubtree(
      key: ValueKey('onboarding-visual-$index'),
      child: child,
    );
    final key = ValueKey('onboarding-content-$index');
    final size = MediaQuery.sizeOf(context);
    if (size.shortestSide >= 640) {
      final wide = size.width > size.height;
      final art = _isDream
          ? SizedBox(height: wide ? 322 : 306, child: visual)
          : visual;
      final heading = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: header,
      );
      return LayoutBuilder(
        builder: (context, viewport) => SingleChildScrollView(
          key: key,
          controller: _scroll,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: viewport.maxHeight),
            child: Padding(
              padding: padding,
              child: Center(
                child: wide
                    ? Row(
                        children: [
                          Expanded(flex: 3, child: heading),
                          const SizedBox(width: 32),
                          Expanded(flex: 5, child: art),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [heading, art],
                      ),
              ),
            ),
          ),
        ),
      );
    }
    if (_isDream) {
      return CustomScrollView(
        key: key,
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: padding.copyWith(bottom: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: header,
              ),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(padding: padding.copyWith(top: 0), child: visual),
          ),
        ],
      );
    }
    return ListView(
      key: key,
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: padding,
      children: [...header, visual],
    );
  }
}
