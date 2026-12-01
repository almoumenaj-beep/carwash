import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/money/money_format.dart';
import '../../../core/money/percent_format.dart';
import '../../../core/whatsapp/open_whatsapp.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/session_controller.dart';
import '../../settings/data/settings_repository.dart';
import '../../settings/domain/message_templates.dart';
import '../data/reports_repository.dart';
import '../domain/management_reports.dart';
import 'report_period_scaffold.dart';

const _shortColor = Color(0xFFD64545);
const _overColor = Color(0xFF1E7A4F);

/// Whether the money is sound: drawers counted short or over (or never counted), and the discounts and
/// refunds given, by whom and why.
class CashControlScreen extends StatelessWidget {
  const CashControlScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ReportPeriodScaffold(
      title: AppLocalizations.of(context).cashControlTitle,
      builder: (period) => LoadedReport(
        provider: cashControlProvider(period),
        builder: (report) => _CashControlView(report: report),
      ),
    );
  }
}

class _CashControlView extends ConsumerWidget {
  const _CashControlView({required this.report});

  final CashControl report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final money = ref.watch(moneyFormatProvider);
    final date = MaterialLocalizations.of(context).formatMediumDate;
    final drawers = report.drawers;
    final discounts = report.discounts;
    final refunds = report.refunds;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportFigures(
          figures: [
            ReportFigure(
              label: l10n.cashShort,
              value: money.format(drawers.short),
              color: drawers.short > 0 ? _shortColor : null,
            ),
            ReportFigure(label: l10n.cashOver, value: money.format(drawers.over)),
            ReportFigure(label: l10n.discountsSection, value: money.format(discounts.total)),
            ReportFigure(label: l10n.refundsLabel, value: money.format(refunds.total)),
          ],
        ),
        ReportCard(
          title: l10n.drawersSection,
          note: l10n.drawersSummary(drawers.closed, drawers.counted),
          children: [
            if (drawers.shifts.isEmpty && drawers.closed > 0)
              ListTile(
                leading: const Icon(Icons.verified_outlined, color: _overColor),
                title: Text(l10n.drawersAllMatched),
              ),
            for (final shift in drawers.shifts)
              ListTile(
                title: Text('${shift.openedBy} · ${shift.branchName}'),
                subtitle: Text([date(shift.closedAt), ?shift.note].join(' · ')),
                trailing: shift.isCounted
                    ? Text(
                        money.format(shift.variance!),
                        style: TextStyle(
                          color: shift.variance! < 0 ? _shortColor : _overColor,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : Text(
                        l10n.notCounted,
                        style: const TextStyle(color: _shortColor, fontWeight: FontWeight.w700),
                      ),
              ),
          ],
        ),
        if (discounts.count > 0)
          ReportCard(
            title: l10n.discountsSection,
            children: [
              for (final staff in discounts.byUser)
                ListTile(
                  dense: true,
                  title: Text(staff.name),
                  subtitle: Text(l10n.timesCount(staff.count)),
                  trailing: Text(money.format(staff.amount)),
                ),
              const Divider(height: 1),
              _Subheading(l10n.largestSection),
              for (final discount in discounts.largest)
                ListTile(
                  dense: true,
                  title: Text(discount.reason ?? l10n.noReason),
                  subtitle: Text([discount.by, ?discount.customer, date(discount.at)].join(' · ')),
                  trailing: Text('${money.format(discount.amount)} / ${money.format(discount.before)}'),
                ),
            ],
          ),
        if (refunds.count > 0)
          ReportCard(
            title: l10n.refundsLabel,
            children: [
              for (final staff in refunds.byUser)
                ListTile(
                  dense: true,
                  title: Text(staff.name),
                  subtitle: Text(l10n.timesCount(staff.count)),
                  trailing: Text(money.format(staff.amount)),
                ),
              const Divider(height: 1),
              _Subheading(l10n.largestSection),
              for (final refund in refunds.largest)
                ListTile(
                  dense: true,
                  title: Text(refund.reason),
                  subtitle: Text('${refund.by} · ${date(refund.at)}'),
                  trailing: Text(money.format(refund.amount)),
                ),
            ],
          ),
      ],
    );
  }
}

class _Subheading extends StatelessWidget {
  const _Subheading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Text(text, style: Theme.of(context).textTheme.labelLarge),
    );
  }
}

/// How the wash ran: cars in and out, the average minutes in each stage with the slowest marked, and the
/// share of cars held past the owner's delay limit.
class OperationsReportScreen extends StatelessWidget {
  const OperationsReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ReportPeriodScaffold(
      title: AppLocalizations.of(context).operationsReportTitle,
      builder: (period) => LoadedReport(
        provider: operationsReportProvider(period),
        builder: (report) => _OperationsView(report: report),
      ),
    );
  }
}

class _OperationsView extends StatelessWidget {
  const _OperationsView({required this.report});

  final OperationsReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (report.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(48),
        child: Text(l10n.noCarsInPeriod, textAlign: TextAlign.center),
      );
    }

    final stages = [
      (label: l10n.stageWaiting, minutes: report.waitingMinutes),
      (label: l10n.stageWashing, minutes: report.washingMinutes),
      (label: l10n.stagePickup, minutes: report.pickupMinutes),
    ];
    final longest = stages.fold(0, (max, stage) => (stage.minutes ?? 0) > max ? stage.minutes! : max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportFigures(
          figures: [
            ReportFigure(label: l10n.opsCheckedIn, value: '${report.checkedIn}'),
            ReportFigure(label: l10n.opsDelivered, value: '${report.delivered}'),
            ReportFigure(label: l10n.opsCancelled, value: '${report.cancelled}'),
            ReportFigure(
              label: l10n.opsDelayedShare,
              value: report.delayedBps == null ? '—' : '${PercentFormat.format(report.delayedBps!)}%',
              color: (report.delayedBps ?? 0) > 0 ? _shortColor : null,
            ),
          ],
        ),
        ReportCard(
          title: l10n.stageTimesSection,
          note: '${l10n.slowestStageNote}\n${l10n.delayedNote(report.delayMinutes)}',
          children: [
            for (final stage in stages)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            stage.label,
                            style: TextStyle(
                              fontWeight: stage.minutes == longest && longest > 0 ? FontWeight.w700 : null,
                            ),
                          ),
                        ),
                        Text(
                          stage.minutes == null ? '—' : '${stage.minutes} ${l10n.minutesUnit}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        minHeight: 8,
                        value: longest == 0 ? 0 : (stage.minutes ?? 0) / longest,
                        color: stage.minutes == longest && longest > 0 ? _shortColor : theme.colorScheme.primary,
                        backgroundColor: theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ),
              ),
            ListTile(
              title: Text(l10n.stageTotal, style: const TextStyle(fontWeight: FontWeight.w700)),
              trailing: Text(
                report.totalMinutes == null ? '—' : '${report.totalMinutes} ${l10n.minutesUnit}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Who came: new and returning customers, the most frequent with what they spent, and those who have not come
/// back lately, each with a WhatsApp invite in the owner's words.
class CustomersReportScreen extends StatelessWidget {
  const CustomersReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ReportPeriodScaffold(
      title: AppLocalizations.of(context).customersReportTitle,
      builder: (period) => LoadedReport(
        provider: customersReportProvider(period),
        builder: (report) => _CustomersView(report: report),
      ),
    );
  }
}

class _CustomersView extends ConsumerWidget {
  const _CustomersView({required this.report});

  final CustomersReport report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final money = ref.watch(moneyFormatProvider);
    final date = MaterialLocalizations.of(context).formatMediumDate;

    void invite(String? name, String phone) => openWhatsApp(
      context,
      phone,
      (ref.read(settingsProvider).value?.messageTemplates ?? const MessageTemplates()).render(
        MessageTemplateKind.comeback,
        {MessageToken.name: name ?? '', MessageToken.carWash: ref.read(sessionProvider).value?.carWashName ?? ''},
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportFigures(
          figures: [
            ReportFigure(label: l10n.custVisited, value: '${report.visited}'),
            ReportFigure(label: l10n.custNew, value: '${report.newCustomers}'),
            ReportFigure(label: l10n.custReturning, value: '${report.returning}'),
            ReportFigure(label: l10n.custWithout, value: '${report.withoutCustomer}'),
          ],
        ),
        if (report.top.isNotEmpty)
          ReportCard(
            title: l10n.topCustomersSection,
            children: [
              for (final customer in report.top)
                ListTile(
                  dense: true,
                  title: Text(customer.name ?? customer.phone),
                  subtitle: Text(l10n.visitsCount(customer.visits)),
                  trailing: Text(money.format(customer.spent)),
                ),
            ],
          ),
        ReportCard(
          title: l10n.lapsedSection(report.lapsedDays),
          note: report.lapsed.isEmpty ? null : l10n.lapsedNote,
          children: [
            if (report.lapsed.isEmpty) ListTile(title: Text(l10n.noLapsed)),
            for (final customer in report.lapsed)
              ListTile(
                title: Text(customer.name ?? customer.phone),
                subtitle: Text('${l10n.lastVisit(date(customer.lastVisitAt))} · ${l10n.visitsCount(customer.visits)}'),
                trailing: IconButton(
                  tooltip: l10n.whatsAppButton,
                  icon: const Icon(Icons.chat_outlined),
                  onPressed: () => invite(customer.name, customer.phone),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
