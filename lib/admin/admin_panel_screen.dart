import 'package:caliu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../theme/caliu_colors.dart';
import 'admin_history_section.dart';
import 'admin_scope.dart';
import 'admin_summary_section.dart';
import 'admin_users_section.dart';

/// Admin panel sections (H.U #237).
enum AdminSection { summary, users, history }

/// Width from which the panel uses the side menu (desktop
/// browser) instead of the bottom bar (mobile).
const adminWideLayoutBreakpoint = 720.0;

/// Admin panel (task #336): common structure for web and app.
///
/// On a wide screen it shows a side menu and, on mobile, a bottom bar.
/// Each section is built the first time it is opened and then
/// kept, so data is not reloaded when switching tabs.
class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({
    super.key,
    this.initialSection = AdminSection.summary,
    this.sectionBuilder,
  });

  final AdminSection initialSection;

  /// For tests; by default, [buildAdminSection].
  final Widget Function(BuildContext context, AdminSection section)?
  sectionBuilder;

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

/// Default content of each section.
Widget buildAdminSection(BuildContext context, AdminSection section) {
  return switch (section) {
    AdminSection.summary => const AdminSummarySection(),
    AdminSection.users => const AdminUsersSection(),
    AdminSection.history => const AdminHistorySection(),
  };
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  late AdminSection _section = widget.initialSection;
  late final Set<AdminSection> _opened = {widget.initialSection};

  void _select(int index) {
    setState(() {
      _section = AdminSection.values[index];
      _opened.add(_section);
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final scope = AdminScope.maybeOf(context);
    final builder = widget.sectionBuilder ?? buildAdminSection;
    final content = IndexedStack(
      index: _section.index,
      children: [
        for (final section in AdminSection.values)
          if (_opened.contains(section))
            KeyedSubtree(
              key: ValueKey('admin-section-${section.name}'),
              child: builder(context, section),
            )
          else
            const SizedBox.shrink(),
      ],
    );
    final destinations = [
      for (final section in AdminSection.values)
        (
          icon: _icon(section, selected: false),
          selectedIcon: _icon(section, selected: true),
          label: _label(strings, section),
        ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= adminWideLayoutBreakpoint;
        return Scaffold(
          backgroundColor: CaliuColors.beige,
          appBar: AppBar(
            backgroundColor: CaliuColors.beige,
            foregroundColor: CaliuColors.maroon,
            title: Text(strings.adminPanelTitle),
            actions: [
              if (scope != null && wide)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Center(
                    child: Text(
                      strings.adminSignedInAs(
                        scope.admin.username ?? scope.admin.email,
                      ),
                      style: const TextStyle(color: CaliuColors.textMuted),
                    ),
                  ),
                ),
              if (scope?.onSignOut case final signOut?)
                IconButton(
                  key: const Key('admin-sign-out'),
                  tooltip: strings.adminSignOut,
                  onPressed: signOut,
                  icon: const Icon(Icons.logout),
                ),
            ],
          ),
          body: wide
              ? Row(
                  children: [
                    NavigationRail(
                      backgroundColor: CaliuColors.beigeCard,
                      selectedIndex: _section.index,
                      onDestinationSelected: _select,
                      extended: constraints.maxWidth >= 1100,
                      labelType: constraints.maxWidth >= 1100
                          ? NavigationRailLabelType.none
                          : NavigationRailLabelType.all,
                      destinations: [
                        for (final d in destinations)
                          NavigationRailDestination(
                            icon: d.icon,
                            selectedIcon: d.selectedIcon,
                            label: Text(d.label),
                          ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1100),
                          child: content,
                        ),
                      ),
                    ),
                  ],
                )
              : content,
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: _section.index,
                  onDestinationSelected: _select,
                  destinations: [
                    for (final d in destinations)
                      NavigationDestination(
                        icon: d.icon,
                        selectedIcon: d.selectedIcon,
                        label: d.label,
                      ),
                  ],
                ),
        );
      },
    );
  }

  static Widget _icon(AdminSection section, {required bool selected}) {
    return Icon(switch (section) {
      AdminSection.summary =>
        selected ? Icons.dashboard : Icons.dashboard_outlined,
      AdminSection.users => selected ? Icons.people : Icons.people_outline,
      AdminSection.history => selected ? Icons.history : Icons.history_outlined,
    });
  }
}

String _label(AppLocalizations strings, AdminSection section) {
  return switch (section) {
    AdminSection.summary => strings.adminSectionSummary,
    AdminSection.users => strings.adminSectionUsers,
    AdminSection.history => strings.adminSectionHistory,
  };
}
