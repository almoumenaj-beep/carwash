/// The home screen's summary, from `/dashboard`. A part the user has no permission for is null, so the home
/// screen leaves it out.
class HomeDashboard {
  const HomeDashboard({
    required this.operations,
    required this.carsToday,
    required this.sales,
    required this.bookings,
    required this.lowStock,
    required this.uncountedShifts,
  });

  factory HomeDashboard.fromJson(Map<String, dynamic> json) => HomeDashboard(
    operations: _parse(json['operations'], Operations.fromJson),
    carsToday: _parse(json['cars_today'], CarsToday.fromJson),
    sales: _parse(json['sales'], SalesSummary.fromJson),
    bookings: _parse(json['bookings'], BookingsSummary.fromJson),
    lowStock: _parse(json['low_stock'], LowStock.fromJson),
    uncountedShifts: json['uncounted_shifts'] as int?,
  );

  final Operations? operations;
  final CarsToday? carsToday;
  final SalesSummary? sales;
  final BookingsSummary? bookings;
  final LowStock? lowStock;

  /// Shifts closed on their own whose drawer nobody has counted.
  final int? uncountedShifts;

  /// Whether anything needs someone to act on it.
  bool get needsAttention => (bookings?.pending ?? 0) > 0 || (lowStock?.count ?? 0) > 0 || (uncountedShifts ?? 0) > 0;

  static T? _parse<T>(Object? json, T Function(Map<String, dynamic>) fromJson) =>
      json == null ? null : fromJson(json as Map<String, dynamic>);
}

/// The cars in the wash now, by stage; [delayed] counts those over [delayMinutes] in their stage.
class Operations {
  const Operations({
    required this.waiting,
    required this.inProgress,
    required this.ready,
    required this.total,
    required this.delayed,
    required this.delayMinutes,
  });

  factory Operations.fromJson(Map<String, dynamic> json) => Operations(
    waiting: json['waiting'] as int,
    inProgress: json['in_progress'] as int,
    ready: json['ready'] as int,
    total: json['total'] as int,
    delayed: json['delayed'] as int,
    delayMinutes: json['delay_minutes'] as int,
  );

  final int waiting;
  final int inProgress;
  final int ready;
  final int total;
  final int delayed;
  final int delayMinutes;
}

/// Today's check-ins and hand-overs, and the average minutes from joining the queue to the wash starting
/// (null until a wash has started).
class CarsToday {
  const CarsToday({required this.checkedIn, required this.delivered, required this.averageWaitMinutes});

  factory CarsToday.fromJson(Map<String, dynamic> json) => CarsToday(
    checkedIn: json['checked_in'] as int,
    delivered: json['delivered'] as int,
    averageWaitMinutes: json['average_wait_minutes'] as int?,
  );

  final int checkedIn;
  final int delivered;
  final int? averageWaitMinutes;
}

/// Sales in minor units: today, the same weekday last week, and each of the last seven days ending today.
class SalesSummary {
  const SalesSummary({required this.today, required this.sameDayLastWeek, required this.lastSevenDays});

  factory SalesSummary.fromJson(Map<String, dynamic> json) => SalesSummary(
    today: json['today'] as int,
    sameDayLastWeek: json['same_day_last_week'] as int,
    lastSevenDays: [
      for (final day in json['last_7_days'] as List)
        (date: DateTime.parse((day as Map<String, dynamic>)['date'] as String), total: day['total'] as int),
    ],
  );

  final int today;
  final int sameDayLastWeek;
  final List<({DateTime date, int total})> lastSevenDays;

  /// Today against the same weekday last week, in whole percent; null when last week had no sales.
  int? get changePercent => sameDayLastWeek == 0 ? null : ((today - sameDayLastWeek) * 100 / sameDayLastWeek).round();
}

/// Today's bookings, those from the customer page awaiting confirmation, and when the next car is due.
class BookingsSummary {
  const BookingsSummary({required this.today, required this.pending, required this.nextAt});

  factory BookingsSummary.fromJson(Map<String, dynamic> json) => BookingsSummary(
    today: json['today'] as int,
    pending: json['pending'] as int,
    nextAt: switch (json['next_at']) {
      final String at => DateTime.parse(at).toLocal(),
      _ => null,
    },
  );

  final int today;
  final int pending;
  final DateTime? nextAt;
}

/// Materials at or below their minimum: how many, and the first few by name.
class LowStock {
  const LowStock({required this.count, required this.names});

  factory LowStock.fromJson(Map<String, dynamic> json) =>
      LowStock(count: json['count'] as int, names: [for (final name in json['names'] as List) name as String]);

  final int count;
  final List<String> names;
}
