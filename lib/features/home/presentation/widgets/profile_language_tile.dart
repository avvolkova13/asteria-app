import 'package:asteria_app/core/di/di.dart';
import 'package:asteria_app/core/localization/localization.dart';
import 'package:asteria_app/core/ui_kit/ui_kit.dart';
import 'package:asteria_app/core/ui_kit/widgets/modal_glass_surface.dart';
import 'package:asteria_app/features/profile_flow/profile_flow_ui.dart';
import 'package:flutter/material.dart';

class ProfileLanguageTile extends StatefulWidget {
  const ProfileLanguageTile({super.key});

  @override
  State<ProfileLanguageTile> createState() => _ProfileLanguageTileState();
}

class _ProfileLanguageTileState extends State<ProfileLanguageTile> {
  late final _locale = di.get<AppLocaleService>();
  bool _choosing = false;

  String _label(AppLanguage language, AppLocalizations l10n) =>
      switch (language) {
        AppLanguage.system => l10n.profileLanguageSystem,
        AppLanguage.russian => 'Русский',
        AppLanguage.english => 'English',
      };

  Future<void> _chooseLanguage() async {
    if (_choosing) return;
    _choosing = true;
    try {
      final choice = await showDialog<AppLanguage>(
        context: context,
        barrierColor: ModalGlassTokens.barrier,
        builder: (context) => ModalGlassAlert(
          title: Text(context.l10n.profileLanguage),
          contentPadding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
          content: Material(
            type: MaterialType.transparency,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final language in AppLanguage.values)
                  ListTile(
                    selected: language == _locale.language,
                    selectedColor: AppColorsDark.linkGold,
                    textColor: ModalGlassTokens.text,
                    title: Text(_label(language, context.l10n)),
                    trailing: language == _locale.language
                        ? const Icon(Icons.check_rounded)
                        : null,
                    onTap: () => Navigator.pop(context, language),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: ModalGlassTokens.text,
              ),
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n.commonCancel),
            ),
          ],
        ),
      );
      if (choice != null) await _locale.selectLanguage(choice);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.profileLanguageSaveError)),
      );
    } finally {
      _choosing = false;
    }
  }

  @override
  Widget build(BuildContext context) => ProfileGlassCard(
    padding: EdgeInsets.zero,
    child: ListenableBuilder(
      listenable: _locale,
      builder: (context, child) => ListTile(
        leading: const Icon(Icons.language_rounded),
        title: Text(context.l10n.profileLanguage),
        subtitle: Text(
          _label(_locale.language, context.l10n),
          style: const TextStyle(color: AppColorsDark.textSecondary),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        textColor: ModalGlassTokens.text,
        iconColor: ModalGlassTokens.text,
        onTap: _chooseLanguage,
      ),
    ),
  );
}
