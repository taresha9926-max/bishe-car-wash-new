/// A Storekeeper's request to write off store stock (damaged, expired, lost) and/or take
/// an item out of use. Only the Super Admin approves it; until then the stock is unchanged.
class StockWriteOff {
  static const String pending = 'pending';
  static const String approved = 'approved';
  static const String rejected = 'rejected';

  final String id;
  final String itemId;
  final String itemName;
  final String unit;
  final double qty; // 0 = nothing written off, only taken out of use
  final double unitCost;
  final bool takeOutOfUse;
  final String reason;
  final DateTime requestedAt;
  final String requestedBy;
  final String status;
  final DateTime? decidedAt;
  final String? decidedBy;

  const StockWriteOff({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.unit,
    required this.qty,
    required this.unitCost,
    required this.takeOutOfUse,
    required this.reason,
    required this.requestedAt,
    required this.requestedBy,
    this.status = pending,
    this.decidedAt,
    this.decidedBy,
  });

  bool get isPending => status == pending;
  double get cost => qty * unitCost;

  StockWriteOff decide(bool approve, String by) => StockWriteOff(
        id: id,
        itemId: itemId,
        itemName: itemName,
        unit: unit,
        qty: qty,
        unitCost: unitCost,
        takeOutOfUse: takeOutOfUse,
        reason: reason,
        requestedAt: requestedAt,
        requestedBy: requestedBy,
        status: approve ? approved : rejected,
        decidedAt: DateTime.now(),
        decidedBy: by,
      );

  Map<String, dynamic> toDbRow() => {
        'id': id,
        'item_id': itemId,
        'item_name': itemName,
        'unit': unit,
        'qty': qty,
        'unit_cost': unitCost,
        'take_out_of_use': takeOutOfUse,
        'reason': reason,
        'requested_at': requestedAt.toUtc().toIso8601String(),
        'requested_by': requestedBy,
        'status': status,
        'decided_at': decidedAt?.toUtc().toIso8601String(),
        'decided_by': decidedBy,
      };

  static double _d(dynamic v) => v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0.0;

  factory StockWriteOff.fromDbRow(Map<String, dynamic> r) => StockWriteOff(
        id: r['id']?.toString() ?? '',
        itemId: r['item_id']?.toString() ?? '',
        itemName: r['item_name']?.toString() ?? '',
        unit: r['unit']?.toString() ?? '',
        qty: _d(r['qty']),
        unitCost: _d(r['unit_cost']),
        takeOutOfUse: r['take_out_of_use'] == true,
        reason: r['reason']?.toString() ?? '',
        requestedAt: DateTime.tryParse(r['requested_at']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
        requestedBy: r['requested_by']?.toString() ?? '',
        status: const [approved, rejected].contains(r['status']?.toString()) ? r['status'].toString() : pending,
        decidedAt: DateTime.tryParse(r['decided_at']?.toString() ?? '')?.toLocal(),
        decidedBy: r['decided_by']?.toString(),
      );
}
