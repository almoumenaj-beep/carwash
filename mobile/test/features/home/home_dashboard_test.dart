import 'package:carwash_app/features/home/domain/home_dashboard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> summary({int pending = 0, int lowStock = 0, int uncounted = 0, int lastWeek = 2000}) => {
    'branch_id': null,
    'date': '2026-11-10',
    'operations': {'waiting': 1, 'in_progress': 1, 'ready': 1, 'total': 3, 'delayed': 2, 'delay_minutes': 30},
    'cars_today': {'checked_in': 3, 'delivered': 0, 'average_wait_minutes': 13},
    'sales': {
      'today': 2500,
      'same_day_last_week': lastWeek,
      'last_7_days': [
        {'date': '2026-11-04', 'total': 0},
        {'date': '2026-11-10', 'total': 2500},
      ],
    },
    'bookings': {'today': 2, 'pending': pending, 'next_at': '2026-11-10T12:00:00+03:00'},
    'low_stock': {
      'count': lowStock,
      'names': lowStock > 0 ? ['Shampoo'] : <String>[],
    },
    'uncounted_shifts': uncounted,
  };

  test('reads the summary with each part', () {
    final dashboard = HomeDashboard.fromJson(summary());

    expect(dashboard.operations!.delayed, 2);
    expect(dashboard.operations!.delayMinutes, 30);
    expect(dashboard.carsToday!.averageWaitMinutes, 13);
    expect(dashboard.sales!.lastSevenDays.last.total, 2500);
    expect(dashboard.bookings!.nextAt, DateTime.utc(2026, 11, 10, 9).toLocal());
  });

  test('compares today with the same day last week, or not at all when last week had no sales', () {
    expect(HomeDashboard.fromJson(summary()).sales!.changePercent, 25);
    expect(HomeDashboard.fromJson(summary(lastWeek: 5000)).sales!.changePercent, -50);
    expect(HomeDashboard.fromJson(summary(lastWeek: 0)).sales!.changePercent, isNull);
  });

  test('needs attention only when there is something to act on', () {
    expect(HomeDashboard.fromJson(summary()).needsAttention, isFalse);
    expect(HomeDashboard.fromJson(summary(pending: 1)).needsAttention, isTrue);
    expect(HomeDashboard.fromJson(summary(lowStock: 1)).needsAttention, isTrue);
    expect(HomeDashboard.fromJson(summary(uncounted: 1)).needsAttention, isTrue);
  });

  test('leaves out the parts the user may not see', () {
    final dashboard = HomeDashboard.fromJson({
      ...summary(),
      'sales': null,
      'bookings': null,
      'low_stock': null,
      'uncounted_shifts': null,
    });

    expect(dashboard.sales, isNull);
    expect(dashboard.bookings, isNull);
    expect(dashboard.needsAttention, isFalse);
    expect(dashboard.operations, isNotNull);
  });
}
