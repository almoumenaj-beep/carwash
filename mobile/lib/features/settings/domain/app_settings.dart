import 'message_templates.dart';

/// The car wash's settings, from `/settings`.
class AppSettings {
  const AppSettings({
    required this.name,
    required this.currency,
    required this.currencyDecimals,
    required this.locale,
    required this.timezone,
    required this.vatRate,
    required this.pricesIncludeVat,
    required this.vatNumber,
    this.appointmentGraceMinutes,
    this.queueDelayMinutes = defaultQueueDelayMinutes,
    this.pointsEnabled = false,
    this.pointsEarnAmount = 1000,
    this.pointsRedeemPoints = 100,
    this.pointsRedeemValue = 2000,
    this.pointsExpiryMonths,
    this.membershipsEnabled = false,
    this.messageTemplates = const MessageTemplates(),
    this.socialLinks = const {},
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    name: json['name'] as String,
    currency: json['currency'] as String,
    currencyDecimals: json['currency_decimals'] as int,
    locale: json['locale'] as String,
    timezone: json['timezone'] as String,
    vatRate: (json['vat_rate'] as num).toDouble(),
    pricesIncludeVat: json['prices_include_vat'] as bool,
    vatNumber: json['vat_number'] as String?,
    appointmentGraceMinutes: json['appointment_grace_minutes'] as int?,
    queueDelayMinutes: json['queue_delay_minutes'] as int? ?? defaultQueueDelayMinutes,
    pointsEnabled: json['points_enabled'] as bool? ?? false,
    pointsEarnAmount: json['points_earn_amount'] as int? ?? 1000,
    pointsRedeemPoints: json['points_redeem_points'] as int? ?? 100,
    pointsRedeemValue: json['points_redeem_value'] as int? ?? 2000,
    pointsExpiryMonths: json['points_expiry_months'] as int?,
    membershipsEnabled: json['memberships_enabled'] as bool? ?? false,
    messageTemplates: MessageTemplates.fromJson(json['message_templates'] as Map<String, dynamic>?),
    socialLinks: {
      for (final entry in ((json['social_links'] as Map<String, dynamic>?) ?? const {}).entries)
        entry.key: entry.value as String,
    },
  );

  final String name;

  /// ISO 4217 code; amounts are integers in its minor unit (BHD: fils, 3 decimals).
  final String currency;
  final int currencyDecimals;
  final String locale;
  final String timezone;

  /// Percentage, e.g. 10.0.
  final double vatRate;
  final bool pricesIncludeVat;
  final String? vatNumber;

  /// Minutes after its time a booked car may still come before the booking becomes a no-show; null leaves late
  /// bookings to the staff.
  final int? appointmentGraceMinutes;

  /// Minutes a car may stay in one stage of the queue before it counts as delayed, on the queue and the home
  /// screen; set by the owner.
  final int queueDelayMinutes;

  /// The delay used until the settings are loaded.
  static const defaultQueueDelayMinutes = 20;

  /// Points: one is earned per [pointsEarnAmount] paid (minor units), [pointsRedeemPoints] of them take off
  /// [pointsRedeemValue] (minor units), and a balance lapses after [pointsExpiryMonths] without activity, or never.
  final bool pointsEnabled;
  final int pointsEarnAmount;
  final int pointsRedeemPoints;
  final int pointsRedeemValue;
  final int? pointsExpiryMonths;

  /// Whether memberships can be sold and used; the plans are set on their own screen.
  final bool membershipsEnabled;

  /// The WhatsApp messages staff send, as the owner wrote them.
  final MessageTemplates messageTemplates;

  /// The accounts shown on the customer page, by platform (see [socialPlatforms]): a link, a username or a number.
  final Map<String, String> socialLinks;

  /// The platforms an account can be given for, in display order; the keys of [socialLinks].
  static const socialPlatforms = ['whatsapp', 'instagram', 'tiktok', 'snapchat', 'x', 'facebook', 'youtube'];
}
