import 'package:carwash_app/features/branches/domain/branch.dart';
import 'package:carwash_app/features/orders/domain/order.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const wash = Bay(id: 'w', name: 'Bay 1', sortOrder: 0, isActive: true, categoryIds: ['washing']);
  const polish = Bay(id: 'p', name: 'Detailing', sortOrder: 1, isActive: true, categoryIds: ['polishing']);
  const any = Bay(id: 'a', name: 'Spare', sortOrder: 2, isActive: true);

  List<String> offered(List<String?> work) => [
    for (final bay in baysFor([wash, polish, any], work)) bay.id,
  ];

  test('offers the bays that take the work, and those that take everything', () {
    expect(offered(['polishing']), ['p', 'a']);
    expect(offered(['washing', 'polishing']), ['w', 'p', 'a']);
  });

  test('offers every bay for work no bay is set up for, or before a service is chosen', () {
    expect(offered(['waxing']), ['w', 'p', 'a']);
    expect(offered([null]), ['w', 'p', 'a']);
    expect(offered([]), ['w', 'p', 'a']);
  });

  test('gives a car being washed the time of its services when that is longer than the delay limit', () {
    Order order(String status, int minutes) => Order.fromJson({
      'id': 'o',
      'reference': 'MAIN-1',
      'branch_id': 'b',
      'status': status,
      'allowed_next': <String>[],
      'customer': null,
      'plate_number': '1',
      'bay': null,
      'staff': <Object>[],
      'items': <Object>[],
      'subtotal': 0,
      'estimated_minutes': minutes,
      'notes': null,
      'cancel_reason': null,
      'created_by': {'id': 'u', 'name': 'Sara'},
      'created_at': '2026-11-03T10:00:00+03:00',
    });

    expect(order('in_progress', 120).delayLimit(20), 120);
    expect(order('in_progress', 15).delayLimit(20), 20);
    expect(order('waiting', 120).delayLimit(20), 20);
  });

  test('reads where a car goes next', () {
    final next = NextBay.fromJson({
      'category_name': 'Polishing',
      'bays': [
        {'id': 'p', 'name': 'Detailing'},
      ],
    });

    expect(next.categoryName, 'Polishing');
    expect(next.bays.single.name, 'Detailing');
  });
}
