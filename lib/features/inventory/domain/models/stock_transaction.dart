class StockTransaction {
  final String id;
  final DateTime date;
  final String itemId;
  final String itemName;
  final String type; // 'receiveStock', 'decommission', 'dailyConsumption', 'adjustment'
  final double quantity;
  final String unit;
  final double unitCostEtb;
  final double totalCostEtb;
  final String supplier;
  final String? invoiceScreenshot;
  final String recordedBy;
  final String notes;
  /// An undo row: the id of the movement it cancels (type 'undo').
  final String? reversesId;

  const StockTransaction({
    required this.id,
    required this.date,
    required this.itemId,
    required this.itemName,
    required this.type,
    required this.quantity,
    this.unit = 'Units',
    this.unitCostEtb = 0.0,
    this.totalCostEtb = 0.0,
    this.supplier = '',
    this.invoiceScreenshot,
    this.recordedBy = 'Storekeeper',
    this.notes = '',
    this.reversesId,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'itemId': itemId,
    'itemName': itemName,
    'type': type,
    'quantity': quantity,
    'unit': unit,
    'unitCostEtb': unitCostEtb,
    'totalCostEtb': totalCostEtb,
    'supplier': supplier,
    'invoice_screenshot': invoiceScreenshot,
    'recordedBy': recordedBy,
    'notes': notes,
    if (reversesId != null) 'reversesId': reversesId,
  };

  factory StockTransaction.fromJson(Map<String, dynamic> json) {
    return StockTransaction(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      itemId: json['itemId'] as String? ?? '',
      itemName: json['itemName'] as String? ?? 'Item',
      type: json['type'] as String? ?? 'receiveStock',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? 'Units',
      unitCostEtb: (json['unitCostEtb'] as num?)?.toDouble() ?? 0.0,
      totalCostEtb: (json['totalCostEtb'] as num?)?.toDouble() ?? 0.0,
      supplier: json['supplier'] as String? ?? '',
      invoiceScreenshot: json['invoice_screenshot'] as String?,
      recordedBy: json['recordedBy'] as String? ?? 'Storekeeper',
      notes: json['notes'] as String? ?? '',
      reversesId: json['reversesId'] as String?,
    );
  }

  // ---- stock_movements table row (times saved in UTC; never the invoice photo in lists) ----
  Map<String, dynamic> toDbRow() => {
    'id': id,
    'moved_at': date.toUtc().toIso8601String(),
    'item_id': itemId,
    'item_name': itemName,
    'type': type,
    'quantity': quantity,
    'unit': unit,
    'unit_cost': unitCostEtb,
    'total_cost': totalCostEtb,
    'supplier': supplier,
    'recorded_by': recordedBy,
    'notes': notes,
    if (invoiceScreenshot != null) 'invoice_screenshot': invoiceScreenshot,
    if (reversesId != null) 'reverses_id': reversesId,
  };

  static StockTransaction fromDbRow(Map<String, dynamic> r) {
    double n(dynamic v) => v is num ? v.toDouble() : (double.tryParse(v?.toString() ?? '') ?? 0.0);
    return StockTransaction(
      id: r['id'].toString(),
      date: (DateTime.tryParse(r['moved_at']?.toString() ?? '') ?? DateTime.now()).toLocal(),
      itemId: r['item_id']?.toString() ?? '',
      itemName: r['item_name']?.toString() ?? 'Item',
      type: r['type']?.toString() ?? 'receiveStock',
      quantity: n(r['quantity']),
      unit: r['unit']?.toString() ?? 'Units',
      unitCostEtb: n(r['unit_cost']),
      totalCostEtb: n(r['total_cost']),
      supplier: r['supplier']?.toString() ?? '',
      recordedBy: r['recorded_by']?.toString() ?? '',
      notes: r['notes']?.toString() ?? '',
      reversesId: r['reverses_id']?.toString(),
    );
  }

  /// Movements without the undone ones and without the undo rows themselves.
  static List<StockTransaction> withoutUndone(Iterable<StockTransaction> all) {
    final undone = {for (final t in all) if (t.reversesId != null) t.reversesId!};
    return [for (final t in all) if (t.reversesId == null && t.type != 'undo' && !undone.contains(t.id)) t];
  }
}
