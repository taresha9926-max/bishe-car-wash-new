/// A purchase the Admin recorded. The stock goes up only when the Storekeeper counts the
/// delivery and signs for it; from then on the items are her responsibility.
class StockPurchaseLine {
  static const String consumable = 'consumable';
  static const String retail = 'retail';

  final String kind; // consumable | retail
  final String itemId;
  final String itemName;
  final String unit;
  final double qtyOrdered;
  final double unitCost;
  final double? qtyReceived; // set when the Storekeeper signs

  const StockPurchaseLine({
    required this.kind,
    required this.itemId,
    required this.itemName,
    required this.unit,
    required this.qtyOrdered,
    required this.unitCost,
    this.qtyReceived,
  });

  bool get isRetail => kind == retail;
  double get orderedCost => qtyOrdered * unitCost;
  double get difference => (qtyReceived ?? qtyOrdered) - qtyOrdered;

  StockPurchaseLine withReceived(double q) => StockPurchaseLine(
        kind: kind,
        itemId: itemId,
        itemName: itemName,
        unit: unit,
        qtyOrdered: qtyOrdered,
        unitCost: unitCost,
        qtyReceived: q,
      );

  Map<String, dynamic> toJson() => {
        'kind': kind,
        'item_id': itemId,
        'item_name': itemName,
        'unit': unit,
        'qty_ordered': qtyOrdered,
        'unit_cost': unitCost,
        if (qtyReceived != null) 'qty_received': qtyReceived,
      };

  static double _d(dynamic v) => v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0.0;

  factory StockPurchaseLine.fromJson(Map<String, dynamic> m) => StockPurchaseLine(
        kind: m['kind']?.toString() == retail ? retail : consumable,
        itemId: m['item_id']?.toString() ?? '',
        itemName: m['item_name']?.toString() ?? '',
        unit: m['unit']?.toString() ?? '',
        qtyOrdered: _d(m['qty_ordered']),
        unitCost: _d(m['unit_cost']),
        qtyReceived: m['qty_received'] == null ? null : _d(m['qty_received']),
      );
}

class StockPurchase {
  static const String pending = 'pending'; // recorded by the Admin, not yet counted
  static const String received = 'received'; // counted and signed by the Storekeeper

  final String id;
  final DateTime createdAt;
  final String createdBy;
  final String supplier;
  final String note;
  final List<StockPurchaseLine> lines;
  final bool hasInvoice; // the photo itself is loaded only when opened
  final String status;
  final DateTime? receivedAt;
  final String? receivedBy; // the Storekeeper's signature (her name)
  final String? receiveNote;

  const StockPurchase({
    required this.id,
    required this.createdAt,
    required this.createdBy,
    required this.supplier,
    required this.lines,
    this.note = '',
    this.hasInvoice = false,
    this.status = pending,
    this.receivedAt,
    this.receivedBy,
    this.receiveNote,
  });

  bool get isPending => status == pending;
  bool get isReceived => status == received;
  double get totalCost => lines.fold<double>(0, (s, l) => s + l.orderedCost);
  bool get hasDifference => isReceived && lines.any((l) => l.difference.abs() > 0.0001);

  StockPurchase copyWith({
    List<StockPurchaseLine>? lines,
    String? status,
    DateTime? receivedAt,
    String? receivedBy,
    String? receiveNote,
  }) =>
      StockPurchase(
        id: id,
        createdAt: createdAt,
        createdBy: createdBy,
        supplier: supplier,
        note: note,
        lines: lines ?? this.lines,
        hasInvoice: hasInvoice,
        status: status ?? this.status,
        receivedAt: receivedAt ?? this.receivedAt,
        receivedBy: receivedBy ?? this.receivedBy,
        receiveNote: receiveNote ?? this.receiveNote,
      );

  /// The row without the invoice photo (that is saved once, with the new purchase).
  Map<String, dynamic> toDbRow() => {
        'id': id,
        'created_at': createdAt.toUtc().toIso8601String(),
        'created_by': createdBy,
        'supplier': supplier,
        'note': note,
        'lines': lines.map((l) => l.toJson()).toList(),
        'has_invoice': hasInvoice,
        'status': status,
        'received_at': receivedAt?.toUtc().toIso8601String(),
        'received_by': receivedBy,
        'receive_note': receiveNote,
      };

  factory StockPurchase.fromDbRow(Map<String, dynamic> r) {
    final raw = r['lines'];
    final lines = raw is List
        ? raw.whereType<Map>().map((m) => StockPurchaseLine.fromJson(Map<String, dynamic>.from(m))).toList()
        : <StockPurchaseLine>[];
    return StockPurchase(
      id: r['id']?.toString() ?? '',
      createdAt: DateTime.tryParse(r['created_at']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
      createdBy: r['created_by']?.toString() ?? '',
      supplier: r['supplier']?.toString() ?? '',
      note: r['note']?.toString() ?? '',
      lines: lines,
      hasInvoice: r['has_invoice'] == true,
      status: r['status']?.toString() == received ? received : pending,
      receivedAt: DateTime.tryParse(r['received_at']?.toString() ?? '')?.toLocal(),
      receivedBy: r['received_by']?.toString(),
      receiveNote: r['receive_note']?.toString(),
    );
  }
}
