/// A car or carpet that was washed and paid but never registered at the desk.
///
/// The Cashier or Operational Manager reports it (same day only); the Admin checks
/// it (e.g. on CCTV) and approves or rejects it. The Admin can also record one for
/// any date, approved at once. On approval it becomes a normal paid booking dated
/// on the day it was washed; its washer commission goes into the reporting desk's
/// next payout.
class MissedCarRequest {
  static const String pending = 'pending';
  static const String approved = 'approved';
  static const String rejected = 'rejected';

  /// Who received the money: the desk that took the cash, or the Admin's bank account.
  static const String toCashier = 'cashier';
  static const String toManager = 'manager';
  static const String toAdminBank = 'admin_bank';

  final String id;
  final DateTime createdAt;
  final String requestedBy; // staff name
  final String requestedRole; // 'cashier', 'manager' or 'admin'
  final String status; // pending / approved / rejected
  final String plate;
  final bool isCarpet;
  final String packageId;
  final String packageName;
  final String carType; // CarType.name
  final double price;
  final double tip;
  final DateTime washedAt;
  final String paymentMethod; // PaymentMethod.name
  final String receivedBy; // toCashier / toManager / toAdminBank
  final String? transactionRef;
  /// Which station phone the digital money went to ('manager' / 'brighten'); null for cash.
  final String? paidToPhone;
  final List<String> washerIds;
  final String reason;
  final String? decidedBy;
  final DateTime? decidedAt;
  final String? decisionNote;
  final String? bookingId;

  /// How it was served, mirroring the booking screen: ServiceType.name
  /// (walkInStation / valetPickUp / atHomeMobile).
  final String serviceType;

  /// Car: the ticked custom detailing services (names); null when a preset package
  /// was chosen.
  final List<String>? selectedServices;

  /// Carpet: 'type_a' / 'type_b', area and the measured size (e.g. "3.0m x 2.0m").
  final String? carpetType;
  final double? carpetAreaSqMeters;
  final String? carpetDimensions;

  const MissedCarRequest({
    required this.id,
    required this.createdAt,
    required this.requestedBy,
    required this.requestedRole,
    required this.status,
    required this.plate,
    required this.isCarpet,
    required this.packageId,
    required this.packageName,
    required this.carType,
    required this.price,
    required this.tip,
    required this.washedAt,
    required this.paymentMethod,
    required this.receivedBy,
    this.transactionRef,
    this.paidToPhone,
    required this.washerIds,
    required this.reason,
    this.decidedBy,
    this.decidedAt,
    this.decisionNote,
    this.bookingId,
    this.serviceType = 'walkInStation',
    this.selectedServices,
    this.carpetType,
    this.carpetAreaSqMeters,
    this.carpetDimensions,
  });

  bool get isPending => status == pending;

  /// The desk whose money totals and next commission payout include this car:
  /// the desk that took the cash, or for money paid into the Admin's bank account,
  /// the desk that reported it.
  String get collectingRole {
    if (receivedBy == toCashier || receivedBy == toManager) return receivedBy;
    return requestedRole;
  }

  MissedCarRequest decide({
    required String status,
    required String by,
    String? note,
    String? bookingId,
  }) =>
      MissedCarRequest(
        id: id,
        createdAt: createdAt,
        requestedBy: requestedBy,
        requestedRole: requestedRole,
        status: status,
        plate: plate,
        isCarpet: isCarpet,
        packageId: packageId,
        packageName: packageName,
        carType: carType,
        price: price,
        tip: tip,
        washedAt: washedAt,
        paymentMethod: paymentMethod,
        receivedBy: receivedBy,
        transactionRef: transactionRef,
        paidToPhone: paidToPhone,
        washerIds: washerIds,
        reason: reason,
        decidedBy: by,
        decidedAt: DateTime.now(),
        decisionNote: note,
        bookingId: bookingId ?? this.bookingId,
        serviceType: serviceType,
        selectedServices: selectedServices,
        carpetType: carpetType,
        carpetAreaSqMeters: carpetAreaSqMeters,
        carpetDimensions: carpetDimensions,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'created_at': createdAt.toUtc().toIso8601String(),
        'requested_by': requestedBy,
        'requested_role': requestedRole,
        'status': status,
        'plate': plate,
        'is_carpet': isCarpet,
        'package_id': packageId,
        'package_name': packageName,
        'car_type': carType,
        'price': price,
        'tip': tip,
        'washed_at': washedAt.toUtc().toIso8601String(),
        'payment_method': paymentMethod,
        'received_by': receivedBy,
        'transaction_ref': transactionRef,
        // Sent only when set, so cash reports still save where the column is not added yet.
        if (paidToPhone != null) 'paid_to_phone': paidToPhone,
        'washer_ids': washerIds,
        'reason': reason,
        'decided_by': decidedBy,
        'decided_at': decidedAt?.toUtc().toIso8601String(),
        'decision_note': decisionNote,
        'booking_id': bookingId,
        'service_type': serviceType,
        'selected_services': selectedServices,
        'carpet_type': carpetType,
        'carpet_area': carpetAreaSqMeters,
        'carpet_dimensions': carpetDimensions,
      };

  static DateTime? _date(dynamic v) => v == null ? null : DateTime.tryParse(v.toString())?.toLocal();
  static double _num(dynamic v) => v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0.0;

  static MissedCarRequest? fromJson(dynamic j) {
    if (j is! Map) return null;
    final id = j['id']?.toString() ?? '';
    final washedAt = _date(j['washed_at']);
    if (id.isEmpty || washedAt == null) return null;
    final ids = j['washer_ids'];
    final services = j['selected_services'];
    final area = j['carpet_area'];
    return MissedCarRequest(
      id: id,
      createdAt: _date(j['created_at']) ?? DateTime.now(),
      requestedBy: j['requested_by']?.toString() ?? '',
      requestedRole: j['requested_role']?.toString() ?? 'cashier',
      status: j['status']?.toString() ?? pending,
      plate: j['plate']?.toString() ?? '',
      isCarpet: j['is_carpet'] == true,
      packageId: j['package_id']?.toString() ?? '',
      packageName: j['package_name']?.toString() ?? '',
      carType: j['car_type']?.toString() ?? 'automobile',
      price: _num(j['price']),
      tip: _num(j['tip']),
      washedAt: washedAt,
      paymentMethod: j['payment_method']?.toString() ?? 'cash',
      receivedBy: j['received_by']?.toString() ?? toCashier,
      transactionRef: j['transaction_ref']?.toString(),
      paidToPhone: j['paid_to_phone']?.toString(),
      washerIds: ids is List ? ids.map((e) => e.toString()).toList() : const [],
      reason: j['reason']?.toString() ?? '',
      decidedBy: j['decided_by']?.toString(),
      decidedAt: _date(j['decided_at']),
      decisionNote: j['decision_note']?.toString(),
      bookingId: j['booking_id']?.toString(),
      serviceType: j['service_type']?.toString() ?? 'walkInStation',
      selectedServices: services is List ? services.map((e) => e.toString()).toList() : null,
      carpetType: j['carpet_type']?.toString(),
      carpetAreaSqMeters: area == null ? null : _num(area),
      carpetDimensions: j['carpet_dimensions']?.toString(),
    );
  }
}
