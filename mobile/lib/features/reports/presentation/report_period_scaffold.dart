import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/branch_chips.dart';
import '../../../core/widgets/error_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../expenses/domain/expense.dart';
import '../data/reports_repository.dart';

/// The quick periods offered above a report.
enum _Period { thisMonth, lastMonth, thisYear, custom }

/// A report over a period opened from the reports screen: the branch and the period up top (this month by
/// default), and [builder] given the chosen ones.
class ReportPeriodScaffold extends StatefulWidget {
  const ReportPeriodScaffold({super.key, required this.title, required this.builder});

  final String title;
  final Widget Function(ReportPeriod period) builder;

  @override
  State<ReportPeriodScaffold> createState() => _ReportPeriodScaffoldState();
}

class _ReportPeriodScaffoldState extends State<ReportPeriodScaffold> {
  /// Null for every branch.
  String? _branchId;
  _Period _period = _Period.thisMonth;
  late DateTimeRange _range = _rangeFor(_Period.thisMonth);

  DateTimeRange _rangeFor(_Period period) {
    final today = DateUtils.dateOnly(DateTime.now());
    return switch (period) {
      _Period.thisMonth => DateTimeRange(start: DateTime(today.year, today.month), end: today),
      _Period.lastMonth => DateTimeRange(
        start: DateTime(today.year, today.month - 1),
        end: DateTime(today.year, today.month, 0),
      ),
      _Period.thisYear => DateTimeRange(start: DateTime(today.year), end: today),
      _Period.custom => _range,
    };
  }

  Future<void> _choose(_Period period) async {
    if (period != _Period.custom) {
      setState(() {
        _period = period;
        _range = _rangeFor(period);
      });
      return;
    }

    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _range,
      firstDate: DateTime(2024),
      lastDate: DateUtils.dateOnly(DateTime.now()),
    );
    if (picked != null) {
      setState(() {
        _period = _Period.custom;
        _range = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = MaterialLocalizations.of(context).formatMediumDate;

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          BranchChips(selected: _branchId, onChanged: (id) => setState(() => _branchId = id)),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                for (final (option, label) in [
                  (_Period.thisMonth, l10n.thisMonth),
                  (_Period.lastMonth, l10n.lastMonth),
                  (_Period.thisYear, l10n.thisYear),
                  (_Period.custom, l10n.customPeriod),
                ])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: _period == option,
                      onSelected: (_) => _choose(option),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('${date(_range.start)} – ${date(_range.end)}', style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(child: widget.builder((branchId: _branchId, from: apiDate(_range.start), to: apiDate(_range.end)))),
        ],
      ),
    );
  }
}

/// A report once loaded, with pull to refresh, a spinner while loading and a retry on failure.
class LoadedReport<T> extends ConsumerWidget {
  const LoadedReport({super.key, required this.provider, required this.builder});

  final FutureProvider<T> provider;
  final Widget Function(T report) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () => ref.refresh(provider.future),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          switch (ref.watch(provider)) {
            AsyncData(:final value) => builder(value),
            AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
            _ => const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            ),
          },
        ],
      ),
    );
  }
}

/// A titled card of rows, for lists richer than label and value.
class ReportCard extends StatelessWidget {
  const ReportCard({super.key, required this.title, required this.children, this.note});

  final String title;
  final List<Widget> children;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(title, style: theme.textTheme.titleMedium),
          ),
          ...children,
          if (note != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Text(note!, style: theme.textTheme.bodySmall),
            ),
        ],
      ),
    );
  }
}

/// A big figure with its label, for the headline numbers at the top of a report.
class ReportFigure extends StatelessWidget {
  const ReportFigure({super.key, required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, color: color),
              ),
            ),
            Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

/// Headline figures two to a row.
class ReportFigures extends StatelessWidget {
  const ReportFigures({super.key, required this.figures});

  final List<ReportFigure> figures;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final perRow = constraints.maxWidth >= 700 ? 4 : 2;
        final width = (constraints.maxWidth - 12 * (perRow - 1)) / perRow;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [for (final figure in figures) SizedBox(width: width, child: figure)],
        );
      },
    );
  }
}
