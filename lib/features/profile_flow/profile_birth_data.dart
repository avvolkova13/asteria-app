import 'package:asteria_app/core/ui_kit/ui_kit.dart';
import 'package:asteria_app/core/ui_kit/widgets/modal_glass_surface.dart';
import 'package:asteria_app/features/auth/presentation/widgets/date_picker_bottom_sheet.dart';
import 'package:asteria_app/features/profile_flow/profile_flow_ui.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

String birthDataLabel(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ru' ? 'Данные' : 'Data';

class ProfileBirthDataScreen extends StatefulWidget {
  const ProfileBirthDataScreen({
    super.key,
    required this.date,
    required this.time,
    required this.onSave,
  });

  final DateTime date;
  final TimeOfDay? time;
  final Future<void> Function(TimeOfDay) onSave;

  @override
  State<ProfileBirthDataScreen> createState() => _ProfileBirthDataScreenState();
}

class _ProfileBirthDataScreenState extends State<ProfileBirthDataScreen> {
  late TimeOfDay? _time = widget.time;
  bool _saving = false;

  bool get _isRussian => Localizations.localeOf(context).languageCode == 'ru';
  String _label(String ru, String en) => _isRussian ? ru : en;

  Future<void> _pickTime(String title) {
    final selectedTime = _time ?? const TimeOfDay(hour: 12, minute: 0);
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: ModalGlassTokens.barrier,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => DateTimePickerBottomSheet(
        title: title,
        mode: CupertinoDatePickerMode.time,
        initialDate: DateTime(
          2000,
          1,
          1,
          selectedTime.hour,
          selectedTime.minute,
        ),
        use24hFormat:
            Localizations.localeOf(sheetContext).languageCode == 'ru' ||
            MediaQuery.alwaysUse24HourFormatOf(sheetContext),
        onDateChanged: (_) {},
        onTimeChanged: (value) => setState(() => _time = value),
      ),
    );
  }

  Future<void> _save() async {
    final time = _time;
    if (_saving || time == null) return;
    setState(() => _saving = true);
    try {
      await widget.onSave(time);
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_label('Данные сохранены', 'Birth data saved'))),
      );
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _label(
              'Не удалось сохранить данные. Попробуйте ещё раз.',
              'Could not save your birth data. Try again.',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = _label('Дата рождения', 'Birth date');
    final timeLabel = _label('Время рождения', 'Birth time');
    final material = MaterialLocalizations.of(context);
    final time = _time;
    final changed = time != widget.time;
    return Scaffold(
      backgroundColor: ProfileFlowColors.background,
      body: ProfileFlowBackground(
        imageAsset: 'assets/images/home/profile_background.webp',
        child: SafeArea(
          child: ListTileTheme(
            data: ListTileThemeData(
              textColor: ModalGlassTokens.text,
              iconColor: ModalGlassTokens.text,
              titleTextStyle: context.textTheme.inverseUrbanistRegular14,
              subtitleTextStyle: context.textTheme.inverseUrbanistSemiBold16,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                ProfileFlowHeader(
                  title: _label('Данные рождения', 'Birth data'),
                  canPop: true,
                ),
                const SizedBox(height: 24),
                ProfileGlassCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    title: Text(dateLabel),
                    subtitle: Text(material.formatShortDate(widget.date)),
                  ),
                ),
                const SizedBox(height: 8),
                ProfileGlassCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    title: Text(timeLabel),
                    subtitle: Text(
                      time == null
                          ? _label('Не указано', 'Not set')
                          : material.formatTimeOfDay(
                              time,
                              alwaysUse24HourFormat: _isRussian,
                            ),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _saving ? null : () => _pickTime(timeLabel),
                  ),
                ),
                const SizedBox(height: 24),
                ProfilePrimaryButton(
                  text: _label('Сохранить', 'Save'),
                  isLoading: _saving,
                  onPressed: changed && !_saving ? _save : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
