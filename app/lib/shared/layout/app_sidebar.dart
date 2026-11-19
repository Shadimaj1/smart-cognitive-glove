import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_mode/data_source_mode.dart';
import '../../core/hardware/glove_connection.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/app_localizations.dart';

/// Left navigation sidebar.
///
/// [extended] shows labels and group headings (desktop); otherwise only
/// icons with tooltips are shown (tablet / narrow desktop). The same widget
/// is used inside the mobile drawer with `extended: true`.
class AppSidebar extends ConsumerWidget {
  const AppSidebar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.extended,
  });

  final int? selectedIndex;
  final ValueChanged<int> onSelected;
  final bool extended;

  static const double extendedWidth = 248;
  static const double collapsedWidth = 76;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(dataSourceModeProvider);
    final conn = ref.watch(gloveConnectionProvider);
    final deviceLine = !conn.isConnected
        ? 'No device connected'
        : conn.isHardware
            ? 'ESP32 connected'
            : 'Simulator streaming';

    final items = <Widget>[];
    NavGroup? currentGroup;
    for (var i = 0; i < appDestinations.length; i++) {
      final d = appDestinations[i];
      if (d.group != currentGroup) {
        currentGroup = d.group;
        items.add(extended
            ? _GroupHeading(navGroupLabel(d.group, l10n))
            : const SizedBox(height: AppSpacing.md));
      }
      items.add(_NavItem(
        icon: selectedIndex == i ? d.selectedIcon : d.icon,
        label: d.label(l10n),
        selected: selectedIndex == i,
        extended: extended,
        onTap: () => onSelected(i),
      ));
    }

    return Container(
      width: extended ? extendedWidth : collapsedWidth,
      decoration: BoxDecoration(
        color: c.backgroundSecondary,
        border: Border(right: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Brand(extended: extended),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                children: items,
              ),
            ),
            _ModeFooter(mode: mode, extended: extended, deviceLine: deviceLine),
          ],
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.extended});
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final mark = Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: c.accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: c.accent.withValues(alpha: 0.4)),
      ),
      child: Icon(Icons.back_hand_outlined, size: 18, color: c.accent),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
          extended ? AppSpacing.lg + 4 : 0, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
      child: extended
          ? Row(
              children: [
                mark,
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Smart Cognitive',
                          style: TextStyle(
                              color: c.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              height: 1.2)),
                      Text('Glove',
                          style: TextStyle(
                              color: c.textSecondary,
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                              height: 1.2)),
                    ],
                  ),
                ),
              ],
            )
          : Center(child: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.lg),
              child: mark,
            )),
    );
  }
}

class _GroupHeading extends StatelessWidget {
  const _GroupHeading(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.lg, AppSpacing.md, AppSpacing.xs),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: context.colors.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = selected ? c.accent : c.textSecondary;

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: 40,
      padding: EdgeInsets.symmetric(horizontal: extended ? AppSpacing.md : 0),
      decoration: BoxDecoration(
        color: selected ? c.accent.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        mainAxisAlignment:
            extended ? MainAxisAlignment.start : MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: fg),
          if (extended) ...[
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? c.textPrimary : c.textSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    final item = Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onTap,
          child: content,
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: extended
          ? item
          : Tooltip(message: label, preferBelow: false, child: item),
    );
  }
}

/// Persistent indicator of the active data source at the bottom of the
/// sidebar. Hardware status is reported honestly: until a transport exists
/// it always reads "No device connected".
class _ModeFooter extends StatelessWidget {
  const _ModeFooter({
    required this.mode,
    required this.extended,
    required this.deviceLine,
  });
  final DataSourceMode mode;
  final bool extended;
  final String deviceLine;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = mode.isSimulated ? c.accentSecondary : c.success;
    final icon = mode.isSimulated ? Icons.science_outlined : Icons.sensors;

    if (!extended) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Tooltip(
          message: '${mode.label} mode - ${mode.description}',
          child: Icon(icon, size: 20, color: color),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${mode.label} mode',
                    style: TextStyle(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  deviceLine,
                  style: TextStyle(color: c.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
