import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/route_permissions.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/session_controller.dart';
import '../../home/presentation/app_shell.dart';
import '../../home/presentation/home_sections.dart';

/// The reports in one place, each shown only to those who may open it: today, profit and cash, the drawers
/// and discounts, how the wash ran, the customers, and the materials used.
List<HomeSection> reportSections(AppLocalizations l10n) => [
  (path: '/reports/daily', icon: Icons.today_outlined, title: l10n.dailySalesTitle, subtitle: l10n.dailySalesSubtitle),
  (
    path: '/finance',
    icon: Icons.query_stats_outlined,
    title: l10n.financialReportsTitle,
    subtitle: l10n.financialReportsSubtitle,
  ),
  (
    path: '/reports/cash',
    icon: Icons.point_of_sale_outlined,
    title: l10n.cashControlTitle,
    subtitle: l10n.cashControlHint,
  ),
  (
    path: '/reports/operations',
    icon: Icons.timer_outlined,
    title: l10n.operationsReportTitle,
    subtitle: l10n.operationsReportHint,
  ),
  (
    path: '/reports/customers',
    icon: Icons.groups_outlined,
    title: l10n.customersReportTitle,
    subtitle: l10n.customersReportHint,
  ),
  (path: '/inventory', icon: Icons.inventory_2_outlined, title: l10n.inventoryTitle, subtitle: l10n.materialsUsageHint),
];

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(sessionProvider).value;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reports = me == null
        ? const <HomeSection>[]
        : openable(
            reportSections(l10n),
            me,
          ).where((report) => report.path != '/reports/customers' || me.can(Permissions.customersView)).toList();

    return Scaffold(
      appBar: AppBar(leading: const ShellMenuButton(), title: Text(l10n.reportsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final report in reports)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                minTileHeight: 72,
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(report.icon, color: theme.colorScheme.onTertiaryContainer),
                ),
                title: Text(report.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(report.subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(report.path),
              ),
            ),
        ],
      ),
    );
  }
}
