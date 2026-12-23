import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';

/// A numbered range of coupons the Admin gave an institution (e.g. 1–100).
class CreditCouponRange {
  final int from;
  final int to;

  const CreditCouponRange(this.from, this.to);

  bool contains(int n) => n >= from && n <= to;
  int get count => to - from + 1;

  Map<String, dynamic> toJson() => {'from': from, 'to': to};

  static CreditCouponRange? fromJson(dynamic j) {
    if (j is! Map) return null;
    final a = int.tryParse(j['from']?.toString() ?? '');
    final b = int.tryParse(j['to']?.toString() ?? '');
    if (a == null || b == null || a <= 0 || b < a) return null;
    return CreditCouponRange(a, b);
  }

  @override
  String toString() => '${from.toString().padLeft(4, '0')}–${to.toString().padLeft(4, '0')}';
}

/// An institution (government office, company) whose cars are washed on credit and paid
/// later (end of month or as agreed with the Admin). Only the Admin changes it.
class CreditCustomer {
  final String id;
  final String name;
  final String contactPerson;
  final String phone;
  final String tin;
  /// Payment terms, e.g. "End of month".
  final String terms;
  /// Plates allowed on credit. Empty: any car of the institution.
  final List<String> plates;
  final List<CreditCouponRange> couponRanges;
  /// Credit price per car type, for each car wash detailing service (its id) and each
  /// preset package (key [packageKey], e.g. "pkg:gold").
  final Map<String, Map<CarType, double>> prices;

  /// Key of a preset package in [prices].
  static String packageKey(String packageId) => 'pkg:$packageId';
  final bool isActive;
  final DateTime createdAt;

  const CreditCustomer({
    required this.id,
    required this.name,
    this.contactPerson = '',
    this.phone = '',
    this.tin = '',
    this.terms = '',
    this.plates = const [],
    this.couponRanges = const [],
    this.prices = const {},
    this.isActive = true,
    required this.createdAt,
  });

  /// Plates are compared without spaces, dashes or dots, in capitals ("ET 3-B98124" = "ET3B98124").
  static String normalizePlate(String p) => p.toUpperCase().replaceAll(RegExp(r'[\s\-\.]'), '');

  bool allowsPlate(String plate) {
    if (plates.isEmpty) return true;
    final n = normalizePlate(plate);
    return plates.any((p) => normalizePlate(p) == n);
  }

  bool couponInRange(int n) => couponRanges.any((r) => r.contains(n));

  double? priceFor(String serviceId, CarType carType) {
    final p = prices[serviceId]?[carType];
    return (p != null && p > 0) ? p : null;
  }

  /// Total credit price of [serviceIds] for [carType]; null when one of them has no credit price.
  double? totalFor(Iterable<String> serviceIds, CarType carType) {
    if (serviceIds.isEmpty) return null;
    var total = 0.0;
    for (final id in serviceIds) {
      final p = priceFor(id, carType);
      if (p == null) return null;
      total += p;
    }
    return total;
  }

  CreditCustomer copyWith({
    String? name,
    String? contactPerson,
    String? phone,
    String? tin,
    String? terms,
    List<String>? plates,
    List<CreditCouponRange>? couponRanges,
    Map<String, Map<CarType, double>>? prices,
    bool? isActive,
  }) =>
      CreditCustomer(
        id: id,
        name: name ?? this.name,
        contactPerson: contactPerson ?? this.contactPerson,
        phone: phone ?? this.phone,
        tin: tin ?? this.tin,
        terms: terms ?? this.terms,
        plates: plates ?? this.plates,
        couponRanges: couponRanges ?? this.couponRanges,
        prices: prices ?? this.prices,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt,
      );

  Map<String, dynamic> toDbRow() => {
        'id': id,
        'name': name,
        'contact_person': contactPerson,
        'phone': phone,
        'tin': tin,
        'terms': terms,
        'plates': plates,
        'coupon_ranges': [for (final r in couponRanges) r.toJson()],
        'prices': {
          for (final e in prices.entries) e.key: {for (final p in e.value.entries) p.key.name: p.value},
        },
        'is_active': isActive,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };

  factory CreditCustomer.fromDbRow(Map<String, dynamic> r) {
    final prices = <String, Map<CarType, double>>{};
    final rawPrices = r['prices'];
    if (rawPrices is Map) {
      for (final e in rawPrices.entries) {
        if (e.value is! Map) continue;
        final m = <CarType, double>{};
        for (final t in CarType.values) {
          final v = double.tryParse((e.value as Map)[t.name]?.toString() ?? '');
          if (v != null && v > 0) m[t] = v;
        }
        if (m.isNotEmpty) prices[e.key.toString()] = m;
      }
    }
    return CreditCustomer(
      id: r['id'].toString(),
      name: r['name']?.toString() ?? '',
      contactPerson: r['contact_person']?.toString() ?? '',
      phone: r['phone']?.toString() ?? '',
      tin: r['tin']?.toString() ?? '',
      terms: r['terms']?.toString() ?? '',
      plates: [
        for (final p in (r['plates'] is List ? r['plates'] as List : const []))
          if (p.toString().trim().isNotEmpty) p.toString().trim(),
      ],
      couponRanges: [
        for (final j in (r['coupon_ranges'] is List ? r['coupon_ranges'] as List : const []))
          if (CreditCouponRange.fromJson(j) != null) CreditCouponRange.fromJson(j)!,
      ],
      prices: prices,
      isActive: r['is_active'] != false,
      createdAt: DateTime.tryParse(r['created_at']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
    );
  }
}

/// One credit car settled at a desk with a signed coupon (the institution owes [amount]).
class CreditWash {
  final String customerId;
  final String customerName;
  final int couponNo;
  final String bookingId;
  final String plate;
  final CarType carType;
  final List<String> services;
  final double amount;
  final String driverName;
  /// The signed coupon's photo (picture or a storage reference).
  final String? couponPhoto;
  /// 'cashier', 'manager' or 'admin'.
  final String desk;
  final String recordedBy;
  final DateTime washedAt;

  const CreditWash({
    required this.customerId,
    required this.customerName,
    required this.couponNo,
    required this.bookingId,
    required this.plate,
    required this.carType,
    required this.services,
    required this.amount,
    required this.driverName,
    this.couponPhoto,
    required this.desk,
    required this.recordedBy,
    required this.washedAt,
  });

  String get couponLabel => couponNo.toString().padLeft(4, '0');

  Map<String, dynamic> toDbRow() => {
        'customer_id': customerId,
        'coupon_no': couponNo,
        'booking_id': bookingId,
        'customer_name': customerName,
        'plate': plate,
        'car_type': carType.name,
        'services': services,
        'amount': amount,
        'driver_name': driverName,
        'coupon_photo': couponPhoto,
        'desk': desk,
        'recorded_by': recordedBy,
        'washed_at': washedAt.toUtc().toIso8601String(),
      };

  factory CreditWash.fromDbRow(Map<String, dynamic> r) => CreditWash(
        customerId: r['customer_id']?.toString() ?? '',
        customerName: r['customer_name']?.toString() ?? '',
        couponNo: int.tryParse(r['coupon_no']?.toString() ?? '') ?? 0,
        bookingId: r['booking_id']?.toString() ?? '',
        plate: r['plate']?.toString() ?? '',
        carType: CarType.values.where((t) => t.name == r['car_type']?.toString()).firstOrNull ?? CarType.automobile,
        services: [for (final s in (r['services'] is List ? r['services'] as List : const [])) s.toString()],
        amount: double.tryParse(r['amount']?.toString() ?? '') ?? 0,
        driverName: r['driver_name']?.toString() ?? '',
        couponPhoto: r['coupon_photo']?.toString(),
        desk: r['desk']?.toString() ?? 'cashier',
        recordedBy: r['recorded_by']?.toString() ?? '',
        washedAt: DateTime.tryParse(r['washed_at']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
      );
}

/// Money an institution paid on its credit account (recorded by the Admin or the Accountant).
class CreditPayment {
  static const accounts = ['brighten', 'owner', 'manager', 'bank', 'cash'];

  final String id;
  final String customerId;
  final double amount;
  final DateTime paidAt;
  /// Where the money went: 'brighten', 'owner', 'manager', 'bank' or 'cash'.
  final String account;
  final String reference;
  final String note;
  final String recordedBy;
  final String recordedByRole;

  const CreditPayment({
    required this.id,
    required this.customerId,
    required this.amount,
    required this.paidAt,
    required this.account,
    this.reference = '',
    this.note = '',
    required this.recordedBy,
    required this.recordedByRole,
  });

  Map<String, dynamic> toDbRow() => {
        'id': id,
        'customer_id': customerId,
        'amount': amount,
        'paid_at': paidAt.toUtc().toIso8601String(),
        'account': account,
        'reference': reference,
        'note': note,
        'recorded_by': recordedBy,
        'recorded_by_role': recordedByRole,
      };

  factory CreditPayment.fromDbRow(Map<String, dynamic> r) => CreditPayment(
        id: r['id'].toString(),
        customerId: r['customer_id']?.toString() ?? '',
        amount: double.tryParse(r['amount']?.toString() ?? '') ?? 0,
        paidAt: DateTime.tryParse(r['paid_at']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
        account: r['account']?.toString() ?? 'brighten',
        reference: r['reference']?.toString() ?? '',
        note: r['note']?.toString() ?? '',
        recordedBy: r['recorded_by']?.toString() ?? '',
        recordedByRole: r['recorded_by_role']?.toString() ?? 'admin',
      );
}

/// What an institution washed and paid in total, and what it still owes.
class CreditBalance {
  final double washed;
  final int cars;
  final double paid;

  const CreditBalance({this.washed = 0, this.cars = 0, this.paid = 0});

  double get balance => washed - paid;
}
