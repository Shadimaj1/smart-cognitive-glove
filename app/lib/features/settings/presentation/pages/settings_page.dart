import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_mode/data_source_mode.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app/app_widgets.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(appLocaleProvider);
    final mode = ref.watch(dataSourceModeProvider);
    final hardwareAvailable = ref.watch(hardwareTransportAvailableProvider);
    final c = context.colors;

    return PageScaffold(
      title: l10n.settings,
      subtitle: 'Appearance, language, data source and application info',
      children: [
        SectionCard(
          title: l10n.appearance,
          child: _SettingRow(
            label: 'Theme',
            description: 'Dark is the primary theme',
            control: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_outlined, size: 16),
                    label: Text('Dark')),
                ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_outlined, size: 16),
                    label: Text('Light')),
                ButtonSegment(
                    value: ThemeMode.system,
                    icon: Icon(Icons.settings_suggest_outlined, size: 16),
                    label: Text('System')),
              ],
              selected: {themeMode},
              onSelectionChanged: (s) =>
                  ref.read(themeModeProvider.notifier).setThemeMode(s.first),
            ),
          ),
        ),
        SectionCard(
          title: l10n.language,
          child: _SettingRow(
            label: l10n.language,
            description: 'Interface language',
            control: DropdownButton<String>(
              value: locale.languageCode,
              underline: const SizedBox.shrink(),
              borderRadius: BorderRadius.circular(AppRadius.md),
              items: [
                for (final l in SupportedLocales.locales)
                  DropdownMenuItem(
                    value: l.languageCode,
                    child:
                        Text(SupportedLocales.getLocaleName(l.languageCode)),
                  ),
              ],
              onChanged: (code) {
                if (code != null) {
                  ref
                      .read(appLocaleProvider.notifier)
                      .setLocaleFromLanguageCode(code);
                }
              },
            ),
          ),
        ),
        SectionCard(
          title: 'Data source',
          subtitle: 'Simulated data is always labelled and never presented '
              'as real research results.',
          child: RadioGroup<DataSourceMode>(
            groupValue: mode,
            onChanged: (value) {
              if (value != null) {
                ref.read(dataSourceModeProvider.notifier).select(value);
              }
            },
            child: Column(
              children: [
                RadioListTile<DataSourceMode>(
                  value: DataSourceMode.simulation,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Simulation'),
                  subtitle: Text(DataSourceMode.simulation.description),
                ),
                RadioListTile<DataSourceMode>(
                  value: DataSourceMode.hardware,
                  enabled: hardwareAvailable,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Hardware (ESP32 glove)'),
                  subtitle: Text(hardwareAvailable
                      ? DataSourceMode.hardware.description
                      : 'Unavailable here: USB serial needs the web app in '
                          'Chrome or Edge (Web Serial). Desktop and Bluetooth '
                          'support are planned.'),
                ),
              ],
            ),
          ),
        ),
        SectionCard(
          title: l10n.about,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SettingRow(
                label: 'Smart Cognitive Glove',
                description: 'Version 0.1.0 · Phase 1 foundation',
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'A motor and cognitive-task measurement system. It records '
                'hand movement, finger bending, reaction time and task '
                'execution. It does not measure brain activity and does not '
                'diagnose neurological or medical conditions.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
        SectionCard(
          title: 'Developer',
          child: _SettingRow(
            label: 'Starter template showcase',
            description:
                'Original flutter-starter-app pages (components, forms, '
                'skeletons, error handling) kept for reference.',
            control: OutlinedButton(
              onPressed: () => context.go(AppRoutes.starterShowcase),
              child: const Text('Open'),
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.label,
    required this.description,
    this.control,
  });

  final String label;
  final String description;
  final Widget? control;

  @override
  Widget build(BuildContext context) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 2),
        Text(description,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: context.colors.textSecondary)),
      ],
    );
    if (control == null) return text;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.md,
      children: [text, control!],
    );
  }
}
