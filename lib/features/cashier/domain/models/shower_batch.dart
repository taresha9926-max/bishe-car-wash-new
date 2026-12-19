/// A batch of shower tickets handed to a desk (red: Cashier, blue: Manager) or of shower
/// soaps handed to the Storekeeper. Each shower person paid uses one ticket at that desk
/// and one soap at the store. When a batch is used up, its holder reconciles it once:
/// what was given, what the app recorded and what is physically left.
class ShowerBatch {
  static const String cashier = 'cashier';
  static const String manager = 'manager';
  static const String storekeeper = 'storekeeper';

  final String id;
  /// 'cashier' (red tickets), 'manager' (blue tickets) or 'storekeeper' (soaps).
  final String holder;
  final int quantity;
  final DateTime issuedAt;
  final String issuedBy;
  /// 'open' while in use, 'closed' once reconciled.
  final String status;
  /// Shower persons recorded in the app since the batch was given (kept by the server).
  final int usedPersons;
  /// Money recorded in the app for those showers.
  final double usedAmount;
  final DateTime? closedAt;
  final String? closedBy;
  /// Tickets / soaps physically left when the batch was reconciled.
  final int? countedLeft;
  final String? note;

  const ShowerBatch({
    required this.id,
    required this.holder,
    required this.quantity,
    required this.issuedAt,
    required this.issuedBy,
    this.status = 'open',
    this.usedPersons = 0,
    this.usedAmount = 0,
    this.closedAt,
    this.closedBy,
    this.countedLeft,
    this.note,
  });

  bool get isOpen => status == 'open';
  bool get isTickets => holder != storekeeper;

  /// What should be left by the app's count.
  int get leftByApp => quantity - usedPersons;

  /// Tickets / soaps gone without a shower recorded in the app (positive = missing).
  int get missing => countedLeft == null ? 0 : leftByApp - countedLeft!;

  /// The desk a shower record belongs to, from the role that recorded it.
  static String deskOfRole(String? role) {
    final r = (role ?? '').toLowerCase();
    return (r == 'manager' || r == 'operationalmanager') ? manager : cashier;
  }

  ShowerBatch copyWith({
    String? status,
    int? usedPersons,
    double? usedAmount,
    DateTime? closedAt,
    String? closedBy,
    int? countedLeft,
    String? note,
  }) =>
      ShowerBatch(
        id: id,
        holder: holder,
        quantity: quantity,
        issuedAt: issuedAt,
        issuedBy: issuedBy,
        status: status ?? this.status,
        usedPersons: usedPersons ?? this.usedPersons,
        usedAmount: usedAmount ?? this.usedAmount,
        closedAt: closedAt ?? this.closedAt,
        closedBy: closedBy ?? this.closedBy,
        countedLeft: countedLeft ?? this.countedLeft,
        note: note ?? this.note,
      );

  Map<String, dynamic> toDbRow() => {
        'id': id,
        'holder': holder,
        'quantity': quantity,
        'issued_at': issuedAt.toUtc().toIso8601String(),
        'issued_by': issuedBy,
        'status': status,
        'closed_at': closedAt?.toUtc().toIso8601String(),
        'closed_by': closedBy,
        'counted_left': countedLeft,
        'note': note,
      };

  static ShowerBatch fromDbRow(Map<String, dynamic> r) {
    double n(dynamic v) => v is num ? v.toDouble() : (double.tryParse(v?.toString() ?? '') ?? 0.0);
    DateTime? t(dynamic v) => DateTime.tryParse(v?.toString() ?? '')?.toLocal();
    return ShowerBatch(
      id: r['id'].toString(),
      holder: r['holder']?.toString() ?? cashier,
      quantity: n(r['quantity']).toInt(),
      issuedAt: t(r['issued_at']) ?? DateTime.now(),
      issuedBy: r['issued_by']?.toString() ?? '',
      status: r['status']?.toString() ?? 'open',
      usedPersons: n(r['used_persons']).toInt(),
      usedAmount: n(r['used_amount']),
      closedAt: t(r['closed_at']),
      closedBy: r['closed_by']?.toString(),
      countedLeft: r['counted_left'] == null ? null : n(r['counted_left']).toInt(),
      note: r['note']?.toString(),
    );
  }
}
