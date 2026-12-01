import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/route_permissions.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/domain/me.dart';
import 'app_shell.dart';

/// A section of the app: where it opens, and how it is shown.
typedef HomeSection = ({String path, IconData icon, String title, String subtitle});

/// Related sections shown together under one heading.
typedef HomeGroup = ({String id, IconData icon, String title, List<HomeSection> sections});

/// The sections used every day, shown as tiles on the home screen.
List<HomeSection> dailySections(AppLocalizations l10n) => [
  (path: '/queue', icon: Icons.local_car_wash_outlined, title: l10n.queueTitle, subtitle: l10n.queueSubtitle),
  (
    path: '/appointments',
    icon: Icons.event_available_outlined,
    title: l10n.appointmentsTitle,
    subtitle: l10n.appointmentsSubtitle,
  ),
  (path: '/shift', icon: Icons.point_of_sale_outlined, title: l10n.shiftTitle, subtitle: l10n.shiftSubtitle),
  (path: '/customers', icon: Icons.people_alt_outlined, title: l10n.customersTitle, subtitle: l10n.customersSubtitle),
  (path: '/stock-issue', icon: Icons.outbox_outlined, title: l10n.issueMaterials, subtitle: l10n.stockIssueSubtitle),
];

/// The other sections, grouped by what they are about.
List<HomeGroup> sectionGroups(AppLocalizations l10n) => [
  (
    id: 'finance',
    icon: Icons.account_balance_outlined,
    title: l10n.groupFinance,
    sections: [
      (
        path: '/reports',
        icon: Icons.bar_chart_outlined,
        title: l10n.dailySalesTitle,
        subtitle: l10n.dailySalesSubtitle,
      ),
      (
        path: '/finance',
        icon: Icons.query_stats_outlined,
        title: l10n.financialReportsTitle,
        subtitle: l10n.financialReportsSubtitle,
      ),
      (
        path: '/expenses',
        icon: Icons.account_balance_wallet_outlined,
        title: l10n.expensesTitle,
        subtitle: l10n.expensesSubtitle,
      ),
    ],
  ),
  (
    id: 'resources',
    icon: Icons.inventory_2_outlined,
    title: l10n.groupResources,
    sections: [
      (
        path: '/inventory',
        icon: Icons.inventory_2_outlined,
        title: l10n.inventoryTitle,
        subtitle: l10n.inventorySubtitle,
      ),
    ],
  ),
  (
    id: 'people',
    icon: Icons.groups_outlined,
    title: l10n.groupPeople,
    sections: [
      (
        path: '/staff-affairs',
        icon: Icons.badge_outlined,
        title: l10n.staffAffairsTitle,
        subtitle: l10n.staffAffairsSubtitle,
      ),
      (path: '/staff', icon: Icons.manage_accounts_outlined, title: l10n.staffTitle, subtitle: l10n.staffSubtitle),
      (path: '/roles', icon: Icons.admin_panel_settings_outlined, title: l10n.rolesTitle, subtitle: l10n.rolesSubtitle),
    ],
  ),
  (
    id: 'setup',
    icon: Icons.settings_outlined,
    title: l10n.groupSetup,
    sections: [
      (path: '/catalog', icon: Icons.sell_outlined, title: l10n.catalogTitle, subtitle: l10n.catalogSubtitle),
      (path: '/branches', icon: Icons.store_outlined, title: l10n.branchesTitle, subtitle: l10n.branchesSubtitle),
      (path: '/offers', icon: Icons.local_offer_outlined, title: l10n.offersTitle, subtitle: l10n.offersSubtitle),
      (path: '/devices', icon: Icons.devices_other_outlined, title: l10n.devicesTitle, subtitle: l10n.devicesSubtitle),
      (path: '/settings', icon: Icons.tune_outlined, title: l10n.settingsTitle, subtitle: l10n.settingsSubtitle),
    ],
  ),
];

/// The sections [me] may open.
List<HomeSection> openable(List<HomeSection> sections, Me me) =>
    sections.where((section) => canOpen(section.path, me)).toList();

/// The home screen's bottom buttons, at most four, from the daily sections the user may open: issuing
/// materials takes the customers' place for those allowed to issue them (owner, managers, store keepers), since
/// they do it many times a day while reception and cashiers find customers when checking a car in.
List<HomeSection> quickActionsFor(List<HomeSection> openableDaily) {
  final issuesMaterials = openableDaily.any((section) => section.path == '/stock-issue');
  return openableDaily
      .where((section) => section.path != (issuesMaterials ? '/customers' : '/stock-issue'))
      .take(4)
      .toList();
}

/// The sections of one group that the user may open.
class SectionGroupScreen extends ConsumerWidget {
  const SectionGroupScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(sessionProvider).value;
    final l10n = AppLocalizations.of(context);
    final group = sectionGroups(l10n).where((group) => group.id == groupId).firstOrNull;
    final sections = me == null || group == null ? const <HomeSection>[] : openable(group.sections, me);

    return Scaffold(
      appBar: AppBar(leading: const ShellMenuButton(), title: Text(group?.title ?? '')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (final section in sections)
                  ListTile(
                    leading: Icon(section.icon),
                    title: Text(section.title),
                    subtitle: Text(section.subtitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(section.path),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
