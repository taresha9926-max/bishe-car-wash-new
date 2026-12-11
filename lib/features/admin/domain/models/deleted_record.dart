/// A note kept when the Super Admin deletes a car wash, carpet, shower entry or retail
/// sale that was recorded by mistake (table deleted_records). The record itself is gone
/// from the app and all totals; this note says who removed what, when, how much and why,
/// and what else was undone. Notes are never edited or deleted.
class DeletedRecord {
  final String id;
  final DateTime deletedAt;
  final String deletedBy;

  /// 'car', 'carpet', 'retail' or 'shower'.
  final String kind;
  final String recordId;

  /// Plate number, item name or "Shower ×2".
  final String label;
  final double amount;
  final String? paymentMethod;

  /// Desk that collected the money ('cashier' / 'operationalManager' / 'manager').
  final String? collectedByRole;

  /// When the money was counted (paid / recorded).
  final DateTime? recordAt;
  final String reason;

  /// What else was undone (stock returned, commission noted, closing corrected...).
  final String undone;

  const DeletedRecord({
    required this.id,
    required this.deletedAt,
    required this.deletedBy,
    required this.kind,
    required this.recordId,
    required this.label,
    required this.amount,
    required this.reason,
    this.paymentMethod,
    this.collectedByRole,
    this.recordAt,
    this.undone = '',
  });

  Map<String, dynamic> toDbRow() => {
        'id': id,
        'deleted_at': deletedAt.toUtc().toIso8601String(),
        'deleted_by': deletedBy,
        'record_kind': kind,
        'record_id': recordId,
        'label': label,
        'amount': amount,
        'payment_method': paymentMethod,
        'collected_by_role': collectedByRole,
        'record_at': recordAt?.toUtc().toIso8601String(),
        'reason': reason,
        'undone': undone,
      };

  static DeletedRecord fromDbRow(Map<String, dynamic> r) {
    final a = r['amount'];
    DateTime? t(dynamic v) => DateTime.tryParse(v?.toString() ?? '')?.toLocal();
    return DeletedRecord(
      id: r['id']?.toString() ?? '',
      deletedAt: t(r['deleted_at']) ?? DateTime.now(),
      deletedBy: r['deleted_by']?.toString() ?? 'Super Admin',
      kind: r['record_kind']?.toString() ?? 'car',
      recordId: r['record_id']?.toString() ?? '',
      label: r['label']?.toString() ?? '',
      amount: a is num ? a.toDouble() : (double.tryParse(a?.toString() ?? '') ?? 0.0),
      paymentMethod: r['payment_method']?.toString(),
      collectedByRole: r['collected_by_role']?.toString(),
      recordAt: t(r['record_at']),
      reason: r['reason']?.toString() ?? '',
      undone: r['undone']?.toString() ?? '',
    );
  }
}
