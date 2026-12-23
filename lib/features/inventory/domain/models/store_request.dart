/// The Storekeeper asks the Admin to buy items that run low (or the app lists them itself).
/// One request holds one or more items with their stock when it was sent.
class StoreRequest {
  static const String open = 'open';
  static const String done = 'done';
  /// An item of kind [repairKind] is an asset the Storekeeper reports as needing repair.
  static const String repairKind = 'repair';
  static String assetRepairId(String assetId) => 'asset:$assetId';

  final String id;
  final DateTime requestedAt;
  final String requestedBy;
  /// [{id, name, unit, stock, min}] at the time of the request.
  final List<Map<String, dynamic>> items;
  final String note;
  final String status;
  final String? doneBy;
  final DateTime? doneAt;

  const StoreRequest({
    required this.id,
    required this.requestedAt,
    required this.requestedBy,
    required this.items,
    this.note = '',
    this.status = open,
    this.doneBy,
    this.doneAt,
  });

  bool get isOpen => status == open;

  Set<String> get itemIds => {for (final i in items) i['id']?.toString() ?? ''};

  StoreRequest markDone(String by, DateTime at) => StoreRequest(
        id: id,
        requestedAt: requestedAt,
        requestedBy: requestedBy,
        items: items,
        note: note,
        status: done,
        doneBy: by,
        doneAt: at,
      );

  Map<String, dynamic> toDbRow() => {
        'id': id,
        'requested_at': requestedAt.toUtc().toIso8601String(),
        'requested_by': requestedBy,
        'items': items,
        'note': note,
        'status': status,
        'done_by': doneBy,
        'done_at': doneAt?.toUtc().toIso8601String(),
      };

  factory StoreRequest.fromDbRow(Map<String, dynamic> r) => StoreRequest(
        id: r['id'].toString(),
        requestedAt: DateTime.tryParse(r['requested_at']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
        requestedBy: r['requested_by']?.toString() ?? '',
        items: [
          for (final e in (r['items'] is List ? r['items'] as List : const []))
            if (e is Map) Map<String, dynamic>.from(e),
        ],
        note: r['note']?.toString() ?? '',
        status: r['status']?.toString() ?? open,
        doneBy: r['done_by']?.toString(),
        doneAt: DateTime.tryParse(r['done_at']?.toString() ?? '')?.toLocal(),
      );
}
