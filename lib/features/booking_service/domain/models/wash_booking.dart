import 'package:bishe_car_wash/core/localization/app_strings.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/bay_station.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/service_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_package.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';

class WashBooking {
  final String id;
  final String customerName;
  final String customerPhone;
  final ServiceType serviceType;
  final String? deliveryLocation; // Bishoftu street/landmark for mobile van
  final CarType carType;
  final String licensePlate;
  final WashPackage package;
  final WashStatus status;
  final BayType? assignedBay;
  final String? assignedWasherId;
  final String? assignedWasherName; // all assigned names, e.g. "abebe, kebede"
  /// Washers responsible for this car (tips, damage, missed spots). One or more.
  /// Null on older bookings: then [assignedWasherId] alone is the assigned washer.
  final List<String>? assignedWasherIds;
  /// Washers present when Start Wash was pressed: they share this car's commission.
  final List<String>? crewWasherIds;
  /// Washers ticked for the tip at payment (shared equally). Null: the assigned washers.
  final List<String>? tipWasherIds;
  /// Washers whose part of a digital tip the desk has paid in cash (tapped Paid).
  final List<String>? tipPaidWasherIds;
  /// Desk that owns this car and collects its payment: 'cashier' or 'manager' (the desk
  /// that registered it, or the one it was transferred to). Null: any desk (online bookings).
  final String? ownerDesk;
  final DateTime? washStartedAt;
  /// 4-digit code sent to the customer at Start Wash: needed to track this car.
  final String? trackCode;
  /// Missed car approved on a later day: its commission goes into the reporting
  /// desk's payout on this day (yyyy-mm-dd). Null for normal bookings.
  final String? lateCommissionDay;
  /// Missed car note, e.g. "Late entry: reported by Cashier, approved by Admin".
  final String? lateNote;
  final PaymentInfo payment;
  final DateTime createdAt;
  final DateTime? scheduledTime;
  final DateTime? completedAt;
  final bool commissionLogged;
  final bool isPhoneBooking;
  final String? gpsCoordinates;
  final bool isCarpet;
  final String? carpetType; // 'type_a' or 'type_b'
  final double? carpetAreaSqMeters;
  final String? carpetDimensions;
  final double? customTotalPrice;
  final List<String>? selectedServices;
  final bool isOnlineBooking;
  final bool isPostponed;
  final String? postponedReason;
  final DateTime? postponedAt;
  final String? postponedByRole;
  final bool isHandedOverToManager;
  final String? handedOverBy;
  final String? handoverNote;
  final DateTime? handedOverAt;
  /// Catalog price at booking (package / services + delivery fee, or carpet area price).
  final double? standardPrice;
  /// Who agreed a negotiated price, e.g. "Cashier • Chaltu". Null when the standard price applies.
  final String? priceSetBy;
  /// Single services added on top of a package (e.g. Gold + Engine wash).
  final List<String>? addOnServices;
  /// Order changes made while washing: one line each (what was added/removed, price, who, when).
  final List<String>? orderChanges;

  /// Loyalty at this visit: the level it was charged at ('silver', 'gold', 'platinum'), its
  /// discount (percent), the price before that discount, and the car's counters before this visit
  /// (to tell at payment whether the car reaches a new level).
  final String? loyaltyLevel;
  final double loyaltyPercent;
  final double? loyaltyBase;
  final int? loyaltyWashes;
  final double? loyaltyMoney;

  const WashBooking({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.serviceType,
    this.deliveryLocation,
    required this.carType,
    required this.licensePlate,
    required this.package,
    this.status = WashStatus.pending,
    this.assignedBay,
    this.assignedWasherId,
    this.assignedWasherName,
    this.assignedWasherIds,
    this.crewWasherIds,
    this.tipWasherIds,
    this.tipPaidWasherIds,
    this.ownerDesk,
    this.washStartedAt,
    this.trackCode,
    this.lateCommissionDay,
    this.lateNote,
    required this.payment,
    required this.createdAt,
    this.scheduledTime,
    this.completedAt,
    this.commissionLogged = false,
    this.isPhoneBooking = false,
    this.gpsCoordinates,
    this.isCarpet = false,
    this.carpetType,
    this.carpetAreaSqMeters,
    this.carpetDimensions,
    this.customTotalPrice,
    this.selectedServices,
    this.isOnlineBooking = false,
    this.isPostponed = false,
    this.postponedReason,
    this.postponedAt,
    this.postponedByRole,
    this.isHandedOverToManager = false,
    this.handedOverBy,
    this.handoverNote,
    this.handedOverAt,
    this.standardPrice,
    this.priceSetBy,
    this.addOnServices,
    this.orderChanges,
    this.loyaltyLevel,
    this.loyaltyPercent = 0,
    this.loyaltyBase,
    this.loyaltyWashes,
    this.loyaltyMoney,
  });

  /// Assigned washer ids (one or more; empty when none).
  /// Who shares the tip: the washers ticked at payment, else the assigned washers.
  List<String> get tipRecipientIds =>
      (tipWasherIds != null && tipWasherIds!.isNotEmpty) ? tipWasherIds! : assignedWasherIdList;

  List<String> get assignedWasherIdList {
    if (assignedWasherIds != null && assignedWasherIds!.isNotEmpty) return assignedWasherIds!;
    if (assignedWasherId != null && assignedWasherId!.isNotEmpty) return [assignedWasherId!];
    return const [];
  }

  /// The loyalty discount on this visit in birr (0 when none).
  double get loyaltyDiscount =>
      (loyaltyPercent > 0 && loyaltyBase != null && loyaltyBase! > totalPrice) ? loyaltyBase! - totalPrice : 0;

  double get totalPrice {
    if (customTotalPrice != null && customTotalPrice! > 0) return customTotalPrice!;
    if (payment.amount > 0) return payment.amount;
    return package.getPriceFor(carType);
  }

  String get serviceDisplayName {
    if (isCarpet) {
      final dims = carpetDimensions != null && carpetDimensions!.isNotEmpty ? ' ($carpetDimensions)' : '';
      return '${carpetType == "type_b" ? "Deep Clean (Type B)" : "Standard Clean (Type A)"}$dims';
    }
    if (selectedServices != null && selectedServices!.isNotEmpty) {
      if (selectedServices!.length <= 2) {
        return selectedServices!.join(' + ');
      }
      return '${selectedServices!.first} (+${selectedServices!.length - 1} services)';
    }
    return package.name;
  }

  String localizedServiceDisplayName(dynamic lang) {
    if (isCarpet) {
      // Screens pass the language either as AppLanguage or as its code ('EN', 'om', ...).
      final appLang = lang is AppLanguage ? lang : AppLanguage.fromCode(lang?.toString() ?? 'en');
      final dims = carpetDimensions != null && carpetDimensions!.isNotEmpty ? ' ($carpetDimensions)' : '';
      final carpetName = carpetType == 'type_b' ? AppStrings.get('carpetTypeB', appLang) : AppStrings.get('carpetTypeA', appLang);
      return '$carpetName$dims';
    }
    if (selectedServices != null && selectedServices!.isNotEmpty) {
      final localizedList = selectedServices!.map((s) => AppStrings.translateServiceName(s, lang)).toList();
      if (localizedList.length <= 2) {
        return localizedList.join(' + ');
      }
      return '${localizedList.first} (+${localizedList.length - 1})';
    }
    final code = lang is AppLanguage ? lang.code : (lang?.toString() ?? 'en');
    final pkgName = package.localizedName(code);
    if (addOnServices != null && addOnServices!.isNotEmpty) {
      return '$pkgName + ${addOnServices!.map((s) => AppStrings.translateServiceName(s, lang)).join(' + ')}';
    }
    return pkgName;
  }

  WashBooking copyWith({
    String? id,
    String? customerName,
    String? customerPhone,
    ServiceType? serviceType,
    String? deliveryLocation,
    CarType? carType,
    String? licensePlate,
    WashPackage? package,
    WashStatus? status,
    BayType? assignedBay,
    String? assignedWasherId,
    String? assignedWasherName,
    List<String>? assignedWasherIds,
    List<String>? crewWasherIds,
    List<String>? tipWasherIds,
    List<String>? tipPaidWasherIds,
    String? ownerDesk,
    DateTime? washStartedAt,
    String? trackCode,
    String? lateCommissionDay,
    String? lateNote,
    PaymentInfo? payment,
    DateTime? createdAt,
    DateTime? scheduledTime,
    DateTime? completedAt,
    bool? commissionLogged,
    bool? isPhoneBooking,
    String? gpsCoordinates,
    bool? isCarpet,
    String? carpetType,
    double? carpetAreaSqMeters,
    String? carpetDimensions,
    double? customTotalPrice,
    List<String>? selectedServices,
    bool? isOnlineBooking,
    bool? isPostponed,
    String? postponedReason,
    DateTime? postponedAt,
    String? postponedByRole,
    bool? isHandedOverToManager,
    String? handedOverBy,
    String? handoverNote,
    DateTime? handedOverAt,
    double? standardPrice,
    String? priceSetBy,
    List<String>? addOnServices,
    List<String>? orderChanges,
    String? loyaltyLevel,
    double? loyaltyPercent,
    double? loyaltyBase,
    int? loyaltyWashes,
    double? loyaltyMoney,
    bool clearAssignedBay = false,
  }) {
    return WashBooking(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      serviceType: serviceType ?? this.serviceType,
      deliveryLocation: deliveryLocation ?? this.deliveryLocation,
      carType: carType ?? this.carType,
      licensePlate: licensePlate ?? this.licensePlate,
      package: package ?? this.package,
      status: status ?? this.status,
      assignedBay: clearAssignedBay ? null : (assignedBay ?? this.assignedBay),
      assignedWasherId: assignedWasherId ?? this.assignedWasherId,
      assignedWasherName: assignedWasherName ?? this.assignedWasherName,
      assignedWasherIds: assignedWasherIds ?? this.assignedWasherIds,
      crewWasherIds: crewWasherIds ?? this.crewWasherIds,
      tipWasherIds: tipWasherIds ?? this.tipWasherIds,
      tipPaidWasherIds: tipPaidWasherIds ?? this.tipPaidWasherIds,
      ownerDesk: ownerDesk ?? this.ownerDesk,
      washStartedAt: washStartedAt ?? this.washStartedAt,
      trackCode: trackCode ?? this.trackCode,
      lateCommissionDay: lateCommissionDay ?? this.lateCommissionDay,
      lateNote: lateNote ?? this.lateNote,
      payment: payment ?? this.payment,
      createdAt: createdAt ?? this.createdAt,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      completedAt: completedAt ?? this.completedAt,
      commissionLogged: commissionLogged ?? this.commissionLogged,
      isPhoneBooking: isPhoneBooking ?? this.isPhoneBooking,
      gpsCoordinates: gpsCoordinates ?? this.gpsCoordinates,
      isCarpet: isCarpet ?? this.isCarpet,
      carpetType: carpetType ?? this.carpetType,
      carpetAreaSqMeters: carpetAreaSqMeters ?? this.carpetAreaSqMeters,
      carpetDimensions: carpetDimensions ?? this.carpetDimensions,
      customTotalPrice: customTotalPrice ?? this.customTotalPrice,
      selectedServices: selectedServices ?? this.selectedServices,
      isOnlineBooking: isOnlineBooking ?? this.isOnlineBooking,
      isPostponed: isPostponed ?? this.isPostponed,
      postponedReason: postponedReason ?? this.postponedReason,
      postponedAt: postponedAt ?? this.postponedAt,
      postponedByRole: postponedByRole ?? this.postponedByRole,
      isHandedOverToManager: isHandedOverToManager ?? this.isHandedOverToManager,
      handedOverBy: handedOverBy ?? this.handedOverBy,
      handoverNote: handoverNote ?? this.handoverNote,
      handedOverAt: handedOverAt ?? this.handedOverAt,
      standardPrice: standardPrice ?? this.standardPrice,
      priceSetBy: priceSetBy ?? this.priceSetBy,
      addOnServices: addOnServices ?? this.addOnServices,
      orderChanges: orderChanges ?? this.orderChanges,
      loyaltyLevel: loyaltyLevel ?? this.loyaltyLevel,
      loyaltyPercent: loyaltyPercent ?? this.loyaltyPercent,
      loyaltyBase: loyaltyBase ?? this.loyaltyBase,
      loyaltyWashes: loyaltyWashes ?? this.loyaltyWashes,
      loyaltyMoney: loyaltyMoney ?? this.loyaltyMoney,
    );
  }
}
