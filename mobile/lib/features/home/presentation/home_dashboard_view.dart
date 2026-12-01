import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/money/money_format.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../appointments/application/booking_alerts.dart';
import '../domain/home_dashboard.dart';
import 'home_sections.dart';

/// The stage colours of the queue: waiting blue, washing amber, ready green, delayed red.
const _waiting = Color(0xFF3B82F6);
const _washing = Color(0xFFF59E0B);
const _ready = Color(0xFF22C55E);
const _delayed = Color(0xFFEF4444);

/// The summary's parts in order of importance: the wash right now, today's figures, what needs attention, and
/// the last week's sales. Parts the user may not see are left out.
class HomeDashboardView extends StatelessWidget {
  const HomeDashboardView({super.key, required this.dashboard, this.branchId});

  final HomeDashboard dashboard;

  /// The branch summarised; null for every branch the user works in.
  final String? branchId;

  @override
  Widget build(BuildContext context) {
    final operations = dashboard.operations;
    final sales = dashboard.sales;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (operations != null) _OperationsCard(operations: operations),
        _TodayFigures(dashboard: dashboard, branchId: branchId),
        if (dashboard.needsAttention) _AttentionCard(dashboard: dashboard),
        if (sales != null) _SalesWeekCard(sales: sales),
      ].expand((child) => [child, const SizedBox(height: 16)]).toList(),
    );
  }
}

/// A heading in gold with its icon, as on the side menu.
class _Heading extends StatelessWidget {
  const _Heading({required this.icon, required this.text, this.trailing});

  final IconData icon;
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gold = theme.colorScheme.tertiary;

    return Row(
      children: [
        Icon(icon, size: 20, color: gold),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.titleSmall?.copyWith(color: gold, fontWeight: FontWeight.w700),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// How many cars are in the wash, split by stage, and how many are past the owner's delay limit. A summary
/// only: the cars themselves are on the queue, which the delayed row opens.
class _OperationsCard extends StatelessWidget {
  const _OperationsCard({required this.operations});

  final Operations operations;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final stages = [
      (count: operations.waiting, label: l10n.queueTabWaiting, icon: Icons.schedule_outlined, color: _waiting),
      (count: operations.inProgress, label: l10n.queueTabWashing, icon: Icons.water_drop_outlined, color: _washing),
      (count: operations.ready, label: l10n.statusReady, icon: Icons.check_circle_outline, color: _ready),
    ];

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Heading(icon: Icons.bar_chart_rounded, text: l10n.dashboardOperationsTitle),
            const SizedBox(height: 12),
            if (operations.total == 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(l10n.dashboardWashEmpty, style: theme.textTheme.titleMedium),
              )
            else ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${operations.total}',
                    style: theme.textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w700, height: 1),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      l10n.dashboardCarsInWash,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: SizedBox(
                  height: 10,
                  child: Row(
                    children: [
                      for (final stage in stages.where((stage) => stage.count > 0))
                        Expanded(
                          flex: stage.count,
                          child: Container(margin: const EdgeInsetsDirectional.only(end: 3), color: stage.color),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final (index, stage) in stages.indexed) ...[
                    if (index > 0) const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                        decoration: BoxDecoration(
                          color: stage.color.withValues(alpha: 0.12),
                          border: Border.all(color: stage.color.withValues(alpha: 0.35)),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            Icon(stage.icon, size: 22, color: stage.color),
                            Text(
                              '${stage.count}',
                              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              stage.label,
                              style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              _DelayedRow(operations: operations),
            ],
          ],
        ),
      ),
    );
  }
}

/// The loudest line on the screen when cars are delayed; a quiet all-clear otherwise.
class _DelayedRow extends StatelessWidget {
  const _DelayedRow({required this.operations});

  final Operations operations;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDelayed = operations.delayed > 0;
    final color = isDelayed ? _delayed : _ready;

    return Material(
      color: color.withValues(alpha: isDelayed ? 0.14 : 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color.withValues(alpha: isDelayed ? 0.5 : 0.25)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.push('/queue'),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                Icon(isDelayed ? Icons.warning_amber_rounded : Icons.verified_outlined, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isDelayed ? l10n.dashboardDelayed(operations.delayed) : l10n.dashboardNoneDelayed,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if (isDelayed)
                        Text(l10n.dashboardDelayedHint(operations.delayMinutes), style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Today's sales, cars, bookings and average wait, two to a row on phones.
class _TodayFigures extends ConsumerWidget {
  const _TodayFigures({required this.dashboard, required this.branchId});

  final HomeDashboard dashboard;

  /// The branch summarised; null for every branch the user works in.
  final String? branchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final money = ref.watch(moneyFormatProvider);
    final upColor = Theme.of(context).brightness == Brightness.dark ? const Color(0xFF6FD3A1) : const Color(0xFF1E7A4F);
    final downColor = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFFFB3A3)
        : const Color(0xFFA8321B);
    final weekday = DateFormat.EEEE(l10n.localeName).format(DateTime.now());
    final sales = dashboard.sales;
    final cars = dashboard.carsToday;
    final bookings = dashboard.bookings;

    final tiles = <Widget>[
      if (sales != null)
        _FigureTile(
          icon: Icons.payments_outlined,
          value: money.format(sales.today),
          label: l10n.dashboardSalesToday,
          note: switch (sales.changePercent) {
            final change? => l10n.dashboardVsLastWeek(change > 0 ? '▲ $change' : '▼ ${change.abs()}', weekday),
            null => null,
          },
          noteColor: (sales.changePercent ?? 0) >= 0 ? upColor : downColor,
          onTap: () => context.push('/reports'),
        ),
      if (cars != null)
        _FigureTile(
          icon: Icons.directions_car_outlined,
          value: '${cars.checkedIn}',
          label: l10n.dashboardCarsToday,
          note: l10n.dashboardDelivered(cars.delivered),
          onTap: () => context.push(branchId == null ? '/queue/today' : '/queue/today?branch=$branchId'),
        ),
      if (bookings != null)
        _FigureTile(
          icon: Icons.event_available_outlined,
          value: '${bookings.today}',
          label: l10n.dashboardBookingsToday,
          note: switch (bookings.nextAt) {
            final at? => l10n.dashboardNextBooking(
              MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(at)),
            ),
            null => l10n.dashboardNoMoreBookings,
          },
          onTap: () => context.push('/appointments'),
        ),
      if (cars != null)
        _FigureTile(
          icon: Icons.timer_outlined,
          value: switch (cars.averageWaitMinutes) {
            final minutes? => '$minutes ${l10n.minutesUnit}',
            null => '—',
          },
          label: l10n.dashboardAverageWait,
          note: l10n.dashboardAverageWaitHint,
        ),
    ];

    if (tiles.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final perRow = constraints.maxWidth >= 700 ? 4 : 2;
        final width = (constraints.maxWidth - 12 * (perRow - 1)) / perRow;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [for (final tile in tiles) SizedBox(width: width, child: tile)],
        );
      },
    );
  }
}

class _FigureTile extends StatelessWidget {
  const _FigureTile({
    required this.icon,
    required this.value,
    required this.label,
    this.note,
    this.noteColor,
    this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final String? note;
  final Color? noteColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: theme.colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 20, color: theme.colorScheme.onTertiaryContainer),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(value, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
              ),
              Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
              if (note != null) ...[
                const SizedBox(height: 2),
                Text(
                  note!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: noteColor ?? muted,
                    fontWeight: noteColor == null ? null : FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// What someone should act on: bookings to confirm, materials running out, drawers not counted.
class _AttentionCard extends StatelessWidget {
  const _AttentionCard({required this.dashboard});

  final HomeDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pending = dashboard.bookings?.pending ?? 0;
    final lowStock = dashboard.lowStock;
    final uncounted = dashboard.uncountedShifts ?? 0;
    final rows = [
      if (pending > 0)
        _AttentionRow(
          icon: Icons.event_available_outlined,
          color: _waiting,
          title: l10n.dashboardPendingBookings(pending),
          subtitle: l10n.dashboardPendingBookingsHint,
          path: '/appointments',
        ),
      if (lowStock != null && lowStock.count > 0)
        _AttentionRow(
          icon: Icons.inventory_2_outlined,
          color: _delayed,
          title: l10n.dashboardLowStock(lowStock.count),
          subtitle: lowStock.names.join(l10n.listSeparator),
          path: '/inventory',
        ),
      if (uncounted > 0)
        _AttentionRow(
          icon: Icons.point_of_sale_outlined,
          color: _washing,
          title: l10n.dashboardUncountedShifts(uncounted),
          subtitle: l10n.dashboardUncountedShiftsHint,
          path: '/reports',
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: _Heading(
            icon: Icons.notifications_active_outlined,
            text: l10n.dashboardAttentionTitle,
            trailing: Badge(label: Text('${rows.length}'), backgroundColor: _delayed),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (index, row) in rows.indexed) ...[if (index > 0) const Divider(height: 1), row],
            ],
          ),
        ),
      ],
    );
  }
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.path,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String path;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 64,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, size: 20, color: color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(path),
    );
  }
}

/// Seven small bars ending today, today in gold with its amount; kept short so it never outweighs the wash.
class _SalesWeekCard extends ConsumerWidget {
  const _SalesWeekCard({required this.sales});

  final SalesSummary sales;

  static const _barsHeight = 80.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final money = ref.watch(moneyFormatProvider);
    final days = sales.lastSevenDays;
    final highest = days.fold(0, (max, day) => day.total > max ? day.total : max);
    final total = days.fold(0, (sum, day) => sum + day.total);
    final weekday = DateFormat.E(l10n.localeName);
    final muted = theme.colorScheme.onSurfaceVariant;
    final restColor = theme.brightness == Brightness.dark ? const Color(0xFF33507D) : const Color(0xFFC3CDDD);

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.push('/reports'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Heading(
                icon: Icons.insights_outlined,
                text: l10n.dashboardSalesWeek,
                trailing: Text(money.format(total), style: theme.textTheme.labelLarge?.copyWith(color: muted)),
              ),
              const SizedBox(height: 12),
              Semantics(
                label: '${l10n.dashboardToday}: ${money.format(sales.today)}',
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final (index, day) in days.indexed)
                      Expanded(
                        child: _DayBar(
                          height: highest == 0 ? 4 : 4 + (_barsHeight - 4) * day.total / highest,
                          isToday: index == days.length - 1,
                          label: index == days.length - 1 ? l10n.dashboardToday : weekday.format(day.date),
                          amount: index == days.length - 1 ? money.formatNumber(day.total) : null,
                          restColor: restColor,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.height,
    required this.isToday,
    required this.label,
    required this.amount,
    required this.restColor,
  });

  final double height;
  final bool isToday;
  final String label;
  final String? amount;
  final Color restColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gold = theme.colorScheme.tertiary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (amount != null)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                amount!,
                style: theme.textTheme.labelSmall?.copyWith(color: gold, fontWeight: FontWeight.w700),
              ),
            ),
          const SizedBox(height: 4),
          Container(
            height: height,
            constraints: const BoxConstraints(maxWidth: 28),
            decoration: BoxDecoration(
              gradient: isToday
                  ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppTheme.lightGold, AppTheme.gold],
                    )
                  : null,
              color: isToday ? null : restColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(6), bottom: Radius.circular(2)),
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isToday ? gold : theme.colorScheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w700 : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The daily sections as large buttons along the bottom, within thumb reach: the queue first in gold, the rest
/// in navy, with the bookings awaiting confirmation on the bookings button.
class QuickActionsBar extends ConsumerWidget {
  const QuickActionsBar({super.key, required this.sections});

  final List<HomeSection> sections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final pendingBookings = ref.watch(pendingBookingsCountProvider);

    return Semantics(
      container: true,
      label: l10n.dashboardQuickActions,
      child: Material(
        color: isDark ? theme.colorScheme.surfaceContainerLow : Colors.white,
        elevation: 8,
        shadowColor: Colors.black26,
        shape: Border(
          top: BorderSide(color: AppTheme.gold.withValues(alpha: isDark ? 0.35 : 0.45)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: [
                for (final (index, section) in sections.indexed) ...[
                  if (index > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _QuickAction(
                      section: section,
                      isPrimary: index == 0,
                      badge: section.path == '/appointments' && pendingBookings > 0 ? pendingBookings : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.section, required this.isPrimary, this.badge});

  final HomeSection section;
  final bool isPrimary;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final navy = theme.brightness == Brightness.dark ? theme.colorScheme.surfaceContainerHighest : AppTheme.navy;
    final foreground = isPrimary ? AppTheme.deepNavy : Colors.white;

    return SizedBox(
      height: 72,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isPrimary
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppTheme.lightGold, AppTheme.gold],
                )
              : null,
          color: isPrimary ? null : navy,
          borderRadius: BorderRadius.circular(16),
          border: isPrimary ? null : Border.all(color: AppTheme.lightGold.withValues(alpha: 0.4)),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => context.push(section.path),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Badge(
                  isLabelVisible: badge != null,
                  label: Text('${badge ?? ''}'),
                  child: Icon(section.icon, size: 26, color: isPrimary ? AppTheme.deepNavy : AppTheme.lightGold),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      section.title,
                      style: theme.textTheme.labelLarge?.copyWith(color: foreground, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
