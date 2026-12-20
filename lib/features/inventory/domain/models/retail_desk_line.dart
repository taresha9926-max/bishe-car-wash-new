/// One line of a desk's temporary stock card: retail items the Storekeeper handed to the
/// Cashier / Operational Manager to sell. The desk signs it, sells from it, and at closing
/// confirms the list with the Storekeeper's code. Unsold items go back to the store; a
/// difference is recorded as a shortage against the desk.
class RetailDeskLine {
  static const String issued = 'issued'; // handed over, waiting for the desk's signature
  static const String signed = 'signed'; // on the desk's card: can be sold
  static const String confirmed = 'confirmed'; // closing confirmed with the code

  final String id;
  final String desk; // 'cashier' or 'manager'
  final String itemId;
  final String itemName;
  final String unit;
  final int qtyTaken;
  final int qtySold;
  final int qtyReturned;
  final double unitCost;
  final DateTime issuedAt;
  final String issuedBy; // Storekeeper
  final String? signedBy; // the desk's signature
  final DateTime? signedAt;
  final String? confirmOtp; // the code the Storekeeper generated for the closing
  final String status;
  final DateTime? confirmedAt;
  final String? confirmedBy;
  final int shortage; // taken - sold - returned - kept, set at confirmation
  final bool returnApplied; // the returned items were added back to the store stock
  /// Unsold items the desk keeps for the next day (counted by the Storekeeper with the code).
  /// At confirmation they move to a new line on the same desk's card: not a shortage.
  final int qtyKept;
  /// Set on a line made from items kept overnight: the id of the line they came from.
  final String? carriedFrom;

  const RetailDeskLine({
    required this.id,
    required this.desk,
    required this.itemId,
    required this.itemName,
    this.unit = 'pcs',
    required this.qtyTaken,
    this.qtySold = 0,
    this.qtyReturned = 0,
    this.unitCost = 0.0,
    required this.issuedAt,
    this.issuedBy = 'Storekeeper',
    this.signedBy,
    this.signedAt,
    this.confirmOtp,
    this.status = issued,
    this.confirmedAt,
    this.confirmedBy,
    this.shortage = 0,
    this.returnApplied = false,
    this.qtyKept = 0,
    this.carriedFrom,
  });

  bool get isCarried => carriedFrom != null && carriedFrom!.isNotEmpty;

  bool get isSigned => status == signed;
  bool get isConfirmed => status == confirmed;
  /// Items still with the desk (signed, not yet confirmed).
  int get onHand => isSigned ? (qtyTaken - qtySold - qtyReturned).clamp(0, 1 << 30) : 0;
  double get shortageCost => shortage * unitCost;

  RetailDeskLine copyWith({
    int? qtySold,
    int? qtyReturned,
    String? signedBy,
    DateTime? signedAt,
    String? confirmOtp,
    bool clearOtp = false,
    String? status,
    DateTime? confirmedAt,
    String? confirmedBy,
    int? shortage,
    bool? returnApplied,
    int? qtyKept,
  }) =>
      RetailDeskLine(
        id: id,
        desk: desk,
        itemId: itemId,
        itemName: itemName,
        unit: unit,
        qtyTaken: qtyTaken,
        qtySold: qtySold ?? this.qtySold,
        qtyReturned: qtyReturned ?? this.qtyReturned,
        unitCost: unitCost,
        issuedAt: issuedAt,
        issuedBy: issuedBy,
        signedBy: signedBy ?? this.signedBy,
        signedAt: signedAt ?? this.signedAt,
        confirmOtp: clearOtp ? null : (confirmOtp ?? this.confirmOtp),
        status: status ?? this.status,
        confirmedAt: confirmedAt ?? this.confirmedAt,
        confirmedBy: confirmedBy ?? this.confirmedBy,
        shortage: shortage ?? this.shortage,
        returnApplied: returnApplied ?? this.returnApplied,
        qtyKept: qtyKept ?? this.qtyKept,
        carriedFrom: carriedFrom,
      );

  Map<String, dynamic> toDbRow() => {
        'id': id,
        'desk': desk,
        'item_id': itemId,
        'item_name': itemName,
        'unit': unit,
        'qty_taken': qtyTaken,
        'qty_sold': qtySold,
        'qty_returned': qtyReturned,
        'unit_cost': unitCost,
        'issued_at': issuedAt.toUtc().toIso8601String(),
        'issued_by': issuedBy,
        'signed_by': signedBy,
        'signed_at': signedAt?.toUtc().toIso8601String(),
        'confirm_otp': confirmOtp,
        'status': status,
        'confirmed_at': confirmedAt?.toUtc().toIso8601String(),
        'confirmed_by': confirmedBy,
        'shortage': shortage,
        'return_applied': returnApplied,
        'qty_kept': qtyKept, // column added by 20261231_retail_keep_and_sk_reopen.sql
        if (isCarried) 'carried_from': carriedFrom,
      };

  static DateTime? _dt(dynamic v) => v == null ? null : DateTime.tryParse(v.toString())?.toLocal();

  static RetailDeskLine fromDbRow(Map<String, dynamic> r) => RetailDeskLine(
        id: r['id']?.toString() ?? '',
        desk: r['desk']?.toString() ?? 'cashier',
        itemId: r['item_id']?.toString() ?? '',
        itemName: r['item_name']?.toString() ?? 'Item',
        unit: r['unit']?.toString() ?? 'pcs',
        qtyTaken: (r['qty_taken'] as num?)?.toInt() ?? 0,
        qtySold: (r['qty_sold'] as num?)?.toInt() ?? 0,
        qtyReturned: (r['qty_returned'] as num?)?.toInt() ?? 0,
        unitCost: (r['unit_cost'] as num?)?.toDouble() ?? 0.0,
        issuedAt: _dt(r['issued_at']) ?? DateTime.now(),
        issuedBy: r['issued_by']?.toString() ?? 'Storekeeper',
        signedBy: r['signed_by']?.toString(),
        signedAt: _dt(r['signed_at']),
        confirmOtp: r['confirm_otp']?.toString(),
        status: r['status']?.toString() ?? issued,
        confirmedAt: _dt(r['confirmed_at']),
        confirmedBy: r['confirmed_by']?.toString(),
        shortage: (r['shortage'] as num?)?.toInt() ?? 0,
        returnApplied: r['return_applied'] == true,
        qtyKept: (r['qty_kept'] as num?)?.toInt() ?? 0,
        carriedFrom: r['carried_from']?.toString(),
      );
}
