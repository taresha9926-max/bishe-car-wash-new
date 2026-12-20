/// The Storekeeper's end of day: what the head washer took (he signs a printed stock
/// card; she uploads its photo), the Cashier's desk card confirmed with her code, the
/// Manager's card left open for the morning, shower soap used, deliveries signed,
/// write-offs and low items. Anything missing is listed in [issues] and the Admin is warned.
class StorekeeperClosing {
  final String id;
  final String day; // station day, yyyy-mm-dd (one closing per day)
  final DateTime closedAt;
  final String closedBy;
  final String headWasher;
  /// Plain values shown again later: washer_items [{name, qty, unit}], cashier_status,
  /// cashier_shortages, manager_open, soap_used, soap_left, deliveries_signed,
  /// delivery_differences, deliveries_waiting, write_offs_sent, write_offs_waiting, low_items.
  final Map<String, dynamic> summary;
  final List<String> issues;
  final bool hasSheet; // the photo itself is loaded only when opened
  final String note;

  const StorekeeperClosing({
    required this.id,
    required this.day,
    required this.closedAt,
    required this.closedBy,
    required this.headWasher,
    required this.summary,
    this.issues = const [],
    this.hasSheet = false,
    this.note = '',
  });

  StorekeeperClosing withSheet() => StorekeeperClosing(
        id: id,
        day: day,
        closedAt: closedAt,
        closedBy: closedBy,
        headWasher: headWasher,
        summary: summary,
        issues: issues.where((i) => i != issueNoSheet).toList(),
        hasSheet: true,
        note: note,
      );

  /// Reopened by the Storekeeper (with her PIN) and not closed again yet.
  bool get isReopened => summary['is_reopened'] == true;

  /// How many times this day's closing was reopened (0 = never).
  int get reopenCount => (summary['reopen_count'] as num?)?.toInt() ?? 0;

  /// When the day was closed the first time (before any reopen).
  DateTime get firstClosedAt =>
      DateTime.tryParse(summary['first_closed_at']?.toString() ?? '')?.toLocal() ?? closedAt;

  /// The same closing, reopened at [at].
  StorekeeperClosing reopen(DateTime at) => StorekeeperClosing(
        id: id,
        day: day,
        closedAt: closedAt,
        closedBy: closedBy,
        headWasher: headWasher,
        summary: {
          ...summary,
          'is_reopened': true,
          'reopen_count': reopenCount + 1,
          'first_closed_at': summary['first_closed_at'] ?? closedAt.toUtc().toIso8601String(),
          'reopened_at': at.toUtc().toIso8601String(),
        },
        issues: issues,
        hasSheet: hasSheet,
        note: note,
      );

  /// What a new closing of the same day keeps from this one (it is closed again, not reopened).
  Map<String, dynamic> get reopenHistory => {
        if (reopenCount > 0) 'reopen_count': reopenCount,
        if (summary['first_closed_at'] != null) 'first_closed_at': summary['first_closed_at'],
        if (summary['reopened_at'] != null) 'reopened_at': summary['reopened_at'],
      };

  /// Issue codes (shown translated on screen).
  static const String issueCashierOpen = 'cashier_card_open';
  static const String issueNoSheet = 'washer_sheet_missing';
  static const String issueDeliveryDiff = 'delivery_difference';
  static const String issueDeliveryWaiting = 'delivery_not_signed';

  static String dayKey(DateTime stationDay) =>
      '${stationDay.year.toString().padLeft(4, '0')}-${stationDay.month.toString().padLeft(2, '0')}-${stationDay.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toDbRow() => {
        'id': id,
        'day': day,
        'closed_at': closedAt.toUtc().toIso8601String(),
        'closed_by': closedBy,
        'head_washer': headWasher,
        'summary': summary,
        'issues': issues,
        'has_sheet': hasSheet,
        'note': note,
      };

  factory StorekeeperClosing.fromDbRow(Map<String, dynamic> r) => StorekeeperClosing(
        id: r['id']?.toString() ?? '',
        day: r['day']?.toString() ?? '',
        closedAt: DateTime.tryParse(r['closed_at']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
        closedBy: r['closed_by']?.toString() ?? '',
        headWasher: r['head_washer']?.toString() ?? '',
        summary: r['summary'] is Map ? Map<String, dynamic>.from(r['summary'] as Map) : <String, dynamic>{},
        issues: r['issues'] is List ? (r['issues'] as List).map((e) => e.toString()).toList() : const [],
        hasSheet: r['has_sheet'] == true,
        note: r['note']?.toString() ?? '',
      );
}
