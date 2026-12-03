/// Whether one washer is at work (one row per station day per washer, shift 'day').
///
/// Start Wash copies the present washers onto the car; that car's commission is
/// shared by them. Saved online so every device sees the same list.
/// A washer with no row counts as present.
class WasherShiftAttendance {
  final String id; // e.g. 2026-12-01-day-w3
  final DateTime shiftDate; // station day
  final String shift; // 'day' or 'night'
  final String washerId;
  final bool isPresent;
  final String updatedBy;
  final DateTime updatedAt;

  const WasherShiftAttendance({
    required this.id,
    required this.shiftDate,
    required this.shift,
    required this.washerId,
    required this.isPresent,
    required this.updatedBy,
    required this.updatedAt,
  });

  static String dateKey(DateTime day) =>
      '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

  static String idFor(DateTime day, String shift, String washerId) => '${dateKey(day)}-$shift-$washerId';

  Map<String, dynamic> toJson() => {
        'id': id,
        'shift_date': dateKey(shiftDate),
        'shift': shift,
        'washer_id': washerId,
        'is_present': isPresent,
        'updated_by': updatedBy,
        'updated_at': updatedAt.toUtc().toIso8601String(),
      };

  static WasherShiftAttendance? fromJson(dynamic json) {
    if (json is! Map) return null;
    final id = json['id']?.toString() ?? '';
    final shift = json['shift']?.toString() ?? '';
    final washerId = json['washer_id']?.toString() ?? '';
    if (id.isEmpty || washerId.isEmpty || (shift != 'day' && shift != 'night')) return null;
    final present = json['is_present'];
    return WasherShiftAttendance(
      id: id,
      shiftDate: DateTime.tryParse(json['shift_date']?.toString() ?? '') ?? DateTime.now(),
      shift: shift,
      washerId: washerId,
      isPresent: present is bool ? present : present?.toString() != 'false',
      updatedBy: json['updated_by']?.toString() ?? '',
      updatedAt: (DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now()).toLocal(),
    );
  }
}
