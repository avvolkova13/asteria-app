import 'package:asteria_app/core/config/app_feature_visibility.dart';
import 'package:asteria_app/core/ui_kit/widgets/asteria_entrance.dart';
import 'package:asteria_app/app/providers/user_provider.dart';
import 'package:asteria_app/core/di/di.dart';
import 'package:asteria_app/core/localization/locale_formatters.dart';
import 'package:asteria_app/core/services/calendar_plan_reminders.dart';
import 'package:asteria_app/core/location/widgets/current_location_controls.dart';
import 'package:asteria_app/core/ui_kit/widgets/modal_glass_surface.dart';
import 'package:asteria_app/features/auth/presentation/widgets/date_picker_bottom_sheet.dart';
import 'package:asteria_app/core/ui_kit/ui_kit.dart';
import 'package:asteria_app/features/profile_flow/profile_flow_ui.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileFlowColors.background,
      body: ProfileFlowBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: AsteriaEntrance.sections([
                ProfileFlowHeader(
                  title: context.l10n.settingsNotifications,
                  canPop: true,
                ),
                const SizedBox(height: 32),
                const _CurrentLocationSettingsCard(),
                const SizedBox(height: 16),
                if (AppFeatureVisibility.horoscopes) ...[
                  _SettingsListTile(title: context.l10n.settingsDailyHoroscope),
                  const SizedBox(height: 16),
                ],
                _DailyReminderSetting(
                  kind: DailyReminderKind.lunarCalendar,
                  title: context.l10n.settingsLunarCalendar,
                ),
                const SizedBox(height: 16),
                _DailyReminderSetting(
                  kind: DailyReminderKind.affirmations,
                  title: context.l10n.settingsDailyAffirmations,
                ),
                const SizedBox(height: 16),
                _SettingsListTile(
                  title: context.l10n.settingsPushNotifications,
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _CurrentLocationSettingsCard extends StatelessWidget {
  const _CurrentLocationSettingsCard();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<UserProvider>.value(
      value: di.get<UserProvider>(),
      child: Consumer<UserProvider>(
        builder: (context, userProvider, _) {
          final location = userProvider.currentUser?.currentLocation;
          return ProfileGlassCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            borderRadius: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.settingsGeolocation,
                  style: context.textTheme.playfairSemiBold24.copyWith(
                    color: AppColors.textInverse,
                    fontSize:
                        MediaQuery.sizeOf(context).width < 360 &&
                            MediaQuery.textScalerOf(context).scale(24) > 36
                        ? 20
                        : null,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.settingsCurrentLocationDescription,
                  style: context.textTheme.inverseUrbanistRegular14.copyWith(
                    color: AppColorsDark.textSecondary,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 14),
                if (location == null) ...[
                  Text(
                    context.l10n.locationNotConfigured,
                    style: context.textTheme.inverseUrbanistRegular17.copyWith(
                      color: const Color(0xFFE6994D),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                const CurrentLocationControls(),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DailyReminderSetting extends StatelessWidget {
  const _DailyReminderSetting({required this.kind, required this.title});

  final DailyReminderKind kind;
  final String title;

  @override
  Widget build(BuildContext context) {
    if (!const CalendarPlanReminders().supported) {
      return _SettingsListTile(title: title);
    }
    return ListenableBuilder(
      listenable: di.get<UserProvider>(),
      builder: (context, _) {
        final owner = di.get<UserProvider>().currentUser?.id;
        if (owner == null || owner.isEmpty) {
          return _SettingsListTile(title: title);
        }
        return _DailyReminderTile(
          key: ValueKey((owner, kind)),
          owner: owner,
          kind: kind,
          title: title,
        );
      },
    );
  }
}

class _DailyReminderTile extends StatefulWidget {
  const _DailyReminderTile({
    super.key,
    required this.owner,
    required this.kind,
    required this.title,
  });

  final String owner, title;
  final DailyReminderKind kind;

  @override
  State<_DailyReminderTile> createState() => _DailyReminderTileState();
}

class _DailyReminderTileState extends State<_DailyReminderTile>
    with WidgetsBindingObserver {
  static const _reminders = CalendarPlanReminders();
  int? _minutes;
  bool _ready = false;
  bool _busy = false;
  PlanReminderResult? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_busy) _refresh();
  }

  Future<void> _refresh() async {
    try {
      final minutes = await _reminders.dailyTime(widget.owner, widget.kind);
      if (!mounted || _busy) return;
      setState(() {
        _minutes = minutes;
        _ready = true;
        _error = null;
      });
    } catch (_) {
      if (!mounted || _busy) return;
      setState(() {
        _ready = true;
        _error = PlanReminderResult.unavailable;
      });
    }
  }

  Future<void> _change(bool enabled) async {
    if (_busy || !_ready) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (enabled) {
        final now = DateTime.now();
        final minutes = _minutes ?? 9 * 60;
        DateTime? chosen;
        await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: Colors.transparent,
          barrierColor: ModalGlassTokens.barrier,
          builder: (context) => DateTimePickerBottomSheet(
            title: context.l10n.planReminderTime,
            initialDate: DateTime(
              now.year,
              now.month,
              now.day,
              minutes ~/ 60,
              minutes % 60,
            ),
            mode: CupertinoDatePickerMode.time,
            use24hFormat: LocaleFormatters.uses24HourFormat(context),
            onDateChanged: (value) => chosen = value,
          ),
        );
        final time = chosen;
        if (!mounted ||
            time == null ||
            di.get<UserProvider>().currentUser?.id != widget.owner) {
          return;
        }
        final minuteOfDay = time.hour * 60 + time.minute;
        final ru = Localizations.localeOf(context).languageCode == 'ru';
        final body = widget.kind == DailyReminderKind.lunarCalendar
            ? (ru
                  ? 'Загляни в лунный календарь.'
                  : 'Take a look at the lunar calendar.')
            : (ru
                  ? 'Найди минуту, чтобы послушать аффирмацию.'
                  : 'Take a moment to listen to an affirmation.');
        final result = await _reminders.scheduleDaily(
          owner: widget.owner,
          kind: widget.kind,
          minutes: minuteOfDay,
          title: widget.title,
          body: body,
        );
        if (!mounted) return;
        if (result == PlanReminderResult.scheduled) {
          _minutes = minuteOfDay;
        } else {
          _error = result;
        }
      } else {
        final removed = await _reminders.cancelDaily(widget.owner, widget.kind);
        if (!mounted) return;
        if (removed) {
          _minutes = null;
        } else {
          _error = PlanReminderResult.unavailable;
        }
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final minutes = _minutes;
    final l = context.l10n;
    final error = _error;
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final time = minutes == null
        ? null
        : MaterialLocalizations.of(context).formatTimeOfDay(
            TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
            alwaysUse24HourFormat: LocaleFormatters.uses24HourFormat(context),
          );
    final subtitle = time == null
        ? (ru ? 'Ежедневное напоминание' : 'Daily reminder')
        : (ru ? 'Каждый день в $time' : 'Every day at $time');
    return _SettingsListTile(
      title: widget.title,
      subtitle: subtitle,
      enabled: minutes != null,
      onChanged: _ready && !_busy ? _change : null,
      detail: error != null
          ? Semantics(
              liveRegion: true,
              child: Text(
                error == PlanReminderResult.denied
                    ? (_reminders.usesInexactTiming
                          ? l.planReminderAndroidDenied
                          : l.planReminderDenied)
                    : l.planReminderUnavailable,
                style: context.textTheme.inverseUrbanistRegular14,
              ),
            )
          : minutes != null && _reminders.usesInexactTiming
          ? Text(
              l.planReminderAndroidTiming,
              style: context.textTheme.inverseUrbanistRegular14,
            )
          : null,
      edit: minutes == null || _busy ? null : () => _change(true),
    );
  }
}

class _SettingsListTile extends StatelessWidget {
  const _SettingsListTile({
    required this.title,
    this.subtitle,
    this.enabled = false,
    this.onChanged,
    this.detail,
    this.edit,
  });

  final String title;
  final String? subtitle;
  final bool enabled;
  final ValueChanged<bool>? onChanged;
  final Widget? detail;
  final VoidCallback? edit;

  @override
  Widget build(BuildContext context) {
    final description = subtitle ?? context.l10n.commonUnavailable;
    final card = ProfileGlassCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
      borderRadius: 16,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stackControl =
              constraints.maxWidth <
              MediaQuery.textScalerOf(context).scale(17) * 12;
          final label = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.textTheme.inverseUrbanistRegular17),
              const SizedBox(height: 4),
              Text(
                description,
                style: context.textTheme.inverseUrbanistRegular14.copyWith(
                  color: AppColorsDark.textSecondary,
                ),
              ),
              if (detail != null) ...[const SizedBox(height: 6), detail!],
              if (edit != null)
                TextButton(
                  onPressed: edit,
                  child: Text(context.l10n.planReminderEdit),
                ),
            ],
          );
          final control = ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Semantics(
              label: title,
              child: CupertinoSwitch(
                value: enabled,
                onChanged: onChanged,
                // Asteria UI kit Toggle uses gold when on and indigo when off.
                activeTrackColor: const Color(0xFFF3B76A),
                inactiveTrackColor: const Color(0xFF31296D),
                thumbColor: AppColors.textPrimary,
                inactiveThumbColor: AppColors.cardTinted,
                trackOutlineColor: const WidgetStatePropertyAll(
                  AppColorsDark.textTertiary,
                ),
                trackOutlineWidth: const WidgetStatePropertyAll(1),
              ),
            ),
          );
          return stackControl
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    label,
                    const SizedBox(height: 8),
                    Align(alignment: Alignment.centerRight, child: control),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: label),
                    const SizedBox(width: 12),
                    control,
                  ],
                );
        },
      ),
    );
    return subtitle == null
        ? Semantics(
            label: '$title. $description',
            enabled: false,
            toggled: false,
            excludeSemantics: true,
            child: card,
          )
        : card;
  }
}
