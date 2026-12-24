import 'package:bishe_car_wash/features/booking_service/domain/models/loyalty.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_batch.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'package:bishe_car_wash/core/utils/photo_store.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_purchase.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_item.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_write_off.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/storekeeper_closing.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/store_request.dart';
import 'package:bishe_car_wash/features/admin/domain/models/credit_customer.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_desk_line.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:bishe_car_wash/core/utils/local_storage_helper.dart';
import 'package:bishe_car_wash/features/admin/domain/models/commission_log.dart';
import 'package:bishe_car_wash/features/admin/domain/models/commission_disbursement.dart';
import 'package:bishe_car_wash/features/admin/domain/models/washer_shift_attendance.dart';
import 'package:bishe_car_wash/features/admin/domain/models/missed_car_request.dart';
import 'package:bishe_car_wash/features/admin/domain/models/petty_cash_expense.dart';
import 'package:bishe_car_wash/features/admin/domain/models/deleted_record.dart';
import 'package:bishe_car_wash/features/admin/domain/models/salary_payment.dart';
import 'package:bishe_car_wash/features/admin/domain/models/account_transfer.dart';
import 'package:bishe_car_wash/features/admin/domain/models/monthly_expense.dart';
import 'package:bishe_car_wash/features/admin/domain/models/tip_payout_sheet.dart';
import 'package:bishe_car_wash/features/admin/domain/models/held_cash.dart';
import 'package:bishe_car_wash/features/admin/domain/models/bank_deposit_record.dart';
import 'package:bishe_car_wash/features/admin/domain/models/pending_approval_request.dart';
import 'package:bishe_car_wash/features/admin/domain/models/daily_financial_closing.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_credential.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_member.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/auth_roles/data/pending_write_queue.dart';
import 'package:bishe_car_wash/features/auth_roles/data/staff_session_store.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/bay_station.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_wash_service_item.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/service_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_booking.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_package.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/booking_service/domain/repositories/i_wash_repository.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/welcome/domain/models/customer_feedback.dart';
import 'package:bishe_car_wash/features/welcome/domain/models/tiktok_ad_video.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/fixed_asset.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/consumable_item.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/daily_handover.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_transaction.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/bank_incoming_transaction.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/retail_sale_record.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/payguard_phone.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/sentinel_config.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_record.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_action_event.dart';

class SupabaseWashRepositoryImpl implements IWashRepository {
  static const String _handoverMetaPrefix = '[HANDOVER_META:';

  static String? extractCleanNotes(String? rawNotes) {
    if (rawNotes == null) return null;
    final idx = rawNotes.indexOf(_handoverMetaPrefix);
    final trimmed = (idx == -1 ? rawNotes : rawNotes.substring(0, idx)).trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static String encodeClosingNotesWithMeta(DailyFinancialClosing closing) {
    final cleanNote = extractCleanNotes(closing.notes);
    final meta = {
      'shiftType': closing.shiftType,
      'closedByRole': closing.closedByRole,
      'handoverTo': closing.handoverTo,
      'handoverCashAmount': closing.handoverCashAmount,
      'isHandoverAccepted': closing.isHandoverAccepted,
      'acceptedByName': closing.acceptedByName,
      'acceptedAt': closing.acceptedAt?.toIso8601String(),
      'carriedCashAmount': closing.carriedCashAmount,
      'handoverMethod': closing.handoverMethod,
      'handoverOtp': closing.handoverOtp,
      'bankAccountName': closing.bankAccountName,
      'bankAccountNumber': closing.bankAccountNumber,
      'depositSlipRef': closing.depositSlipRef,
      'carpetsCleanedCount': closing.carpetsCleanedCount,
      'carpetRevenue': closing.carpetRevenue,
      'showerUsersCount': closing.showerUsersCount,
      'showerRevenue': closing.showerRevenue,
      'retailSalesCount': closing.retailSalesCount,
      'retailRevenue': closing.retailRevenue,
      'retailCogs': closing.retailCogs,
      'totalTipsAmount': closing.totalTipsAmount,
      if (closing.digitalCheckWarning != null) 'digitalCheckWarning': closing.digitalCheckWarning,
      if (closing.adminCorrections.isNotEmpty) 'adminCorrections': closing.adminCorrections,
      if (closing.expectedCash != null) 'expectedCash': closing.expectedCash,
      if (closing.countedCash != null) 'countedCash': closing.countedCash,
      if (closing.floatKept > 0) 'floatKept': closing.floatKept,
      if (closing.varianceReason != null && closing.varianceReason!.isNotEmpty) 'varianceReason': closing.varianceReason,
    };
    final tag = '$_handoverMetaPrefix${jsonEncode(meta)}]';
    return (cleanNote == null || cleanNote.isEmpty) ? tag : '$cleanNote\n$tag';
  }

  static double _safeDouble(dynamic val, [double fallback = 0.0]) {
    if (val == null) return fallback;
    if (val is num) return val.toDouble();
    if (val is String) return double.tryParse(val) ?? fallback;
    return fallback;
  }

  static int _safeInt(dynamic val, [int fallback = 0]) {
    if (val == null) return fallback;
    if (val is num) return val.toInt();
    if (val is String) return int.tryParse(val) ?? fallback;
    return fallback;
  }

  static DailyFinancialClosing applyHandoverMetaToClosing(
    DailyFinancialClosing base,
    String? rawNotes,
  ) {
    if (rawNotes == null) return base;
    final startIdx = rawNotes.indexOf(_handoverMetaPrefix);
    if (startIdx == -1) return base;
    final jsonStart = startIdx + _handoverMetaPrefix.length;
    final endIdx = rawNotes.lastIndexOf(']');
    if (endIdx <= jsonStart) return base;
    try {
      final decoded = jsonDecode(rawNotes.substring(jsonStart, endIdx));
      if (decoded is Map) {
        final meta = Map<String, dynamic>.from(decoded);
        return DailyFinancialClosing(
          id: base.id,
          closingDate: base.closingDate,
          closedAt: base.closedAt,
          cashierName: base.cashierName,
          grossRevenue: base.grossRevenue,
          cashRevenue: base.cashRevenue,
          digitalRevenue: base.digitalRevenue,
          providerBreakdown: base.providerBreakdown,
          carsWashedCount: base.carsWashedCount,
          carpetsCleanedCount: _safeInt(meta['carpetsCleanedCount'], base.carpetsCleanedCount),
          carpetRevenue: _safeDouble(meta['carpetRevenue'], base.carpetRevenue),
          showerUsersCount: _safeInt(meta['showerUsersCount'], base.showerUsersCount),
          showerRevenue: _safeDouble(meta['showerRevenue'], base.showerRevenue),
          retailSalesCount: _safeInt(meta['retailSalesCount'], base.retailSalesCount),
          retailRevenue: _safeDouble(meta['retailRevenue'], base.retailRevenue),
          retailCogs: _safeDouble(meta['retailCogs'], base.retailCogs),
          totalTipsAmount: _safeDouble(meta['totalTipsAmount'], base.totalTipsAmount),
          commissionPool: base.commissionPool,
          netStationProfit: base.netStationProfit,
          cashDeposited: base.cashDeposited,
          pettyCashExpenses: base.pettyCashExpenses,
          cashRemaining: base.cashRemaining,
          washerDividends: base.washerDividends,
          notes: extractCleanNotes(rawNotes),
          isConfirmed: base.isConfirmed,
          shiftType: meta['shiftType']?.toString() ?? base.shiftType,
          closedByRole: meta['closedByRole']?.toString() ?? base.closedByRole,
          handoverTo: meta['handoverTo']?.toString() ?? base.handoverTo,
          handoverCashAmount: _safeDouble(meta['handoverCashAmount'], base.handoverCashAmount),
          isHandoverAccepted: meta['isHandoverAccepted'] == true,
          acceptedByName: meta['acceptedByName']?.toString(),
          acceptedAt: meta['acceptedAt'] != null ? DateTime.tryParse(meta['acceptedAt'].toString())?.toLocal() : null,
          carriedCashAmount: _safeDouble(meta['carriedCashAmount'], base.carriedCashAmount),
          handoverMethod: meta['handoverMethod']?.toString() ?? base.handoverMethod,
          handoverOtp: meta['handoverOtp']?.toString(),
          bankAccountName: meta['bankAccountName']?.toString(),
          bankAccountNumber: meta['bankAccountNumber']?.toString(),
          depositSlipRef: meta['depositSlipRef']?.toString(),
          digitalCheckWarning: meta['digitalCheckWarning']?.toString(),
          adminCorrections: meta['adminCorrections'] is List
              ? (meta['adminCorrections'] as List).map((e) => e.toString()).toList()
              : base.adminCorrections,
          expectedCash: meta['expectedCash'] == null ? null : _safeDouble(meta['expectedCash']),
          countedCash: meta['countedCash'] == null ? null : _safeDouble(meta['countedCash']),
          floatKept: _safeDouble(meta['floatKept']),
          varianceReason: meta['varianceReason']?.toString(),
        );
      }
    } catch (e) {
      debugPrint('Failed to decode closing handover meta: $e');
    }
    return base;
  }

  static const String _bookingMetaPrefix = '[BOOKING_META:';

  static String? extractCleanDeliveryLocation(String? raw) {
    if (raw == null) return null;
    final idx = raw.indexOf(_bookingMetaPrefix);
    final trimmed = (idx == -1 ? raw : raw.substring(0, idx)).trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static Map<String, dynamic> decodeBookingMeta(String? raw) {
    if (raw == null) return const {};
    final startIdx = raw.indexOf(_bookingMetaPrefix);
    if (startIdx == -1) return const {};
    final jsonStart = startIdx + _bookingMetaPrefix.length;
    final endIdx = raw.lastIndexOf(']');
    if (endIdx <= jsonStart) return const {};
    try {
      final decoded = jsonDecode(raw.substring(jsonStart, endIdx));
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return const {};
  }

  static String? encodeDeliveryLocationWithMeta({
    required String? baseText,
    required bool isOnlineBooking,
    required bool isPostponed,
    String? postponedReason,
    DateTime? postponedAt,
    String? postponedByRole,
    bool isHandedOverToManager = false,
    String? handedOverBy,
    String? handoverNote,
    DateTime? handedOverAt,
    String? gpsCoordinates,
    DateTime? paidAt,
    double splitCashAmount = 0.0,
    double splitDigitalAmount = 0.0,
    String overpaymentAction = 'none',
    String verificationStatus = 'unverified',
    String? collectedByRole,
    String? collectedByName,
    String? paidToPhone,
    String? splitDigitalMethod,
    String? confirmStatus,
    String? confirmedBy,
    DateTime? confirmedAt,
    List<String>? washerIds,
    List<String>? crewIds,
    List<String>? tipIds,
    double tipAmount = 0.0,
    List<String>? tipPaidIds,
    String? ownerDesk,
    DateTime? washStartedAt,
    String? lateDay,
    String? lateNote,
    double? standardPrice,
    String? priceSetBy,
    List<String>? services,
    List<String>? addOnServices,
    List<String>? orderChanges,
    DateTime? refundedAt,
    String? refundedBy,
    String? refundReason,
    String? creditCustomerId,
    String? creditCustomerName,
    bool onAccount = false,
    String? couponNo,
    String? driverName,
    String? loyaltyLevel,
    double loyaltyPercent = 0,
    double? loyaltyBase,
    int? loyaltyWashes,
    double? loyaltyMoney,
  }) {
    final clean = extractCleanDeliveryLocation(baseText);
    final hasTeam = (creditCustomerId != null && creditCustomerId.isNotEmpty) || (washerIds != null && washerIds.length > 1) || crewIds != null || (tipIds != null && tipIds.isNotEmpty) || tipAmount > 0 || (tipPaidIds != null && tipPaidIds.isNotEmpty) || (ownerDesk != null && ownerDesk.isNotEmpty) || washStartedAt != null || lateDay != null || lateNote != null;
    if (!hasTeam && !isOnlineBooking && !isPostponed && !isHandedOverToManager && paidAt == null && (gpsCoordinates == null || gpsCoordinates.isEmpty) && splitCashAmount <= 0 && splitDigitalAmount <= 0 && overpaymentAction == 'none' && verificationStatus == 'unverified' && (collectedByRole == null || collectedByRole.isEmpty) && (collectedByName == null || collectedByName.isEmpty) && (paidToPhone == null || paidToPhone.isEmpty) && confirmStatus == null && standardPrice == null && priceSetBy == null && (orderChanges == null || orderChanges.isEmpty) && (addOnServices == null || addOnServices.isEmpty) && loyaltyLevel == null) {
      return clean;
    }
    final meta = <String, dynamic>{
      if (isOnlineBooking) 'isOnline': true,
      if (isPostponed) 'isPostponed': true,
      if (postponedReason != null && postponedReason.isNotEmpty) 'postponedReason': postponedReason,
      if (postponedAt != null) 'postponedAt': postponedAt.toIso8601String(),
      if (postponedByRole != null && postponedByRole.isNotEmpty) 'postponedByRole': postponedByRole,
      if (isHandedOverToManager) 'isHandedOverToManager': true,
      if (handedOverBy != null && handedOverBy.isNotEmpty) 'handedOverBy': handedOverBy,
      if (handoverNote != null && handoverNote.isNotEmpty) 'handoverNote': handoverNote,
      if (handedOverAt != null) 'handedOverAt': handedOverAt.toIso8601String(),
      if (gpsCoordinates != null && gpsCoordinates.isNotEmpty) 'gps': gpsCoordinates,
      if (paidAt != null) 'paidAt': paidAt.toIso8601String(),
      if (splitCashAmount > 0) 'splitCash': splitCashAmount,
      if (splitDigitalAmount > 0) 'splitDigital': splitDigitalAmount,
      if (overpaymentAction != 'none') 'overpaymentAction': overpaymentAction,
      if (verificationStatus != 'unverified') 'verifStatus': verificationStatus,
      if (collectedByRole != null && collectedByRole.isNotEmpty) 'collectedByRole': collectedByRole,
      if (collectedByName != null && collectedByName.isNotEmpty) 'collectedByName': collectedByName,
      if (paidToPhone != null && paidToPhone.isNotEmpty) 'paidToPhone': paidToPhone,
      if (splitDigitalMethod != null && splitDigitalMethod.isNotEmpty) 'splitMethod': splitDigitalMethod,
      // Manual check by the account owner (PayGuard on hold).
      if (confirmStatus != null && confirmStatus.isNotEmpty) 'confStatus': confirmStatus,
      if (confirmedBy != null && confirmedBy.isNotEmpty) 'confBy': confirmedBy,
      if (confirmedAt != null) 'confAt': confirmedAt.toIso8601String(),
      // Several assigned washers (one washer is kept in assigned_washer_id as before).
      if (washerIds != null && washerIds.length > 1) 'washerIds': washerIds,
      // Washers present at Start Wash: they share this car's commission.
      if (crewIds != null) 'crewIds': crewIds,
      // Washers ticked for the tip at payment.
      if (tipIds != null && tipIds.isNotEmpty) 'tipIds': tipIds,
      // Tip (amount received above the price): kept so it shows after reloading.
      if (tipAmount > 0) 'tip': tipAmount,
      // Washers whose tip the desk has paid in cash.
      if (tipPaidIds != null && tipPaidIds.isNotEmpty) 'tipPaid': tipPaidIds,
      // Desk that collects this car's payment (registered it, or got it by transfer).
      if (ownerDesk != null && ownerDesk.isNotEmpty) 'owner': ownerDesk,
      if (washStartedAt != null) 'washStartedAt': washStartedAt.toIso8601String(),
      // Missed car approved later: commission goes into that day's payout.
      if (lateDay != null) 'lateDay': lateDay,
      if (lateNote != null) 'lateNote': lateNote,
      // Standard (catalog) price at booking and who agreed a negotiated price.
      if (standardPrice != null) 'stdPrice': standardPrice,
      if (priceSetBy != null && priceSetBy.isNotEmpty) 'priceBy': priceSetBy,
      // Order changed while washing: current services, add-ons on a package, and the change log.
      if (orderChanges != null && orderChanges.isNotEmpty && services != null) 'svc': services,
      if (addOnServices != null && addOnServices.isNotEmpty) 'addOns': addOnServices,
      if (orderChanges != null && orderChanges.isNotEmpty) 'orderLog': orderChanges,
      // Refunded by the Admin: no washer commission on this car.
      if (refundedAt != null) 'rfAt': refundedAt.toIso8601String(),
      if (refundedAt != null && refundedBy != null) 'rfBy': refundedBy,
      if (refundedAt != null && refundReason != null) 'rfWhy': refundReason,
      // Credit car wash: the institution, and once settled the signed coupon.
      if (creditCustomerId != null && creditCustomerId.isNotEmpty) 'crId': creditCustomerId,
      if (creditCustomerId != null && creditCustomerName != null) 'crName': creditCustomerName,
      if (onAccount) 'onAcct': true,
      if (couponNo != null && couponNo.isNotEmpty) 'coupon': couponNo,
      if (driverName != null && driverName.isNotEmpty) 'driver': driverName,
      // Loyalty level of this visit, its discount, the price before it and the car's counters.
      if (loyaltyLevel != null) 'loyLvl': loyaltyLevel,
      if (loyaltyLevel != null && loyaltyPercent > 0) 'loyPct': loyaltyPercent,
      if (loyaltyLevel != null && loyaltyBase != null) 'loyBase': loyaltyBase,
      if (loyaltyLevel != null && loyaltyWashes != null) 'loyW': loyaltyWashes,
      if (loyaltyLevel != null && loyaltyMoney != null) 'loyM': loyaltyMoney,
    };
    final tag = '$_bookingMetaPrefix${jsonEncode(meta)}]';
    return (clean == null || clean.isEmpty) ? tag : '$clean\n$tag';
  }

  static String? _encodeMetaFromBooking(WashBooking b) {
    final baseLoc = b.deliveryLocation ??
        (b.selectedServices != null && b.selectedServices!.isNotEmpty
            ? 'Services: ${b.selectedServices!.join(", ")}'
            : b.gpsCoordinates);
    return encodeDeliveryLocationWithMeta(
      baseText: baseLoc,
      isOnlineBooking: b.isOnlineBooking,
      isPostponed: b.isPostponed,
      postponedReason: b.postponedReason,
      postponedAt: b.postponedAt,
      postponedByRole: b.postponedByRole,
      isHandedOverToManager: b.isHandedOverToManager,
      handedOverBy: b.handedOverBy,
      handoverNote: b.handoverNote,
      handedOverAt: b.handedOverAt,
      gpsCoordinates: b.gpsCoordinates,
      paidAt: b.payment.paidAt,
      splitCashAmount: b.payment.splitCashAmount,
      splitDigitalAmount: b.payment.splitDigitalAmount,
      overpaymentAction: b.payment.overpaymentAction,
      verificationStatus: b.payment.verificationStatus,
      collectedByRole: b.payment.collectedByRole,
      collectedByName: b.payment.collectedByName,
      paidToPhone: b.payment.paidToPhone,
      splitDigitalMethod: b.payment.splitDigitalMethod?.name,
      confirmStatus: b.payment.confirmStatus,
      confirmedBy: b.payment.confirmedBy,
      confirmedAt: b.payment.confirmedAt,
      washerIds: b.assignedWasherIds,
      crewIds: b.crewWasherIds,
      tipIds: b.tipWasherIds,
      tipAmount: b.payment.tipAmount,
      tipPaidIds: b.tipPaidWasherIds,
      ownerDesk: b.ownerDesk,
      washStartedAt: b.washStartedAt,
      lateDay: b.lateCommissionDay,
      lateNote: b.lateNote,
      standardPrice: b.standardPrice,
      priceSetBy: b.priceSetBy,
      services: b.selectedServices,
      addOnServices: b.addOnServices,
      orderChanges: b.orderChanges,
      refundedAt: b.payment.refundedAt,
      refundedBy: b.payment.refundedBy,
      refundReason: b.payment.refundReason,
      creditCustomerId: b.payment.creditCustomerId,
      creditCustomerName: b.payment.creditCustomerName,
      onAccount: b.payment.onAccount,
      couponNo: b.payment.couponNo,
      driverName: b.payment.driverName,
      loyaltyLevel: b.loyaltyLevel,
      loyaltyPercent: b.loyaltyPercent,
      loyaltyBase: b.loyaltyBase,
      loyaltyWashes: b.loyaltyWashes,
      loyaltyMoney: b.loyaltyMoney,
    );
  }

  static List<String>? _idList(dynamic raw) =>
      raw is List ? raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList() : null;

  final String supabaseUrl;
  final String anonKey;
  final http.Client? _httpClient;
  final WashRepositoryImpl _fallbackLocalRepo = WashRepositoryImpl();
  static DateTime _dataPurgeEpoch = DateTime.parse('2026-11-06T16:25:00Z');
  String? _lastClosingSyncError;

  // In-memory caches to eliminate redundant network roundtrips and cut egress by >90%
  List<WashPackage>? _cachedPackages;
  DateTime? _packagesFetchedAt;
  static const Duration _packagesCacheTtl = Duration(minutes: 15);

  List<StaffMember>? _cachedStaff;
  DateTime? _staffFetchedAt;
  static const Duration _staffCacheTtl = Duration(minutes: 15);

  List<StationBay>? _cachedBays;
  DateTime? _baysFetchedAt;
  static const Duration _baysCacheTtl = Duration(seconds: 30);

  @override
  String? get lastClosingSyncError => _lastClosingSyncError;

  @override
  void clearClosingSyncError() {
    _lastClosingSyncError = null;
  }

  // ------------------------------------------------------------------
  // Staff session (Supabase Auth). Customers never sign in: they use the
  // public RPCs (station_status, create_customer_booking, track_my_bookings).
  // ------------------------------------------------------------------
  StaffSession? _session;
  String? _lastAuthFailure;
  Future<bool>? _refreshInFlight;
  bool _flushing = false;

  /// Public queue snapshot for the customer home screen (no names or phones).
  List<WashBooking>? _publicQueue;
  DateTime? _publicStatusFetchedAt;
  List<StationBay>? _publicBays;

  /// Feedback ids already on the server (so customers only send new ones).
  final Set<String> _serverFeedbackIds = {};

  static const String _myBookingIdsKey = 'bishe_my_booking_ids_v1';

  SupabaseWashRepositoryImpl({
    required this.supabaseUrl,
    required this.anonKey,
    http.Client? httpClient,
  }) : _httpClient = httpClient {
    // The app always opens on the customer side, so a stored staff session is not
    // made active here (customers on a shared tablet must not see staff data).
    // It is only used to send saves that were still waiting (see flushPendingWrites).
    StaffSessionStore.purgeLegacyPlainPins();
    // Photos kept in Storage are downloaded with the signed-in staff token when shown.
    PhotoStore.loader = _downloadPhoto;
  }

  // ---------------------------------------------------------------------------
  // Photos: a staff save that holds a picture ("data:image/...") uploads it to the
  // private Storage bucket "photos" first and saves only the reference. If the upload
  // fails (offline...) the picture stays in the record as before, so nothing is lost.
  // ---------------------------------------------------------------------------
  static bool _isInlinePhoto(Object? v) => v is String && v.length > 200 && v.startsWith('data:image/');

  static bool _hasInlinePhoto(Object? v) {
    if (_isInlinePhoto(v)) return true;
    if (v is Map) return v.values.any(_hasInlinePhoto);
    if (v is List) return v.any(_hasInlinePhoto);
    return false;
  }

  Future<Object?> _photosToStorage(Object? v, String folder) async {
    if (_isInlinePhoto(v)) return await _uploadPhoto(v as String, folder) ?? v;
    if (v is Map) {
      final out = <String, dynamic>{};
      for (final e in v.entries) {
        out[e.key.toString()] = await _photosToStorage(e.value, folder);
      }
      return out;
    }
    if (v is List) {
      return [for (final x in v) await _photosToStorage(x, folder)];
    }
    return v;
  }

  /// Uploads one picture; returns its reference, or null when it could not be uploaded.
  Future<String?> _uploadPhoto(String dataUrl, String folder) async {
    try {
      final comma = dataUrl.indexOf(',');
      if (comma < 0) return null;
      final mime = dataUrl.substring(5, comma).split(';').first; // e.g. image/jpeg
      if (!mime.startsWith('image/')) return null;
      final bytes = base64Decode(base64.normalize(dataUrl.substring(comma + 1).replaceAll(RegExp(r'\s'), '')));
      if (bytes.isEmpty) return null;
      if (_session != null && _session!.refreshToken != null && _session!.needsRefresh) {
        await _refreshSession();
      }
      final token = _session?.accessToken;
      if (token == null) return null;
      final now = DateTime.now().toUtc();
      final ext = mime.split('/').last == 'jpeg' ? 'jpg' : mime.split('/').last;
      final rnd = math.Random.secure().nextInt(1 << 30).toRadixString(16); // 1 << 32 is 0 in a browser
      final path = '$folder/${now.year}-${now.month.toString().padLeft(2, '0')}/${now.microsecondsSinceEpoch}-$rnd.$ext';
      final uri = Uri.parse('$supabaseUrl/storage/v1/object/photos/$path');
      final headers = {'apikey': anonKey, 'Authorization': 'Bearer $token', 'Content-Type': mime};
      final client = _httpClient;
      final r = client != null ? await client.post(uri, headers: headers, body: bytes) : await http.post(uri, headers: headers, body: bytes);
      if (r.statusCode >= 200 && r.statusCode < 300) return '${PhotoStore.prefix}$path';
      debugPrint('Photo upload refused (${r.statusCode}): ${r.body}');
    } catch (e) {
      debugPrint('Photo upload failed: $e');
    }
    return null;
  }

  Future<Uint8List?> _downloadPhoto(String path) async {
    final token = _session?.accessToken;
    if (token == null) return null;
    final uri = Uri.parse('$supabaseUrl/storage/v1/object/authenticated/photos/$path');
    final headers = {'apikey': anonKey, 'Authorization': 'Bearer $token'};
    final client = _httpClient;
    final r = client != null ? await client.get(uri, headers: headers) : await http.get(uri, headers: headers);
    return r.statusCode >= 200 && r.statusCode < 300 ? r.bodyBytes : null;
  }

  /// Test hook only: pretend a staff member is signed in with this token.
  @visibleForTesting
  void setAuthToken(String? token) {
    _session = token == null
        ? null
        : StaffSession(
            role: 'cashier',
            username: 'test',
            fullName: 'Test',
            accessToken: token,
            expiresAt: DateTime.now().add(const Duration(hours: 1)),
          );
  }

  @override
  StaffSession? get currentStaffSession => _session;

  @override
  String? get lastAuthFailure => _lastAuthFailure;

  @override
  int get pendingWriteCount => PendingWriteQueue.length;

  bool _sessionBorrowedForFlush = false;
  bool get _isStaff => _session != null && !_sessionBorrowedForFlush;

  Map<String, String> _headersFor({String? prefer, bool asAnon = false}) => {
        'apikey': anonKey,
        'Authorization': 'Bearer ${asAnon ? anonKey : (_session?.accessToken ?? anonKey)}',
        'Content-Type': 'application/json',
        'Prefer': prefer ?? 'return=representation',
      };

  bool _isUuid(String? str) {
    if (str == null || str.length != 36) return false;
    final uuidRegex = RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$');
    return uuidRegex.hasMatch(str);
  }

  Future<http.Response> _send(String method, Uri uri, Map<String, String> headers, String? body) {
    final client = _httpClient;
    switch (method) {
      case 'GET':
        return client != null ? client.get(uri, headers: headers) : http.get(uri, headers: headers);
      case 'POST':
        return client != null
            ? client.post(uri, headers: headers, body: body)
            : http.post(uri, headers: headers, body: body);
      case 'PATCH':
        return client != null
            ? client.patch(uri, headers: headers, body: body)
            : http.patch(uri, headers: headers, body: body);
      default:
        return client != null ? client.delete(uri, headers: headers) : http.delete(uri, headers: headers);
    }
  }

  bool _isJwtExpired(http.Response r) =>
      r.statusCode == 401 || (r.statusCode == 403 && r.body.contains('JWT'));

  /// One REST call with: fresh token, one retry after a token refresh, and
  /// offline queueing for staff saves. Returns the decoded body, or null on failure.
  Future<dynamic> _request(
    String method,
    String endpoint, {
    Map<String, dynamic>? data,
    String? prefer,
    bool queueIfOffline = true,
  }) async {
    final uri = Uri.parse('$supabaseUrl/rest/v1/$endpoint');
    // Pictures go to Storage first (staff only; customers keep the old way).
    if (data != null && method != 'GET' && _isStaff && _hasInlinePhoto(data)) {
      final folder = endpoint.split('?').first.split('/').last.replaceAll(RegExp(r'[^a-z0-9_]'), '');
      data = Map<String, dynamic>.from(await _photosToStorage(data, folder.isEmpty ? 'misc' : folder) as Map);
    }
    final body = data == null ? null : jsonEncode(data);

    // Keep the order of saves: while older saves are still waiting, this one waits too
    // (e.g. a status change must not reach the server before the booking it changes).
    if (method != 'GET' && queueIfOffline && _isStaff && !_flushing && PendingWriteQueue.length > 0) {
      await flushPendingWrites();
      if (PendingWriteQueue.length > 0) {
        _enqueue(method, endpoint, data, prefer);
        return null;
      }
    }

    // A staff save must never go out with the public key: a PIN unlocked offline has no
    // server token, and the server would refuse the save as "not staff" (row-level security).
    // Get a fresh token first; without one, keep the save in the queue for later.
    if (method != 'GET' && _isStaff && (_session!.isOffline || _session!.accessToken == null)) {
      final fresh = _session!.refreshToken != null && await _refreshSession(force: true);
      if (!fresh) {
        if (queueIfOffline) _enqueue(method, endpoint, data, prefer);
        return null;
      }
    }

    try {
      if (_session != null && _session!.refreshToken != null && _session!.needsRefresh) {
        await _refreshSession();
      }
      var response = await _send(method, uri, _headersFor(prefer: prefer), body);
      if (_isJwtExpired(response) && _session?.refreshToken != null) {
        if (await _refreshSession(force: true)) {
          response = await _send(method, uri, _headersFor(prefer: prefer), body);
        }
      }
      if (response.statusCode >= 200 && response.statusCode < 300) {
        // A DELETE asked to return the removed rows (Prefer: return=representation) gives
        // them back, so the caller can check the row was really deleted (not hidden by RLS).
        if (method == 'DELETE') {
          return (prefer != null && response.body.isNotEmpty) ? jsonDecode(response.body) : true;
        }
        return response.body.isNotEmpty ? jsonDecode(response.body) : [];
      }
      if (method == 'POST' && _alreadySaved(endpoint, response.statusCode)) return [];
      debugPrint('Supabase $method [$endpoint] error ${response.statusCode}: ${response.body}');
      if (method != 'GET' && queueIfOffline && _isStaff && _isRetryableStatus(response.statusCode)) {
        _enqueue(method, endpoint, data, prefer);
      } else if (method != 'GET' && _isStaff && _reportsRefusal(endpoint, response.statusCode)) {
        // Refused by the server (rules, wrong data): kept and shown as "not saved", never silent.
        PendingWriteQueue.moveToFailed(
          PendingWrite(method: method, endpoint: endpoint, body: data, prefer: prefer, queuedAt: DateTime.now()),
          '${response.statusCode}: ${response.body.length > 300 ? response.body.substring(0, 300) : response.body}',
        );
      }
      return null;
    } catch (e) {
      debugPrint('Supabase $method [$endpoint] exception: $e');
      if (method != 'GET' && queueIfOffline && _isStaff) {
        _enqueue(method, endpoint, data, prefer);
      }
      return null;
    }
  }

  /// An activity-log line the server already has (sent twice): nothing to do.
  bool _alreadySaved(String endpoint, int code) => code == 409 && endpoint.startsWith('staff_actions');

  /// Log lines queued by older versions asked to "skip if it exists", which the server
  /// refuses for every desk but the Admin's; they are sent as a plain insert instead.
  PendingWrite _fixOldLogWrite(PendingWrite w) => w.endpoint == 'staff_actions?on_conflict=id'
      ? PendingWrite(method: w.method, endpoint: 'staff_actions', body: w.body, prefer: 'return=minimal', queuedAt: w.queuedAt)
      : w;

  bool _isRetryableStatus(int code) => code == 401 || code == 408 || code == 429 || code >= 500;

  /// Refusals worth showing: not a missing table / function (the app falls back by design),
  /// not the receipt-photo retry, not a login call.
  bool _reportsRefusal(String endpoint, int code) {
    if (code == 404 || code == 406) return false;
    if (endpoint.startsWith('rpc/adjust_')) return false;
    return true;
  }

  @override
  List<PendingWrite> get refusedSaves => PendingWriteQueue.failed;

  @override
  Future<bool> retryRefusedSave(int index) async {
    final list = PendingWriteQueue.failed;
    if (index < 0 || index >= list.length) return false;
    final w = _fixOldLogWrite(list[index]);
    final body = w.body == null ? null : (Map<String, dynamic>.from(w.body!)..remove('__error'));
    try {
      final uri = Uri.parse('$supabaseUrl/rest/v1/${w.endpoint}');
      final r = await _send(w.method, uri, _headersFor(prefer: w.prefer), body == null ? null : jsonEncode(body));
      if ((r.statusCode >= 200 && r.statusCode < 300) || _alreadySaved(w.endpoint, r.statusCode)) {
        PendingWriteQueue.removeFailedAt(index);
        return true;
      }
    } catch (_) {}
    return false;
  }

  @override
  void dismissRefusedSave(int index) => PendingWriteQueue.removeFailedAt(index);

  void _enqueue(String method, String endpoint, Map<String, dynamic>? data, String? prefer) {
    final ok = PendingWriteQueue.add(PendingWrite(
      method: method,
      endpoint: endpoint,
      body: data,
      prefer: prefer,
      queuedAt: DateTime.now(),
    ));
    if (!ok) {
      debugPrint('Pending write queue is full; save not queued: $method $endpoint');
    }
  }

  /// Sends saves that were made while offline. Stops at the first network
  /// failure so the order is kept. Returns how many were sent.
  @override
  Future<int> flushPendingWrites() async {
    if (_flushing) return 0;
    var items = PendingWriteQueue.load();
    if (items.isEmpty) return 0;
    // Nobody signed in (e.g. page reloaded): borrow the stored session only to send.
    final borrowed = _session == null;
    if (borrowed) {
      final stored = StaffSessionStore.loadSession();
      if (stored?.refreshToken == null) return 0;
      _session = stored;
      _sessionBorrowedForFlush = true;
    }
    if (_session!.isOffline || _session!.needsRefresh) {
      // An offline unlock has no fresh token. Try to get one with the refresh token.
      if (_session!.refreshToken == null || !await _refreshSession(force: true)) {
        if (borrowed) {
          _session = null;
          _sessionBorrowedForFlush = false;
        }
        return 0;
      }
    }
    _flushing = true;
    var sent = 0;
    try {
      while (items.isNotEmpty) {
        final w = _fixOldLogWrite(items.first);
        final current = _session;
        if (current == null) break; // signed out meanwhile
        final uri = Uri.parse('$supabaseUrl/rest/v1/${w.endpoint}');
        final payload = w.body == null ? null : jsonEncode(w.body);
        http.Response? r;
        try {
          if (current.needsRefresh) await _refreshSession();
          r = await _send(w.method, uri, _headersFor(prefer: w.prefer), payload);
          if (_isJwtExpired(r) && await _refreshSession(force: true)) {
            r = await _send(w.method, uri, _headersFor(prefer: w.prefer), payload);
          }
        } catch (_) {
          r = null;
        }
        if (r == null) break; // still offline
        if ((r.statusCode >= 200 && r.statusCode < 300) || _alreadySaved(w.endpoint, r.statusCode)) {
          sent++;
        } else if (_isRetryableStatus(r.statusCode)) {
          break;
        } else {
          PendingWriteQueue.moveToFailed(w, '${r.statusCode}: ${r.body}');
        }
        items = items.sublist(1);
        PendingWriteQueue.replaceAll(items);
      }
    } finally {
      _flushing = false;
      if (borrowed) {
        _session = null;
        _sessionBorrowedForFlush = false;
      }
    }
    return sent;
  }

  Future<dynamic> _get(String endpoint) => _request('GET', endpoint);

  Future<dynamic> _post(String endpoint, Map<String, dynamic> data, {String? prefer, bool queueIfOffline = true}) =>
      _request('POST', endpoint, data: data, prefer: prefer, queueIfOffline: queueIfOffline);

  Future<dynamic> _patch(String endpoint, Map<String, dynamic> data) =>
      _request('PATCH', endpoint, data: data);

  Future<bool> _delete(String endpoint) async => (await _request('DELETE', endpoint)) == true;

  /// Customer RPC: always sent with the anon key, never queued.
  Future<dynamic> _publicRpc(String fn, Map<String, dynamic> args) async {
    try {
      final uri = Uri.parse('$supabaseUrl/rest/v1/rpc/$fn');
      final r = await _send('POST', uri, _headersFor(asAnon: true), jsonEncode(args));
      if (r.statusCode >= 200 && r.statusCode < 300) {
        return r.body.isNotEmpty ? jsonDecode(r.body) : null;
      }
      debugPrint('Supabase RPC [$fn] error ${r.statusCode}: ${r.body}');
    } catch (e) {
      debugPrint('Supabase RPC [$fn] exception: $e');
    }
    return null;
  }

  // ------------------------------------------------------------------
  // Supabase Auth (GoTrue REST)
  // ------------------------------------------------------------------
  Future<http.Response> _authCall(String path, Map<String, dynamic> body, {String? bearer}) {
    final uri = Uri.parse('$supabaseUrl/auth/v1/$path');
    final headers = {
      'apikey': anonKey,
      'Authorization': 'Bearer ${bearer ?? anonKey}',
      'Content-Type': 'application/json',
    };
    final client = _httpClient;
    return client != null
        ? client.post(uri, headers: headers, body: jsonEncode(body))
        : http.post(uri, headers: headers, body: jsonEncode(body));
  }

  StaffSession? _sessionFromAuth(dynamic json, {required StaffSession? base}) {
    if (json is! Map || json['access_token'] == null) return null;
    final expiresIn = int.tryParse(json['expires_in']?.toString() ?? '') ?? 3600;
    final user = json['user'] is Map ? json['user'] as Map : const {};
    return StaffSession(
      role: base?.role ?? '',
      username: base?.username ?? '',
      fullName: base?.fullName ?? '',
      userId: user['id']?.toString() ?? base?.userId,
      accessToken: json['access_token'].toString(),
      refreshToken: json['refresh_token']?.toString() ?? base?.refreshToken,
      expiresAt: DateTime.now().add(Duration(seconds: expiresIn)),
    );
  }

  Future<bool> _refreshSession({bool force = false}) {
    final existing = _refreshInFlight;
    if (existing != null) return existing;
    final future = () async {
      final s = _session;
      if (s == null || s.refreshToken == null) return false;
      if (!force && !s.needsRefresh) return true;
      try {
        final r = await _authCall('token?grant_type=refresh_token', {'refresh_token': s.refreshToken});
        if (r.statusCode >= 200 && r.statusCode < 300) {
          final next = _sessionFromAuth(jsonDecode(r.body), base: s);
          if (next != null) {
            _session = next.copyWith(isOffline: false);
            StaffSessionStore.saveSession(_session);
            return true;
          }
        } else if (r.statusCode == 400 || r.statusCode == 401) {
          // Refresh token revoked or expired: the staff member must sign in again online.
          _session = s.copyWith(isOffline: true);
          StaffSessionStore.saveSession(null);
        }
      } catch (_) {
        // offline: keep the current session as it is
      }
      return false;
    }();
    _refreshInFlight = future;
    return future.whenComplete(() => _refreshInFlight = null);
  }

  /// Signs a staff member in. Online: Supabase Auth with `<role>@staff.bishe.app`.
  /// Only when the internet is down: the offline unlock record of this device.
  /// A wrong PIN online NEVER falls back to anything else.
  @override
  Future<bool> verifyStaffPin(UserRole role, String enteredPin) async {
    _lastAuthFailure = null;
    final pin = enteredPin.trim();
    if (role == UserRole.customer) return true;
    if (pin.isEmpty) {
      _lastAuthFailure = 'wrong_pin';
      return false;
    }

    // The Admin button has two logins: the Super Admin (admin@) and the Secondary Admin
    // (admin2@). The PIN decides who signs in: the Super Admin's login is tried first.
    final emails = role == UserRole.admin
        ? const ['admin@staff.bishe.app', 'admin2@staff.bishe.app']
        : ['${role.name.toLowerCase()}@staff.bishe.app'];
    late http.Response r;
    try {
      for (final email in emails) {
        r = await _authCall('token?grant_type=password', {'email': email, 'password': pin});
        final accepted = r.statusCode >= 200 && r.statusCode < 300;
        if (accepted || r.statusCode >= 500) break;
      }
    } catch (e) {
      debugPrint('Staff sign-in network error: $e');
      return _unlockOffline(role, pin);
    }

    if (r.statusCode >= 500) {
      return _unlockOffline(role, pin);
    }
    if (r.statusCode < 200 || r.statusCode >= 300) {
      _lastAuthFailure = 'wrong_pin';
      return false;
    }

    final authSession = _sessionFromAuth(jsonDecode(r.body), base: null);
    if (authSession == null) {
      _lastAuthFailure = 'wrong_pin';
      return false;
    }
    _session = authSession;

    // Which role does the server give this login?
    final profile = await _request('POST', 'rpc/my_staff_profile', data: const {}, queueIfOffline: false);
    if (profile is! Map || profile['is_active'] != true) {
      _session = null;
      _lastAuthFailure = 'not_linked';
      try {
        await _authCall('logout', const {}, bearer: authSession.accessToken);
      } catch (_) {}
      return false;
    }
    final serverRole = profile['role']?.toString() ?? '';
    final expectedRoles = role == UserRole.admin ? {'admin', 'super_admin'} : {role.name};
    if (!expectedRoles.contains(serverRole)) {
      _session = null;
      _lastAuthFailure = 'not_linked';
      return false;
    }

    _session = StaffSession(
      role: serverRole,
      username: profile['username']?.toString() ?? role.name,
      fullName: profile['full_name']?.toString() ?? role.name,
      userId: authSession.userId,
      accessToken: authSession.accessToken,
      refreshToken: authSession.refreshToken,
      expiresAt: authSession.expiresAt,
    );
    StaffSessionStore.saveSession(_session);
    StaffSessionStore.rememberForOffline(appRole: role.name, pin: pin, session: _session!);
    // ignore: unawaited_futures
    flushPendingWrites();
    return true;
  }

  /// Supervisor approval (e.g. Manager or Admin PIN typed on the Cashier desk):
  /// checks the PIN with Supabase Auth but keeps the desk's own session. The
  /// temporary login is ended right away on this device only (scope=local), so the
  /// real Manager/Admin stays signed in elsewhere. Offline: the PIN must match the
  /// one last used online on this device for that role.
  @override
  Future<bool> checkStaffPin(UserRole role, String enteredPin) async {
    final pin = enteredPin.trim();
    if (pin.isEmpty || role == UserRole.customer) return false;
    final email = '${role.name.toLowerCase()}@staff.bishe.app';
    http.Response r;
    try {
      r = await _authCall('token?grant_type=password', {'email': email, 'password': pin});
    } catch (_) {
      return StaffSessionStore.unlockOffline(appRole: role.name, pin: pin).session != null;
    }
    if (r.statusCode >= 500) {
      return StaffSessionStore.unlockOffline(appRole: role.name, pin: pin).session != null;
    }
    if (r.statusCode < 200 || r.statusCode >= 300) return false;
    final body = jsonDecode(r.body);
    final token = body is Map ? body['access_token']?.toString() : null;
    if (token == null || token.isEmpty) return false;
    try {
      await _authCall('logout?scope=local', const {}, bearer: token);
    } catch (_) {}
    return true;
  }

  bool _unlockOffline(UserRole role, String pin) {
    final result = StaffSessionStore.unlockOffline(appRole: role.name, pin: pin);
    if (result.session == null) {
      _lastAuthFailure = result.failure == 'wrong_pin' || result.failure == 'locked'
          ? result.failure
          : 'offline_no_record';
      return false;
    }
    // Keep a stored refresh token (same person, same device) so queued saves can be sent later.
    final stored = StaffSessionStore.loadSession();
    _session = (stored != null && stored.username == result.session!.username)
        ? stored.copyWith(isOffline: true)
        : result.session;
    _lastAuthFailure = null;
    return true;
  }

  @override
  Future<void> signOutStaff() async {
    // Try once more to send waiting saves while this person's token is still valid.
    if (PendingWriteQueue.length > 0) {
      try {
        await flushPendingWrites();
      } catch (_) {}
    }
    final s = _session;
    if (PendingWriteQueue.length > 0) {
      // Still offline: keep the session (not active) so the saves can be sent later.
      _session = null;
      return;
    }
    _session = null;
    StaffSessionStore.saveSession(null);
    _cachedBays = null;
    _baysFetchedAt = null;
    if (s?.accessToken != null && !(s!.isOffline)) {
      try {
        await _authCall('logout', const {}, bearer: s.accessToken);
      } catch (_) {}
    }
  }


  // ------------------------------------------------------------------
  // Customer (not signed in) — public RPCs only. No names or phone numbers
  // of other customers ever reach this device.
  // ------------------------------------------------------------------
  List<String> _loadMyBookingIds() {
    try {
      final raw = LocalStorageHelper.getString(_myBookingIdsKey);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      return decoded is List ? decoded.map((e) => e.toString()).where(_isUuid).toList() : [];
    } catch (_) {
      return [];
    }
  }

  void _rememberMyBookingId(String id) {
    if (!_isUuid(id)) return;
    final ids = _loadMyBookingIds()..remove(id);
    ids.insert(0, id);
    LocalStorageHelper.setString(_myBookingIdsKey, jsonEncode(ids.take(10).toList()));
  }

  Future<WashBooking> _createCustomerBooking(WashBooking booking) async {
    final clientId = _isUuid(booking.id) ? booking.id : StaffSessionStore.newUuid();
    final args = {
      'p_booking': {
        'id': clientId,
        'owner_name': booking.customerName,
        'customer_phone': booking.customerPhone,
        'car_type': booking.carType.name,
        'service_type': booking.serviceType.name,
        'package_id': _isUuid(booking.package.id) ? booking.package.id : null,
        'license_plate': booking.licensePlate,
        'delivery_location': _encodeMetaFromBooking(booking),
        'scheduled_time': booking.scheduledTime?.toUtc().toIso8601String(),
        'payment_method': booking.payment.method.name,
        'total_amount': booking.totalPrice,
        'custom_total_price': booking.customTotalPrice,
        'is_carpet': booking.isCarpet,
        'carpet_type': booking.carpetType,
        'carpet_area_sq_meters': booking.carpetAreaSqMeters,
        'carpet_dimensions': booking.carpetDimensions,
      },
    };
    final res = await _publicRpc('create_customer_booking', args);
    if (res is Map && res['id'] != null) {
      final serverTotal = double.tryParse(res['total_amount']?.toString() ?? '');
      final saved = booking.copyWith(
        id: res['id'].toString(),
        status: WashStatus.pending,
        createdAt: DateTime.tryParse(res['created_at']?.toString() ?? '')?.toLocal() ?? booking.createdAt,
        payment: serverTotal == null ? null : booking.payment.copyWith(amount: serverTotal),
      );
      _rememberMyBookingId(saved.id);
      await _fallbackLocalRepo.createBooking(saved);
      return saved;
    }
    throw StateError('Booking not sent: no connection to the station server. Try again, or call the station.');
  }

  /// This phone's own bookings, refreshed from the server (status only).
  Future<List<WashBooking>> _getMyCustomerBookings({List<String>? onlyIds}) async {
    final ids = (onlyIds ?? _loadMyBookingIds()).where(_isUuid).take(10).toList();
    final local = await _fallbackLocalRepo.getBookings();
    final localById = {for (final b in local) b.id: b};
    if (ids.isEmpty) return local.where((b) => _isUuid(b.id)).toList();

    final res = await _publicRpc('track_my_bookings', {'p_ids': ids});
    if (res is! List) {
      return ids.map((id) => localById[id]).whereType<WashBooking>().toList();
    }
    final packages = await getPackages();
    final out = <WashBooking>[];
    for (final row in res.whereType<Map>()) {
      final fromServer = _mapBookingFromJson(row, packages);
      final mine = localById[fromServer.id];
      out.add(mine == null
          ? fromServer
          : mine.copyWith(
              status: fromServer.status,
              assignedBay: fromServer.assignedBay,
              payment: mine.payment.copyWith(isPaid: fromServer.payment.isPaid),
            ));
    }
    return out;
  }

  /// Customer search by plate or phone (only that booking's status comes back).
  @override
  Future<WashBooking?> findCustomerBooking({required String code, String plate = ''}) async {
    if (_isStaff) return null;
    // The server checks the code (and the plate when given) and returns only a car in progress.
    final res = await _publicRpc('track_my_bookings', {'p_search': plate.trim(), 'p_code': code.trim()});
    if (res is! List || res.isEmpty) return null;
    final packages = await getPackages();
    // Newest first; a wash marked Completed (or cancelled) can no longer be tracked.
    WashBooking? open;
    for (final row in res) {
      final b = _mapBookingFromJson(row, packages);
      if (b.status != WashStatus.completed && b.status != WashStatus.cancelled) {
        open = b;
        break;
      }
    }
    if (open == null) return null;
    final found = open;
    _rememberMyBookingId(found.id);
    final local = await _fallbackLocalRepo.getBookings();
    if (!local.any((b) => b.id == found.id)) {
      await _fallbackLocalRepo.createBooking(found);
    }
    return found;
  }

  Future<void> _refreshPublicStationStatus() async {
    if (_publicStatusFetchedAt != null &&
        DateTime.now().difference(_publicStatusFetchedAt!) < const Duration(seconds: 20)) {
      return;
    }
    final res = await _publicRpc('station_status', const {});
    if (res is! Map) return;
    _publicStatusFetchedAt = DateTime.now();

    final bays = <StationBay>[];
    for (final b in (res['bays'] is List ? res['bays'] as List : const []).whereType<Map>()) {
      final n = int.tryParse(b['bay_number']?.toString() ?? '') ?? 1;
      bays.add(StationBay(
        type: n == 2 ? BayType.bay2 : (n == 3 ? BayType.mobileVan : BayType.bay1),
        status: b['is_occupied'] == true ? BayStatus.occupied : BayStatus.vacant,
        startedAt: DateTime.tryParse(b['started_at']?.toString() ?? '')?.toLocal(),
      ));
    }
    if (bays.isNotEmpty) _publicBays = bays;

    final packages = await getPackages();
    final queue = <WashBooking>[];
    var i = 0;
    for (final q in (res['queue'] is List ? res['queue'] as List : const []).whereType<Map>()) {
      i++;
      final b = _mapBookingFromJson({...q, 'id': 'queue-$i'}, packages);
      queue.add(b.copyWith(
        customerName: '',
        customerPhone: '',
        licensePlate: '',
        createdAt: DateTime.tryParse(q['created_at']?.toString() ?? '')?.toLocal() ?? b.createdAt,
      ));
    }
    _publicQueue = queue;
  }

  @override
  Future<List<WashBooking>?> getPublicQueueSnapshot() async {
    if (_isStaff) return null;
    await _refreshPublicStationStatus();
    return _publicQueue;
  }

  @override
  Future<List<WashPackage>> getPackages() async {
    if (_cachedPackages != null &&
        _packagesFetchedAt != null &&
        DateTime.now().difference(_packagesFetchedAt!) < _packagesCacheTtl) {
      return _cachedPackages!;
    }
    try {
      final dynamic data = await _get('wash_packages?select=*&order=created_at.asc');
      if (data == null || data is! List || data.isEmpty) {
        return await _fallbackLocalRepo.getPackages();
      }

      final packages = data.map((json) {
        final double autoPrice = double.tryParse(json['price_automobile']?.toString() ?? '300') ?? 300.0;
        final double minibusPrice = double.tryParse(json['price_minibus']?.toString() ?? '450') ?? 450.0;
        final double truckPrice = double.tryParse(json['price_truck']?.toString() ?? '600') ?? 600.0;

        List<String> features = [];
        if (json['features'] != null) {
          if (json['features'] is List) {
            features = List<String>.from(json['features']);
          }
        }

        return WashPackage(
          id: json['id'].toString(),
          name: json['name'] ?? 'Custom Wash',
          description: json['description'] ?? '',
          durationMinutes: json['estimated_minutes'] ?? 30,
          pricingByCarType: {
            CarType.automobile: autoPrice,
            CarType.minibus: minibusPrice,
            CarType.truck: truckPrice,
          },
          features: features,
        );
      }).toList();

      _cachedPackages = packages;
      _packagesFetchedAt = DateTime.now();
      return packages;
    } catch (_) {
      return await _fallbackLocalRepo.getPackages();
    }
  }

  @override
  Future<void> updatePackagePrice(String packageId, CarType carType, double newPrice) async {
    _cachedPackages = null;
    _packagesFetchedAt = null;
    try {
      if (_isUuid(packageId)) {
        String colName = 'price_automobile';
        if (carType == CarType.minibus) colName = 'price_minibus';
        if (carType == CarType.truck) colName = 'price_truck';
        await _patch('wash_packages?id=eq.$packageId', {colName: newPrice});
      }
    } catch (_) {}
    await _fallbackLocalRepo.updatePackagePrice(packageId, carType, newPrice);
  }

  @override
  Future<List<CarWashServiceItem>> getServiceItems() async {
    try {
      final dynamic data = await _get('staff_credentials?username=eq.app_config_service_items&select=id,username,full_name,is_active');
      if (data is List && data.isNotEmpty) {
        final rawJson = data.first['full_name']?.toString() ?? '';
        if (rawJson.isNotEmpty) {
          final dynamic decoded = jsonDecode(rawJson);
          if (decoded is List && decoded.isNotEmpty) {
            return decoded
                .map((e) => CarWashServiceItem.fromMap(Map<String, dynamic>.from(e as Map)))
                .toList();
          }
        }
      }
    } catch (e) {
      debugPrint('Supabase getServiceItems exception: $e');
    }
    return _fallbackLocalRepo.getServiceItems();
  }

  @override
  Future<void> saveServiceItems(List<CarWashServiceItem> items) async {
    try {
      final jsonPayload = jsonEncode(items.map((i) => i.toMap()).toList());
      final dynamic existing = await _get('staff_credentials?username=eq.app_config_service_items&select=id');
      if (existing is List && existing.isNotEmpty) {
        await _patch('staff_credentials?username=eq.app_config_service_items', {
          'full_name': jsonPayload,
          'is_active': true,
        });
      } else {
        await _post('staff_credentials', {
          'username': 'app_config_service_items',
          'pin_hash': 'system_config',
          'role': 'admin',
          'full_name': jsonPayload,
          'is_active': true,
        });
      }
    } catch (e) {
      debugPrint('Supabase saveServiceItems exception: $e');
    }
    await _fallbackLocalRepo.saveServiceItems(items);
  }

  @override
  Future<List<StaffMember>> getStaffMembers() async {
    if (_cachedStaff != null &&
        _staffFetchedAt != null &&
        DateTime.now().difference(_staffFetchedAt!) < _staffCacheTtl) {
      return _cachedStaff!;
    }
    // Signed-out visitors (customers) cannot read this staff table (RLS refuses them):
    // skip the request instead of sending one that is always refused (saves egress).
    if (!_isStaff) return const [];
    try {
      final dynamic data = await _get('staff_members?select=*&order=created_at.asc');
      if (data == null || data is! List) {
        return await _fallbackLocalRepo.getStaffMembers();
      }
      if (data.isEmpty) {
        _cachedStaff = [];
        _staffFetchedAt = DateTime.now();
        return [];
      }

      final staff = data.map((json) {
        final roleText = (json['role'] ?? '').toString();
        final role = StaffRole.fromDb(roleText);

        return StaffMember(
          id: json['id'].toString(),
          name: json['name'] ?? 'Staff',
          phone: json['phone'] ?? '',
          role: role,
          baseSalaryMonthlyETB: double.tryParse(json['base_salary']?.toString() ?? '5000') ?? 5000.0,
          commissionRate: double.tryParse(json['commission_rate']?.toString() ?? '0.15') ?? 0.15,
          isAvailable: json['is_active'] ?? true,
          completedWashesCount: 0,
          totalCommissionEarnedETB: 0.0,
          customTitle: StaffRole.customTitleFromDb(roleText),
        );
      }).toList();

      _cachedStaff = staff;
      _staffFetchedAt = DateTime.now();
      return staff;
    } catch (_) {
      return await _fallbackLocalRepo.getStaffMembers();
    }
  }

  @override
  Future<void> updateStaffSalary(String staffId, double baseSalary, double commissionRate) async {
    _cachedStaff = null;
    _staffFetchedAt = null;
    try {
      if (_isUuid(staffId)) {
        await _patch('staff_members?id=eq.$staffId', {
          'base_salary': baseSalary,
          'commission_rate': commissionRate,
        });
      }
    } catch (_) {}
    await _fallbackLocalRepo.updateStaffSalary(staffId, baseSalary, commissionRate);
  }

  @override
  Future<void> addStaffMember(StaffMember staff) async {
    _cachedStaff = null;
    _staffFetchedAt = null;
    try {
      await _post('staff_members', {
        'name': staff.name,
        'role': staff.roleDbValue,
        'phone': staff.phone,
        'base_salary': staff.baseSalaryMonthlyETB,
        'commission_rate': staff.commissionRate,
        'is_active': true,
      });
    } catch (_) {}
    await _fallbackLocalRepo.addStaffMember(staff);
  }

  @override
  Future<void> deleteStaffMember(String staffId) async {
    _cachedStaff = null;
    _staffFetchedAt = null;
    try {
      if (_isUuid(staffId)) {
        await _delete('staff_members?id=eq.$staffId');
      }
    } catch (e) {
      debugPrint('Supabase deleteStaffMember exception: $e');
    }
    await _fallbackLocalRepo.deleteStaffMember(staffId);
  }

  @override
  Future<List<StationBay>> getBays() async {
    if (!_isStaff) {
      await _refreshPublicStationStatus();
      return _publicBays ?? await _fallbackLocalRepo.getBays();
    }
    if (_cachedBays != null &&
        _baysFetchedAt != null &&
        DateTime.now().difference(_baysFetchedAt!) < _baysCacheTtl) {
      return _cachedBays!;
    }
    try {
      final dynamic data = await _get('station_bays?select=*&order=bay_number.asc');
      if (data == null || data is! List) {
        return await _fallbackLocalRepo.getBays();
      }
      if (data.isEmpty) {
        return const [
          StationBay(type: BayType.bay1, status: BayStatus.vacant),
          StationBay(type: BayType.bay2, status: BayStatus.vacant),
          StationBay(type: BayType.mobileVan, status: BayStatus.vacant),
        ];
      }

      final bays = data.map((json) {
        BayType bayType = BayType.bay1;
        final typeStr = (json['bay_type'] ?? '').toString();
        if (typeStr == 'bay2' || json['bay_number'] == 2) {
          bayType = BayType.bay2;
        } else if (typeStr == 'mobileVan' || json['bay_number'] == 3) {
          bayType = BayType.mobileVan;
        }

        final isOccupied = json['is_occupied'] == true;

        return StationBay(
          type: bayType,
          status: isOccupied ? BayStatus.occupied : BayStatus.vacant,
          activeBookingId: json['current_booking_id']?.toString(),
          activeLicensePlate: json['active_license_plate'],
          assignedWasherName: json['assigned_washer_name'],
          startedAt: json['started_at'] != null ? DateTime.tryParse(json['started_at'].toString())?.toLocal() : null,
        );
      }).toList();

      _cachedBays = bays;
      _baysFetchedAt = DateTime.now();
      return bays;
    } catch (_) {
      return await _fallbackLocalRepo.getBays();
    }
  }

  WashBooking _mapBookingFromJson(dynamic json, List<WashPackage> packages) {
    CarType carType = CarType.automobile;
    final carStr = (json['car_type'] ?? '').toString().toLowerCase();
    if (carStr.contains('truck')) {
      carType = CarType.truck;
    } else if (carStr.contains('minibus') || carStr.contains('large')) {
      carType = CarType.minibus;
    }

    ServiceType serviceType = ServiceType.walkInStation;
    final stStr = (json['service_type'] ?? '').toString();
    if (stStr.contains('atHome')) {
      serviceType = ServiceType.atHomeMobile;
    } else if (stStr.contains('valet') || stStr.contains('pickUp')) {
      serviceType = ServiceType.valetPickUp;
    } else if (stStr.contains('phone')) {
      serviceType = ServiceType.phoneCallBooking;
    }

    WashStatus status = WashStatus.pending;
    for (var s in WashStatus.values) {
      if (s.name == json['status']) {
        status = s;
        break;
      }
    }

    WashPackage pkg = packages.isNotEmpty
        ? packages.first
        : const WashPackage(
            id: 'pkg-standard',
            name: 'Standard Wash',
            description: 'Standard exterior body wash',
            durationMinutes: 30,
            pricingByCarType: {
              CarType.automobile: 350.0,
              CarType.minibus: 450.0,
              CarType.truck: 650.0,
            },
            features: ['Foam wash', 'Rinse', 'Tire shine'],
          );
    if (json['package_id'] != null) {
      final found = packages.where((p) => p.id == json['package_id'].toString());
      if (found.isNotEmpty) pkg = found.first;
    }

    BayType? assignedBay;
    final bayIdStr = json['assigned_bay_id']?.toString();
    if (bayIdStr == 'b0000000-0000-0000-0000-000000000001') {
      assignedBay = BayType.bay1;
    } else if (bayIdStr == 'b0000000-0000-0000-0000-000000000002') {
      assignedBay = BayType.bay2;
    } else if (bayIdStr == 'b0000000-0000-0000-0000-000000000003') {
      assignedBay = BayType.mobileVan;
    }

    PaymentMethod pMethod = PaymentMethod.cash;
    final mStr = (json['payment_method'] ?? '').toString().toLowerCase();
    if (mStr.contains('telebirr')) {
      pMethod = PaymentMethod.telebirr;
    } else if (mStr.contains('cbe')) {
      pMethod = PaymentMethod.cbeBirr;
    } else if (mStr.contains('abyssinia') || mStr.contains('boa')) {
      pMethod = PaymentMethod.bankOfAbyssinia;
    } else if (mStr.contains('awash')) {
      pMethod = PaymentMethod.awashBank;
    } else if (mStr.contains('dashen') || mStr.contains('amole')) {
      pMethod = PaymentMethod.dashenBank;
    } else if (mStr.contains('bank')) {
      pMethod = PaymentMethod.otherBankTransfer;
    }

    final isPhone = json['booking_origin'] == 'phone_booking';
    final rawPlate = json['license_plate']?.toString() ?? '';
    final isCarpet = (json['is_carpet'] == true) || rawPlate.startsWith('CPT-');
    final carpetType = json['carpet_type']?.toString();
    final carpetAreaSqMeters = json['carpet_area_sq_meters'] != null
        ? double.tryParse(json['carpet_area_sq_meters'].toString())
        : null;
    final carpetDimensions = json['carpet_dimensions']?.toString();
    final customTotalPrice = json['custom_total_price'] != null
        ? double.tryParse(json['custom_total_price'].toString())
        : (json['total_amount'] != null ? double.tryParse(json['total_amount'].toString()) : null);

    final rawLoc = json['delivery_location']?.toString();
    final cleanLoc = extractCleanDeliveryLocation(rawLoc);
    final bookingMeta = decodeBookingMeta(rawLoc);

    List<String>? selectedServices;
    if (json['selected_services'] != null) {
      if (json['selected_services'] is List) {
        selectedServices = (json['selected_services'] as List).map((e) => e.toString()).toList();
      } else if (json['selected_services'] is String) {
        try {
          final dec = jsonDecode(json['selected_services']);
          if (dec is List) selectedServices = dec.map((e) => e.toString()).toList();
        } catch (_) {}
      }
    }
    // Services changed during the wash are kept in the metadata and win.
    if (bookingMeta['svc'] is List) {
      selectedServices = (bookingMeta['svc'] as List).map((e) => e.toString()).toList();
    }
    if (selectedServices == null && cleanLoc != null) {
      if (cleanLoc.startsWith('Services: ')) {
        selectedServices = cleanLoc.substring('Services: '.length).split(', ').map((s) => s.trim()).toList();
      }
    }

    final paidAt = bookingMeta['paidAt'] != null
        ? DateTime.tryParse(bookingMeta['paidAt'].toString())
        : (json['payment_meta'] != null && json['payment_meta'] is Map && json['payment_meta']['paidAt'] != null
            ? DateTime.tryParse(json['payment_meta']['paidAt'].toString())
            : (json['completed_at'] != null ? DateTime.tryParse(json['completed_at'].toString())?.toLocal() : null));
    final postponedAt = bookingMeta['postponedAt'] != null
        ? DateTime.tryParse(bookingMeta['postponedAt'].toString())
        : null;
    final handedOverAt = bookingMeta['handedOverAt'] != null
        ? DateTime.tryParse(bookingMeta['handedOverAt'].toString())
        : null;

    return WashBooking(
      id: json['id'].toString(),
      customerName: json['owner_name'] ?? 'Customer',
      customerPhone: json['customer_phone'] ?? '',
      serviceType: serviceType,
      deliveryLocation: cleanLoc,
      carType: carType,
      licensePlate: rawPlate,
      package: pkg,
      status: status,
      assignedBay: assignedBay,
      assignedWasherId: json['assigned_washer_id']?.toString(),
      assignedWasherName: json['washer_1_name'] ?? json['washer_2_name'],
      assignedWasherIds: _idList(bookingMeta['washerIds']),
      crewWasherIds: _idList(bookingMeta['crewIds']),
      tipWasherIds: _idList(bookingMeta['tipIds']),
      tipPaidWasherIds: _idList(bookingMeta['tipPaid']),
      ownerDesk: bookingMeta['owner']?.toString(),
      washStartedAt: bookingMeta['washStartedAt'] != null
          ? DateTime.tryParse(bookingMeta['washStartedAt'].toString())?.toLocal()
          : null,
      lateCommissionDay: bookingMeta['lateDay']?.toString(),
      trackCode: (json is Map && json['track_code'] != null) ? json['track_code'].toString() : null,
      lateNote: bookingMeta['lateNote']?.toString(),
      standardPrice: double.tryParse(bookingMeta['stdPrice']?.toString() ?? ''),
      priceSetBy: bookingMeta['priceBy']?.toString(),
      addOnServices: bookingMeta['addOns'] is List ? (bookingMeta['addOns'] as List).map((e) => e.toString()).toList() : null,
      orderChanges: bookingMeta['orderLog'] is List ? (bookingMeta['orderLog'] as List).map((e) => e.toString()).toList() : null,
      loyaltyLevel: bookingMeta['loyLvl']?.toString(),
      loyaltyPercent: double.tryParse(bookingMeta['loyPct']?.toString() ?? '') ?? 0,
      loyaltyBase: double.tryParse(bookingMeta['loyBase']?.toString() ?? ''),
      loyaltyWashes: int.tryParse(bookingMeta['loyW']?.toString() ?? ''),
      loyaltyMoney: double.tryParse(bookingMeta['loyM']?.toString() ?? ''),
      payment: PaymentInfo(
        isPaid: json['is_paid'] ?? false,
        method: pMethod,
        amount: double.tryParse(json['total_amount']?.toString() ?? '300') ?? 300.0,
        transactionRef: json['transaction_ref'],
        receiptScreenshot: json['receipt_url'],
        paidAt: paidAt,
        splitCashAmount: double.tryParse(bookingMeta['splitCash']?.toString() ?? '0') ?? 0.0,
        splitDigitalAmount: double.tryParse(bookingMeta['splitDigital']?.toString() ?? '0') ?? 0.0,
        overpaymentAction: bookingMeta['overpaymentAction']?.toString() ?? 'none',
        verificationStatus: bookingMeta['verifStatus']?.toString() ?? 'unverified',
        collectedByRole: bookingMeta['collectedByRole']?.toString(),
        collectedByName: bookingMeta['collectedByName']?.toString(),
        paidToPhone: bookingMeta['paidToPhone']?.toString(),
        tipAmount: double.tryParse(bookingMeta['tip']?.toString() ?? '0') ?? 0.0,
        splitDigitalMethod: PaymentMethod.values.where((m) => m.name == bookingMeta['splitMethod']?.toString()).firstOrNull,
        confirmStatus: bookingMeta['confStatus']?.toString(),
        confirmedBy: bookingMeta['confBy']?.toString(),
        confirmedAt: bookingMeta['confAt'] != null ? DateTime.tryParse(bookingMeta['confAt'].toString())?.toLocal() : null,
        refundedAt: bookingMeta['rfAt'] != null ? DateTime.tryParse(bookingMeta['rfAt'].toString())?.toLocal() : null,
        refundedBy: bookingMeta['rfBy']?.toString(),
        refundReason: bookingMeta['rfWhy']?.toString(),
        creditCustomerId: bookingMeta['crId']?.toString(),
        creditCustomerName: bookingMeta['crName']?.toString(),
        onAccount: bookingMeta['onAcct'] == true,
        couponNo: bookingMeta['coupon']?.toString(),
        driverName: bookingMeta['driver']?.toString(),
      ),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
      scheduledTime: json['scheduled_time'] != null ? DateTime.tryParse(json['scheduled_time'].toString())?.toLocal() : null,
      completedAt: json['completed_at'] != null ? DateTime.tryParse(json['completed_at'].toString())?.toLocal() : null,
      commissionLogged: json['commission_logged'] ?? false,
      isPhoneBooking: isPhone,
      gpsCoordinates: bookingMeta['gps']?.toString(),
      isCarpet: isCarpet,
      carpetType: carpetType,
      carpetAreaSqMeters: carpetAreaSqMeters,
      carpetDimensions: carpetDimensions,
      customTotalPrice: customTotalPrice,
      selectedServices: selectedServices,
      isOnlineBooking: bookingMeta['isOnline'] == true || json['booking_origin'] == 'customer_app',
      isPostponed: bookingMeta['isPostponed'] == true,
      postponedReason: bookingMeta['postponedReason']?.toString(),
      postponedAt: postponedAt,
      postponedByRole: bookingMeta['postponedByRole']?.toString(),
      isHandedOverToManager: bookingMeta['isHandedOverToManager'] == true,
      handedOverBy: bookingMeta['handedOverBy']?.toString(),
      handoverNote: bookingMeta['handoverNote']?.toString(),
      handedOverAt: handedOverAt,
    );
  }

  @override
  Future<List<WashBooking>> getBookings() async {
    if (!_isStaff) return _getMyCustomerBookings();
    try {
      // The working window: today, yesterday and every unpaid car (not the newest 60, which
      // dropped a busy day's morning cars from the queue and the day's money).
      final dynamic data =
          await _get('wash_bookings?select=*&${_bookingWindowFilter()}&order=created_at.desc&limit=400');
      if (data == null || data is! List) {
        return await _fallbackLocalRepo.getBookings();
      }
      _bookingsWatermark = null;
      if (data.isEmpty) {
        return [];
      }

      final packages = await getPackages();
      for (final row in data.whereType<Map>()) {
        _noteBookingWatermark(row);
      }
      return _cacheBookings(data.map((json) => _mapBookingFromJson(json, packages)).toList());
    } catch (e) {
      debugPrint('Supabase getBookings exception: $e');
      return await _fallbackLocalRepo.getBookings();
    }
  }

  @override
  Future<List<WashBooking>> getPendingOnlineAlerts() async {
    if (!_isStaff) return const [];
    try {
      final dynamic data = await _get(
        'wash_bookings?select=*&status=eq.pending&order=created_at.desc&limit=10',
      );
      if (data == null || data is! List) {
        return await _fallbackLocalRepo.getPendingOnlineAlerts();
      }
      if (data.isEmpty) {
        return [];
      }

      final packages = await getPackages();
      return data
          .map((json) => _mapBookingFromJson(json, packages))
          .where((b) => b.isOnlineBooking && b.status == WashStatus.pending)
          .take(5)
          .toList();
    } catch (e) {
      debugPrint('Supabase getPendingOnlineAlerts exception: $e');
      return await _fallbackLocalRepo.getPendingOnlineAlerts();
    }
  }

  @override
  Future<List<WashBooking>> getOlderBookings({required int offset, int limit = 50}) async {
    if (!_isStaff) return const [];
    try {
      final dynamic data = await _get(
        'wash_bookings?select=*&order=created_at.desc&offset=$offset&limit=$limit',
      );
      if (data == null || data is! List) {
        return await _fallbackLocalRepo.getOlderBookings(offset: offset, limit: limit);
      }
      if (data.isEmpty) {
        return [];
      }

      final packages = await getPackages();
      return data.map((json) => _mapBookingFromJson(json, packages)).toList();
    } catch (e) {
      debugPrint('Supabase getOlderBookings exception: $e');
      return await _fallbackLocalRepo.getOlderBookings(offset: offset, limit: limit);
    }
  }

  @override
  Future<List<WashBooking>> getBookingsForDateRange(DateTime start, DateTime end) async {
    if (!_isStaff) return const [];
    try {
      final startIso = start.toUtc().toIso8601String();
      final endIso = end.toUtc().toIso8601String();
      // Pages of 500 (at most 8: 4000 cars), so a long range is complete.
      final data = <dynamic>[];
      for (var page = 0; page < 8; page++) {
        final dynamic rows = await _get(
          'wash_bookings?select=*&created_at=gte.$startIso&created_at=lte.$endIso&order=created_at.desc'
          '&limit=500&offset=${page * 500}',
        );
        if (rows == null || rows is! List) {
          if (page == 0) return await _fallbackLocalRepo.getBookingsForDateRange(start, end);
          break;
        }
        data.addAll(rows);
        if (rows.length < 500) break;
      }
      if (data.isEmpty) {
        return [];
      }

      final packages = await getPackages();
      return data.map((json) => _mapBookingFromJson(json, packages)).toList();
    } catch (e) {
      debugPrint('Supabase getBookingsForDateRange exception: $e');
      return await _fallbackLocalRepo.getBookingsForDateRange(start, end);
    }
  }

  @override
  Future<WashBooking?> getBookingById(String id) async {
    if (!_isStaff) {
      final mine = await _getMyCustomerBookings(onlyIds: [id]);
      return mine.where((b) => b.id == id).firstOrNull;
    }
    // One row, read directly (a car outside the working window is found too).
    if (_isUuid(id)) {
      try {
        final dynamic data = await _get('wash_bookings?id=eq.$id&select=*&limit=1');
        if (data is List) {
          final match = data.whereType<Map>().where((r) => r['id']?.toString() == id).firstOrNull;
          if (match == null) return null;
          return _cacheBookings([_mapBookingFromJson(match, await getPackages())]).first;
        }
      } catch (e) {
        debugPrint('Supabase getBookingById exception: $e');
      }
    }
    final all = await _fallbackLocalRepo.getBookings();
    try {
      return all.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<WashBooking> createBooking(WashBooking booking) async {
    if (!_isStaff) return _createCustomerBooking(booking);
    // Client-made id: a booking saved offline keeps the same id on the server,
    // so later status changes (also queued) reach the right row.
    final clientId = _isUuid(booking.id) ? booking.id : StaffSessionStore.newUuid();
    try {
      final bayId = booking.assignedBay == BayType.bay1
          ? 'b0000000-0000-0000-0000-000000000001'
          : (booking.assignedBay == BayType.bay2
              ? 'b0000000-0000-0000-0000-000000000002'
              : (booking.assignedBay == BayType.mobileVan
                  ? 'b0000000-0000-0000-0000-000000000003'
                  : null));

      final payload = {
        'id': clientId,
        'owner_name': booking.customerName,
        'customer_phone': booking.customerPhone,
        'car_type': booking.carType.name,
        'service_type': booking.serviceType.name,
        'package_id': _isUuid(booking.package.id) ? booking.package.id : null,
        'assigned_bay_id': bayId,
        'license_plate': booking.licensePlate,
        'delivery_location': _encodeMetaFromBooking(booking),
        'status': booking.status.name,
        'is_paid': booking.payment.isPaid,
        'payment_method': booking.payment.method.name,
        'total_amount': booking.totalPrice,
        'booking_origin': booking.isPhoneBooking ? 'phone_booking' : (booking.isOnlineBooking ? 'customer_app' : 'gate_walk_in'),
        'washer_1_name': booking.assignedWasherName,
        'washer_1_id': _isUuid(booking.assignedWasherId) ? booking.assignedWasherId : null,
        'scheduled_time': booking.scheduledTime?.toUtc().toIso8601String(),
        'transaction_ref': booking.payment.transactionRef,
        'receipt_url': booking.payment.receiptScreenshot,
        'is_carpet': booking.isCarpet,
        'carpet_type': booking.carpetType,
        'carpet_area_sq_meters': booking.carpetAreaSqMeters,
        'carpet_dimensions': booking.carpetDimensions,
        'custom_total_price': booking.customTotalPrice,
      };

      const upsertPrefer = 'return=representation,resolution=ignore-duplicates';
      final queuedBefore = PendingWriteQueue.length;
      dynamic res = await _post('wash_bookings?on_conflict=id', payload, prefer: upsertPrefer);
      var queuedOffline = res == null && PendingWriteQueue.length > queuedBefore;
      if (res == null && !queuedOffline && booking.isCarpet) {
        // Fallback: If remote Supabase table has not run the 20261107 migration yet, omit extra columns so POST succeeds!
        final fallbackPayload = Map<String, dynamic>.from(payload)
          ..remove('is_carpet')
          ..remove('carpet_type')
          ..remove('carpet_area_sq_meters')
          ..remove('carpet_dimensions')
          ..remove('custom_total_price');
        res = await _post('wash_bookings?on_conflict=id', fallbackPayload, prefer: upsertPrefer);
        queuedOffline = res == null && PendingWriteQueue.length > queuedBefore;
      }
      // A list (even empty = it was already saved) means the server has it.
      if (res is List || queuedOffline) {
        final newId = clientId;

        if (booking.assignedBay != null && !booking.isCarpet) {
          _cachedBays = null;
          _baysFetchedAt = null;
          final bayNum = booking.assignedBay == BayType.bay1 ? 1 : (booking.assignedBay == BayType.bay2 ? 2 : 3);
          await _patch('station_bays?bay_number=eq.$bayNum', {
            'is_occupied': true,
            'current_booking_id': newId,
            'active_license_plate': booking.licensePlate,
            'assigned_washer_name': booking.assignedWasherName,
            'started_at': DateTime.now().toUtc().toIso8601String(),
          });
        }

        final persistedBooking = booking.copyWith(id: newId);
        _fallbackLocalRepo.createBooking(persistedBooking);
        _bookingCache[newId] = persistedBooking; // offline: a later payment keeps its details
        return persistedBooking;
      }
    } catch (e) {
      debugPrint('Supabase createBooking exception: $e');
    }
    // The server refused the booking (not a network drop, which is queued above).
    // Never keep it only on this device: it would vanish from the queue on the next
    // refresh while staff believe it was saved. Report it so the desk shows an error.
    throw StateError('bookingNotSavedServer');
  }

  @override
  Future<WashBooking> updateWashStatus(String bookingId, WashStatus newStatus) async {
    try {
      if (_isUuid(bookingId)) {
        await _patch('wash_bookings?id=eq.$bookingId', {
          'status': newStatus.name,
          'completed_at': newStatus == WashStatus.completed ? DateTime.now().toUtc().toIso8601String() : null,
        });

        final booking = await getBookingById(bookingId);
        if (booking != null && newStatus == WashStatus.completed && !booking.commissionLogged && booking.payment.isPaid) {
          if (booking.assignedBay != null && !booking.isCarpet) {
            _cachedBays = null;
            _baysFetchedAt = null;
            final bayNum = booking.assignedBay == BayType.bay1 ? 1 : (booking.assignedBay == BayType.bay2 ? 2 : 3);
            await _patch('station_bays?bay_number=eq.$bayNum', {
              'is_occupied': false,
              'current_booking_id': null,
              'active_license_plate': null,
              'assigned_washer_name': null,
            });
          }

          final washerName = (booking.assignedWasherName != null && booking.assignedWasherName!.trim().isNotEmpty)
              ? booking.assignedWasherName!.trim()
              : 'Team Washers';
          final commissionEarned = (booking.totalPrice * 0.85) * 0.15;

          await _post('commission_logs', {
            'booking_id': _isUuid(booking.id) ? booking.id : null,
            'staff_id': _isUuid(booking.assignedWasherId) ? booking.assignedWasherId : null,
            'staff_name': washerName,
            'car_type': booking.carType.name,
            'service_name': booking.package.name,
            'earned_amount': commissionEarned,
            'license_plate': booking.licensePlate,
            'is_settled': false,
            'logged_at': DateTime.now().toUtc().toIso8601String(),
          });

          await _patch('wash_bookings?id=eq.$bookingId', {
            'commission_logged': true,
            'commission_amount': commissionEarned,
          });
        }

        if (booking != null) {
          final updated = booking.copyWith(
            status: newStatus,
            completedAt: newStatus == WashStatus.completed ? DateTime.now() : booking.completedAt,
            commissionLogged: newStatus == WashStatus.completed ? true : booking.commissionLogged,
          );
          try {
            await _fallbackLocalRepo.updateWashStatus(bookingId, newStatus);
          } catch (_) {}
          return updated;
        }
      }
    } catch (e) {
      debugPrint('Supabase updateWashStatus exception: $e');
    }
    return await _fallbackLocalRepo.updateWashStatus(bookingId, newStatus);
  }

  @override
  Future<WashBooking> assignBayAndWasher({
    required String bookingId,
    required BayType bay,
    required String washerId,
    required String washerName,
  }) async {
    try {
      if (_isUuid(bookingId)) {
        _cachedBays = null;
        _baysFetchedAt = null;
        final bayNum = bay == BayType.bay1 ? 1 : (bay == BayType.bay2 ? 2 : 3);
        final bayId = bay == BayType.bay1
            ? 'b0000000-0000-0000-0000-000000000001'
            : (bay == BayType.bay2
                ? 'b0000000-0000-0000-0000-000000000002'
                : 'b0000000-0000-0000-0000-000000000003');

        await _patch('wash_bookings?id=eq.$bookingId', {
          'assigned_bay_id': bayId,
          'assigned_washer_id': _isUuid(washerId) ? washerId : null,
          'washer_1_name': washerName,
          'status': WashStatus.washing.name,
        });

        final booking = await getBookingById(bookingId);

        await _patch('station_bays?bay_number=eq.$bayNum', {
          'is_occupied': true,
          'current_booking_id': _isUuid(bookingId) ? bookingId : null,
          'active_license_plate': booking?.licensePlate,
          'assigned_washer_name': washerName,
          'started_at': DateTime.now().toUtc().toIso8601String(),
        });

        if (booking != null) {
          final updated = booking.copyWith(
            assignedBay: bay,
            assignedWasherId: washerId,
            assignedWasherName: washerName,
            status: WashStatus.washing,
          );
          try {
            await _fallbackLocalRepo.assignBayAndWasher(
              bookingId: bookingId,
              bay: bay,
              washerId: washerId,
              washerName: washerName,
            );
          } catch (_) {}
          return updated;
        }
      }
    } catch (e) {
      debugPrint('Supabase assignBayAndWasher exception: $e');
    }
    return await _fallbackLocalRepo.assignBayAndWasher(
      bookingId: bookingId,
      bay: bay,
      washerId: washerId,
      washerName: washerName,
    );
  }

  @override
  Future<WashBooking> processPayment({
    required String bookingId,
    required PaymentMethod method,
    required double amount,
    double tipAmount = 0.0,
    String? transactionRef,
    String? receiptScreenshot,
    double? splitCashAmount,
    double? splitDigitalAmount,
    String? overpaymentAction,
    String? verificationStatus,
    String? collectedByRole,
    String? collectedByName,
    String? paidToPhone,
    PaymentMethod? splitDigitalMethod,
    DateTime? paidAt,
  }) async {
    try {
      if (_isUuid(bookingId)) {
        final now = paidAt ?? DateTime.now();
        // Offline (nothing read): the last copy this phone read, so the payment keeps its
        // desk, paid-to account, split and tip when it is sent later.
        final existing = await getBookingById(bookingId) ?? _bookingCache[bookingId];
        // Another phone already took this car's money: never record it twice.
        if (existing != null && existing.payment.isPaid) {
          throw PaymentAlreadyRecordedException(existing);
        }
        final updatedPayment = (existing?.payment ?? const PaymentInfo(amount: 0)).copyWith(
          isPaid: true,
          method: method,
          amount: amount,
          tipAmount: tipAmount,
          transactionRef: transactionRef,
          receiptScreenshot: receiptScreenshot,
          paidAt: now,
          splitCashAmount: splitCashAmount,
          splitDigitalAmount: splitDigitalAmount,
          overpaymentAction: overpaymentAction,
          verificationStatus: verificationStatus,
          collectedByRole: collectedByRole,
          collectedByName: collectedByName,
          paidToPhone: paidToPhone,
          splitDigitalMethod: splitDigitalMethod,
        );
        final patchPayload = <String, dynamic>{
          'is_paid': true,
          'payment_method': method.name,
          'total_amount': amount,
          if (transactionRef != null && transactionRef.trim().isNotEmpty) 'transaction_ref': transactionRef,
          if (receiptScreenshot != null && receiptScreenshot.isNotEmpty) 'receipt_url': receiptScreenshot,
          if (existing != null)
            'delivery_location': _encodeMetaFromBooking(
              existing.copyWith(payment: updatedPayment),
            ),
        };

        // Saved only while the car is still unpaid on the server (two phones at once).
        final unpaidOnly = 'wash_bookings?id=eq.$bookingId&is_paid=not.is.true';
        dynamic res = await _patch(unpaidOnly, patchPayload);
        if (res == null && patchPayload.containsKey('receipt_url')) {
          // Fallback: If remote schema rejects receipt_url or payload size, retry without receipt_url
          final fallbackPayload = Map<String, dynamic>.from(patchPayload)..remove('receipt_url');
          res = await _patch(unpaidOnly, fallbackPayload);
          // The retry worked: the first refusal was only the photo, not a lost payment.
          if (res != null) {
            final f = PendingWriteQueue.failed;
            if (f.isNotEmpty && f.last.endpoint == unpaidOnly) PendingWriteQueue.removeFailedAt(f.length - 1);
          }
        }
        if (res is List && res.isEmpty) {
          final now2 = await getBookingById(bookingId);
          if (now2 != null && now2.payment.isPaid) {
            throw PaymentAlreadyRecordedException(now2);
          }
        }

        // Link and match incoming bank SMS credit in cloud
        if (transactionRef != null && transactionRef.trim().isNotEmpty) {
          try {
            await _patch('bank_incoming_transactions?ref_no=ilike.${transactionRef.trim()}', {
              'match_status': 'matched',
              'matched_booking_id': bookingId,
            });
          } catch (_) {}
        }

        final booking = await getBookingById(bookingId);
        if (booking != null) {
          if (booking.status == WashStatus.completed && !booking.commissionLogged) {
            final washerName = (booking.assignedWasherName != null && booking.assignedWasherName!.trim().isNotEmpty)
                ? booking.assignedWasherName!.trim()
                : 'Team Washers';
            final commissionEarned = ((amount * 0.85) * 0.15) + tipAmount;

            try {
              await _post('commission_logs', {
                'booking_id': _isUuid(booking.id) ? booking.id : null,
                'staff_id': _isUuid(booking.assignedWasherId) ? booking.assignedWasherId : null,
                'staff_name': washerName,
                'car_type': booking.carType.name,
                'service_name': booking.package.name,
                'earned_amount': commissionEarned,
                'license_plate': booking.licensePlate,
                'is_settled': false,
                'logged_at': DateTime.now().toUtc().toIso8601String(),
              });

              await _patch('wash_bookings?id=eq.$bookingId', {
                'commission_logged': true,
                'commission_amount': commissionEarned,
              });
            } catch (_) {}
          }

          final updated = booking.copyWith(
            payment: updatedPayment,
          );
          try {
            await _fallbackLocalRepo.processPayment(
              bookingId: bookingId,
              method: method,
              amount: amount,
              tipAmount: tipAmount,
              transactionRef: transactionRef,
              receiptScreenshot: receiptScreenshot,
              splitCashAmount: splitCashAmount,
              splitDigitalAmount: splitDigitalAmount,
              overpaymentAction: overpaymentAction,
              verificationStatus: verificationStatus,
              collectedByRole: collectedByRole,
              collectedByName: collectedByName,
              paidToPhone: paidToPhone,
              splitDigitalMethod: splitDigitalMethod,
            );
          } catch (_) {}
          return updated;
        }
      }
    } catch (e) {
      if (e is PaymentAlreadyRecordedException) rethrow;
      debugPrint('Supabase processPayment exception: $e');
    }
    return await _fallbackLocalRepo.processPayment(
      bookingId: bookingId,
      method: method,
      amount: amount,
      tipAmount: tipAmount,
      transactionRef: transactionRef,
      receiptScreenshot: receiptScreenshot,
      splitCashAmount: splitCashAmount,
      splitDigitalAmount: splitDigitalAmount,
      overpaymentAction: overpaymentAction,
      verificationStatus: verificationStatus,
      collectedByRole: collectedByRole,
      collectedByName: collectedByName,
      paidToPhone: paidToPhone,
      splitDigitalMethod: splitDigitalMethod,
    );
  }

  @override
  Future<WashBooking?> setBookingPaymentConfirmation({
    required String bookingId,
    required String status,
    required String confirmedBy,
    required DateTime confirmedAt,
  }) async {
    try {
      if (_isUuid(bookingId)) {
        // Read the latest booking first so nothing written by another desk is lost.
        final existing = await getBookingById(bookingId);
        if (existing != null) {
          final updated = existing.copyWith(
            payment: existing.payment.copyWith(
              confirmStatus: status,
              confirmedBy: confirmedBy,
              confirmedAt: confirmedAt,
            ),
          );
          await _patch('wash_bookings?id=eq.$bookingId', {
            'delivery_location': _encodeMetaFromBooking(updated),
          });
          try {
            await _fallbackLocalRepo.setBookingPaymentConfirmation(
              bookingId: bookingId,
              status: status,
              confirmedBy: confirmedBy,
              confirmedAt: confirmedAt,
            );
          } catch (_) {}
          return updated;
        }
      }
    } catch (e) {
      debugPrint('Supabase setBookingPaymentConfirmation exception: $e');
    }
    return _fallbackLocalRepo.setBookingPaymentConfirmation(
      bookingId: bookingId,
      status: status,
      confirmedBy: confirmedBy,
      confirmedAt: confirmedAt,
    );
  }

  @override
  Future<WashBooking> postponeBooking({
    required String bookingId,
    required DateTime nextScheduledTime,
    String? reason,
    String? postponedByRole,
  }) async {
    final now = DateTime.now();
    try {
      if (_isUuid(bookingId)) {
        final existing = await getBookingById(bookingId);
        if (existing != null) {
          if (existing.assignedBay != null && !existing.isCarpet) {
            _cachedBays = null;
            _baysFetchedAt = null;
            final bayNum = existing.assignedBay == BayType.bay1 ? 1 : (existing.assignedBay == BayType.bay2 ? 2 : 3);
            await _patch('station_bays?bay_number=eq.$bayNum', {
              'is_occupied': false,
              'current_booking_id': null,
              'active_license_plate': null,
              'assigned_washer_name': null,
            });
          }
          final updated = existing.copyWith(
            isPostponed: true,
            postponedReason: (reason != null && reason.trim().isNotEmpty) ? reason.trim() : existing.postponedReason,
            postponedAt: now,
            postponedByRole: postponedByRole ?? existing.postponedByRole,
            scheduledTime: nextScheduledTime,
            clearAssignedBay: true,
          );
          await _patch('wash_bookings?id=eq.$bookingId', {
            'assigned_bay_id': null,
            'scheduled_time': nextScheduledTime.toUtc().toIso8601String(),
            'delivery_location': _encodeMetaFromBooking(updated),
          });
          try {
            await _fallbackLocalRepo.postponeBooking(
              bookingId: bookingId,
              nextScheduledTime: nextScheduledTime,
              reason: reason,
              postponedByRole: postponedByRole,
            );
          } catch (_) {}
          return updated;
        }
      }
    } catch (e) {
      debugPrint('Supabase postponeBooking exception: $e');
    }
    return await _fallbackLocalRepo.postponeBooking(
      bookingId: bookingId,
      nextScheduledTime: nextScheduledTime,
      reason: reason,
      postponedByRole: postponedByRole,
    );
  }

  @override
  Future<WashBooking> handoverBookingToManager({
    required String bookingId,
    required String handedOverBy,
    String? note,
  }) async {
    final now = DateTime.now();
    try {
      if (_isUuid(bookingId)) {
        final existing = await getBookingById(bookingId);
        if (existing != null) {
          final updated = existing.copyWith(
            isHandedOverToManager: true,
            handedOverBy: handedOverBy.trim().isNotEmpty ? handedOverBy.trim() : 'Cashier',
            handoverNote: (note != null && note.trim().isNotEmpty) ? note.trim() : existing.handoverNote,
            handedOverAt: now,
          );
          await _patch('wash_bookings?id=eq.$bookingId', {
            'delivery_location': _encodeMetaFromBooking(updated),
          });
          try {
            await _fallbackLocalRepo.handoverBookingToManager(
              bookingId: bookingId,
              handedOverBy: handedOverBy,
              note: note,
            );
          } catch (_) {}
          return updated;
        }
      }
    } catch (e) {
      debugPrint('Supabase handoverBookingToManager exception: $e');
    }
    return await _fallbackLocalRepo.handoverBookingToManager(
      bookingId: bookingId,
      handedOverBy: handedOverBy,
      note: note,
    );
  }

  @override
  Future<WashBooking> updateBookingDetails({
    required String bookingId,
    String? licensePlate,
    String? customerName,
    String? customerPhone,
    CarType? carType,
    WashPackage? package,
    double? customTotalPrice,
    String? carpetType,
    double? carpetAreaSqMeters,
    String? carpetDimensions,
    String? notes,
  }) async {
    try {
      if (_isUuid(bookingId)) {
        final existing = await getBookingById(bookingId);
        if (existing != null) {
          final effectivePackage = package ?? existing.package;
          final effectiveCarType = carType ?? existing.carType;
          final effectivePrice = customTotalPrice ?? (existing.customTotalPrice ?? effectivePackage.getPriceFor(effectiveCarType));

          PaymentInfo updatedPayment = existing.payment;
          if (existing.payment.isPaid && customTotalPrice != null && customTotalPrice > 0) {
            updatedPayment = existing.payment.copyWith(amount: customTotalPrice);
          }

          final updated = existing.copyWith(
            licensePlate: (licensePlate != null && licensePlate.trim().isNotEmpty) ? licensePlate.trim().toUpperCase() : existing.licensePlate,
            customerName: (customerName != null && customerName.trim().isNotEmpty) ? customerName.trim() : existing.customerName,
            customerPhone: customerPhone != null ? customerPhone.trim() : existing.customerPhone,
            carType: effectiveCarType,
            package: effectivePackage,
            customTotalPrice: effectivePrice,
            carpetType: carpetType ?? existing.carpetType,
            carpetAreaSqMeters: carpetAreaSqMeters ?? existing.carpetAreaSqMeters,
            carpetDimensions: carpetDimensions ?? existing.carpetDimensions,
            deliveryLocation: notes ?? existing.deliveryLocation,
            payment: updatedPayment,
          );

          final patchPayload = <String, dynamic>{
            'license_plate': updated.licensePlate,
            'owner_name': updated.customerName,
            'customer_phone': updated.customerPhone,
            'car_type': updated.carType.name,
            if (_isUuid(updated.package.id)) 'package_id': updated.package.id,
            'total_amount': updated.totalPrice,
            if (updated.customTotalPrice != null) 'custom_total_price': updated.customTotalPrice,
            if (updated.carpetType != null) 'carpet_type': updated.carpetType,
            if (updated.carpetAreaSqMeters != null) 'carpet_area_sq_meters': updated.carpetAreaSqMeters,
            if (updated.carpetDimensions != null) 'carpet_dimensions': updated.carpetDimensions,
            'delivery_location': _encodeMetaFromBooking(updated),
          };

          dynamic res = await _patch('wash_bookings?id=eq.$bookingId', patchPayload);
          if (res == null) {
            // Fallback for schemas missing carpet or custom_total_price columns
            final fallbackPayload = Map<String, dynamic>.from(patchPayload)
              ..remove('carpet_type')
              ..remove('carpet_area_sq_meters')
              ..remove('carpet_dimensions')
              ..remove('custom_total_price');
            await _patch('wash_bookings?id=eq.$bookingId', fallbackPayload);
          }

          try {
            await _fallbackLocalRepo.updateBookingDetails(
              bookingId: bookingId,
              licensePlate: licensePlate,
              customerName: customerName,
              customerPhone: customerPhone,
              carType: carType,
              package: package,
              customTotalPrice: customTotalPrice,
              carpetType: carpetType,
              carpetAreaSqMeters: carpetAreaSqMeters,
              carpetDimensions: carpetDimensions,
              notes: notes,
            );
          } catch (_) {}
          return updated;
        }
      }
    } catch (e) {
      debugPrint('Supabase updateBookingDetails exception: $e');
    }
    return await _fallbackLocalRepo.updateBookingDetails(
      bookingId: bookingId,
      licensePlate: licensePlate,
      customerName: customerName,
      customerPhone: customerPhone,
      carType: carType,
      package: package,
      customTotalPrice: customTotalPrice,
      carpetType: carpetType,
      carpetAreaSqMeters: carpetAreaSqMeters,
      carpetDimensions: carpetDimensions,
      notes: notes,
    );
  }

  @override
  Future<void> deleteBooking(String bookingId) async {
    try {
      if (_isUuid(bookingId)) {
        final existing = await getBookingById(bookingId);
        if (existing?.assignedBay != null && !(existing?.isCarpet ?? false)) {
          _cachedBays = null;
          _baysFetchedAt = null;
          final bayNum = existing!.assignedBay == BayType.bay1 ? 1 : (existing.assignedBay == BayType.bay2 ? 2 : 3);
          await _patch('station_bays?bay_number=eq.$bayNum', {
            'is_occupied': false,
            'current_booking_id': null,
            'active_license_plate': null,
            'assigned_washer_name': null,
          });
        }
        await _delete('wash_bookings?id=eq.$bookingId');
      }
    } catch (e) {
      debugPrint('Supabase deleteBooking exception: $e');
    }
    await _fallbackLocalRepo.deleteBooking(bookingId);
  }

  /// Super Admin delete: removes the booking and its commission entries on the server,
  /// frees its bay, and reports whether the booking row was really deleted.
  @override
  Future<bool> deleteBookingCompletely(String bookingId) async {
    if (!_isUuid(bookingId)) {
      await _fallbackLocalRepo.deleteBooking(bookingId);
      return true;
    }
    final id = Uri.encodeComponent(bookingId);
    try {
      final existing = await getBookingById(bookingId);
      if (existing?.assignedBay != null && !(existing?.isCarpet ?? false)) {
        _cachedBays = null;
        _baysFetchedAt = null;
        final bayNum = existing!.assignedBay == BayType.bay1 ? 1 : (existing.assignedBay == BayType.bay2 ? 2 : 3);
        await _patch('station_bays?bay_number=eq.$bayNum&current_booking_id=eq.$id', {
          'is_occupied': false,
          'current_booking_id': null,
          'active_license_plate': null,
          'assigned_washer_name': null,
        });
      }
      // Commission entries point to the booking (foreign key): they go first.
      await _request('DELETE', 'commission_logs?booking_id=eq.$id', prefer: 'return=minimal', queueIfOffline: false);
      final res = await _request('DELETE', 'wash_bookings?id=eq.$id', prefer: 'return=representation', queueIfOffline: false);
      final ok = res is List && res.isNotEmpty;
      if (ok) await _fallbackLocalRepo.deleteBooking(bookingId);
      return ok;
    } catch (e) {
      debugPrint('Supabase deleteBookingCompletely exception: $e');
      return false;
    }
  }

  @override
  Future<void> clearAllBookings() async {
    _dataPurgeEpoch = DateTime.now();
    _lastClosingSyncError = null;
    _cachedPackages = null;
    _packagesFetchedAt = null;
    _cachedStaff = null;
    _staffFetchedAt = null;
    _cachedBays = null;
    _baysFetchedAt = null;
    try {
      // 1. Invoke server-side RPC function (truncates bookings, logs, sms, and resets bays)
      await _post('rpc/clear_all_bookings', {});
    } catch (e) {
      debugPrint('Supabase clearAllBookings RPC call error: $e');
    }

    try {
      // 2. Direct REST deletes to guarantee complete purge
      await _delete('wash_bookings?id=neq.00000000-0000-0000-0000-000000000000');
      await _delete('commission_logs?id=neq.00000000-0000-0000-0000-000000000000');
      await _delete('sms_outbox?id=neq.00000000-0000-0000-0000-000000000000');
      await _delete('daily_closings?id=neq.00000000-0000-0000-0000-000000000000');
      
      // 3. Reset station bays to vacant
      await _patch('station_bays?id=neq.00000000-0000-0000-0000-000000000000', {
        'is_occupied': false,
        'current_booking_id': null,
        'active_license_plate': null,
        'assigned_washer_name': null,
        'started_at': null,
      });
    } catch (e) {
      debugPrint('Supabase clearAllBookings direct REST error: $e');
    }

    // 4. Wipe in-memory fallback repository
    await _fallbackLocalRepo.clearAllBookings();
  }

  @override
  Future<List<CommissionLog>> getCommissionLogs() async {
    // Signed-out visitors (customers) cannot read this staff table (RLS refuses them):
    // skip the request instead of sending one that is always refused (saves egress).
    if (!_isStaff) return const [];
    try {
      final dynamic data = await _get('commission_logs?select=*&order=logged_at.desc&limit=50');
      if (data == null || data is! List) {
        return _fallbackLocalRepo.getCommissionLogs();
      }
      if (data.isEmpty) {
        return [];
      }

      return data.map((json) {
        CarType carType = CarType.automobile;
        final cType = (json['car_type'] ?? '').toString().toLowerCase();
        if (cType.contains('minibus') || cType.contains('truck') || cType.contains('large')) {
          carType = CarType.minibus;
        }

        return CommissionLog(
          id: json['id'].toString(),
          bookingId: json['booking_id']?.toString() ?? '',
          washerId: json['staff_id']?.toString() ?? '',
          washerName: json['staff_name'] ?? 'Washer',
          carPlate: json['license_plate'] ?? '',
          carType: carType,
          servicePackageName: json['service_name'] ?? 'Wash',
          totalWashPriceETB: 500.0,
          commissionRate: 0.15,
          commissionEarnedETB: double.tryParse(json['earned_amount']?.toString() ?? '75') ?? 75.0,
          completedAt: DateTime.tryParse(json['logged_at']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
        );
      }).toList();
    } catch (_) {
      return _fallbackLocalRepo.getCommissionLogs();
    }
  }

  @override
  Future<List<StaffCredential>> getStaffCredentials() async {
    // Only signed-in staff can read staff_profiles (admin sees everyone, others see
    // themselves). PINs never come back to the app.
    if (!_isStaff) return const [];
    final dynamic data = await _get('staff_profiles?select=id,username,role,full_name,is_active&order=role.asc');
    if (data is! List) return const [];

    final Map<UserRole, StaffCredential> primaryRoleCreds = {};
    final List<StaffCredential> customStaff = [];
    for (final json in data.whereType<Map>()) {
      final roleStr = (json['role'] ?? 'cashier').toString().toLowerCase();
      final UserRole role;
      if (roleStr == 'admin' || roleStr == 'super_admin') {
        role = UserRole.admin;
      } else if (roleStr == 'manager') {
        role = UserRole.manager;
      } else if (roleStr == 'storekeeper') {
        role = UserRole.storekeeper;
      } else if (roleStr == 'accountant') {
        role = UserRole.accountant;
      } else {
        role = UserRole.cashier;
      }
      final c = StaffCredential(
        id: json['id'].toString(),
        username: json['username']?.toString() ?? 'staff',
        pin: '', // PINs are never sent to the app
        role: role,
        fullName: json['full_name']?.toString() ?? 'Staff Member',
        isActive: json['is_active'] == true,
      );
      // Old duplicate admin test rows (e.g. tare, dawit named "Bishe Super Admin") are hidden.
      if (c.role == UserRole.admin &&
          c.username.toLowerCase() != 'admin' &&
          (c.fullName.toLowerCase() == 'bishe super admin' ||
              c.username.toLowerCase() == 'tare' ||
              c.username.toLowerCase() == 'dawit')) {
        continue;
      }
      if (c.username.toLowerCase() == c.role.name || !primaryRoleCreds.containsKey(c.role)) {
        if (primaryRoleCreds.containsKey(c.role)) customStaff.add(primaryRoleCreds[c.role]!);
        primaryRoleCreds[c.role] = c;
      } else {
        customStaff.add(c);
      }
    }
    return [...primaryRoleCreds.values, ...customStaff];
  }

  /// Admin changes a PIN on the server (admin_update_staff_pin). The PIN is never
  /// kept on this device.
  @override
  Future<void> updateStaffCredential(String id, String pin, String fullName) async {
    if (!_isUuid(id)) {
      throw StateError('staffLoginMissing'); // translation key, shown via state.tr
    }
    final res = await _post(
      'rpc/admin_update_staff_pin',
      {'p_staff_id': id, 'p_new_pin': pin.trim(), 'p_full_name': fullName.trim()},
      queueIfOffline: false,
    );
    if (res == null) {
      throw StateError('pinChangeFailed'); // translation key, shown via state.tr
    }
  }

  /// New staff logins are created in the Supabase dashboard (Authentication -> Add user)
  /// and linked with supabase/setup_staff_profiles.sql. The app cannot create logins.
  @override
  Future<void> addStaffCredential(StaffCredential cred) async {
    throw UnsupportedError('createLoginInSupabase'); // translation key, shown via state.tr
  }

  /// Turns a staff login off (keeps the history). Only admin can do this.
  @override
  Future<void> deleteStaffCredential(String id) async {
    if (!_isUuid(id)) return;
    await _patch('staff_profiles?id=eq.$id', {'is_active': false, 'updated_at': DateTime.now().toUtc().toIso8601String()});
  }

  @override
  Future<List<DailyFinancialClosing>> getDailyFinancialClosings() async {
    // Signed-out visitors (customers) cannot read this staff table (RLS refuses them):
    // skip the request instead of sending one that is always refused (saves egress).
    if (!_isStaff) return _fallbackLocalRepo.getDailyFinancialClosings();
    try {
      final res = await _get('daily_closings?order=closing_date.desc&limit=30');
      if (res is List) {
        return res.map((item) {
          final map = item is Map ? Map<String, dynamic>.from(item) : <String, dynamic>{};
          final cDate = (DateTime.tryParse(map['closing_date']?.toString() ?? '') ?? DateTime.now()).toLocal();
          final cClosed = (DateTime.tryParse(map['closed_at']?.toString() ?? '') ?? cDate).toLocal();
          final rawNotes = map['notes']?.toString();
          final base = DailyFinancialClosing(
            id: map['id']?.toString() ?? '',
            closingDate: cDate,
            closedAt: cClosed,
            cashierName: map['cashier_name']?.toString() ?? 'Cashier',
            grossRevenue: _safeDouble(map['gross_revenue']),
            cashRevenue: _safeDouble(map['cash_revenue']),
            digitalRevenue: _safeDouble(map['digital_revenue']),
            providerBreakdown: map['provider_breakdown'] is Map
                ? (map['provider_breakdown'] as Map).map((k, v) => MapEntry(k.toString(), _safeDouble(v)))
                : {},
            carsWashedCount: _safeInt(map['cars_washed_count']),
            commissionPool: _safeDouble(map['commission_pool']),
            netStationProfit: _safeDouble(map['net_station_profit']),
            cashDeposited: _safeDouble(map['cash_deposited']),
            pettyCashExpenses: _safeDouble(map['petty_cash_expenses']),
            cashRemaining: _safeDouble(map['cash_remaining']),
            washerDividends: map['washer_dividends'] is Map
                ? (map['washer_dividends'] as Map).map((k, v) => MapEntry(k.toString(), _safeDouble(v)))
                : {},
            notes: extractCleanNotes(rawNotes),
            isConfirmed: map['is_confirmed'] == true,
            shiftType: map['id']?.toString().endsWith('-night') == true ? 'night' : 'day',
          );
          return applyHandoverMetaToClosing(base, rawNotes);
        }).where((c) => c.closedAt.isAfter(_dataPurgeEpoch)).toList();
      }
    } catch (e) {
      debugPrint('Supabase getDailyFinancialClosings exception: $e');
    }
    return _fallbackLocalRepo.getDailyFinancialClosings();
  }

  /// Today's per-shift commission payout records (shared across devices).
  @override
  Future<List<CommissionDisbursement>> getCommissionDisbursements(DateTime day) async {
    final key = CommissionDisbursement.dateKey(day);
    final res = await _get('commission_disbursements?shift_date=eq.$key&select=*&limit=2');
    if (res is List) {
      final list = res.map(CommissionDisbursement.fromJson).whereType<CommissionDisbursement>().toList();
      for (final d in list) {
        await _fallbackLocalRepo.saveCommissionDisbursement(d);
      }
      return list;
    }
    return _fallbackLocalRepo.getCommissionDisbursements(day);
  }

  /// Records (or updates) one shift's payout. Queued and sent later when offline.
  @override
  Future<void> saveCommissionDisbursement(CommissionDisbursement record) async {
    await _fallbackLocalRepo.saveCommissionDisbursement(record);
    await _post('commission_disbursements?on_conflict=id', record.toJson(),
        prefer: 'return=representation,resolution=merge-duplicates');
  }

  /// One station day's washer attendance per shift (small, filtered query; staff only).
  @override
  Future<List<WasherShiftAttendance>> getWasherShiftAttendance(DateTime day) async {
    if (!_isStaff) return _fallbackLocalRepo.getWasherShiftAttendance(day);
    final key = WasherShiftAttendance.dateKey(day);
    final res = await _get('washer_shift_attendance?shift_date=eq.$key&select=*&limit=200');
    if (res is List) {
      final list = res.map(WasherShiftAttendance.fromJson).whereType<WasherShiftAttendance>().toList();
      await _fallbackLocalRepo.saveWasherShiftAttendance(list);
      return list;
    }
    return _fallbackLocalRepo.getWasherShiftAttendance(day);
  }

  /// Saves attendance changes. Queued and sent later when offline.
  @override
  Future<void> saveWasherShiftAttendance(List<WasherShiftAttendance> records) async {
    await _fallbackLocalRepo.saveWasherShiftAttendance(records);
    for (final r in records) {
      await _post('washer_shift_attendance?on_conflict=id', r.toJson(),
          prefer: 'return=representation,resolution=merge-duplicates');
    }
  }

  @override
  Future<void> saveDailyFinancialClosing(DailyFinancialClosing closing) async {
    final payload = <String, dynamic>{
      'id': closing.id,
      'closing_date': closing.closingDate.toUtc().toIso8601String(),
      'closed_at': closing.closedAt.toUtc().toIso8601String(),
      'cashier_name': closing.cashierName,
      'gross_revenue': closing.grossRevenue,
      'cash_revenue': closing.cashRevenue,
      'digital_revenue': closing.digitalRevenue,
      'cars_washed_count': closing.carsWashedCount,
      'commission_pool': closing.commissionPool,
      'net_station_profit': closing.netStationProfit,
      'cash_deposited': closing.cashDeposited,
      'petty_cash_expenses': closing.pettyCashExpenses,
      'cash_remaining': closing.cashRemaining,
      'provider_breakdown': closing.providerBreakdown,
      'washer_dividends': closing.washerDividends,
      'notes': encodeClosingNotesWithMeta(closing),
      'is_confirmed': closing.isConfirmed,
    };

    final encodedId = Uri.encodeComponent(closing.id);
    try {
      // Check existence first so new rows use plain INSERT (never failing UPDATE RLS check on on_conflict=id),
      // and existing rows verify PATCH actually modified a row under return=representation.
      final existing = await _get('daily_closings?id=eq.$encodedId&select=id');
      if (existing is List && existing.isEmpty) {
        final inserted = await _post('daily_closings', payload);
        if (inserted is List && inserted.isNotEmpty) {
          _lastClosingSyncError = null;
        } else {
          _lastClosingSyncError =
              'Supabase daily_closings INSERT failed. Apply supabase/migrations/20261111_fix_rls_closings_and_bookings.sql.';
          debugPrint('Supabase daily_closings insert failed for ${closing.id}');
        }
      } else if (existing is List && existing.isNotEmpty) {
        final patched = await _patch('daily_closings?id=eq.$encodedId', payload);
        if (patched is List && patched.isNotEmpty) {
          _lastClosingSyncError = null;
        } else {
          _lastClosingSyncError =
              'Supabase daily_closings UPDATE blocked by RLS policy (0 rows updated). Run supabase/migrations/20261111_fix_rls_closings_and_bookings.sql in Supabase SQL Editor.';
          debugPrint(_lastClosingSyncError);
        }
      } else {
        // Network/SELECT error fallback: attempt plain POST
        final inserted = await _post('daily_closings', payload);
        _lastClosingSyncError = (inserted is List && inserted.isNotEmpty)
            ? null
            : 'Supabase daily_closings cloud sync failed; saved locally.';
      }
    } catch (e) {
      _lastClosingSyncError = 'Supabase saveDailyFinancialClosing exception: $e';
      debugPrint(_lastClosingSyncError);
    }
    await _fallbackLocalRepo.saveDailyFinancialClosing(closing);
  }

  @override
  Future<void> deleteDailyFinancialClosing(String id) async {
    _lastClosingSyncError = null;
    try {
      await _delete('daily_closings?id=eq.$id');
    } catch (e) {
      debugPrint('Supabase deleteDailyFinancialClosing exception: $e');
    }
    await _fallbackLocalRepo.deleteDailyFinancialClosing(id);
  }

  @override
  Future<List<TikTokAdVideo>> getTikTokReels() async {
    try {
      final dynamic data = await _get('staff_credentials?username=eq.app_config_tiktok_reels&select=id,username,full_name,is_active');
      if (data is List && data.isNotEmpty) {
        final rawJson = data.first['full_name']?.toString() ?? '';
        if (rawJson.isNotEmpty) {
          final dynamic decoded = jsonDecode(rawJson);
          if (decoded is List && decoded.isNotEmpty) {
            return decoded
                .map((e) => TikTokAdVideo.fromMap(Map<String, dynamic>.from(e as Map)))
                .toList();
          }
        }
      }
    } catch (e) {
      debugPrint('Supabase getTikTokReels exception: $e');
    }
    return _fallbackLocalRepo.getTikTokReels();
  }

  @override
  Future<void> saveTikTokReels(List<TikTokAdVideo> reels) async {
    final jsonPayload = jsonEncode(reels.map((r) => r.toMap()).toList());
    try {
      final dynamic existing = await _get('staff_credentials?username=eq.app_config_tiktok_reels&select=id');
      if (existing is List && existing.isNotEmpty) {
        await _patch('staff_credentials?username=eq.app_config_tiktok_reels', {
          'full_name': jsonPayload,
          'is_active': true,
        });
      } else {
        await _post('staff_credentials', {
          'username': 'app_config_tiktok_reels',
          'pin_hash': 'system_config',
          'role': 'admin',
          'full_name': jsonPayload,
          'is_active': true,
        });
      }
    } catch (e) {
      debugPrint('Supabase saveTikTokReels exception: $e');
    }
    await _fallbackLocalRepo.saveTikTokReels(reels);
  }

  @override
  Future<String> getCustomerPhoneBookingNumber() async {
    try {
      final dynamic data = await _get('staff_credentials?username=eq.app_config_phone_booking&select=id,username,full_name,is_active');
      if (data is List && data.isNotEmpty) {
        final phone = data.first['full_name']?.toString() ?? '';
        if (phone.isNotEmpty) return phone;
      }
    } catch (e) {
      debugPrint('Supabase getCustomerPhoneBookingNumber exception: $e');
    }
    return _fallbackLocalRepo.getCustomerPhoneBookingNumber();
  }

  @override
  Future<void> saveCustomerPhoneBookingNumber(String phone) async {
    try {
      final dynamic existing = await _get('staff_credentials?username=eq.app_config_phone_booking&select=id');
      if (existing is List && existing.isNotEmpty) {
        await _patch('staff_credentials?username=eq.app_config_phone_booking', {
          'full_name': phone.trim(),
          'is_active': true,
        });
      } else {
        await _post('staff_credentials', {
          'username': 'app_config_phone_booking',
          'pin_hash': 'system_config',
          'role': 'admin',
          'full_name': phone.trim(),
          'is_active': true,
        });
      }
    } catch (e) {
      debugPrint('Supabase saveCustomerPhoneBookingNumber exception: $e');
    }
    await _fallbackLocalRepo.saveCustomerPhoneBookingNumber(phone);
  }

  /// Missed cars (staff only, newest 60).
  @override
  Future<List<MissedCarRequest>> getMissedCarRequests() async {
    if (!_isStaff) return _fallbackLocalRepo.getMissedCarRequests();
    final res = await _get('missed_car_requests?select=*&order=created_at.desc&limit=60');
    if (res is List) {
      final list = res.map(MissedCarRequest.fromJson).whereType<MissedCarRequest>().toList();
      for (final r in list) {
        await _fallbackLocalRepo.updateMissedCarRequest(r);
      }
      return list;
    }
    return _fallbackLocalRepo.getMissedCarRequests();
  }

  /// A desk reports a missed car. Queued and sent later when offline.
  @override
  Future<void> addMissedCarRequest(MissedCarRequest request) async {
    await _fallbackLocalRepo.addMissedCarRequest(request);
    await _post('missed_car_requests', request.toJson(), prefer: 'return=representation');
  }

  /// The Admin's decision on a missed car.
  @override
  Future<void> updateMissedCarRequest(MissedCarRequest request) async {
    await _fallbackLocalRepo.updateMissedCarRequest(request);
    await _patch('missed_car_requests?id=eq.${Uri.encodeComponent(request.id)}', {
      'status': request.status,
      'decided_by': request.decidedBy,
      'decided_at': request.decidedAt?.toUtc().toIso8601String(),
      'decision_note': request.decisionNote,
      'booking_id': request.bookingId,
    });
  }

  /// Saves who is responsible for a car (assigned washers) and who shares its
  /// commission (crew present at Start Wash). Queued and sent later when offline.
  @override
  Future<void> saveTrackCode(String bookingId, String code) async {
    await _fallbackLocalRepo.saveTrackCode(bookingId, code);
    if (!_isStaff || !_isUuid(bookingId)) return;
    await _patch('wash_bookings?id=eq.$bookingId', {'track_code': code});
  }

  @override
  Future<void> saveBookingTeam(WashBooking booking) async {
    await _fallbackLocalRepo.saveBookingTeam(booking);
    if (!_isStaff || !_isUuid(booking.id)) return;
    // Start from the server copy so other details saved meanwhile (payment etc.) are kept.
    WashBooking? fresh;
    try {
      final rows = await _get('wash_bookings?id=eq.${booking.id}&select=*&limit=1');
      if (rows is List && rows.isNotEmpty) fresh = _mapBookingFromJson(rows.first, await getPackages());
    } catch (_) {}
    final merged = (fresh ?? booking).copyWith(
      assignedWasherId: booking.assignedWasherId,
      assignedWasherName: booking.assignedWasherName,
      assignedWasherIds: booking.assignedWasherIds,
      crewWasherIds: booking.crewWasherIds,
      tipWasherIds: booking.tipWasherIds,
      tipPaidWasherIds: booking.tipPaidWasherIds,
      ownerDesk: booking.ownerDesk,
      isHandedOverToManager: booking.isHandedOverToManager,
      washStartedAt: booking.washStartedAt,
      lateCommissionDay: booking.lateCommissionDay,
      lateNote: booking.lateNote,
      standardPrice: booking.standardPrice,
      priceSetBy: booking.priceSetBy,
      selectedServices: booking.selectedServices,
      addOnServices: booking.addOnServices,
      orderChanges: booking.orderChanges,
    );
    // Offline: the payment saved right after (e.g. with the tip washers) starts from this copy.
    _bookingCache[booking.id] = merged;
    await _patch('wash_bookings?id=eq.${booking.id}', {
      'delivery_location': _encodeMetaFromBooking(merged),
      'assigned_washer_id': _isUuid(merged.assignedWasherId) ? merged.assignedWasherId : null,
      'washer_1_name': merged.assignedWasherName,
    });
  }

  @override
  Future<void> savePaymentCorrection(WashBooking booking) async {
    await _fallbackLocalRepo.savePaymentCorrection(booking);
    if (!_isStaff || !_isUuid(booking.id)) return;
    // Start from the server copy so its other details are kept; only the payment record changes.
    WashBooking? fresh;
    try {
      final rows = await _get('wash_bookings?id=eq.${booking.id}&select=*&limit=1');
      if (rows is List && rows.isNotEmpty) fresh = _mapBookingFromJson(rows.first, await getPackages());
    } catch (_) {}
    final base = fresh ?? booking;
    if (!base.payment.isPaid) return;
    // The record as corrected on the desk; the amount is always the server's.
    final payment = booking.payment.copyWith(amount: base.payment.amount, isPaid: true);
    final toSave = base.copyWith(payment: payment);
    _bookingCache[booking.id] = toSave;
    // Only a paid car: the amount column is not sent, so it can't change here.
    await _patch('wash_bookings?id=eq.${booking.id}&is_paid=eq.true', {
      'payment_method': toSave.payment.method.name,
      'delivery_location': _encodeMetaFromBooking(toSave),
    });
  }

  /// Gemini runs on the Supabase server function `ai-executive`, which holds the key as
  /// a secret and checks the caller is signed-in staff. The key never reaches a browser.
  @override
  Future<Map<String, dynamic>?> askAiServer(Map<String, dynamic> request) async {
    // Signed-out visitors (customers) use the local engine: no request is sent.
    if (!_isStaff) return null;
    final uri = Uri.parse('$supabaseUrl/functions/v1/ai-executive');
    final res = await _send('POST', uri, _headersFor(), jsonEncode(request)).timeout(const Duration(seconds: 40));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      if (data is Map<String, dynamic>) return data;
      return {'error': 'Empty answer from the AI server'};
    }
    try {
      final err = jsonDecode(res.body);
      if (err is Map && err['error'] != null) return {'error': err['error'].toString()};
    } catch (_) {}
    return {'error': 'AI server HTTP ${res.statusCode}'};
  }

  Future<String?> _getStaffConfigPayload(String key) async {
    try {
      final dynamic data = await _get('staff_credentials?username=eq.$key&select=id,username,full_name,is_active');
      if (data is List && data.isNotEmpty) {
        final raw = data.first['full_name']?.toString() ?? '';
        if (raw.isNotEmpty) return raw;
      }
    } catch (e) {
      debugPrint('Supabase get config [$key] exception: $e');
    }
    return null;
  }

  Future<void> _saveStaffConfigPayload(String key, String payload) async {
    try {
      final dynamic existing = await _get('staff_credentials?username=eq.$key&select=id');
      if (existing is List && existing.isNotEmpty) {
        await _patch('staff_credentials?username=eq.$key', {
          'full_name': payload,
          'is_active': true,
        });
      } else {
        await _post('staff_credentials', {
          'username': key,
          'pin_hash': 'system_config',
          'role': 'admin',
          'full_name': payload,
          'is_active': true,
        });
      }
    } catch (e) {
      debugPrint('Supabase save config [$key] exception: $e');
    }
  }

  @override
  Future<List<CustomerFeedback>> getCustomerFeedback() async {
    final rawJson = await _getStaffConfigPayload('app_config_customer_feedback');
    if (rawJson != null) {
      try {
        final dynamic decoded = jsonDecode(rawJson);
        if (decoded is List) {
          final list = decoded
              .map((e) => CustomerFeedback.fromMap(Map<String, dynamic>.from(e as Map)))
              .toList();
          _serverFeedbackIds
            ..clear()
            ..addAll(list.map((f) => f.id));
          return list;
        }
      } catch (e) {
        debugPrint('Supabase decode customer feedback exception: $e');
      }
    }
    return _fallbackLocalRepo.getCustomerFeedback();
  }

  @override
  Future<void> saveCustomerFeedback(List<CustomerFeedback> feedbackList) async {
    if (!_isStaff) {
      // Customers can only add new feedback (saved as pending for admin review).
      for (final f in feedbackList.where((f) => !_serverFeedbackIds.contains(f.id))) {
        final ok = await _publicRpc('submit_customer_feedback', {'p_entry': f.toMap()});
        if (ok == true) _serverFeedbackIds.add(f.id);
      }
      await _fallbackLocalRepo.saveCustomerFeedback(feedbackList);
      return;
    }
    final jsonPayload = jsonEncode(feedbackList.map((f) => f.toMap()).toList());
    await _saveStaffConfigPayload('app_config_customer_feedback', jsonPayload);
    await _fallbackLocalRepo.saveCustomerFeedback(feedbackList);
  }

  @override
  Future<Map<String, dynamic>> getAdminNoted() async {
    final raw = await _getStaffConfigPayload('app_config_admin_noted');
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (e) {
        debugPrint('Supabase decode admin noted exception: $e');
      }
    }
    return {};
  }

  @override
  Future<void> saveAdminNoted(Map<String, dynamic> noted) async {
    await _saveStaffConfigPayload('app_config_admin_noted', jsonEncode(noted));
  }

  @override
  Future<Map<String, dynamic>> getPricingAndCommissionConfig() async {
    final rawJson = await _getStaffConfigPayload('app_config_pricing_rules');
    if (rawJson != null) {
      try {
        final dynamic decoded = jsonDecode(rawJson);
        if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        }
      } catch (e) {
        debugPrint('Supabase decode pricing config exception: $e');
      }
    }
    return _fallbackLocalRepo.getPricingAndCommissionConfig();
  }

  @override
  Future<void> savePricingAndCommissionConfig(Map<String, dynamic> config) async {
    await _saveStaffConfigPayload('app_config_pricing_rules', jsonEncode(config));
    await _fallbackLocalRepo.savePricingAndCommissionConfig(config);
  }

  @override
  Future<List<FixedAsset>> getFixedAssets() async {
    final server = await _serverFixedAssets();
    if (server != null) {
      for (final a in server) {
        await _fallbackLocalRepo.saveFixedAsset(a);
      }
      return server;
    }
    return _fallbackLocalRepo.getFixedAssets();
  }

  Future<List<FixedAsset>?> _serverFixedAssets() async {
    final rawJson = await _getStaffConfigPayload('app_config_fixed_assets');
    if (rawJson == null) return null;
    try {
      final dynamic decoded = jsonDecode(rawJson);
      if (decoded is List) {
        return decoded.whereType<Map>().map((e) => FixedAsset.fromJson(Map<String, dynamic>.from(e))).toList();
      }
    } catch (e) {
      debugPrint('Supabase decode fixed assets exception: $e');
    }
    return null;
  }

  /// Saves one fixed asset into the server's list read fresh (not the whole list from this
  /// phone's own copy, which could undo another phone's change).
  @override
  Future<void> saveFixedAsset(FixedAsset asset) async {
    await _fallbackLocalRepo.saveFixedAsset(asset);
    final server = await _serverFixedAssets();
    final List<FixedAsset> all;
    if (server == null) {
      all = List.of(await _fallbackLocalRepo.getFixedAssets());
    } else {
      all = List.of(server);
      final i = all.indexWhere((a) => a.id == asset.id);
      if (i == -1) {
        all.add(asset);
      } else {
        all[i] = asset;
      }
    }
    await _saveStaffConfigPayload('app_config_fixed_assets', jsonEncode(all.map((a) => a.toJson()).toList()));
  }

  @override
  Future<void> deleteFixedAsset(String id) async {
    await _fallbackLocalRepo.deleteFixedAsset(id);
    final server = await _serverFixedAssets();
    final all = server == null
        ? List.of(await _fallbackLocalRepo.getFixedAssets())
        : server.where((a) => a.id != id).toList();
    await _saveStaffConfigPayload('app_config_fixed_assets', jsonEncode(all.map((a) => a.toJson()).toList()));
  }

  @override
  Future<List<ConsumableItem>> getConsumables() async {
    // Store items table (one row per item; stock changes are +/- on the server).
    if (_isStaff) {
      final res = await _get('consumables?select=*&order=name.asc&limit=1000');
      // The table is used once it holds the items (the SQL copies them in); an empty or
      // missing table leaves the old list in use.
      if (res is List && res.isNotEmpty) {
        _consumablesTableReady = true;
        final list = <ConsumableItem>[];
        for (final r in res.whereType<Map>()) {
          final c = _consumableFromRow(r);
          _consumableSeen[c.id] = c;
          list.add(c);
          await _fallbackLocalRepo.saveConsumable(c);
        }
        if (list.isNotEmpty) return list;
      }
    }
    final server = await _serverConsumables();
    if (server != null) {
      // Keep this phone's copy up to date with the server.
      for (final c in server) {
        await _fallbackLocalRepo.saveConsumable(c);
      }
      return server;
    }
    return _fallbackLocalRepo.getConsumables();
  }

  Future<List<ConsumableItem>?> _serverConsumables() async {
    final rawJson = await _getStaffConfigPayload('app_config_consumables');
    if (rawJson == null) return null;
    try {
      final dynamic decoded = jsonDecode(rawJson);
      if (decoded is List) {
        return decoded.whereType<Map>().map((e) => ConsumableItem.fromJson(Map<String, dynamic>.from(e))).toList();
      }
    } catch (e) {
      debugPrint('Supabase decode consumables exception: $e');
    }
    return null;
  }

  /// Saves one store item: the server's list is read fresh and only this item changes.
  /// (Earlier the whole list was written from this phone's own copy, so a shower soap on a
  /// desk put every other item back to that desk's old numbers, e.g. undoing a float.)
  // Store items table found (SQL 20261230 run) and the last version of each item read or saved.
  bool _consumablesTableReady = false;
  final Map<String, ConsumableItem> _consumableSeen = {};

  ConsumableItem _consumableFromRow(Map r) {
    double n(dynamic v) => v is num ? v.toDouble() : (double.tryParse(v?.toString() ?? '') ?? 0.0);
    return ConsumableItem(
      id: r['id'].toString(),
      name: r['name']?.toString() ?? 'Item',
      nameAmharic: r['name_amharic']?.toString() ?? '',
      category: r['category']?.toString() ?? '',
      unit: r['unit']?.toString() ?? 'Units',
      currentStock: n(r['current_stock']),
      minThreshold: n(r['min_threshold']),
      unitCostEtb: n(r['unit_cost']),
      isDailyHandoverItem: r['is_daily_handover_item'] == true,
      isDecommissioned: r['is_decommissioned'] == true,
      decommissionReason: r['decommission_reason']?.toString(),
      usageGroup: r['usage_group']?.toString(),
    );
  }

  Map<String, dynamic> _consumableRow(ConsumableItem c, {bool withStock = false}) => {
        'id': c.id,
        'name': c.name,
        'name_amharic': c.nameAmharic,
        'category': c.category,
        'unit': c.unit,
        if (withStock) 'current_stock': c.currentStock < 0 ? 0 : c.currentStock,
        'min_threshold': c.minThreshold,
        'unit_cost': c.unitCostEtb,
        'is_daily_handover_item': c.isDailyHandoverItem,
        'is_decommissioned': c.isDecommissioned,
        'decommission_reason': c.decommissionReason,
        'usage_group': c.group, // column added by 20261231_store_item_groups.sql
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };

  bool _sameDetails(ConsumableItem a, ConsumableItem b) =>
      a.name == b.name &&
      a.nameAmharic == b.nameAmharic &&
      a.category == b.category &&
      a.unit == b.unit &&
      a.minThreshold == b.minThreshold &&
      a.unitCostEtb == b.unitCostEtb &&
      a.isDailyHandoverItem == b.isDailyHandoverItem &&
      a.isDecommissioned == b.isDecommissioned &&
      a.decommissionReason == b.decommissionReason &&
      a.group == b.group;

  /// Saves one store item. With the table: a new item is added whole; for a known item the
  /// stock change is sent as +/- (so two phones changing stock at once both count) and the
  /// other details only when they changed.
  @override
  Future<void> saveConsumable(ConsumableItem item) async {
    if (_consumablesTableReady && _isStaff) {
      await _fallbackLocalRepo.saveConsumable(item);
      final seen = _consumableSeen[item.id];
      if (seen == null) {
        await _post('consumables?on_conflict=id', _consumableRow(item, withStock: true),
            prefer: 'resolution=merge-duplicates,return=minimal');
        _consumableSeen[item.id] = item;
        return;
      }
      if (!_sameDetails(seen, item)) {
        await _patch('consumables?id=eq.${Uri.encodeComponent(item.id)}', _consumableRow(item));
      }
      final delta = item.currentStock - seen.currentStock;
      var newStock = item.currentStock;
      if (delta.abs() > 0.0000001) {
        final res = await _post('rpc/adjust_consumable_stock', {'p_id': item.id, 'p_delta': delta});
        if (res is num) newStock = res.toDouble();
      }
      _consumableSeen[item.id] = item.copyWith(currentStock: newStock);
      return;
    }
    await _fallbackLocalRepo.saveConsumable(item);
    final server = await _serverConsumables();
    final List<ConsumableItem> all;
    if (server == null) {
      all = List.of(await _fallbackLocalRepo.getConsumables());
    } else {
      final i = server.indexWhere((c) => c.id == item.id);
      all = List.of(server);
      if (i == -1) {
        all.add(item);
      } else {
        all[i] = item;
      }
      for (final c in all) {
        await _fallbackLocalRepo.saveConsumable(c);
      }
    }
    await _saveStaffConfigPayload('app_config_consumables', jsonEncode(all.map((c) => c.toJson()).toList()));
  }

  @override
  Future<void> deleteConsumable(String id) async {
    await _fallbackLocalRepo.deleteConsumable(id);
    if (_consumablesTableReady && _isStaff) {
      await _delete('consumables?id=eq.${Uri.encodeComponent(id)}');
      _consumableSeen.remove(id);
      return;
    }
    final server = await _serverConsumables();
    final all = server == null
        ? List.of(await _fallbackLocalRepo.getConsumables())
        : server.where((c) => c.id != id).toList();
    await _saveStaffConfigPayload('app_config_consumables', jsonEncode(all.map((c) => c.toJson()).toList()));
  }

  @override
  Future<List<DailyHandover>> getDailyHandovers() async {
    final rawJson = await _getStaffConfigPayload('app_config_store_handovers');
    if (rawJson != null) {
      try {
        final dynamic decoded = jsonDecode(rawJson);
        if (decoded is List) {
          return decoded.whereType<Map>().map((e) => DailyHandover.fromJson(Map<String, dynamic>.from(e))).toList();
        }
      } catch (e) {
        debugPrint('Supabase decode store handovers exception: $e');
      }
    }
    return _fallbackLocalRepo.getDailyHandovers();
  }

  @override
  Future<void> saveDailyHandover(DailyHandover handover) async {
    await _fallbackLocalRepo.saveDailyHandover(handover);
    final all = await _fallbackLocalRepo.getDailyHandovers();
    await _saveStaffConfigPayload('app_config_store_handovers', jsonEncode(all.take(60).map((h) => h.toJson()).toList()));
  }

  @override
  Future<List<StockTransaction>> getStockTransactions() async {
    // Store movements table: the last 90 days (shower soaps: today only), every float still
    // with the head washer and every undo; afterwards only the rows added since the last read.
    if (_isStaff) {
      final rows = await _readStockMovements();
      if (rows != null) return StockTransaction.withoutUndone(rows);
    }
    // Before the table exists (SQL not run yet): the old list in the settings record.
    final rawJson = await _getStaffConfigPayload('app_config_stock_transactions');
    if (rawJson != null) {
      try {
        final dynamic decoded = jsonDecode(rawJson);
        if (decoded is List) {
          return decoded.whereType<Map>().map((e) => StockTransaction.fromJson(Map<String, dynamic>.from(e))).toList();
        }
      } catch (e) {
        debugPrint('Supabase decode stock transactions exception: $e');
      }
    }
    return _fallbackLocalRepo.getStockTransactions();
  }

  @override
  Future<void> recordStockTransaction(StockTransaction tx) async {
    await _fallbackLocalRepo.recordStockTransaction(tx);
    if (_stockTableReady && _isStaff) {
      // One row per movement, never overwritten (queued while offline, sent once).
      await _post('stock_movements?on_conflict=id', tx.toDbRow(), prefer: 'resolution=ignore-duplicates,return=minimal');
      return;
    }
    final all = await _fallbackLocalRepo.getStockTransactions();
    await _saveStaffConfigPayload('app_config_stock_transactions', jsonEncode(all.take(120).map((t) => t.toJson()).toList()));
  }

  @override
  Future<String?> getSupplyRecipesJson() async {
    final raw = await _getStaffConfigPayload('app_config_supply_recipes');
    return raw ?? await _fallbackLocalRepo.getSupplyRecipesJson();
  }

  @override
  Future<String?> getSupplyRealUseJson() => _getStaffConfigPayload('app_config_supply_real_use');

  @override
  Future<void> saveSupplyRecipesJson(String json) async {
    await _fallbackLocalRepo.saveSupplyRecipesJson(json);
    await _saveStaffConfigPayload('app_config_supply_recipes', json);
  }

  // ---- Retail sales, shower entries and petty cash: one row per entry ----
  // (tables from supabase/migrations/20261210_petty_retail_shower_tables.sql).
  // Reads cover the last 35 days, newest first, with a limit (egress).
  static const Duration _moneyListWindow = Duration(days: 35);
  static const int _moneyListLimit = 300;

  String get _moneyListSince =>
      Uri.encodeComponent(DateTime.now().toUtc().subtract(_moneyListWindow).toIso8601String());

  @override
  Future<List<RetailSaleRecord>> getRetailSales() async {
    if (!_isStaff) return _fallbackLocalRepo.getRetailSales();
    final res = await _get('retail_sales?select=*&recorded_at=gte.$_moneyListSince&order=recorded_at.desc&limit=$_moneyListLimit');
    if (res is List) {
      final list = res.whereType<Map>().map((e) => RetailSaleRecord.fromDbRow(Map<String, dynamic>.from(e))).toList();
      await _fallbackLocalRepo.saveRetailSales(list);
      return list;
    }
    return _fallbackLocalRepo.getRetailSales();
  }

  /// Local copy only; each sale is saved on the server by [upsertRetailSale].
  @override
  Future<void> saveRetailSales(List<RetailSaleRecord> sales) => _fallbackLocalRepo.saveRetailSales(sales);

  @override
  Future<void> upsertRetailSale(RetailSaleRecord sale) async {
    await _fallbackLocalRepo.upsertRetailSale(sale);
    await _post('retail_sales?on_conflict=id', sale.toDbRow(),
        prefer: 'return=representation,resolution=merge-duplicates');
  }

  @override
  Future<bool> deleteRetailSaleRecord(String id) async {
    await _fallbackLocalRepo.deleteRetailSaleRecord(id);
    final res = await _request('DELETE', 'retail_sales?id=eq.${Uri.encodeComponent(id)}',
        prefer: 'return=representation', queueIfOffline: false);
    return res is List && res.isNotEmpty;
  }

  @override
  Future<List<ShowerRecord>> getShowerRecords() async {
    if (!_isStaff) return _fallbackLocalRepo.getShowerRecords();
    final res = await _get('shower_records?select=*&recorded_at=gte.$_moneyListSince&order=recorded_at.desc&limit=$_moneyListLimit');
    if (res is List) {
      final list = res.whereType<Map>().map((e) => ShowerRecord.fromDbRow(Map<String, dynamic>.from(e))).toList();
      await _fallbackLocalRepo.saveShowerRecords(list);
      return list;
    }
    return _fallbackLocalRepo.getShowerRecords();
  }

  /// Local copy only; each entry is saved on the server by [upsertShowerRecord].
  @override
  Future<void> saveShowerRecords(List<ShowerRecord> records) => _fallbackLocalRepo.saveShowerRecords(records);

  @override
  Future<void> upsertShowerRecord(ShowerRecord record) async {
    await _fallbackLocalRepo.upsertShowerRecord(record);
    await _post('shower_records?on_conflict=id', record.toDbRow(),
        prefer: 'return=representation,resolution=merge-duplicates');
  }

  @override
  Future<bool> deleteShowerRecordById(String id) async {
    await _fallbackLocalRepo.deleteShowerRecordById(id);
    final res = await _request('DELETE', 'shower_records?id=eq.${Uri.encodeComponent(id)}',
        prefer: 'return=representation', queueIfOffline: false);
    return res is List && res.isNotEmpty;
  }

  @override
  Future<List<PettyCashExpense>> getPettyCashExpenses() async {
    if (!_isStaff) return _fallbackLocalRepo.getPettyCashExpenses();
    final res = await _get('petty_cash_expenses?select=*&logged_at=gte.$_moneyListSince&order=logged_at.desc&limit=$_moneyListLimit');
    if (res is List) {
      final list = res.whereType<Map>().map((e) => PettyCashExpense.fromDbRow(Map<String, dynamic>.from(e))).toList();
      await _fallbackLocalRepo.replacePettyCashExpenses(list);
      return list;
    }
    return _fallbackLocalRepo.getPettyCashExpenses();
  }

  /// Deletion notes, newest first (last 90 days, limit 200). Admin and Accountant only.
  @override
  Future<List<DeletedRecord>> getDeletedRecords() async {
    if (!_isStaff) return _fallbackLocalRepo.getDeletedRecords();
    final since = Uri.encodeComponent(DateTime.now().toUtc().subtract(const Duration(days: 90)).toIso8601String());
    final res = await _get('deleted_records?select=*&deleted_at=gte.$since&order=deleted_at.desc&limit=200');
    if (res is List) {
      final list = res.whereType<Map>().map((e) => DeletedRecord.fromDbRow(Map<String, dynamic>.from(e))).toList();
      await _fallbackLocalRepo.replaceDeletedRecords(list);
      return list;
    }
    return _fallbackLocalRepo.getDeletedRecords();
  }

  @override
  Future<void> addDeletedRecord(DeletedRecord record) async {
    await _fallbackLocalRepo.addDeletedRecord(record);
    await _post('deleted_records', record.toDbRow(), prefer: 'return=representation');
  }

  @override
  Future<List<PendingApprovalRequest>> getPendingApprovals() async {
    if (!_isStaff) return _fallbackLocalRepo.getPendingApprovals();
    final res = await _get('pending_approvals?status=eq.pending&select=*&order=created_at.desc&limit=50');
    if (res is List) {
      final list = res.map(PendingApprovalRequest.fromDbRow).whereType<PendingApprovalRequest>().toList();
      await _fallbackLocalRepo.replacePendingApprovals(list);
      return list;
    }
    return _fallbackLocalRepo.getPendingApprovals();
  }

  @override
  Future<void> addPendingApproval(PendingApprovalRequest request) async {
    await _fallbackLocalRepo.addPendingApproval(request);
    await _post('pending_approvals', request.toDbRow(), prefer: 'return=minimal');
  }

  /// Only a request still waiting is changed, so two devices cannot apply it twice.
  @override
  Future<bool> decidePendingApproval(String id, {required bool approved, required String decidedBy}) async {
    if (!_isStaff) return _fallbackLocalRepo.decidePendingApproval(id, approved: approved, decidedBy: decidedBy);
    final res = await _request(
      'PATCH',
      'pending_approvals?id=eq.${Uri.encodeComponent(id)}&status=eq.pending',
      data: {
        'status': approved ? 'approved' : 'rejected',
        'decided_at': DateTime.now().toUtc().toIso8601String(),
        'decided_by': decidedBy,
      },
      prefer: 'return=representation',
      queueIfOffline: false,
    );
    await _fallbackLocalRepo.decidePendingApproval(id, approved: approved, decidedBy: decidedBy);
    return res is List && res.isNotEmpty;
  }

  @override
  Future<List<SalaryPayment>> getSalaryPayments(DateTime fromMonth, DateTime toMonth) async {
    if (!_isStaff) return _fallbackLocalRepo.getSalaryPayments(fromMonth, toMonth);
    // Pay months start on the 1st of an Ethiopian month (any Gregorian day).
    final a = MonthlyExpense.monthKey(SalaryPayment.monthStart(fromMonth));
    final b = MonthlyExpense.monthKey(SalaryPayment.monthStart(toMonth));
    final res = await _get('salary_payments?pay_month=gte.$a&pay_month=lte.$b&select=*&order=pay_month.desc&limit=1000');
    if (res is List) {
      final list = res.map(SalaryPayment.fromDbRow).whereType<SalaryPayment>().toList();
      await _fallbackLocalRepo.replaceSalaryPayments(fromMonth, toMonth, list);
      return list;
    }
    return _fallbackLocalRepo.getSalaryPayments(fromMonth, toMonth);
  }

  /// Not queued offline: the Accountant must see at once whether the payment was saved.
  @override
  Future<bool> saveSalaryPayment(SalaryPayment payment) async {
    final res = await _post('salary_payments?on_conflict=id', payment.toDbRow(),
        prefer: 'return=representation,resolution=merge-duplicates', queueIfOffline: false);
    final ok = res is List && res.isNotEmpty;
    if (ok) await _fallbackLocalRepo.saveSalaryPayment(payment);
    return ok;
  }

  @override
  Future<Map<String, int>> getStaffAbsentDays(DateTime from, DateTime toExclusive) async {
    if (!_isStaff) return _fallbackLocalRepo.getStaffAbsentDays(from, toExclusive);
    final a = WasherShiftAttendance.dateKey(from);
    final b = WasherShiftAttendance.dateKey(toExclusive);
    final res = await _get(
        'washer_shift_attendance?is_present=eq.false&shift_date=gte.$a&shift_date=lt.$b&select=washer_id,shift_date&limit=2000');
    if (res is! List) return _fallbackLocalRepo.getStaffAbsentDays(from, toExclusive);
    final days = <String, Set<String>>{};
    for (final row in res.whereType<Map>()) {
      final id = row['washer_id']?.toString() ?? '';
      if (id.isEmpty) continue;
      days.putIfAbsent(id, () => <String>{}).add(row['shift_date']?.toString() ?? '');
    }
    return {for (final e in days.entries) e.key: e.value.length};
  }

  @override
  Future<List<CommissionDisbursement>> getCommissionDisbursementsInRange(DateTime from, DateTime toExclusive) async {
    if (!_isStaff) return _fallbackLocalRepo.getCommissionDisbursementsInRange(from, toExclusive);
    final a = CommissionDisbursement.dateKey(from);
    final b = CommissionDisbursement.dateKey(toExclusive);
    final res = await _get('commission_disbursements?shift_date=gte.$a&shift_date=lt.$b&select=shift_date,desk,washer_shares,washer_tips,id&limit=800');
    if (res is List) {
      return res.map(CommissionDisbursement.fromJson).whereType<CommissionDisbursement>().toList();
    }
    return _fallbackLocalRepo.getCommissionDisbursementsInRange(from, toExclusive);
  }

  @override
  Future<List<WashBooking>> getPaidBookingsInRange(DateTime from, DateTime toInclusive) async {
    if (!_isStaff) return _fallbackLocalRepo.getPaidBookingsInRange(from, toInclusive);
    // A car is paid on or after it was booked, and its last change (updated_at) is on or after
    // the payment: so every car paid in the period has updated_at >= from, however long ago
    // it was booked (carpets take days). Without that column: book dates from 30 days back.
    final a = Uri.encodeComponent(from.toUtc().toIso8601String());
    final a30 = Uri.encodeComponent(from.subtract(const Duration(days: 30)).toUtc().toIso8601String());
    final b = Uri.encodeComponent(toInclusive.toUtc().toIso8601String());
    final packages = await getPackages();
    final out = <WashBooking>[];
    Future<bool> pages(String filter) async {
      for (var page = 0; page < 6; page++) {
        final res = await _get('wash_bookings?select=*&is_paid=eq.true&$filter&created_at=lte.$b'
            '&order=created_at.asc&limit=500&offset=${page * 500}');
        if (res is! List) return page > 0;
        for (final row in res.whereType<Map>()) {
          try {
            out.add(_mapBookingFromJson(Map<String, dynamic>.from(row), packages));
          } catch (_) {}
        }
        if (res.length < 500) break;
      }
      return true;
    }

    if (!await pages('updated_at=gte.$a')) {
      out.clear();
      await pages('created_at=gte.$a30');
    }
    return out.where((bk) {
      final t = bk.payment.paidAt ?? bk.completedAt ?? bk.createdAt;
      return !t.isBefore(from) && !t.isAfter(toInclusive);
    }).toList();
  }

  @override
  Future<List<AccountTransfer>> getAccountTransfersInRange(DateTime from, DateTime toExclusive) async {
    if (!_isStaff) return _fallbackLocalRepo.getAccountTransfersInRange(from, toExclusive);
    final a = Uri.encodeComponent(from.toUtc().toIso8601String());
    final b = Uri.encodeComponent(toExclusive.toUtc().toIso8601String());
    final res = await _get('account_transfers?select=*&transfer_at=gte.$a&transfer_at=lt.$b&order=transfer_at.desc&limit=300');
    if (res is List) {
      return res.whereType<Map>().map((e) => AccountTransfer.fromDbRow(Map<String, dynamic>.from(e))).toList();
    }
    return _fallbackLocalRepo.getAccountTransfersInRange(from, toExclusive);
  }

  @override
  Future<void> insertAccountTransfer(AccountTransfer transfer) async {
    await _fallbackLocalRepo.insertAccountTransfer(transfer);
    if (!_isStaff) return;
    final row = transfer.toDbRow();
    // One photo for the owner's and Brighten's transfer of the same send: uploaded once.
    final photo = row['proof_photo'];
    if (_isInlinePhoto(photo)) {
      if (photo != _lastTransferPhoto) {
        _lastTransferPhotoRef = await _uploadPhoto(photo as String, 'account_transfers');
        _lastTransferPhoto = photo;
      }
      if (_lastTransferPhotoRef != null) row['proof_photo'] = _lastTransferPhotoRef;
    }
    await _post('account_transfers', row, prefer: 'return=minimal');
  }

  String? _lastTransferPhoto;
  String? _lastTransferPhotoRef;

  @override
  Future<List<AccountTransfer>> getPendingAccountTransfers() async {
    if (!_isStaff) return _fallbackLocalRepo.getPendingAccountTransfers();
    final res = await _get('account_transfers?select=*&confirm_status=eq.pending&order=transfer_at.desc&limit=100');
    if (res is List) {
      return res.whereType<Map>().map((e) => AccountTransfer.fromDbRow(Map<String, dynamic>.from(e))).toList();
    }
    return _fallbackLocalRepo.getPendingAccountTransfers();
  }

  @override
  Future<void> confirmAccountTransfer(AccountTransfer confirmed) async {
    await _fallbackLocalRepo.confirmAccountTransfer(confirmed);
    if (!_isStaff) return;
    await _patch('account_transfers?id=eq.${Uri.encodeComponent(confirmed.id)}', {
      'confirm_status': confirmed.confirmStatus,
      'confirmed_by': confirmed.confirmedBy,
      'confirmed_at': confirmed.confirmedAt?.toUtc().toIso8601String(),
    });
  }

  @override
  Future<List<MonthlyExpense>> getMonthlyExpenses(DateTime fromMonth, DateTime toMonth) async {
    if (!_isStaff) return _fallbackLocalRepo.getMonthlyExpenses(fromMonth, toMonth);
    final a = MonthlyExpense.monthKey(fromMonth);
    final b = MonthlyExpense.monthKey(toMonth);
    final res = await _get('monthly_expenses?select=*&month=gte.$a&month=lte.$b&limit=200');
    if (res is List) {
      return res.whereType<Map>().map((e) => MonthlyExpense.fromDbRow(Map<String, dynamic>.from(e))).toList();
    }
    return _fallbackLocalRepo.getMonthlyExpenses(fromMonth, toMonth);
  }

  @override
  Future<List<TipPayoutSheet>> getTipPayoutSheets(DateTime from) async {
    if (!_isStaff) return _fallbackLocalRepo.getTipPayoutSheets(from);
    final a = Uri.encodeComponent(from.toUtc().toIso8601String());
    // No photo in the list (egress): it is loaded only when someone opens it.
    final res = await _get('tip_payout_sheets?select=id,shift_date,desk,washer_tips,booking_ids,total,paid_by,paid_at'
        '&paid_at=gte.$a&order=paid_at.desc&limit=200');
    if (res is List) {
      return res.whereType<Map>().map((e) => TipPayoutSheet.fromDbRow(Map<String, dynamic>.from(e))).toList();
    }
    return _fallbackLocalRepo.getTipPayoutSheets(from);
  }

  @override
  Future<String?> getTipPayoutSheetImage(String id) async {
    final local = await _fallbackLocalRepo.getTipPayoutSheetImage(id);
    if (local != null || !_isStaff) return local;
    final res = await _get('tip_payout_sheets?select=sheet_image&id=eq.${Uri.encodeComponent(id)}&limit=1');
    if (res is List && res.isNotEmpty) return res.first['sheet_image']?.toString();
    return null;
  }

  @override
  Future<List<HeldCash>> getHeldCash(DateTime since) async {
    if (!_isStaff) return _fallbackLocalRepo.getHeldCash(since);
    const cols = 'id,closing_id,held_by,held_by_role,amount,held_since,reason,status,settled_how,settled_to,settled_ref,settled_at,settled_by';
    final a = Uri.encodeComponent(since.toUtc().toIso8601String());
    // Open ones (any age) and the ones settled in the period; never the photos.
    final res = await _get('held_cash?select=$cols&or=(status.eq.open,settled_at.gte.$a)&order=held_since.desc&limit=200');
    if (res is List) {
      final list = res.whereType<Map>().map((e) => HeldCash.fromDbRow(Map<String, dynamic>.from(e))).toList();
      for (final h in list) {
        await _fallbackLocalRepo.upsertHeldCash(h);
      }
      return list;
    }
    return _fallbackLocalRepo.getHeldCash(since);
  }

  @override
  Future<List<RetailDeskLine>> getRetailDeskLines(DateTime since) async {
    if (!_isStaff) return _fallbackLocalRepo.getRetailDeskLines(since);
    final a = Uri.encodeComponent(since.toUtc().toIso8601String());
    // Open lines (any age) and the ones confirmed in the period.
    final res = await _get('retail_desk_cards?select=*&or=(status.neq.confirmed,confirmed_at.gte.$a)&order=issued_at.desc&limit=300');
    if (res is List) {
      final list = res.whereType<Map>().map((e) => RetailDeskLine.fromDbRow(Map<String, dynamic>.from(e))).toList();
      for (final l in list) {
        await _fallbackLocalRepo.upsertRetailDeskLine(l);
      }
      return list;
    }
    return _fallbackLocalRepo.getRetailDeskLines(since);
  }

  @override
  Future<void> upsertRetailDeskLine(RetailDeskLine line) async {
    await _fallbackLocalRepo.upsertRetailDeskLine(line);
    if (!_isStaff) return;
    await _post('retail_desk_cards?on_conflict=id', line.toDbRow(), prefer: 'resolution=merge-duplicates,return=minimal');
  }

  @override
  Future<void> updateRetailDeskLine(RetailDeskLine line) async {
    await _fallbackLocalRepo.updateRetailDeskLine(line);
    if (!_isStaff) return;
    // A plain update: the desks may change their lines but not insert new ones.
    final row = Map<String, dynamic>.from(line.toDbRow())..remove('id');
    await _patch('retail_desk_cards?id=eq.${Uri.encodeComponent(line.id)}', row);
  }

  @override
  Future<bool> claimRetailReturn(String lineId) async {
    if (!_isStaff) return _fallbackLocalRepo.claimRetailReturn(lineId);
    // Older saves first (e.g. the confirmation itself), so they cannot undo the mark later.
    if (PendingWriteQueue.length > 0) await flushPendingWrites();
    if (PendingWriteQueue.length > 0) return false; // offline: try again at the next sync
    // Only one phone can flip return_applied from false to true; the others get no row back.
    final res = await _request(
      'PATCH',
      'retail_desk_cards?id=eq.${Uri.encodeComponent(lineId)}&return_applied=is.false',
      data: {'return_applied': true},
      prefer: 'return=representation',
      queueIfOffline: false,
    );
    final won = res is List && res.isNotEmpty;
    if (won) await _fallbackLocalRepo.claimRetailReturn(lineId);
    return won;
  }

  static const _purchaseCols =
      'id,created_at,created_by,supplier,note,lines,has_invoice,status,received_at,received_by,receive_note';

  @override
  Future<List<StockPurchase>> getStockPurchases(DateTime since) async {
    if (!_isStaff) return _fallbackLocalRepo.getStockPurchases(since);
    final a = Uri.encodeComponent(since.toUtc().toIso8601String());
    final res = await _get('stock_purchases?select=$_purchaseCols&or=(status.eq.pending,created_at.gte.$a)&order=created_at.desc&limit=100');
    if (res is List) {
      final list = res.whereType<Map>().map((e) => StockPurchase.fromDbRow(Map<String, dynamic>.from(e))).toList();
      for (final p in list) {
        await _fallbackLocalRepo.updateStockPurchase(p);
      }
      return list;
    }
    return _fallbackLocalRepo.getStockPurchases(since);
  }

  @override
  Future<void> insertStockPurchase(StockPurchase purchase, {String? invoicePhoto}) async {
    await _fallbackLocalRepo.insertStockPurchase(purchase, invoicePhoto: invoicePhoto);
    if (!_isStaff) return;
    await _post('stock_purchases', {...purchase.toDbRow(), if (invoicePhoto != null) 'invoice_photo': invoicePhoto},
        prefer: 'return=minimal');
  }

  @override
  Future<void> updateStockPurchase(StockPurchase purchase) async {
    await _fallbackLocalRepo.updateStockPurchase(purchase);
    if (!_isStaff) return;
    final row = Map<String, dynamic>.from(purchase.toDbRow())..remove('id');
    await _patch('stock_purchases?id=eq.${Uri.encodeComponent(purchase.id)}', row);
  }

  @override
  Future<String?> getStockPurchaseInvoice(String id) async {
    final local = await _fallbackLocalRepo.getStockPurchaseInvoice(id);
    if (local != null || !_isStaff) return local;
    final res = await _get('stock_purchases?select=invoice_photo&id=eq.${Uri.encodeComponent(id)}&limit=1');
    if (res is List && res.isNotEmpty) return res.first['invoice_photo']?.toString();
    return null;
  }

  @override
  Future<List<StockWriteOff>> getStockWriteOffs(DateTime since) async {
    if (!_isStaff) return _fallbackLocalRepo.getStockWriteOffs(since);
    final a = Uri.encodeComponent(since.toUtc().toIso8601String());
    final res = await _get('stock_write_offs?select=*&or=(status.eq.pending,requested_at.gte.$a)&order=requested_at.desc&limit=100');
    if (res is List) {
      final list = res.whereType<Map>().map((e) => StockWriteOff.fromDbRow(Map<String, dynamic>.from(e))).toList();
      for (final w in list) {
        await _fallbackLocalRepo.insertStockWriteOff(w);
      }
      return list;
    }
    return _fallbackLocalRepo.getStockWriteOffs(since);
  }

  @override
  Future<void> insertStockWriteOff(StockWriteOff w) async {
    await _fallbackLocalRepo.insertStockWriteOff(w);
    if (!_isStaff) return;
    await _post('stock_write_offs', w.toDbRow(), prefer: 'return=minimal');
  }

  @override
  Future<void> updateStockWriteOff(StockWriteOff w) async {
    await _fallbackLocalRepo.updateStockWriteOff(w);
    if (!_isStaff) return;
    final row = Map<String, dynamic>.from(w.toDbRow())..remove('id');
    await _patch('stock_write_offs?id=eq.${Uri.encodeComponent(w.id)}', row);
  }

  static const _skClosingCols = 'id,day,closed_at,closed_by,head_washer,summary,issues,has_sheet,note';

  @override
  Future<List<StorekeeperClosing>> getStorekeeperClosings(DateTime since) async {
    if (!_isStaff) return _fallbackLocalRepo.getStorekeeperClosings(since);
    final a = Uri.encodeComponent(since.toUtc().toIso8601String());
    final res = await _get('storekeeper_closings?select=$_skClosingCols&closed_at=gte.$a&order=closed_at.desc&limit=60');
    if (res is List) {
      final list = res.whereType<Map>().map((e) => StorekeeperClosing.fromDbRow(Map<String, dynamic>.from(e))).toList();
      for (final c in list) {
        await _fallbackLocalRepo.insertStorekeeperClosing(c);
      }
      return list;
    }
    return _fallbackLocalRepo.getStorekeeperClosings(since);
  }

  @override
  Future<void> insertStorekeeperClosing(StorekeeperClosing c, {String? sheetPhoto}) async {
    await _fallbackLocalRepo.insertStorekeeperClosing(c, sheetPhoto: sheetPhoto);
    if (!_isStaff) return;
    await _post('storekeeper_closings', {...c.toDbRow(), if (sheetPhoto != null) 'sheet_photo': sheetPhoto},
        prefer: 'return=minimal');
  }

  @override
  Future<List<StoreRequest>> getStoreRequests() async {
    if (!_isStaff) return _fallbackLocalRepo.getStoreRequests();
    final since = Uri.encodeComponent(DateTime.now().toUtc().subtract(const Duration(days: 30)).toIso8601String());
    final res = await _get('store_requests?select=*&or=(status.eq.open,requested_at.gte.$since)'
        '&order=requested_at.desc&limit=100');
    if (res is! List) return _fallbackLocalRepo.getStoreRequests(); // table not there yet
    final list = res.whereType<Map>().map((e) => StoreRequest.fromDbRow(Map<String, dynamic>.from(e))).toList();
    for (final r in list) {
      await _fallbackLocalRepo.saveStoreRequest(r);
    }
    return list;
  }

  @override
  Future<void> saveStoreRequest(StoreRequest r) async {
    await _fallbackLocalRepo.saveStoreRequest(r);
    if (!_isStaff) return;
    if (r.isOpen) {
      await _post('store_requests', r.toDbRow(), prefer: 'return=minimal');
    } else {
      await _patch('store_requests?id=eq.${Uri.encodeComponent(r.id)}',
          {'status': r.status, 'done_by': r.doneBy, 'done_at': r.doneAt?.toUtc().toIso8601String()});
    }
  }

  // --- Credit car wash ---------------------------------------------------------------

  @override
  Future<List<CreditCustomer>> getCreditCustomers() async {
    if (!_isStaff) return _fallbackLocalRepo.getCreditCustomers();
    final res = await _get('credit_customers?select=*&order=name.asc&limit=300');
    if (res is! List) return _fallbackLocalRepo.getCreditCustomers(); // table not there yet / offline
    final list = res.whereType<Map>().map((e) => CreditCustomer.fromDbRow(Map<String, dynamic>.from(e))).toList();
    for (final c in list) {
      await _fallbackLocalRepo.saveCreditCustomer(c);
    }
    return list;
  }

  @override
  Future<void> saveCreditCustomer(CreditCustomer c) async {
    await _fallbackLocalRepo.saveCreditCustomer(c);
    if (!_isStaff) return;
    await _post('credit_customers?on_conflict=id', c.toDbRow(), prefer: 'resolution=merge-duplicates,return=minimal');
  }

  @override
  Future<String?> creditCouponUsedBy(String customerId, int couponNo) async {
    final local = await _fallbackLocalRepo.creditCouponUsedBy(customerId, couponNo);
    if (local != null || !_isStaff) return local;
    final res = await _get('credit_washes?select=booking_id&customer_id=eq.${Uri.encodeComponent(customerId)}'
        '&coupon_no=eq.$couponNo&limit=1');
    if (res is List && res.isNotEmpty && res.first is Map) return (res.first as Map)['booking_id']?.toString();
    return null;
  }

  @override
  Future<String?> saveCreditWash(CreditWash w) async {
    await _fallbackLocalRepo.saveCreditWash(w);
    if (!_isStaff) return w.couponPhoto;
    // The coupon photo is uploaded once; the booking then points to the same picture.
    var photo = w.couponPhoto;
    if (_isInlinePhoto(photo)) photo = await _uploadPhoto(photo!, 'credit_washes') ?? photo;
    final row = Map<String, dynamic>.from(w.toDbRow())..['coupon_photo'] = photo;
    await _post('credit_washes', row, prefer: 'return=minimal');
    return photo;
  }

  @override
  Future<List<CreditWash>> getCreditWashes({String? customerId, DateTime? from, DateTime? to, int limit = 200}) async {
    if (!_isStaff) return _fallbackLocalRepo.getCreditWashes(customerId: customerId, from: from, to: to, limit: limit);
    final q = StringBuffer('credit_washes?select=*');
    if (customerId != null) q.write('&customer_id=eq.${Uri.encodeComponent(customerId)}');
    if (from != null) q.write('&washed_at=gte.${Uri.encodeComponent(from.toUtc().toIso8601String())}');
    if (to != null) q.write('&washed_at=lt.${Uri.encodeComponent(to.toUtc().toIso8601String())}');
    q.write('&order=washed_at.desc&limit=$limit');
    final res = await _get(q.toString());
    if (res is! List) return _fallbackLocalRepo.getCreditWashes(customerId: customerId, from: from, to: to, limit: limit);
    return res.whereType<Map>().map((e) => CreditWash.fromDbRow(Map<String, dynamic>.from(e))).toList();
  }

  @override
  Future<void> saveCreditPayment(CreditPayment p) async {
    await _fallbackLocalRepo.saveCreditPayment(p);
    if (!_isStaff) return;
    await _post('credit_payments', p.toDbRow(), prefer: 'return=minimal');
  }

  @override
  Future<List<CreditPayment>> getCreditPayments({String? customerId, int limit = 200}) async {
    if (!_isStaff) return _fallbackLocalRepo.getCreditPayments(customerId: customerId, limit: limit);
    final who = customerId == null ? '' : '&customer_id=eq.${Uri.encodeComponent(customerId)}';
    final res = await _get('credit_payments?select=*$who&order=paid_at.desc&limit=$limit');
    if (res is! List) return _fallbackLocalRepo.getCreditPayments(customerId: customerId, limit: limit);
    return res.whereType<Map>().map((e) => CreditPayment.fromDbRow(Map<String, dynamic>.from(e))).toList();
  }

  @override
  Future<({Map<String, dynamic>? rules, List<LoyaltyVisit> visits})?> getCarLoyalty(String plate) async {
    final res = await _publicRpc('car_loyalty', {'p_plate': plate});
    if (res is! Map) return null;
    final rules = res['rules'];
    final raw = res['visits'];
    final visits = <LoyaltyVisit>[
      if (raw is List)
        for (final v in raw)
          if (v is List && v.length == 2 && v[0] is num)
            LoyaltyVisit(DateTime.fromMillisecondsSinceEpoch((v[0] as num).toInt()),
                double.tryParse(v[1]?.toString() ?? '') ?? 0),
    ];
    return (rules: rules is Map ? Map<String, dynamic>.from(rules) : null, visits: visits);
  }

  @override
  Future<List<({String plate, String name, String phone, List<LoyaltyVisit> visits})>?> getLoyaltyCars(DateTime since) async {
    if (!_isStaff) return null;
    final res = await _post('rpc/loyalty_cars', {'p_since': since.toUtc().toIso8601String()}, queueIfOffline: false);
    if (res is! Map) return null;
    final cars = res['cars'] is Map ? res['cars'] as Map : const {};
    final visits = <String, List<LoyaltyVisit>>{};
    if (res['visits'] is List) {
      for (final v in res['visits'] as List) {
        if (v is List && v.length == 3 && v[1] is num) {
          visits.putIfAbsent(v[0].toString(), () => []).add(LoyaltyVisit(
              DateTime.fromMillisecondsSinceEpoch((v[1] as num).toInt()), double.tryParse(v[2]?.toString() ?? '') ?? 0));
        }
      }
    }
    return [
      for (final e in cars.entries)
        if (e.value is List && (e.value as List).length == 3)
          (
            plate: (e.value as List)[0]?.toString() ?? e.key.toString(),
            name: (e.value as List)[1]?.toString() ?? '',
            phone: (e.value as List)[2]?.toString() ?? '',
            visits: visits[e.key.toString()] ?? const <LoyaltyVisit>[],
          ),
    ];
  }

  @override
  Future<Map<String, CreditBalance>?> getCreditBalances() async {
    if (!_isStaff) return _fallbackLocalRepo.getCreditBalances();
    final res = await _get('credit_balances?select=customer_id,washed,cars,paid&limit=300');
    if (res is! List) return null;
    return {
      for (final r in res.whereType<Map>())
        r['customer_id'].toString(): CreditBalance(
          washed: double.tryParse(r['washed']?.toString() ?? '') ?? 0,
          cars: int.tryParse(r['cars']?.toString() ?? '') ?? 0,
          paid: double.tryParse(r['paid']?.toString() ?? '') ?? 0,
        ),
    };
  }

  @override
  Future<void> saveOnAccountPayment(WashBooking booking) async {
    await _fallbackLocalRepo.saveOnAccountPayment(booking);
    if (!_isStaff || !_isUuid(booking.id)) return;
    _bookingCache[booking.id] = booking;
    // Saved only while the car is still unpaid on the server (two phones at once).
    await _patch('wash_bookings?id=eq.${booking.id}&is_paid=not.is.true', {
      'is_paid': true,
      'payment_method': booking.payment.method.name,
      'total_amount': booking.payment.amount,
      if (booking.payment.receiptScreenshot != null) 'receipt_url': booking.payment.receiptScreenshot,
      'delivery_location': _encodeMetaFromBooking(booking),
    });
  }

  @override
  Future<void> updateStorekeeperClosing(StorekeeperClosing c, {String? sheetPhoto}) async {
    await _fallbackLocalRepo.updateStorekeeperClosing(c, sheetPhoto: sheetPhoto);
    if (!_isStaff) return;
    final row = Map<String, dynamic>.from(c.toDbRow())..remove('id')..remove('day');
    await _patch('storekeeper_closings?id=eq.${Uri.encodeComponent(c.id)}',
        {...row, if (sheetPhoto != null) 'sheet_photo': sheetPhoto});
  }

  @override
  Future<void> attachStorekeeperClosingSheet(StorekeeperClosing c, String sheetPhoto) async {
    await _fallbackLocalRepo.attachStorekeeperClosingSheet(c, sheetPhoto);
    if (!_isStaff) return;
    await _patch('storekeeper_closings?id=eq.${Uri.encodeComponent(c.id)}',
        {'has_sheet': true, 'sheet_photo': sheetPhoto, 'issues': c.issues});
  }

  static RetailItem _retailFromRow(Map<String, dynamic> r) => RetailItem(
        id: r['id']?.toString() ?? '',
        name: r['name']?.toString() ?? 'Item',
        nameAmharic: r['name_amharic']?.toString() ?? '',
        nameOromoo: r['name_oromoo']?.toString() ?? '',
        category: r['category']?.toString() ?? 'Retail Sales',
        sellingPriceEtb: (r['selling_price'] is num) ? (r['selling_price'] as num).toDouble() : double.tryParse('${r['selling_price']}') ?? 0,
        unitCostEtb: (r['unit_cost'] is num) ? (r['unit_cost'] as num).toDouble() : double.tryParse('${r['unit_cost']}') ?? 0,
        currentStock: (r['current_stock'] as num?)?.toInt() ?? 0,
        minThreshold: (r['min_threshold'] as num?)?.toInt() ?? 3,
        isActive: r['is_active'] != false,
      );

  @override
  Future<List<RetailItem>?> getRetailItems() async {
    if (!_isStaff) return _fallbackLocalRepo.getRetailItems();
    final res = await _get('retail_items?select=id,name,name_amharic,name_oromoo,category,selling_price,unit_cost,'
        'current_stock,min_threshold,is_active&order=sort_order.asc,id.asc&limit=500');
    if (res is List) {
      return res.whereType<Map>().map((e) => _retailFromRow(Map<String, dynamic>.from(e))).toList();
    }
    return null; // table not there yet (migration not run) or offline: keep the current list
  }

  @override
  Future<void> saveRetailItem(RetailItem item, {int sortOrder = 0}) async {
    await _fallbackLocalRepo.saveRetailItem(item, sortOrder: sortOrder);
    if (!_isStaff) return;
    await _post(
      'retail_items?on_conflict=id',
      {
        'id': item.id,
        'name': item.name,
        'name_amharic': item.nameAmharic,
        'name_oromoo': item.nameOromoo,
        'category': item.category,
        'selling_price': item.sellingPriceEtb,
        'unit_cost': item.unitCostEtb,
        'current_stock': item.currentStock < 0 ? 0 : item.currentStock,
        'min_threshold': item.minThreshold,
        'is_active': item.isActive,
        'sort_order': sortOrder,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      prefer: 'resolution=merge-duplicates,return=minimal',
    );
  }

  @override
  Future<void> deleteRetailItemRow(String id) async {
    await _fallbackLocalRepo.deleteRetailItemRow(id);
    if (!_isStaff) return;
    await _delete('retail_items?id=eq.${Uri.encodeComponent(id)}');
  }

  @override
  Future<int?> adjustRetailStock(String itemId, int delta, {double? unitCost}) async {
    await _fallbackLocalRepo.adjustRetailStock(itemId, delta, unitCost: unitCost);
    if (!_isStaff) return null;
    final res = await _post('rpc/adjust_retail_stock', {
      'p_item_id': itemId,
      'p_delta': delta,
      if (unitCost != null && unitCost > 0) 'p_unit_cost': unitCost,
    });
    return res is num ? res.toInt() : null;
  }

  /// Paid cars with a tip (the tip is in the car's saved details as "tip":), changed since
  /// [since]: a few small rows, for the tips still to pay from earlier days.
  @override
  Future<List<WashBooking>> getPaidTippedBookings(DateTime since) async {
    if (!_isStaff) return const [];
    final a = Uri.encodeComponent(since.toUtc().toIso8601String());
    final like = Uri.encodeComponent('*"tip":*');
    var res = await _get('wash_bookings?select=*&is_paid=eq.true&updated_at=gte.$a&delivery_location=like.$like'
        '&order=created_at.desc&limit=500');
    res ??= await _get('wash_bookings?select=*&is_paid=eq.true&created_at=gte.$a&delivery_location=like.$like'
        '&order=created_at.desc&limit=500');
    if (res is! List) return const [];
    final packages = await getPackages();
    final out = <WashBooking>[];
    for (final row in res.whereType<Map>()) {
      try {
        out.add(_mapBookingFromJson(Map<String, dynamic>.from(row), packages));
      } catch (_) {}
    }
    return _cacheBookings(out);
  }

  // The last copy of each car this phone read from the server (used when offline).
  final Map<String, WashBooking> _bookingCache = {};

  List<WashBooking> _cacheBookings(List<WashBooking> list) {
    for (final b in list) {
      _bookingCache[b.id] = b;
    }
    return list;
  }

  // --- Cars changed since the last read (egress: only what moved) ---
  // Newest updated_at seen in the last booking read; null = read the whole window again
  // (also when the updated_at column is not there yet).
  String? _bookingsWatermark;
  DateTime? _bookingsWatermarkAt;

  /// Today, yesterday (station day) and every unpaid car that is not cancelled.
  String _bookingWindowFilter() {
    final now = DateTime.now();
    final since = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1)).toUtc().toIso8601String();
    return 'or=(created_at.gte.$since,and(is_paid.not.is.true,status.neq.cancelled))';
  }

  void _noteBookingWatermark(Map row) {
    final raw = row['updated_at']?.toString();
    if (raw == null || raw.isEmpty) return;
    final at = DateTime.tryParse(raw);
    if (at == null) return;
    if (_bookingsWatermarkAt == null || at.isAfter(_bookingsWatermarkAt!)) {
      _bookingsWatermarkAt = at;
      _bookingsWatermark = raw;
    }
  }

  @override
  Future<BookingChanges?> getBookingChanges() async {
    if (!_isStaff || _bookingsWatermark == null) return null;
    try {
      final wm = Uri.encodeComponent(_bookingsWatermark!);
      final dynamic data = await _get('wash_bookings?select=*&updated_at=gt.$wm&order=updated_at.asc&limit=200');
      if (data is! List || data.length >= 200) return null;
      final dynamic ids = await _get('wash_bookings?select=id&${_bookingWindowFilter()}&limit=1000');
      if (ids is! List) return null;
      final packages = data.isEmpty ? const <WashPackage>[] : await getPackages();
      final changed = <WashBooking>[];
      for (final row in data.whereType<Map>()) {
        _noteBookingWatermark(row);
        try {
          changed.add(_mapBookingFromJson(row, packages));
        } catch (_) {}
      }
      _cacheBookings(changed);
      return BookingChanges(changed, {for (final r in ids.whereType<Map>()) r['id'].toString()});
    } catch (e) {
      debugPrint('Supabase getBookingChanges exception: $e');
      return null;
    }
  }

  // --- Showers and shop sales of a period (history ranges), never the photos ---
  static const _showerRangeCols =
      'id,user_count,unit_price,total_amount,payment_method,recorded_at,recorded_by,recorded_by_role,transaction_ref,notes,paid_to_phone,confirm_status,confirmed_by,confirmed_at';
  static const _retailRangeCols =
      'id,item_id,item_name,quantity,unit_price,unit_cost,total_amount,payment_method,recorded_at,recorded_by,recorded_by_role,customer_name,customer_phone,transaction_ref,notes,paid_to_phone,confirm_status,confirmed_by,confirmed_at';

  @override
  Future<List<ShowerRecord>> getShowerRecordsInRange(DateTime from, DateTime to) async {
    if (!_isStaff) return _fallbackLocalRepo.getShowerRecordsInRange(from, to);
    final a = Uri.encodeComponent(from.toUtc().toIso8601String());
    final b = Uri.encodeComponent(to.toUtc().toIso8601String());
    final res = await _get('shower_records?select=$_showerRangeCols&recorded_at=gte.$a&recorded_at=lte.$b'
        '&order=recorded_at.desc&limit=3000');
    if (res is! List) return const [];
    return res.whereType<Map>().map((e) => ShowerRecord.fromDbRow(Map<String, dynamic>.from(e))).toList();
  }

  @override
  Future<List<RetailSaleRecord>> getRetailSalesInRange(DateTime from, DateTime to) async {
    if (!_isStaff) return _fallbackLocalRepo.getRetailSalesInRange(from, to);
    final a = Uri.encodeComponent(from.toUtc().toIso8601String());
    final b = Uri.encodeComponent(to.toUtc().toIso8601String());
    final res = await _get('retail_sales?select=$_retailRangeCols&recorded_at=gte.$a&recorded_at=lte.$b'
        '&order=recorded_at.desc&limit=3000');
    if (res is! List) return const [];
    return res.whereType<Map>().map((e) => RetailSaleRecord.fromDbRow(Map<String, dynamic>.from(e))).toList();
  }

  // Store movements table found (SQL 20261229 run): movements are saved one row each.
  bool _stockTableReady = false;
  static const _movementCols =
      'id,moved_at,item_id,item_name,type,quantity,unit,unit_cost,total_cost,supplier,recorded_by,notes,reverses_id,created_at';
  // Rows read so far (undo rows included) and the newest created_at among them.
  List<StockTransaction>? _movementCache;
  DateTime? _movementMarkAt;
  String? _movementMark;

  void _noteMovementMark(Map row) {
    final raw = row['created_at']?.toString();
    final at = raw == null ? null : DateTime.tryParse(raw);
    if (at == null) return;
    if (_movementMarkAt == null || at.isAfter(_movementMarkAt!)) {
      _movementMarkAt = at;
      _movementMark = raw;
    }
  }

  bool _keepMovement(StockTransaction t) {
    if (t.type == 'initialFloatIssue' || t.type == 'undo' || t.type == 'emptiesCleared') return true;
    final now = DateTime.now();
    if (t.type == 'showerSoap') return !t.date.isBefore(DateTime(now.year, now.month, now.day));
    return t.date.isAfter(now.subtract(const Duration(days: 90)));
  }

  /// Null when the table is not there (the old list is used).
  Future<List<StockTransaction>?> _readStockMovements() async {
    List<StockTransaction> parse(List res) {
      final out = <StockTransaction>[];
      for (final e in res.whereType<Map>()) {
        _noteMovementMark(e);
        try {
          out.add(StockTransaction.fromDbRow(Map<String, dynamic>.from(e)));
        } catch (_) {}
      }
      return out;
    }

    if (_movementCache != null && _movementMark != null) {
      final mark = Uri.encodeComponent(_movementMark!);
      final res = await _get('stock_movements?select=$_movementCols&created_at=gt.$mark&order=created_at.asc&limit=1000');
      if (res is List && res.length < 1000) {
        final fresh = parse(res);
        final ids = {for (final t in fresh) t.id};
        _movementCache = [...fresh, ..._movementCache!.where((t) => !ids.contains(t.id))]
            .where(_keepMovement)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        return _movementCache;
      }
    }
    final now = DateTime.now();
    final since = Uri.encodeComponent(now.toUtc().subtract(const Duration(days: 90)).toIso8601String());
    final today = Uri.encodeComponent(DateTime(now.year, now.month, now.day).toUtc().toIso8601String());
    final res = await _get('stock_movements?select=$_movementCols'
        '&or=(and(moved_at.gte.$since,type.neq.showerSoap),and(type.eq.showerSoap,moved_at.gte.$today),'
        'type.eq.initialFloatIssue,type.eq.undo,type.eq.emptiesCleared)&order=moved_at.desc&limit=5000');
    if (res is! List) return null;
    _stockTableReady = true;
    _movementMark = null;
    _movementMarkAt = null;
    _movementCache = parse(res);
    return _movementCache;
  }

  @override
  Future<List<PettyCashExpense>> getPettyCashInRange(DateTime from, DateTime to) async {
    if (!_isStaff) return _fallbackLocalRepo.getPettyCashInRange(from, to);
    final a = Uri.encodeComponent(from.toUtc().toIso8601String());
    final b = Uri.encodeComponent(to.toUtc().toIso8601String());
    final res = await _get('petty_cash_expenses?select=id,amount,category,reason,logged_by,logged_by_role,logged_at'
        '&logged_at=gte.$a&logged_at=lte.$b&order=logged_at.desc&limit=3000');
    if (res is! List) return const [];
    return res.whereType<Map>().map((e) => PettyCashExpense.fromDbRow(Map<String, dynamic>.from(e))).toList();
  }

  // --- Shower ticket / soap batches ---
  @override
  Future<List<ShowerBatch>> getShowerBatches() async {
    if (!_isStaff) return _fallbackLocalRepo.getShowerBatches();
    // Open batches and the last reconciled ones (a few small rows).
    final res = await _get('shower_batches?select=*&order=issued_at.desc&limit=12');
    if (res is List) {
      return res.whereType<Map>().map((e) => ShowerBatch.fromDbRow(Map<String, dynamic>.from(e))).toList();
    }
    return _fallbackLocalRepo.getShowerBatches();
  }

  @override
  Future<void> insertShowerBatch(ShowerBatch batch) async {
    if (!_isStaff) return _fallbackLocalRepo.insertShowerBatch(batch);
    final row = Map<String, dynamic>.from(batch.toDbRow())
      ..remove('closed_at')
      ..remove('closed_by')
      ..remove('counted_left')
      ..remove('note');
    // Never queued: a batch is given once, with the internet on (one open batch per holder).
    final res = await _post('shower_batches', row, prefer: 'return=minimal', queueIfOffline: false);
    if (res == null) throw StateError('shower batch not saved');
  }

  @override
  Future<void> closeShowerBatch(ShowerBatch batch) async {
    if (!_isStaff) return _fallbackLocalRepo.closeShowerBatch(batch);
    await _patch('shower_batches?id=eq.${Uri.encodeComponent(batch.id)}', {
      'status': batch.status,
      'closed_at': batch.closedAt?.toUtc().toIso8601String(),
      'closed_by': batch.closedBy,
      'counted_left': batch.countedLeft,
      'note': batch.note,
    });
  }

  @override
  Future<Map<String, int>?> getStationChanges() async {
    if (!_isStaff) return null;
    final res = await _get('station_changes?select=area,seq');
    if (res is! List) return null; // table not there yet or offline
    return {
      for (final r in res.whereType<Map>())
        r['area'].toString(): (r['seq'] is num) ? (r['seq'] as num).toInt() : int.tryParse('${r['seq']}') ?? 0,
    };
  }

  @override
  Future<String?> getStorekeeperClosingSheet(String id) async {
    final local = await _fallbackLocalRepo.getStorekeeperClosingSheet(id);
    if (local != null || !_isStaff) return local;
    final res = await _get('storekeeper_closings?select=sheet_photo&id=eq.${Uri.encodeComponent(id)}&limit=1');
    if (res is List && res.isNotEmpty) return res.first['sheet_photo']?.toString();
    return null;
  }

  @override
  Future<String?> getHeldCashProof(String id) async {
    final local = await _fallbackLocalRepo.getHeldCashProof(id);
    if (local != null || !_isStaff) return local;
    final res = await _get('held_cash?select=proof_image&id=eq.${Uri.encodeComponent(id)}&limit=1');
    if (res is List && res.isNotEmpty) return res.first['proof_image']?.toString();
    return null;
  }

  @override
  Future<List<BankDepositRecord>> getBankDeposits(DateTime since) async {
    if (!_isStaff) return _fallbackLocalRepo.getBankDeposits(since);
    const cols = 'id,deposited_by_name,deposited_by_role,amount_deposited,bank_name,account_number,'
        'account_key,account_name,has_photo,bank_reference_number,notes,created_at';
    final a = Uri.encodeComponent(since.toUtc().toIso8601String());
    final res = await _get('bank_deposits?select=$cols&created_at=gte.$a&order=created_at.desc&limit=300');
    if (res is List) {
      return res.whereType<Map>().map((e) => BankDepositRecord.fromDbRow(Map<String, dynamic>.from(e))).toList();
    }
    return _fallbackLocalRepo.getBankDeposits(since);
  }

  @override
  Future<String?> getBankDepositPhoto(String id) async {
    final local = await _fallbackLocalRepo.getBankDepositPhoto(id);
    if ((local != null && local.isNotEmpty) || !_isStaff) return local;
    final res = await _get('bank_deposits?select=bank_slip_photo_url&id=eq.${Uri.encodeComponent(id)}&limit=1');
    if (res is List && res.isNotEmpty) return res.first['bank_slip_photo_url']?.toString();
    return null;
  }

  @override
  Future<void> insertBankDeposit(BankDepositRecord deposit) async {
    await _fallbackLocalRepo.insertBankDeposit(deposit);
    if (!_isStaff) return;
    await _post('bank_deposits?on_conflict=id', deposit.toDbRow(), prefer: 'resolution=merge-duplicates,return=minimal');
  }

  @override
  Future<void> upsertHeldCash(HeldCash held) async {
    await _fallbackLocalRepo.upsertHeldCash(held);
    if (!_isStaff) return;
    await _post('held_cash?on_conflict=id', held.toDbRow(), prefer: 'resolution=merge-duplicates,return=minimal');
  }

  @override
  Future<void> insertTipPayoutSheet(TipPayoutSheet sheet) async {
    await _fallbackLocalRepo.insertTipPayoutSheet(sheet);
    if (!_isStaff) return;
    await _post('tip_payout_sheets', sheet.toDbRow());
  }

  @override
  Future<void> upsertMonthlyExpense(MonthlyExpense expense) async {
    await _fallbackLocalRepo.upsertMonthlyExpense(expense);
    if (!_isStaff) return;
    await _post('monthly_expenses?on_conflict=month,category', expense.toDbRow(),
        prefer: 'resolution=merge-duplicates,return=minimal');
  }

  @override
  Future<void> unmatchBankSmsForBooking(String bookingId) async {
    if (!_isUuid(bookingId)) return;
    await _patch('bank_incoming_transactions?matched_booking_id=eq.${Uri.encodeComponent(bookingId)}', {
      'match_status': 'unmatched',
      'matched_booking_id': null,
    });
  }

  /// Saved at once; queued and sent later when offline.
  @override
  Future<void> addPettyCashExpense(PettyCashExpense expense) async {
    await _fallbackLocalRepo.addPettyCashExpense(expense);
    await _post('petty_cash_expenses', expense.toDbRow(), prefer: 'return=representation');
  }

  @override
  Future<List<StaffActionEvent>> getStaffActions() async {
    // Activity log table (one row per action): the newest 200, then only rows added since.
    if (_isStaff) {
      final rows = await _readStaffActions();
      if (rows != null) return rows;
    }
    final rawJson = await _getStaffConfigPayload('app_config_staff_actions');
    if (rawJson != null) {
      try {
        final dynamic decoded = jsonDecode(rawJson);
        if (decoded is List) {
          return decoded
              .whereType<Map>()
              .map((e) => StaffActionEvent.fromMap(Map<String, dynamic>.from(e)))
              .toList();
        }
      } catch (e) {
        debugPrint('Supabase decode staff actions exception: $e');
      }
    }
    return _fallbackLocalRepo.getStaffActions();
  }

  @override
  Future<void> saveStaffActions(List<StaffActionEvent> actions) async {
    if (_actionsTableReady && _isStaff) {
      // Only the actions this phone has not sent yet (newest first in the list).
      final fresh = <StaffActionEvent>[];
      for (final a in actions) {
        if (_actionsSent.contains(a.id)) break;
        fresh.add(a);
      }
      for (final a in fresh.reversed) {
        _actionsSent.add(a.id);
        final event = Map<String, dynamic>.from(a.toMap())..remove('devStatePayload');
        // A plain insert: "skip if it exists" (on_conflict) makes the server check that the
        // sender may READ the log, and only the Admin and the Accountant may. A line sent
        // twice comes back as a duplicate (409), which counts as saved.
        await _post('staff_actions', {
          'id': a.id,
          'at': a.timestamp.toUtc().toIso8601String(),
          'staff_name': a.staffName,
          'role': a.role.name,
          'category': a.category.name,
          'title': a.title,
          'is_potential_mistake': a.isPotentialMistake,
          'event': event,
        }, prefer: 'return=minimal');
      }
      await _fallbackLocalRepo.saveStaffActions(actions);
      return;
    }
    final bounded = actions.take(60).map((a) => a.toMap()).toList();
    await _saveStaffConfigPayload('app_config_staff_actions', jsonEncode(bounded));
    await _fallbackLocalRepo.saveStaffActions(actions);
  }

  // Activity log table found (SQL 20261230 run).
  bool _actionsTableReady = false;
  List<StaffActionEvent>? _actionCache;
  String? _actionMark;
  DateTime? _actionMarkAt;
  final Set<String> _actionsSent = {};

  StaffActionEvent? _actionFromRow(Map row) {
    final raw = row['created_at']?.toString();
    final at = raw == null ? null : DateTime.tryParse(raw);
    if (at != null && (_actionMarkAt == null || at.isAfter(_actionMarkAt!))) {
      _actionMarkAt = at;
      _actionMark = raw;
    }
    final ev = row['event'];
    if (ev is! Map) return null;
    try {
      return StaffActionEvent.fromMap(Map<String, dynamic>.from(ev));
    } catch (_) {
      return null;
    }
  }

  /// Null when the table is not there (the old list is used). Desks may add rows but only the
  /// Admin and the Accountant read them (an empty list for the others).
  Future<List<StaffActionEvent>?> _readStaffActions() async {
    if (_actionCache != null && _actionMark != null) {
      final mark = Uri.encodeComponent(_actionMark!);
      final res = await _get('staff_actions?select=event,created_at&created_at=gt.$mark&order=created_at.asc&limit=200');
      if (res is List && res.length < 200) {
        final fresh = [for (final r in res.whereType<Map>()) _actionFromRow(r)].whereType<StaffActionEvent>().toList();
        final ids = {for (final a in fresh) a.id};
        _actionCache = ([...fresh, ..._actionCache!.where((a) => !ids.contains(a.id))]
              ..sort((a, b) => b.timestamp.compareTo(a.timestamp)))
            .take(200)
            .toList();
        return _actionCache;
      }
    }
    final res = await _get('staff_actions?select=event,created_at&order=at.desc&limit=200');
    if (res is! List) return null;
    _actionsTableReady = true;
    _actionMark = null;
    _actionMarkAt = null;
    _actionCache = [for (final r in res.whereType<Map>()) _actionFromRow(r)].whereType<StaffActionEvent>().toList();
    _actionsSent.addAll(_actionCache!.map((a) => a.id));
    return _actionCache;
  }

  @override
  Future<Map<String, dynamic>> checkStationSyncTimestamps() async {
    final result = <String, dynamic>{};
    // Signed-out visitors (customers) cannot read this staff table (RLS refuses them):
    // skip the request instead of sending one that is always refused (saves egress).
    if (!_isStaff) return result;
    try {
      // 1. Ultra-lightweight check for latest shift closing & OTP status (< 150 bytes)
      final dynamic closings = await _get('daily_closings?select=id,closed_at,notes&order=closed_at.desc&limit=1');
      if (closings is List && closings.isNotEmpty && closings.first is Map) {
        final first = closings.first as Map;
        result['closingId'] = first['id'];
        result['closingClosedAt'] = first['closed_at'];
        result['closingNotes'] = first['notes'];
      }
    } catch (e) {
      debugPrint('Sync timestamp closings check: $e');
    }

    try {
      // 2. Ultra-lightweight check for latest booking updates (< 100 bytes)
      final dynamic bookings = await _get('wash_bookings?select=id,status,created_at&order=created_at.desc&limit=1');
      if (bookings is List && bookings.isNotEmpty && bookings.first is Map) {
        final first = bookings.first as Map;
        result['bookingId'] = first['id'];
        result['bookingStatus'] = first['status'];
        result['bookingUpdatedAt'] = first['created_at'];
      }
    } catch (e) {
      debugPrint('Sync timestamp bookings check: $e');
    }

    return result;
  }

  // --- DIGITAL PAYMENTS & SENTINEL (SUPABASE + CACHED FALLBACK) ---
  @override
  Future<List<BankIncomingTransaction>> getBankIncomingTransactions() async {
    // Signed-out visitors (customers) cannot read this staff table (RLS refuses them):
    // skip the request instead of sending one that is always refused (saves egress).
    if (!_isStaff) return const [];
    try {
      final dynamic data = await _get('bank_incoming_transactions?select=*&order=received_at.desc&limit=60');
      if (data is List) {
        return data.whereType<Map<String, dynamic>>().map((j) => BankIncomingTransaction.fromJson(j)).toList();
      }
    } catch (e) {
      debugPrint('Supabase getBankIncomingTransactions error: $e');
    }
    return _fallbackLocalRepo.getBankIncomingTransactions();
  }

  @override
  Future<BankIncomingTransaction?> getBankSmsByRef(String ref) async {
    final r = ref.trim();
    if (!_isStaff || r.isEmpty) return null;
    try {
      final dynamic data =
          await _get('bank_incoming_transactions?select=*&ref_no=ilike.${Uri.encodeComponent(r)}&limit=2');
      if (data is List && data.isNotEmpty && data.first is Map<String, dynamic>) {
        return BankIncomingTransaction.fromJson(data.first as Map<String, dynamic>);
      }
    } catch (e) {
      debugPrint('Supabase getBankSmsByRef error: $e');
    }
    return null;
  }

  @override
  Future<void> deleteBankIncomingTransaction(String id) async {
    // 1. Try RPC delete_bank_incoming_transaction first (bypasses RLS via SECURITY DEFINER)
    try {
      final res = await _post('rpc/delete_bank_incoming_transaction', {'p_id': id});
      if (res != null) {
        await _fallbackLocalRepo.deleteBankIncomingTransaction(id);
        return;
      }
    } catch (e) {
      debugPrint('Supabase deleteBankIncomingTransaction RPC note: $e');
    }

    // 2. Direct REST DELETE fallback
    try {
      final encodedId = Uri.encodeComponent(id);
      await _delete('bank_incoming_transactions?id=eq.$encodedId');
      await _delete('bank_incoming_transactions?ref_no=eq.$encodedId');
    } catch (e) {
      debugPrint('Supabase deleteBankIncomingTransaction REST error: $e');
    }
    await _fallbackLocalRepo.deleteBankIncomingTransaction(id);
  }

  @override
  Future<void> clearAllBankIncomingTransactions() async {
    // 1. Try RPC clear_all_bank_incoming_transactions first (bypasses RLS via SECURITY DEFINER)
    try {
      final res = await _post('rpc/clear_all_bank_incoming_transactions', {});
      if (res != null) {
        await _fallbackLocalRepo.clearAllBankIncomingTransactions();
        return;
      }
    } catch (e) {
      debugPrint('Supabase clearAllBankIncomingTransactions RPC note: $e');
    }

    // 2. Direct REST DELETE fallback
    try {
      await _delete('bank_incoming_transactions?id=not.is.null');
    } catch (e) {
      debugPrint('Supabase clearAllBankIncomingTransactions REST error: $e');
    }
    await _fallbackLocalRepo.clearAllBankIncomingTransactions();
  }

  @override
  Future<void> deleteStationReceipt(String bookingId) async {
    // 1. Try RPC delete_station_receipt first (bypasses RLS via SECURITY DEFINER)
    try {
      final res = await _post('rpc/delete_station_receipt', {'p_booking_id': bookingId});
      if (res != null) {
        await _fallbackLocalRepo.deleteStationReceipt(bookingId);
        return;
      }
    } catch (e) {
      debugPrint('Supabase deleteStationReceipt RPC note: $e');
    }

    // 2. Direct REST PATCH fallback
    try {
      final encodedId = Uri.encodeComponent(bookingId);
      await _patch('wash_bookings?id=eq.$encodedId', {
        'receipt_url': null,
      });
    } catch (e) {
      debugPrint('Supabase deleteStationReceipt error: $e');
    }
    await _fallbackLocalRepo.deleteStationReceipt(bookingId);
  }

  @override
  Future<void> clearAllStationReceipts() async {
    // 1. Try RPC clear_all_station_receipts first (bypasses RLS via SECURITY DEFINER)
    try {
      final res = await _post('rpc/clear_all_station_receipts', {});
      if (res != null) {
        await _fallbackLocalRepo.clearAllStationReceipts();
        return;
      }
    } catch (e) {
      debugPrint('Supabase clearAllStationReceipts RPC note: $e');
    }

    // 2. Direct REST PATCH fallback (PostgREST syntax: not.is.null)
    try {
      await _patch('wash_bookings?receipt_url=not.is.null', {
        'receipt_url': null,
      });
    } catch (e) {
      debugPrint('Supabase clearAllStationReceipts error: $e');
    }
    await _fallbackLocalRepo.clearAllStationReceipts();
  }

  @override
  Future<SentinelConfig> getSentinelConfig() async {
    // Signed-out visitors (customers) cannot read this staff table (RLS refuses them):
    // skip the request instead of sending one that is always refused (saves egress).
    if (!_isStaff) return _fallbackLocalRepo.getSentinelConfig();
    try {
      final dynamic data = await _get('app_config_sentinel?id=eq.primary&select=*');
      if (data is List && data.isNotEmpty && data.first is Map) {
        return SentinelConfig.fromJson(Map<String, dynamic>.from(data.first as Map));
      }
    } catch (e) {
      debugPrint('Supabase getSentinelConfig error: $e');
    }
    return _fallbackLocalRepo.getSentinelConfig();
  }

  @override
  Future<void> updateSentinelConfig(SentinelConfig config) async {
    try {
      // Only the setting the app edits. Status, battery and heartbeat come from the
      // phones themselves and must never be overwritten by a desk's stale copy.
      await _patch('app_config_sentinel?id=eq.primary', {'security_mode': config.securityMode});
    } catch (e) {
      debugPrint('Supabase updateSentinelConfig error: $e');
    }
    await _fallbackLocalRepo.updateSentinelConfig(config);
  }

  @override
  Future<List<PayGuardPhone>> getPayGuardPhones() async {
    // Staff-only table: skip the request for signed-out visitors (saves egress).
    if (!_isStaff) return const [];
    try {
      final dynamic data = await _get(
        'payguard_phones?select=id,display_name,telebirr_phone,cbe_account,reported_name,'
        'battery_level,app_version,last_heartbeat,last_sms_at,token_hint'
        '&is_active=eq.true&order=sort_order.asc&limit=20',
      );
      if (data is List) {
        return data.whereType<Map<String, dynamic>>().map(PayGuardPhone.fromJson).toList();
      }
    } catch (e) {
      debugPrint('Supabase getPayGuardPhones error: $e');
    }
    return const [];
  }

  @override
  Future<String?> setPayGuardToken(String phoneId, String token) async {
    // Never queued offline: a token must not wait in browser storage.
    final dynamic res = await _post(
      'rpc/admin_set_payguard_token',
      {'p_phone_id': phoneId, 'p_token': token.trim()},
      queueIfOffline: false,
    );
    if (res is Map) {
      if (res['success'] == true) return null;
      return res['error']?.toString() ?? 'network';
    }
    return 'network';
  }

  @override
  Future<Map<String, dynamic>> ingestBankSms({
    required String provider,
    required String rawSms,
    String? secretToken,
  }) async {
    try {
      final dynamic result = await _post('rpc/ingest_bank_sms', {
        'p_provider': provider,
        'p_raw_sms': rawSms,
        if (secretToken != null) 'p_secret_token': secretToken,
      });
      if (result is Map) {
        await _fallbackLocalRepo.ingestBankSms(provider: provider, rawSms: rawSms, secretToken: secretToken);
        return Map<String, dynamic>.from(result);
      }
    } catch (e) {
      debugPrint('Supabase ingestBankSms error: $e');
    }
    return _fallbackLocalRepo.ingestBankSms(provider: provider, rawSms: rawSms, secretToken: secretToken);
  }
}
