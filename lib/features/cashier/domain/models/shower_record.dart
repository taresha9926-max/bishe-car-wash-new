import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';

class ShowerRecord {
  final String id;
  final int userCount;
  final double unitPrice; // ETB per person
  final double totalAmount; // userCount * unitPrice
  final PaymentMethod paymentMethod;
  final DateTime recordedAt;
  final String recordedBy;
  final String recordedByRole; // 'cashier' or 'operationalManager'
  final String? receiptScreenshot;
  final String? transactionRef;
  final String? notes;
  /// Account the customer paid to ('manager', 'brighten', 'owner') and its manual check.
  final String? paidToPhone;
  final String? confirmStatus; // 'pending' (or null), 'confirmed', 'notReceived'
  final String? confirmedBy;
  final DateTime? confirmedAt;

  const ShowerRecord({
    required this.id,
    required this.userCount,
    required this.unitPrice,
    required this.totalAmount,
    this.paymentMethod = PaymentMethod.cash,
    required this.recordedAt,
    required this.recordedBy,
    this.recordedByRole = 'cashier',
    this.receiptScreenshot,
    this.transactionRef,
    this.notes,
    this.paidToPhone,
    this.confirmStatus,
    this.confirmedBy,
    this.confirmedAt,
  });

  bool get isCash => paymentMethod == PaymentMethod.cash;
  bool get isDigital => paymentMethod != PaymentMethod.cash;

  ShowerRecord copyWith({
    String? id,
    int? userCount,
    double? unitPrice,
    double? totalAmount,
    PaymentMethod? paymentMethod,
    DateTime? recordedAt,
    String? recordedBy,
    String? recordedByRole,
    String? receiptScreenshot,
    String? transactionRef,
    String? notes,
    String? paidToPhone,
    String? confirmStatus,
    String? confirmedBy,
    DateTime? confirmedAt,
  }) {
    return ShowerRecord(
      id: id ?? this.id,
      userCount: userCount ?? this.userCount,
      unitPrice: unitPrice ?? this.unitPrice,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      recordedAt: recordedAt ?? this.recordedAt,
      recordedBy: recordedBy ?? this.recordedBy,
      recordedByRole: recordedByRole ?? this.recordedByRole,
      receiptScreenshot: receiptScreenshot ?? this.receiptScreenshot,
      transactionRef: transactionRef ?? this.transactionRef,
      notes: notes ?? this.notes,
      paidToPhone: paidToPhone ?? this.paidToPhone,
      confirmStatus: confirmStatus ?? this.confirmStatus,
      confirmedBy: confirmedBy ?? this.confirmedBy,
      confirmedAt: confirmedAt ?? this.confirmedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userCount': userCount,
      'unitPrice': unitPrice,
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod.name,
      'recordedAt': recordedAt.toIso8601String(),
      'recordedBy': recordedBy,
      'recordedByRole': recordedByRole,
      'receiptScreenshot': receiptScreenshot,
      'transactionRef': transactionRef,
      'notes': notes,
      if (paidToPhone != null) 'paidToPhone': paidToPhone,
      if (confirmStatus != null) 'confirmStatus': confirmStatus,
      if (confirmedBy != null) 'confirmedBy': confirmedBy,
      if (confirmedAt != null) 'confirmedAt': confirmedAt!.toIso8601String(),
    };
  }

  factory ShowerRecord.fromJson(Map<String, dynamic> json) {
    PaymentMethod method = PaymentMethod.cash;
    try {
      final methodStr = json['paymentMethod']?.toString() ?? 'cash';
      method = PaymentMethod.values.firstWhere(
        (m) => m.name.toLowerCase() == methodStr.toLowerCase(),
        orElse: () => PaymentMethod.cash,
      );
    } catch (_) {}

    return ShowerRecord(
      id: json['id']?.toString() ?? '',
      userCount: (json['userCount'] as num?)?.toInt() ?? 1,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 50.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 50.0,
      paymentMethod: method,
      recordedAt: DateTime.tryParse(json['recordedAt']?.toString() ?? '') ?? DateTime.now(),
      recordedBy: json['recordedBy']?.toString() ?? 'Cashier',
      recordedByRole: json['recordedByRole']?.toString() ?? 'cashier',
      receiptScreenshot: json['receiptScreenshot']?.toString(),
      transactionRef: json['transactionRef']?.toString(),
      notes: json['notes']?.toString(),
      paidToPhone: json['paidToPhone']?.toString(),
      confirmStatus: json['confirmStatus']?.toString(),
      confirmedBy: json['confirmedBy']?.toString(),
      confirmedAt: DateTime.tryParse(json['confirmedAt']?.toString() ?? ''),
    );
  }

  // ---- shower_records table row (times saved in UTC) ----
  Map<String, dynamic> toDbRow() => {
    'id': id,
    'user_count': userCount,
    'unit_price': unitPrice,
    'total_amount': totalAmount,
    'payment_method': paymentMethod.name,
    'recorded_at': recordedAt.toUtc().toIso8601String(),
    'recorded_by': recordedBy,
    'recorded_by_role': recordedByRole,
    'receipt_screenshot': receiptScreenshot,
    'transaction_ref': transactionRef,
    'notes': notes,
    'paid_to_phone': paidToPhone,
    'confirm_status': confirmStatus,
    'confirmed_by': confirmedBy,
    'confirmed_at': confirmedAt?.toUtc().toIso8601String(),
  };

  static ShowerRecord fromDbRow(Map<String, dynamic> r) {
    double n(dynamic v) => v is num ? v.toDouble() : (double.tryParse(v?.toString() ?? '') ?? 0.0);
    DateTime? t(dynamic v) => DateTime.tryParse(v?.toString() ?? '')?.toLocal();
    return ShowerRecord.fromJson({
      'id': r['id'],
      'userCount': n(r['user_count']).toInt(),
      'unitPrice': n(r['unit_price']),
      'totalAmount': n(r['total_amount']),
      'paymentMethod': r['payment_method'],
      'recordedAt': (t(r['recorded_at']) ?? DateTime.now()).toIso8601String(),
      'recordedBy': r['recorded_by'],
      'recordedByRole': r['recorded_by_role'],
      'receiptScreenshot': r['receipt_screenshot'],
      'transactionRef': r['transaction_ref'],
      'notes': r['notes'],
      'paidToPhone': r['paid_to_phone'],
      'confirmStatus': r['confirm_status'],
      'confirmedBy': r['confirmed_by'],
      'confirmedAt': t(r['confirmed_at'])?.toIso8601String(),
    });
  }
}
