/// One staff member's share of the discounts or refunds: how many and how much (minor units).
typedef StaffTotal = ({String name, int count, int amount});

List<StaffTotal> _staffTotals(Object? json) => [
  for (final row in json as List)
    (name: (row as Map<String, dynamic>)['name'] as String, count: row['count'] as int, amount: row['amount'] as int),
];

DateTime _at(Object? json) => DateTime.parse(json as String).toLocal();

/// Whether the money is sound over a period, from `/reports/cash-control`.
class CashControl {
  const CashControl({required this.drawers, required this.discounts, required this.refunds});

  factory CashControl.fromJson(Map<String, dynamic> json) => CashControl(
    drawers: Drawers.fromJson(json['drawers'] as Map<String, dynamic>),
    discounts: Discounts.fromJson(json['discounts'] as Map<String, dynamic>),
    refunds: Refunds.fromJson(json['refunds'] as Map<String, dynamic>),
  );

  final Drawers drawers;
  final Discounts discounts;
  final Refunds refunds;
}

/// The shifts closed in the period: how many were counted, the cash missing ([short]) and over ([over]), and
/// the shifts that did not match or were never counted.
class Drawers {
  const Drawers({
    required this.closed,
    required this.counted,
    required this.uncounted,
    required this.short,
    required this.over,
    required this.shifts,
  });

  factory Drawers.fromJson(Map<String, dynamic> json) => Drawers(
    closed: json['closed'] as int,
    counted: json['counted'] as int,
    uncounted: json['uncounted'] as int,
    short: json['short'] as int,
    over: json['over'] as int,
    shifts: [for (final shift in json['shifts'] as List) DrawerShift.fromJson(shift as Map<String, dynamic>)],
  );

  final int closed;
  final int counted;
  final int uncounted;
  final int short;
  final int over;
  final List<DrawerShift> shifts;
}

class DrawerShift {
  const DrawerShift({
    required this.branchName,
    required this.openedBy,
    required this.closedAt,
    required this.expectedCash,
    required this.countedCash,
    required this.variance,
    required this.note,
  });

  factory DrawerShift.fromJson(Map<String, dynamic> json) => DrawerShift(
    branchName: json['branch_name'] as String,
    openedBy: json['opened_by'] as String,
    closedAt: _at(json['closed_at']),
    expectedCash: json['expected_cash'] as int?,
    countedCash: json['counted_cash'] as int?,
    variance: json['variance'] as int?,
    note: json['note'] as String?,
  );

  final String branchName;
  final String openedBy;
  final DateTime closedAt;
  final int? expectedCash;

  /// Null while nobody has counted the drawer.
  final int? countedCash;

  /// Counted less expected: below zero is cash missing.
  final int? variance;
  final String? note;

  bool get isCounted => countedCash != null;
}

class Discounts {
  const Discounts({required this.count, required this.total, required this.byUser, required this.largest});

  factory Discounts.fromJson(Map<String, dynamic> json) => Discounts(
    count: json['count'] as int,
    total: json['total'] as int,
    byUser: _staffTotals(json['by_user']),
    largest: [
      for (final row in json['largest'] as List)
        (
          at: _at((row as Map<String, dynamic>)['at']),
          by: row['by'] as String,
          amount: row['amount'] as int,
          before: row['before'] as int,
          reason: row['reason'] as String?,
          customer: row['customer'] as String?,
        ),
    ],
  );

  final int count;
  final int total;
  final List<StaffTotal> byUser;
  final List<({DateTime at, String by, int amount, int before, String? reason, String? customer})> largest;
}

class Refunds {
  const Refunds({required this.count, required this.total, required this.byUser, required this.largest});

  factory Refunds.fromJson(Map<String, dynamic> json) => Refunds(
    count: json['count'] as int,
    total: json['total'] as int,
    byUser: _staffTotals(json['by_user']),
    largest: [
      for (final row in json['largest'] as List)
        (
          at: _at((row as Map<String, dynamic>)['at']),
          by: row['by'] as String,
          amount: row['amount'] as int,
          reason: row['reason'] as String,
        ),
    ],
  );

  final int count;
  final int total;
  final List<StaffTotal> byUser;
  final List<({DateTime at, String by, int amount, String reason})> largest;
}

/// How the wash ran over a period, from `/reports/operations`. Minutes are null when no car went through
/// that stage.
class OperationsReport {
  const OperationsReport({
    required this.checkedIn,
    required this.delivered,
    required this.cancelled,
    required this.inQueue,
    required this.waitingMinutes,
    required this.washingMinutes,
    required this.pickupMinutes,
    required this.totalMinutes,
    required this.delayed,
    required this.delayedBps,
    required this.delayMinutes,
  });

  factory OperationsReport.fromJson(Map<String, dynamic> json) {
    final cars = json['cars'] as Map<String, dynamic>;
    final minutes = json['average_minutes'] as Map<String, dynamic>;
    return OperationsReport(
      checkedIn: cars['checked_in'] as int,
      delivered: cars['delivered'] as int,
      cancelled: cars['cancelled'] as int,
      inQueue: cars['in_queue'] as int,
      waitingMinutes: minutes['waiting'] as int?,
      washingMinutes: minutes['washing'] as int?,
      pickupMinutes: minutes['pickup'] as int?,
      totalMinutes: minutes['total'] as int?,
      delayed: json['delayed'] as int,
      delayedBps: json['delayed_bps'] as int?,
      delayMinutes: json['delay_minutes'] as int,
    );
  }

  final int checkedIn;
  final int delivered;
  final int cancelled;
  final int inQueue;
  final int? waitingMinutes;
  final int? washingMinutes;
  final int? pickupMinutes;
  final int? totalMinutes;

  /// Handed-over cars that stayed in some stage past [delayMinutes]; [delayedBps] of all handed over.
  final int delayed;
  final int? delayedBps;
  final int delayMinutes;

  bool get isEmpty => checkedIn == 0;
}

/// Who came over a period, from `/reports/customers`.
class CustomersReport {
  const CustomersReport({
    required this.visited,
    required this.newCustomers,
    required this.returning,
    required this.visits,
    required this.withoutCustomer,
    required this.top,
    required this.lapsedDays,
    required this.lapsed,
  });

  factory CustomersReport.fromJson(Map<String, dynamic> json) {
    final customers = json['customers'] as Map<String, dynamic>;
    return CustomersReport(
      visited: customers['visited'] as int,
      newCustomers: customers['new'] as int,
      returning: customers['returning'] as int,
      visits: customers['visits'] as int,
      withoutCustomer: customers['without_customer'] as int,
      top: [
        for (final row in json['top'] as List)
          (
            name: (row as Map<String, dynamic>)['name'] as String?,
            phone: row['phone'] as String,
            visits: row['visits'] as int,
            spent: row['spent'] as int,
          ),
      ],
      lapsedDays: json['lapsed_days'] as int,
      lapsed: [
        for (final row in json['lapsed'] as List)
          (
            name: (row as Map<String, dynamic>)['name'] as String?,
            phone: row['phone'] as String,
            visits: row['visits'] as int,
            lastVisitAt: _at(row['last_visit_at']),
          ),
      ],
    );
  }

  final int visited;
  final int newCustomers;
  final int returning;
  final int visits;

  /// Cars checked in without a customer (no phone taken).
  final int withoutCustomer;
  final List<({String? name, String phone, int visits, int spent})> top;
  final int lapsedDays;

  /// Customers who have not come back for [lapsedDays], most recent first.
  final List<({String? name, String phone, int visits, DateTime lastVisitAt})> lapsed;
}
