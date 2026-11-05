import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/app_localizations.dart';
import 'app_sidebar.dart';

/// Responsive application frame shared by every main module.
///
/// * width >= [AppBreakpoints.expanded]: labelled sidebar
/// * width >= [AppBreakpoints.compact]:  icon-only sidebar
/// * narrower (phones):                  top app bar + navigation drawer
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  void _go(BuildContext context, int index) {
    context.go(appDestinations[index].path);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final selected = destinationIndexFor(location);

    if (width < AppBreakpoints.compact) {
      return _CompactShell(selected: selected, onSelected: _go, child: child);
    }

    return Scaffold(
      body: Row(
        children: [
          AppSidebar(
            selectedIndex: selected,
            extended: width >= AppBreakpoints.expanded,
            onSelected: (i) => _go(context, i),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _CompactShell extends StatelessWidget {
  const _CompactShell({
    required this.selected,
    required this.onSelected,
    required this.child,
  });

  final int? selected;
  final void Function(BuildContext context, int index) onSelected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = selected != null
        ? appDestinations[selected!].label(l10n)
        : l10n.appTitle;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        shape: Border(bottom: BorderSide(color: context.colors.border)),
      ),
      drawer: Drawer(
        width: AppSidebar.extendedWidth,
        child: Builder(
          builder: (drawerContext) => AppSidebar(
            selectedIndex: selected,
            extended: true,
            onSelected: (i) {
              Navigator.of(drawerContext).pop();
              onSelected(context, i);
            },
          ),
        ),
      ),
      body: child,
    );
  }
}
