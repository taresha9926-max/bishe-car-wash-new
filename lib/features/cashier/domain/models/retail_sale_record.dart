import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';

/// Represents a direct retail merchandise sale recorded at the Cashier or
/// Operational Manager desk (0% VAT, 0% washer commission, tracked in COGS).
class RetailSaleRecord {
  final String id;
  final String itemId;
  final String itemName;
  final int quantity;
  final double unitPrice; // Selling price ETB per unit
  final double unitCost; // Purchase cost ETB per unit at time of sale
  final double totalAmount; // quantity * unitPrice
  final PaymentMethod paymentMethod;
  final DateTime recordedAt;
  final String recordedBy;
  final String recordedByRole; // 'cashier' or 'operationalManager'
  final String? customerName;
  final String? customerPhone;
  final String? transactionRef;
  final String? receiptScreenshot;
  final String? notes;
  /// Account the customer paid to ('manager', 'brighten', 'owner') and its manual check.
  final String? paidToPhone;
  final String? confirmStatus; // 'pending' (or null), 'confirmed', 'notReceived'
  final String? confirmedBy;
  final DateTime? confirmedAt;

  const RetailSaleRecord({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.unitPrice,
    this.unitCost = 0.0,
    required this.totalAmount,
    this.paymentMethod = PaymentMethod.cash,
    required this.recordedAt,
    required this.recordedBy,
    this.recordedByRole = 'cashier',
    this.customerName,
    this.customerPhone,
    this.transactionRef,
    this.receiptScreenshot,
    this.notes,
    this.paidToPhone,
    this.confirmStatus,
    this.confirmedBy,
    this.confirmedAt,
  });

  bool get isCash => paymentMethod == PaymentMethod.cash;
  bool get isDigital => paymentMethod != PaymentMethod.cash;
  double get totalCost => quantity * unitCost;

  RetailSaleRecord copyWith({
    String? id,
    String? itemId,
    String? itemName,
    int? quantity,
    double? unitPrice,
    double? unitCost,
    double? totalAmount,
    PaymentMethod? paymentMethod,
    DateTime? recordedAt,
    String? recordedBy,
    String? recordedByRole,
    String? customerName,
    String? customerPhone,
    String? transactionRef,
    String? receiptScreenshot,
    String? notes,
    String? paidToPhone,
    String? confirmStatus,
    String? confirmedBy,
    DateTime? confirmedAt,
  }) {
    return RetailSaleRecord(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      unitCost: unitCost ?? this.unitCost,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      recordedAt: recordedAt ?? this.recordedAt,
      recordedBy: recordedBy ?? this.recordedBy,
      recordedByRole: recordedByRole ?? this.recordedByRole,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      transactionRef: transactionRef ?? this.transactionRef,
      receiptScreenshot: receiptScreenshot ?? this.receiptScreenshot,
      notes: notes ?? this.notes,
      paidToPhone: paidToPhone ?? this.paidToPhone,
      confirmStatus: confirmStatus ?? this.confirmStatus,
      confirmedBy: confirmedBy ?? this.confirmedBy,
      confirmedAt: confirmedAt ?? this.confirmedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'itemId': itemId,
    'itemName': itemName,
    'quantity': quantity,
    'unitPrice': unitPrice,
    'unitCost': unitCost,
    'totalAmount': totalAmount,
    'paymentMethod': paymentMethod.name,
    'recordedAt': recordedAt.toIso8601String(),
    'recordedBy': recordedBy,
    'recordedByRole': recordedByRole,
    'customerName': customerName,
    'customerPhone': customerPhone,
    'transactionRef': transactionRef,
    'receiptScreenshot': receiptScreenshot,
    'notes': notes,
    if (paidToPhone != null) 'paidToPhone': paidToPhone,
    if (confirmStatus != null) 'confirmStatus': confirmStatus,
    if (confirmedBy != null) 'confirmedBy': confirmedBy,
    if (confirmedAt != null) 'confirmedAt': confirmedAt!.toIso8601String(),
  };

  factory RetailSaleRecord.fromJson(Map<String, dynamic> json) {
    final methodStr = json['paymentMethod']?.toString() ?? 'cash';
    final method = PaymentMethod.values.where((m) => m.name == methodStr).firstOrNull ?? PaymentMethod.cash;
    return RetailSaleRecord(
      id: json['id']?.toString() ?? '',
      itemId: json['itemId']?.toString() ?? '',
      itemName: json['itemName']?.toString() ?? 'Item',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      unitCost: (json['unitCost'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: method,
      recordedAt: DateTime.tryParse(json['recordedAt']?.toString() ?? '') ?? DateTime.now(),
      recordedBy: json['recordedBy']?.toString() ?? 'Cashier',
      recordedByRole: json['recordedByRole']?.toString() ?? 'cashier',
      customerName: json['customerName']?.toString(),
      customerPhone: json['customerPhone']?.toString(),
      transactionRef: json['transactionRef']?.toString(),
      receiptScreenshot: json['receiptScreenshot']?.toString(),
      notes: json['notes']?.toString(),
      paidToPhone: json['paidToPhone']?.toString(),
      confirmStatus: json['confirmStatus']?.toString(),
      confirmedBy: json['confirmedBy']?.toString(),
      confirmedAt: DateTime.tryParse(json['confirmedAt']?.toString() ?? ''),
    );
  }

  // ---- retail_sales table row (times saved in UTC) ----
  Map<String, dynamic> toDbRow() => {
    'id': id,
    'item_id': itemId,
    'item_name': itemName,
    'quantity': quantity,
    'unit_price': unitPrice,
    'unit_cost': unitCost,
    'total_amount': totalAmount,
    'payment_method': paymentMethod.name,
    'recorded_at': recordedAt.toUtc().toIso8601String(),
    'recorded_by': recordedBy,
    'recorded_by_role': recordedByRole,
    'customer_name': customerName,
    'customer_phone': customerPhone,
    'transaction_ref': transactionRef,
    'receipt_screenshot': receiptScreenshot,
    'notes': notes,
    'paid_to_phone': paidToPhone,
    'confirm_status': confirmStatus,
    'confirmed_by': confirmedBy,
    'confirmed_at': confirmedAt?.toUtc().toIso8601String(),
  };

  static RetailSaleRecord fromDbRow(Map<String, dynamic> r) {
    double n(dynamic v) => v is num ? v.toDouble() : (double.tryParse(v?.toString() ?? '') ?? 0.0);
    DateTime? t(dynamic v) => DateTime.tryParse(v?.toString() ?? '')?.toLocal();
    return RetailSaleRecord.fromJson({
      'id': r['id'],
      'itemId': r['item_id'],
      'itemName': r['item_name'],
      'quantity': n(r['quantity']).toInt(),
      'unitPrice': n(r['unit_price']),
      'unitCost': n(r['unit_cost']),
      'totalAmount': n(r['total_amount']),
      'paymentMethod': r['payment_method'],
      'recordedAt': (t(r['recorded_at']) ?? DateTime.now()).toIso8601String(),
      'recordedBy': r['recorded_by'],
      'recordedByRole': r['recorded_by_role'],
      'customerName': r['customer_name'],
      'customerPhone': r['customer_phone'],
      'transactionRef': r['transaction_ref'],
      'receiptScreenshot': r['receipt_screenshot'],
      'notes': r['notes'],
      'paidToPhone': r['paid_to_phone'],
      'confirmStatus': r['confirm_status'],
      'confirmedBy': r['confirmed_by'],
      'confirmedAt': t(r['confirmed_at'])?.toIso8601String(),
    });
  }
}
