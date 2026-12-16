/// Cash a desk kept after closing ("Keep with me") until it is settled: deposited to the
/// owner's, the Manager's or Brighten's account (photo required), or added to the next
/// closing. Overdue at the end of the desk's next day's shift.
class HeldCash {
  final String id;
  final String? closingId;
  final String heldBy;
  final String heldByRole; // 'cashier' or 'manager'
  final double amount;
  final DateTime heldSince;
  final String? reason;
  final bool settled;
  final String? settledHow; // 'deposit' or 'next_closing'
  final String? settledTo; // 'owner', 'manager', 'brighten' (deposits)
  final String? settledRef; // transfer reference, or the closing id
  final String? proofImage; // not loaded in lists
  final DateTime? settledAt;
  final String? settledBy;

  const HeldCash({
    required this.id,
    this.closingId,
    required this.heldBy,
    this.heldByRole = 'cashier',
    required this.amount,
    required this.heldSince,
    this.reason,
    this.settled = false,
    this.settledHow,
    this.settledTo,
    this.settledRef,
    this.proofImage,
    this.settledAt,
    this.settledBy,
  });

  HeldCash settle({
    required String how,
    String? to,
    String? ref,
    String? proof,
    required String by,
    DateTime? at,
  }) =>
      HeldCash(
        id: id,
        closingId: closingId,
        heldBy: heldBy,
        heldByRole: heldByRole,
        amount: amount,
        heldSince: heldSince,
        reason: reason,
        settled: true,
        settledHow: how,
        settledTo: to,
        settledRef: ref,
        proofImage: proof,
        settledAt: at ?? DateTime.now(),
        settledBy: by,
      );

  Map<String, dynamic> toDbRow() => {
        'id': id,
        'closing_id': closingId,
        'held_by': heldBy,
        'held_by_role': heldByRole,
        'amount': amount,
        'held_since': heldSince.toUtc().toIso8601String(),
        'reason': reason,
        'status': settled ? 'settled' : 'open',
        'settled_how': settledHow,
        'settled_to': settledTo,
        'settled_ref': settledRef,
        if (proofImage != null) 'proof_image': proofImage,
        'settled_at': settledAt?.toUtc().toIso8601String(),
        'settled_by': settledBy,
      };

  static HeldCash fromDbRow(Map<String, dynamic> r) {
    final a = r['amount'];
    DateTime? d(dynamic v) => v == null ? null : DateTime.tryParse(v.toString())?.toLocal();
    return HeldCash(
      id: r['id']?.toString() ?? '',
      closingId: r['closing_id']?.toString(),
      heldBy: r['held_by']?.toString() ?? 'Cashier',
      heldByRole: r['held_by_role']?.toString() ?? 'cashier',
      amount: a is num ? a.toDouble() : (double.tryParse(a?.toString() ?? '') ?? 0.0),
      heldSince: d(r['held_since']) ?? DateTime.now(),
      reason: r['reason']?.toString(),
      settled: r['status']?.toString() == 'settled',
      settledHow: r['settled_how']?.toString(),
      settledTo: r['settled_to']?.toString(),
      settledRef: r['settled_ref']?.toString(),
      proofImage: (r['proof_image']?.toString().isNotEmpty ?? false) ? r['proof_image'].toString() : null,
      settledAt: d(r['settled_at']),
      settledBy: r['settled_by']?.toString(),
    );
  }
}
