import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_locale.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/radio_provider.dart';
import '../../services/update_service.dart';
import '../bold/bold_theme.dart';
import '../region_labels.dart';
import '../update_dialog.dart';
import 'legal_screen.dart';

/// Kept in sync with pubspec.yaml by a unit test (`about version matches pubspec`).
const String appVersion = '1.3.23';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = context.watch<RadioProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.titleSettings, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      // Edge-to-edge: the list must stop above the system navigation bar
      // (3-button and gesture modes both), not scroll underneath it.
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
          _Section(
            title: l10n.titleAppearance,
            children: [
              ListTile(
                leading: const Icon(Icons.brightness_6_outlined),
                title: Text(l10n.labelTheme),
                subtitle: Text(_themeLabel(l10n, provider.themeMode)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _pickTheme(context, provider),
              ),
            ],
          ),
          _Section(
            title: l10n.titleDesign,
            children: [
              for (final option in const ['classic', 'modern', 'cyber', 'abstract'])
                ListTile(
                  leading: _DesignSwatch(option),
                  title: Text(switch (option) {
                    'classic' => l10n.designClassic,
                    'modern' => l10n.designModern,
                    'cyber' => l10n.designCyber,
                    _ => l10n.designAbstract,
                  }),
                  selected: provider.design == option,
                  trailing: provider.design == option ? const Icon(Icons.check) : null,
                  onTap: () => _guard(context, () => provider.setDesign(option)),
                ),
            ],
          ),
          _Section(
            title: l10n.titleLanguage,
            children: [
              ListTile(
                leading: const Icon(Icons.translate),
                title: Text(l10n.labelSelectLanguage),
                subtitle: Text(_languageLabel(l10n, provider.prefs.appLanguage)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _pickLanguage(context, provider),
              ),
            ],
          ),
          _Section(
            title: l10n.titleEnabledRegions,
            children: [
              for (final region in provider.availableRegions)
                SwitchListTile(
                  title: Text(regionLabel(l10n, region)),
                  value: provider.prefs.isRegionEnabled(region),
                  onChanged: (value) async {
                    final ok = await _guard(
                      context,
                      () => provider.setRegionEnabled(region, value),
                    );
                    if (ok == false && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.msgKeepOneRegion)),
                      );
                    }
                  },
                ),
            ],
          ),
          _Section(
            title: l10n.titlePerformance,
            children: [
              SwitchListTile(
                title: Text(l10n.labelPowerSaving),
                subtitle: Text(l10n.descPowerSaving),
                value: provider.prefs.isPowerSavingEnabled,
                onChanged: (value) =>
                    _guard(context, () => provider.setPowerSavingEnabled(value)),
              ),
              SwitchListTile(
                title: Text(l10n.labelAutoOpenPlayer),
                subtitle: Text(l10n.descAutoOpenPlayer),
                value: provider.prefs.autoOpenPlayer,
                onChanged: (value) =>
                    _guard(context, () => provider.setAutoOpenPlayer(value)),
              ),
              SwitchListTile(
                title: Text(l10n.labelStopButtonX),
                subtitle: Text(l10n.descStopButtonX),
                value: provider.prefs.useStopX,
                onChanged: (value) =>
                    _guard(context, () => provider.setUseStopX(value)),
              ),
            ],
          ),
          _Section(
            title: l10n.titleContent,
            children: [
              ListTile(
                leading: const Icon(Icons.refresh),
                title: Text(l10n.labelRefreshStations),
                subtitle: Text(l10n.descRefreshStations),
                onTap: () async {
                  final refreshed = await provider.loadStations();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        refreshed
                            ? l10n.msgStationsUpdated(provider.allStations.length)
                            : l10n.msgStationsUpdateFailed,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          _Section(
            title: l10n.titleUpdate,
            children: [
              ListTile(
                leading: const Icon(Icons.system_update_alt),
                title: Text(l10n.labelCheckForUpdate),
                onTap: () => _checkUpdate(context),
              ),
            ],
          ),
          _Section(
            title: l10n.titleLegal,
            children: [
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(l10n.privacyPolicy),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openLegal(context, l10n.privacyPolicy, l10n.privacyBody),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(l10n.termsOfService),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openLegal(context, l10n.termsOfService, l10n.termsBody),
              ),
            ],
          ),
          _Section(
            title: l10n.titleAbout,
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(l10n.navHeaderSubtitle),
                subtitle: Text(l10n.aboutVersion(appVersion)),
              ),
            ],
          ),
        ],
        ),
      ),
    );
  }

  /// Explicit check: reports every outcome, unlike the silent start-up check.
  Future<void> _checkUpdate(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final service = context.read<UpdateService>();
    final messenger = ScaffoldMessenger.of(context);

    final AppUpdate? update;
    try {
      update = await service.checkNow();
    } catch (error) {
      debugPrint('update check failed: $error');
      messenger.showSnackBar(SnackBar(content: Text(l10n.msgUpdateFailed)));
      return;
    }
    if (!context.mounted) return;

    if (update == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.msgUpdateUpToDate)),
      );
      return;
    }
    await showUpdateDialog(context, service);
  }

  /// Settings must never fail silently: any storage error is shown to the user.
  Future<T?> _guard<T>(BuildContext context, Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      // Log the real cause, show a translated message: never leak internals.
      debugPrint('settings write failed: $error');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).msgStorageError)),
        );
      }
      return null;
    }
  }

  void _openLegal(BuildContext context, String title, String body) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LegalScreen(title: title, body: body)),
    );
  }

  static String _themeLabel(AppLocalizations l10n, ThemeMode mode) => switch (mode) {
        ThemeMode.light => l10n.themeLight,
        ThemeMode.dark => l10n.themeDark,
        ThemeMode.system => l10n.themeSystem,
      };

  static String _languageLabel(AppLocalizations l10n, String code) =>
      languageNames[code] ?? l10n.languageSystem;

  Future<void> _pickTheme(BuildContext context, RadioProvider provider) async {
    final l10n = AppLocalizations.of(context);
    final selected = await showDialog<ThemeMode>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.labelTheme),
        children: [
          for (final mode in ThemeMode.values)
            ListTile(
              title: Text(_themeLabel(l10n, mode)),
              selected: mode == provider.themeMode,
              trailing: mode == provider.themeMode ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(dialogContext, mode),
            ),
        ],
      ),
    );
    if (selected != null && context.mounted) {
      await _guard(context, () => provider.setThemeMode(selected));
    }
  }

  Future<void> _pickLanguage(BuildContext context, RadioProvider provider) async {
    final l10n = AppLocalizations.of(context);
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.labelSelectLanguage),
        children: [
          for (final code in ['system', ...languageNames.keys])
            ListTile(
              title: Text(_languageLabel(l10n, code)),
              selected: code == provider.prefs.appLanguage,
              trailing:
                  code == provider.prefs.appLanguage ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(dialogContext, code),
            ),
        ],
      ),
    );
    if (selected != null && context.mounted) {
      await _guard(context, () => provider.setAppLanguage(selected));
    }
  }
}

/// A small sample of the design: its page, an accent button and its text.
class _DesignSwatch extends StatelessWidget {
  const _DesignSwatch(this.design);

  final String design;

  @override
  Widget build(BuildContext context) {
    final palette = BoldTheme.paletteFor(design, Theme.of(context).brightness);
    final own = BoldTheme.of(context);
    final shape = palette.neon ? BoxShape.rectangle : BoxShape.circle;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: palette.background,
        border: Border.all(
          color: palette.neon ? palette.edge : own.text.withValues(alpha: 0.24),
        ),
        borderRadius: BorderRadius.circular(palette.corners(10)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(color: palette.accent, shape: shape),
          ),
          const SizedBox(width: 3),
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: palette.mark, shape: shape),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final palette = BoldTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 16, 6, 8),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.titleSmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ),
        Material(
          color: scheme.surfaceContainer,
          // The same frame as the cards on the other screens.
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(palette.corners(20)),
            side: palette.frame?.top ?? BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) Divider(height: 1, indent: 16, color: scheme.outlineVariant),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
