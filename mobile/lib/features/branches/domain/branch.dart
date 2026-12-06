/// Week days in display order for the Gulf (the week starts on Saturday); matches the API keys.
const weekDays = ['sat', 'sun', 'mon', 'tue', 'wed', 'thu', 'fri'];

/// Opening and closing time of one day as "HH:MM". A closing time before the opening time means after midnight.
class DayHours {
  const DayHours({required this.opens, required this.closes});

  factory DayHours.fromJson(Map<String, dynamic> json) =>
      DayHours(opens: json['opens'] as String, closes: json['closes'] as String);

  static const standard = DayHours(opens: '08:00', closes: '22:00');

  final String opens;
  final String closes;

  Map<String, String> toJson() => {'opens': opens, 'closes': closes};

  DayHours copyWith({String? opens, String? closes}) =>
      DayHours(opens: opens ?? this.opens, closes: closes ?? this.closes);
}

/// A branch with its weekly hours and bays, from `/branches/{id}`.
class Branch {
  const Branch({
    required this.id,
    required this.name,
    required this.code,
    required this.phone,
    required this.address,
    this.mapsUrl,
    required this.isActive,
    required this.openingHours,
    required this.bays,
  });

  factory Branch.fromJson(Map<String, dynamic> json) {
    final hours = (json['opening_hours'] as Map<String, dynamic>?) ?? const {};

    return Branch(
      id: json['id'] as String,
      name: json['name'] as String,
      code: json['code'] as String,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      mapsUrl: json['maps_url'] as String?,
      isActive: json['is_active'] as bool,
      openingHours: {
        for (final day in weekDays)
          day: hours[day] == null ? null : DayHours.fromJson(hours[day] as Map<String, dynamic>),
      },
      bays: [for (final bay in (json['bays'] as List?) ?? const []) Bay.fromJson(bay as Map<String, dynamic>)],
    );
  }

  final String id;
  final String name;
  final String code;
  final String? phone;
  final String? address;

  /// A link to the branch on the map, shown on the customer page.
  final String? mapsUrl;
  final bool isActive;

  /// Every day of [weekDays]; null means closed.
  final Map<String, DayHours?> openingHours;
  final List<Bay> bays;
}

/// A wash bay or station in a branch.
class Bay {
  const Bay({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.isActive,
    this.categoryIds = const [],
  });

  factory Bay.fromJson(Map<String, dynamic> json) => Bay(
    id: json['id'] as String,
    name: json['name'] as String,
    sortOrder: json['sort_order'] as int,
    isActive: json['is_active'] as bool,
    categoryIds: [for (final id in (json['service_category_ids'] as List?) ?? const []) id as String],
  );

  final String id;
  final String name;
  final int sortOrder;
  final bool isActive;

  /// The service categories the bay takes; empty means every kind of work.
  final List<String> categoryIds;
}

/// The bays that can do any of [work], the service categories of a car's services (null for a service without
/// one). A category no bay is set up for fits every bay, as on the server; so does a car with no work chosen yet.
List<Bay> baysFor(List<Bay> bays, Iterable<String?> work) {
  if (work.isEmpty || work.any((category) => !bays.any((bay) => bay.categoryIds.contains(category)))) {
    return bays;
  }

  return bays.where((bay) => bay.categoryIds.isEmpty || work.any(bay.categoryIds.contains)).toList();
}
