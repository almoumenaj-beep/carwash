import 'package:carwash_app/features/reports/domain/management_reports.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the drawers, discounts and refunds', () {
    final report = CashControl.fromJson({
      'drawers': {
        'closed': 2,
        'counted': 1,
        'uncounted': 1,
        'short': 500,
        'over': 0,
        'shifts': [
          {
            'branch_name': 'Main',
            'opened_by': 'Sara',
            'closed_at': '2026-11-03T22:00:00+03:00',
            'expected_cash': 1800,
            'counted_cash': null,
            'variance': null,
            'note': null,
          },
        ],
      },
      'discounts': {
        'count': 1,
        'total': 200,
        'by_user': [
          {'name': 'Sara', 'count': 1, 'amount': 200},
        ],
        'largest': [
          {
            'at': '2026-11-03T10:00:00+03:00',
            'by': 'Sara',
            'amount': 200,
            'before': 2000,
            'reason': 'Regular',
            'customer': null,
          },
        ],
      },
      'refunds': {'count': 0, 'total': 0, 'by_user': [], 'largest': []},
    });

    expect(report.drawers.short, 500);
    expect(report.drawers.shifts.single.isCounted, isFalse);
    expect(report.discounts.byUser.single.name, 'Sara');
    expect(report.discounts.largest.single.reason, 'Regular');
    expect(report.refunds.largest, isEmpty);
  });

  test('reads the stage minutes, empty when no car went through a stage', () {
    final report = OperationsReport.fromJson({
      'cars': {'checked_in': 3, 'delivered': 1, 'cancelled': 1, 'in_queue': 1},
      'average_minutes': {'waiting': 10, 'washing': 20, 'pickup': null, 'total': null},
      'delayed': 1,
      'delayed_bps': 10000,
      'delay_minutes': 20,
    });

    expect(report.washingMinutes, 20);
    expect(report.pickupMinutes, isNull);
    expect(report.isEmpty, isFalse);
  });

  test('reads the customers who came and those not back', () {
    final report = CustomersReport.fromJson({
      'customers': {'visited': 2, 'new': 1, 'returning': 1, 'visits': 3, 'without_customer': 1},
      'top': [
        {'id': 'a', 'name': null, 'phone': '+97333000000', 'visits': 2, 'spent': 4000},
      ],
      'lapsed_days': 30,
      'lapsed': [
        {'id': 'b', 'name': 'Gone', 'phone': '+97333000001', 'visits': 1, 'last_visit_at': '2026-09-15T09:00:00+03:00'},
      ],
    });

    expect(report.newCustomers, 1);
    expect(report.top.single.name, isNull);
    expect(report.lapsed.single.lastVisitAt, DateTime.utc(2026, 9, 15, 6).toLocal());
  });
}
