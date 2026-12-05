import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/can.dart';
import '../../../core/auth/route_permissions.dart';
import '../../../core/money/money_format.dart';
import '../../../core/widgets/branch_chips.dart';
import '../../../core/widgets/error_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/domain/me.dart';
import '../../settings/data/settings_repository.dart';
import '../../settings/domain/app_settings.dart';
import '../data/orders_repository.dart';
import '../domain/order.dart';
import 'order_widgets.dart';
import '../../home/presentation/app_shell.dart';

/// Semantic colours of the live operations dashboard: waiting is blue, washing (and its quality
/// check) orange, ready green and delayed red.
const _waiting = Color(0xFF3B82F6);
const _washing = Color(0xFFF59E0B);
const _ready = Color(0xFF22C55E);
const _delayed = Color(0xFFEF4444);

/// The dark navy / gold palette of the dashboard cards (kept explicit for a premium SaaS look).
const _navyDeep = Color(0xFF0E1B30);
const _navyCard = Color(0xFF13243F);
const _gold = Color(0xFFC9A24B);

Color _statusColor(OrderStatus status) => switch (status) {
  OrderStatus.waiting => _waiting,
  OrderStatus.inProgress => _washing,
  OrderStatus.ready || OrderStatus.delivered => _ready,
  OrderStatus.cancelled => _delayed,
};

/// The elapsed time is green for the first half of the car's delay limit, orange for the second half, then red.
Color _elapsedColor(int minutes, int delayMinutes) {
  if (minutes >= delayMinutes) return _delayed;
  if (minutes * 2 >= delayMinutes) return _washing;
  return _ready;
}

IconData _actionIcon(OrderStatus next) => switch (next) {
  OrderStatus.inProgress => Icons.play_circle_outline,
  OrderStatus.ready => Icons.check_circle_outline,
  OrderStatus.delivered => Icons.handshake_outlined,
  _ => Icons.arrow_forward,
};

/// How many car boxes fit across the screen at [width]: one on a phone, up to four on a wide
/// desktop. Each box keeps roughly 360px or more so its plate, service and buttons stay legible.
int _columnsForWidth(double width) {
  if (width >= 1520) return 4;
  if (width >= 1140) return 3;
  if (width >= 760) return 2;
  return 1;
}

/// The live queue as an operations dashboard: a summary strip up top, then the cars of the chosen
/// stage. Refreshes on its own every few seconds so several devices stay in step.
class QueueScreen extends ConsumerStatefulWidget {
  const QueueScreen({super.key});

  /// How often the queue is fetched again while it is open; to be replaced by real-time updates (Reverb).
  static const refreshEvery = Duration(seconds: 5);

  @override
  ConsumerState<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends ConsumerState<QueueScreen> {
  String? _branchId;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(QueueScreen.refreshEvery, (_) => _reload());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _reload() {
    final branchId = _branchId;
    if (branchId == null || !mounted) {
      return;
    }
    ref.invalidate(branchOrdersProvider((branchId: branchId, scope: QueueScope.active)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final branches = ref.watch(sessionProvider).value?.branches ?? const <BranchSummary>[];
    final branch = branches.where((b) => b.id == _branchId).firstOrNull ?? branches.firstOrNull;
    _branchId = branch?.id;

    if (branch == null) {
      return Scaffold(
        appBar: AppBar(leading: const ShellMenuButton(), title: Text(l10n.queueTitle)),
        body: Center(child: Text(l10n.noBranchAssigned)),
      );
    }

    final active = ref.watch(branchOrdersProvider((branchId: branch.id, scope: QueueScope.active)));
    final orders = active.value ?? const <Order>[];

    final waitingList = orders.where((o) => o.status == OrderStatus.waiting).toList();
    final inProgress = orders.where((o) => o.status == OrderStatus.inProgress).toList();
    final readyList = orders.where((o) => o.status == OrderStatus.ready).toList();

    Widget activeList(List<Order> shown) => _OrderList(
      orders: active.hasValue ? shown : null,
      error: active.hasValue ? null : active.error,
      onReload: _reload,
    );

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          leading: const ShellMenuButton(),
          title: Text(l10n.queueTitle),
          actions: [
            IconButton(
              tooltip: l10n.queueTodayTitle,
              icon: const Icon(Icons.history),
              onPressed: () async {
                await context.push('/queue/today?branch=${branch.id}');
                _reload();
              },
            ),
          ],
        ),
        floatingActionButton: Can(
          anyOf: const [Permissions.ordersCreate],
          child: FloatingActionButton.extended(
            onPressed: () async {
              await context.push('/queue/new?branch=${branch.id}');
              _reload();
            },
            icon: const Icon(Icons.add),
            label: Text(l10n.checkIn),
          ),
        ),
        body: Column(
          children: [
            if (branches.length >= 2)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: BranchChips(
                  selected: branch.id,
                  includeAll: false,
                  onChanged: (id) => setState(() => _branchId = id),
                ),
              ),
            _StatusBar(
              items: [
                _StatusItem('${l10n.queueTabWaiting} (${waitingList.length})', _waiting),
                _StatusItem('${l10n.queueTabWashing} (${inProgress.length})', _washing),
                _StatusItem('${l10n.statusReady} (${readyList.length})', _ready),
              ],
            ),
            Expanded(
              child: TabBarView(children: [activeList(waitingList), activeList(inProgress), activeList(readyList)]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Every car checked in today at a branch, handed over and cancelled ones included, newest first: where a
/// finished order is found again to refund it, see its invoice or thank the customer. Opened from the queue's
/// bar and from the home screen's cars-today figure.
class QueueTodayScreen extends ConsumerStatefulWidget {
  const QueueTodayScreen({super.key, this.branchId});

  /// The branch first shown; null for the user's first branch.
  final String? branchId;

  @override
  ConsumerState<QueueTodayScreen> createState() => _QueueTodayScreenState();
}

class _QueueTodayScreenState extends ConsumerState<QueueTodayScreen> {
  late String? _branchId = widget.branchId;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(QueueScreen.refreshEvery, (_) => _reload());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _reload() {
    final branchId = _branchId;
    if (branchId != null && mounted) {
      ref.invalidate(branchOrdersProvider((branchId: branchId, scope: QueueScope.today)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final branches = ref.watch(sessionProvider).value?.branches ?? const <BranchSummary>[];
    final branch = branches.where((b) => b.id == _branchId).firstOrNull ?? branches.firstOrNull;
    _branchId = branch?.id;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.queueTodayTitle)),
      body: branch == null
          ? Center(child: Text(l10n.noBranchAssigned))
          : Column(
              children: [
                if (branches.length >= 2)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: BranchChips(
                      selected: branch.id,
                      includeAll: false,
                      onChanged: (id) => setState(() => _branchId = id),
                    ),
                  ),
                Expanded(
                  child: _TodayList(branchId: branch.id, onReload: _reload),
                ),
              ],
            ),
    );
  }
}

/// One status pill in the workflow tracker (label + count + optional status colour dot).
class _StatusItem {
  const _StatusItem(this.label, [this.color]);

  final String label;
  final Color? color;
}

/// The workflow status tracker: a horizontal row of pill cards, the active one highlighted in gold.
class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.items});

  final List<_StatusItem> items;

  @override
  Widget build(BuildContext context) {
    final controller = DefaultTabController.of(context);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: _WorkflowPill(
                        item: items[i],
                        selected: controller.index == i,
                        onTap: () => controller.animateTo(i),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A single workflow pill: the selected tab gets a gold outline while all tabs keep the navy surface.
class _WorkflowPill extends StatelessWidget {
  const _WorkflowPill({required this.item, required this.selected, required this.onTap});

  final _StatusItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeInOutCubic,
      decoration: BoxDecoration(
        color: _navyCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: selected ? _gold : Colors.white.withValues(alpha: 0.14), width: selected ? 2 : 1.2),
        boxShadow: selected
            ? [BoxShadow(color: _gold.withValues(alpha: 0.24), blurRadius: 8, offset: const Offset(0, 3))]
            : const [],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          splashColor: _navyDeep.withValues(alpha: 0.25),
          highlightColor: _navyDeep.withValues(alpha: 0.08),
          hoverColor: _gold.withValues(alpha: 0.12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (item.color != null) ...[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: item.color),
                  ),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : Colors.white.withValues(alpha: 0.85),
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

class _TodayList extends ConsumerWidget {
  const _TodayList({required this.branchId, required this.onReload});

  final String branchId;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(branchOrdersProvider((branchId: branchId, scope: QueueScope.today)));

    return _OrderList(
      orders: today.value,
      error: today.hasValue ? null : today.error,
      onReload: onReload,
      showStatus: true,
    );
  }
}

class _OrderList extends StatelessWidget {
  const _OrderList({required this.orders, required this.error, required this.onReload, this.showStatus = false});

  /// Null while loading for the first time.
  final List<Order>? orders;
  final Object? error;
  final VoidCallback onReload;

  /// On the "today" tab the status is shown instead of the next-step button.
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      return ErrorView(error: error!, onRetry: onReload);
    }

    final orders = this.orders;
    if (orders == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () async => onReload(),
      child: orders.isEmpty
          ? ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(48),
                  child: Text(AppLocalizations.of(context).queueEmpty, textAlign: TextAlign.center),
                ),
              ],
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final columns = _columnsForWidth(constraints.maxWidth);
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
                  physics: const AlwaysScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: 260,
                  ),
                  itemCount: orders.length,
                  itemBuilder: (context, index) =>
                      _OrderCard(order: orders[index], onChanged: onReload, showStatus: showStatus),
                );
              },
            ),
    );
  }
}

class _OrderCard extends ConsumerStatefulWidget {
  const _OrderCard({required this.order, required this.onChanged, required this.showStatus});

  final Order order;
  final VoidCallback onChanged;
  final bool showStatus;

  @override
  ConsumerState<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends ConsumerState<_OrderCard> {
  bool _moving = false;

  Future<void> _move(OrderStatus next) async {
    setState(() => _moving = true);
    final moved = await moveOrder(context, ref, widget.order, next);
    if (mounted) {
      setState(() => _moving = false);
    }
    if (moved != null) {
      widget.onChanged();
    }
  }

  Future<void> _moveBay() async {
    setState(() => _moving = true);
    final moved = await moveToNextBay(context, ref, widget.order);
    if (mounted) {
      setState(() => _moving = false);
    }
    if (moved != null) {
      widget.onChanged();
    }
  }

  Future<void> _openDetails() async {
    await context.push('/queue/${widget.order.id}');
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final money = ref.watch(moneyFormatProvider);
    final order = widget.order;
    final customer = order.customer;
    final minutes = minutesSince(order.stageStartedAt);
    final delayMinutes = order.delayLimit(
      ref.watch(settingsProvider).value?.queueDelayMinutes ?? AppSettings.defaultQueueDelayMinutes,
    );
    final isDelayed = !widget.showStatus && minutes >= delayMinutes;
    final canPay = ref.watch(sessionProvider).value?.can(Permissions.posCheckout) ?? false;

    String? primaryLabel;
    IconData? primaryIcon;
    VoidCallback? primaryAction;
    if (!widget.showStatus) {
      if (order.nextBay case final nextBay? when canMoveTo(ref, OrderStatus.inProgress)) {
        // The rest of the work comes first; finishing the car stays available on its own page.
        primaryLabel = l10n.moveToBayFor(nextBay.categoryName);
        primaryIcon = Icons.swap_horiz;
        primaryAction = _moving ? null : _moveBay;
      } else if (order.status == OrderStatus.ready && !order.isPaid && canPay) {
        primaryLabel = l10n.payAndDeliver;
        primaryIcon = Icons.payments_outlined;
        primaryAction = () async {
          await context.push('/checkout/${order.id}');
          widget.onChanged();
        };
      } else {
        final next = order.nextStep;
        if (next != null && canMoveTo(ref, next)) {
          primaryLabel = actionLabel(l10n, order.status, next);
          primaryIcon = _actionIcon(next);
          primaryAction = _moving ? null : () => _move(next);
        }
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: _navyCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDelayed ? _delayed : Colors.white.withValues(alpha: 0.2),
          width: isDelayed ? 1.5 : 1,
        ),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 14, offset: const Offset(0, 6))],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: _openDetails,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _InfoRow(
                      icon: Icons.directions_car_filled,
                      text: order.plateNumber,
                      prominent: true,
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _ElapsedBadge(text: l10n.elapsedMinutes(minutes), color: _elapsedColor(minutes, delayMinutes)),
                ],
              ),
              const SizedBox(height: 6),
              _InfoRow(
                icon: Icons.person_outline,
                text: customer == null ? l10n.walkIn : (customer.name ?? customer.phone),
              ),
              const SizedBox(height: 6),
              _InfoRow(icon: Icons.local_car_wash_outlined, text: order.servicesSummary, muted: true),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _InfoRow(icon: Icons.account_balance_wallet_outlined, text: money.format(order.subtotal)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _InfoRow(icon: Icons.garage_outlined, text: order.bay?.name ?? '—'),
                  ),
                ],
              ),
              const Spacer(),
              const SizedBox(height: 12),
              // A small tag right above the action, as wide as its words.
              if (isDelayed) ...[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _delayed.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _delayed.withValues(alpha: 0.5)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.warning_amber_rounded, size: 16, color: _delayed),
                        const SizedBox(width: 6),
                        Text(
                          l10n.queueDelayed,
                          style: const TextStyle(color: _delayed, fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              primaryLabel != null
                  ? FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _gold,
                        foregroundColor: _navyDeep,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                      onPressed: primaryAction,
                      icon: Icon(primaryIcon),
                      label: Text(primaryLabel),
                    )
                  : Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _StatusPill(status: order.status),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A coloured status pill for a queue card.
class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(20)),
      child: Text(
        statusLabel(l10n, status),
        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}

/// An icon + text line on a queue card (customer, service).
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.text,
    this.muted = false,
    this.prominent = false,
    this.textDirection,
  });

  final IconData icon;
  final String text;
  final bool muted;
  final bool prominent;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    final color = muted ? Colors.white60 : Colors.white;

    return Row(
      children: [
        Icon(icon, size: prominent ? 20 : 18, color: muted ? Colors.white60 : Colors.white),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            textDirection: textDirection,
            textAlign: textDirection == TextDirection.ltr ? TextAlign.end : TextAlign.start,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: prominent ? 21 : 14,
              fontWeight: prominent ? FontWeight.w800 : FontWeight.w500,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _ElapsedBadge extends StatelessWidget {
  const _ElapsedBadge({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(10)),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.schedule_outlined, size: 22, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                text,
                textDirection: Directionality.of(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: color, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
