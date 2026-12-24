import 'package:bishe_car_wash/features/booking_service/domain/models/loyalty.dart';
import 'package:bishe_car_wash/features/auth_roles/data/pending_write_queue.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_batch.dart';
import 'package:bishe_car_wash/features/admin/domain/models/petty_cash_expense.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_purchase.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_item.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_write_off.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/storekeeper_closing.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/store_request.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_desk_line.dart';
import 'package:bishe_car_wash/features/admin/domain/models/deleted_record.dart';
import 'package:bishe_car_wash/features/admin/domain/models/salary_payment.dart';
import 'package:bishe_car_wash/features/admin/domain/models/account_transfer.dart';
import 'package:bishe_car_wash/features/admin/domain/models/monthly_expense.dart';
import 'package:bishe_car_wash/features/admin/domain/models/tip_payout_sheet.dart';
import 'package:bishe_car_wash/features/admin/domain/models/held_cash.dart';
import 'package:bishe_car_wash/features/admin/domain/models/bank_deposit_record.dart';
import 'package:bishe_car_wash/features/admin/domain/models/pending_approval_request.dart';
import 'dart:convert';
import 'package:bishe_car_wash/core/utils/local_storage_helper.dart';
import 'package:bishe_car_wash/features/auth_roles/data/staff_session_store.dart';
import 'package:bishe_car_wash/features/admin/domain/models/commission_log.dart';
import 'package:bishe_car_wash/features/admin/domain/models/commission_disbursement.dart';
import 'package:bishe_car_wash/features/admin/domain/models/washer_shift_attendance.dart';
import 'package:bishe_car_wash/features/admin/domain/models/missed_car_request.dart';
import 'package:bishe_car_wash/features/admin/domain/models/daily_financial_closing.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_credential.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_member.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/staff_authenticator.dart';
import 'package:bishe_car_wash/features/booking_service/data/datasources/mock_wash_datasource.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/bay_station.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_wash_service_item.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_booking.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_package.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/booking_service/domain/repositories/i_wash_repository.dart';
import 'package:bishe_car_wash/features/welcome/domain/models/customer_feedback.dart';
import 'package:bishe_car_wash/features/welcome/domain/models/tiktok_ad_video.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/fixed_asset.dart';
import 'package:bishe_car_wash/features/admin/domain/models/credit_customer.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/consumable_item.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/daily_handover.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_transaction.dart';
import 'package:bishe_car_wash/features/inventory/data/datasources/initial_inventory_seed.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/bank_incoming_transaction.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/retail_sale_record.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/payguard_phone.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/sentinel_config.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_record.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_action_event.dart';

class WashRepositoryImpl implements IWashRepository {
  List<WashPackage> _packages = [];
  List<CarWashServiceItem> _serviceItems = List.from(CarWashServiceItem.getInitialServiceItems());
  List<StaffMember> _staff = [];
  List<StationBay> _bays = [];
  List<WashBooking> _bookings = [];
  List<CommissionLog> _commissionLogs = [];
  List<StaffCredential> _credentials = [];
  List<FixedAsset> _fixedAssets = List.from(InitialInventorySeed.getFixedAssets());
  List<ConsumableItem> _consumables = List.from(InitialInventorySeed.getConsumables());
  List<DailyHandover> _dailyHandovers = [];
  List<StockTransaction> _stockTransactions = [];
  List<TikTokAdVideo> _tiktokReels = [
    const TikTokAdVideo(
      id: 'reel-1',
      title: 'Active Snow Foam Cannon & Pre-Wash',
      subtitle: 'Triple-action foaming & streak-free dirt lift • Watch Reel',
      tiktokUrl: 'https://www.tiktok.com/@bishecarwash/video/7703232736168791303',
      thumbnailUrl: 'assets/images/reel_1.jpg',
    ),
    const TikTokAdVideo(
      id: 'reel-2',
      title: 'High-Pressure Chassis Steam Bay',
      subtitle: 'Deep wheel-well & engine chassis steam care • Watch Reel',
      tiktokUrl: 'https://www.tiktok.com/@bishecarwash/video/7703201662713728274',
      thumbnailUrl: 'assets/images/reel_2.jpg',
    ),
    const TikTokAdVideo(
      id: 'reel-3',
      title: 'Ceramic Shield & Paint Polish',
      subtitle: 'Hydrophobic ceramic shield & ultimate gloss • Watch Reel',
      tiktokUrl: 'https://www.tiktok.com/@bishecarwash/video/7701736769619905799',
      thumbnailUrl: 'assets/images/reel_3.jpg',
    ),
    const TikTokAdVideo(
      id: 'reel-4',
      title: 'Deep Interior & Leather Care',
      subtitle: 'Anti-bacterial steam & luxury cabin detailing • Watch Reel',
      tiktokUrl: 'https://www.tiktok.com/@bishecarwash/video/7700597195816357127',
      thumbnailUrl: 'assets/images/reel_4.jpg',
    ),
    const TikTokAdVideo(
      id: 'reel-5',
      title: 'Wheel-Well & Tire Gloss Treatment',
      subtitle: 'Brake-dust dissolve & deep satin tire dressing • Watch Reel',
      tiktokUrl: 'https://www.tiktok.com/@bishecarwash/video/7699125432259464455',
      thumbnailUrl: 'assets/images/reel_5.jpg',
    ),
    const TikTokAdVideo(
      id: 'reel-6',
      title: 'Engine Bay Detailing & Degrease',
      subtitle: 'Precision dry-steam grease wipe & harness coat • Watch Reel',
      tiktokUrl: 'https://www.tiktok.com/@bishecarwash/video/7698005404336573703',
      thumbnailUrl: 'assets/images/reel_6.jpg',
    ),
    const TikTokAdVideo(
      id: 'reel-7',
      title: 'Water-Beading Hydrophobic Rinse',
      subtitle: 'Extreme water repelling & fast crystal dry coat • Watch Reel',
      tiktokUrl: 'https://www.tiktok.com/@bishecarwash/video/7696533703924682002',
      thumbnailUrl: 'assets/images/reel_7.jpg',
    ),
  ];

  WashRepositoryImpl() {
    _initData();
  }

  void _initData() {
    _packages = MockWashDataSource.getInitialPackages();
    _staff = MockWashDataSource.getInitialStaff();
    _bays = List.from(MockWashDataSource.getInitialBays());
    _bookings = List.from(MockWashDataSource.getInitialBookings(_packages));
    _commissionLogs = List.from(MockWashDataSource.getInitialCommissionLogs());
    _credentials = List.from(MockWashDataSource.getInitialCredentials());
    _loadLocalCredentials();
  }

  void _loadLocalCredentials() {
    try {
      final cached = LocalStorageHelper.getString('bishe_staff_credentials_cache');
      if (cached != null && cached.isNotEmpty) {
        final decoded = jsonDecode(cached);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map) {
              final id = item['id']?.toString() ?? '';
              final pin = item['pin']?.toString() ?? '';
              final fullName = item['fullName']?.toString() ?? '';
              final roleStr = item['role']?.toString().toLowerCase() ?? '';
              int idx = _credentials.indexWhere((c) => c.id == id);
              if (idx == -1) {
                idx = _credentials.indexWhere((c) =>
                    c.role.name.toLowerCase() == roleStr ||
                    c.role.name.toLowerCase() == id.toLowerCase() ||
                    c.username.toLowerCase() == id.toLowerCase());
              }
              if (idx != -1 && pin.isNotEmpty) {
                _credentials[idx] = _credentials[idx].copyWith(
                  pin: pin,
                  fullName: fullName.isNotEmpty ? fullName : null,
                );
              }
            }
          }
        }
      }
    } catch (_) {}
  }

  void _persistLocalCredentials() {
    try {
      final payload = jsonEncode(_credentials.map((c) => {
        'id': c.id,
        'username': c.username,
        'pin': c.pin,
        'role': c.role.name,
        'fullName': c.fullName,
      }).toList());
      LocalStorageHelper.setString('bishe_staff_credentials_cache', payload);
    } catch (_) {}
  }

  @override
  Future<List<WashBooking>> getBookings() async {
    return List.unmodifiable(_bookings);
  }

  @override
  Future<List<WashBooking>> getPendingOnlineAlerts() async {
    return _bookings
        .where((b) => b.isOnlineBooking && b.status == WashStatus.pending)
        .take(5)
        .toList();
  }

  @override
  Future<List<WashBooking>> getOlderBookings({required int offset, int limit = 50}) async {
    if (offset >= _bookings.length) return [];
    return _bookings.skip(offset).take(limit).toList();
  }

  @override
  Future<List<WashBooking>> getBookingsForDateRange(DateTime start, DateTime end) async {
    return _bookings.where((b) {
      final t = b.payment.paidAt ?? b.createdAt;
      return !t.isBefore(start) && !t.isAfter(end);
    }).toList();
  }

  @override
  Future<WashBooking?> getBookingById(String id) async {
    try {
      return _bookings.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<WashBooking> createBooking(WashBooking booking) async {
    _bookings.insert(0, booking);

    // If bay is already assigned at creation (walk-in gate entry), occupy bay
    if (booking.assignedBay != null && !booking.isCarpet) {
      _occupyBay(booking.assignedBay!, booking);
    }
    return booking;
  }

  @override
  Future<WashBooking> updateWashStatus(String bookingId, WashStatus newStatus) async {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index == -1) {
      throw Exception('Booking $bookingId not found');
    }

    var booking = _bookings[index];
    final oldStatus = booking.status;

    booking = booking.copyWith(
      status: newStatus,
      completedAt: newStatus == WashStatus.completed ? DateTime.now() : booking.completedAt,
    );

    // If marked completed, free bay and trigger automatic commission logging
    if (newStatus == WashStatus.completed && oldStatus != WashStatus.completed) {
      if (booking.assignedBay != null && !booking.isCarpet) {
        _freeBay(booking.assignedBay!);
      }

      // Automatic washer commission logging if already paid
      if (!booking.commissionLogged && booking.payment.isPaid) {
        _triggerCommissionLog(booking);
        booking = booking.copyWith(commissionLogged: true);
      }
    }

    _bookings[index] = booking;
    return booking;
  }

  @override
  Future<WashBooking> assignBayAndWasher({
    required String bookingId,
    required BayType bay,
    required String washerId,
    required String washerName,
  }) async {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index == -1) {
      throw Exception('Booking $bookingId not found');
    }

    var booking = _bookings[index];

    // If previously in a different bay, free that bay
    if (booking.assignedBay != null && booking.assignedBay != bay) {
      _freeBay(booking.assignedBay!);
    }

    booking = booking.copyWith(
      assignedBay: bay,
      assignedWasherId: washerId,
      assignedWasherName: washerName,
      status: (booking.status == WashStatus.pending || booking.status == WashStatus.confirmed)
          ? WashStatus.assignedToBay
          : booking.status,
    );

    _occupyBay(bay, booking);
    _setWasherBusy(washerId, true);

    _bookings[index] = booking;
    return booking;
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
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index == -1) {
      throw Exception('Booking $bookingId not found');
    }

    final booking = _bookings[index];
    final updatedPayment = booking.payment.copyWith(
      isPaid: true,
      method: method,
      amount: amount,
      tipAmount: tipAmount,
      transactionRef: transactionRef,
      receiptScreenshot: receiptScreenshot,
      paidAt: paidAt ?? DateTime.now(),
      splitCashAmount: splitCashAmount,
      splitDigitalAmount: splitDigitalAmount,
      overpaymentAction: overpaymentAction,
      verificationStatus: verificationStatus,
      collectedByRole: collectedByRole,
      collectedByName: collectedByName,
      paidToPhone: paidToPhone,
      splitDigitalMethod: splitDigitalMethod,
    );

    var updatedBooking = booking.copyWith(payment: updatedPayment);

    // Automatic washer commission logging upon payment for completed vehicle
    if (updatedBooking.status == WashStatus.completed && !updatedBooking.commissionLogged) {
      _triggerCommissionLog(updatedBooking);
      updatedBooking = updatedBooking.copyWith(commissionLogged: true);
    }

    _bookings[index] = updatedBooking;

    // Cross-reference and match any pending incoming bank SMS
    if (transactionRef != null && transactionRef.trim().isNotEmpty) {
      final cleanRef = transactionRef.trim().toLowerCase();
      final matchIdx = _bankIncomingTransactions.indexWhere((t) => t.refNo.trim().toLowerCase() == cleanRef);
      if (matchIdx != -1) {
        _bankIncomingTransactions[matchIdx] = _bankIncomingTransactions[matchIdx].copyWith(
          matchStatus: 'matched',
          matchedBookingId: bookingId,
        );
      }
    }

    return updatedBooking;
  }

  @override
  Future<WashBooking?> setBookingPaymentConfirmation({
    required String bookingId,
    required String status,
    required String confirmedBy,
    required DateTime confirmedAt,
  }) async {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index == -1) return null;
    final b = _bookings[index];
    final updated = b.copyWith(
      payment: b.payment.copyWith(confirmStatus: status, confirmedBy: confirmedBy, confirmedAt: confirmedAt),
    );
    _bookings[index] = updated;
    return updated;
  }

  @override
  Future<WashBooking> postponeBooking({
    required String bookingId,
    required DateTime nextScheduledTime,
    String? reason,
    String? postponedByRole,
  }) async {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index == -1) {
      throw Exception('Booking $bookingId not found');
    }
    final booking = _bookings[index];
    if (booking.assignedBay != null && !booking.isCarpet) {
      _freeBay(booking.assignedBay!);
    }
    final updated = booking.copyWith(
      isPostponed: true,
      postponedReason: (reason != null && reason.trim().isNotEmpty) ? reason.trim() : booking.postponedReason,
      postponedAt: DateTime.now(),
      postponedByRole: postponedByRole ?? booking.postponedByRole,
      scheduledTime: nextScheduledTime,
      clearAssignedBay: true,
    );
    _bookings[index] = updated;
    return updated;
  }

  @override
  Future<WashBooking> handoverBookingToManager({
    required String bookingId,
    required String handedOverBy,
    String? note,
  }) async {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index == -1) {
      throw Exception('Booking $bookingId not found');
    }
    final booking = _bookings[index];
    final updated = booking.copyWith(
      isHandedOverToManager: true,
      handedOverBy: handedOverBy.trim().isNotEmpty ? handedOverBy.trim() : 'Cashier',
      handoverNote: (note != null && note.trim().isNotEmpty) ? note.trim() : booking.handoverNote,
      handedOverAt: DateTime.now(),
    );
    _bookings[index] = updated;
    return updated;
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
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index == -1) {
      throw Exception('Booking $bookingId not found');
    }
    final existing = _bookings[index];
    final effectivePackage = package ?? existing.package;
    final effectiveCarType = carType ?? existing.carType;
    final effectivePrice = customTotalPrice ?? (customTotalPrice != null ? customTotalPrice : existing.customTotalPrice ?? effectivePackage.getPriceFor(effectiveCarType));

    // If already paid, sync payment amount with updated price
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
    _bookings[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteBooking(String bookingId) async {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      final booking = _bookings[index];
      if (booking.assignedBay != null && !booking.isCarpet) {
        _freeBay(booking.assignedBay!);
      }
      _bookings.removeAt(index);
    }
  }

  @override
  Future<void> clearAllBookings() async {
    _bookings.clear();
    _commissionLogs.clear();
    _dailyClosings.clear();
    _dailyHandovers.clear();
    _stockTransactions.clear();
    _consumables = List.from(InitialInventorySeed.getConsumables());
    _bays = _bays.map((b) => b.copyWith(
      status: BayStatus.vacant,
      activeBookingId: null,
      activeLicensePlate: null,
      assignedWasherName: null,
    )).toList();
  }

  @override
  Future<List<StationBay>> getBays() async {
    return List.unmodifiable(_bays);
  }

  @override
  Future<List<WashPackage>> getPackages() async {
    return List.unmodifiable(_packages);
  }

  @override
  Future<void> updatePackagePrice(String packageId, CarType carType, double newPrice) async {
    final index = _packages.indexWhere((p) => p.id == packageId);
    if (index != -1) {
      _packages[index] = _packages[index].updatePrice(carType, newPrice);
    }
  }

  @override
  Future<List<CarWashServiceItem>> getServiceItems() async {
    return List.unmodifiable(_serviceItems);
  }

  @override
  Future<void> saveServiceItems(List<CarWashServiceItem> items) async {
    _serviceItems = List.from(items);
  }

  @override
  Future<List<StaffMember>> getStaffMembers() async {
    return List.unmodifiable(_staff);
  }

  @override
  Future<void> updateStaffSalary(String staffId, double baseSalary, double commissionRate) async {
    final index = _staff.indexWhere((s) => s.id == staffId);
    if (index != -1) {
      _staff[index] = _staff[index].copyWith(
        baseSalaryMonthlyETB: baseSalary,
        commissionRate: commissionRate,
      );
    }
  }

  @override
  Future<void> addStaffMember(StaffMember member) async {
    _staff.add(member);
  }

  @override
  Future<void> deleteStaffMember(String staffId) async {
    _staff.removeWhere((s) => s.id == staffId);
  }

  @override
  Future<List<CommissionLog>> getCommissionLogs() async {
    return List.unmodifiable(_commissionLogs);
  }

  @override
  Future<List<StaffCredential>> getStaffCredentials() async {
    return List.unmodifiable(_credentials);
  }

  @override
  Future<bool> verifyStaffPin(UserRole role, String enteredPin) async {
    return StaffAuthenticator.authenticate(
      role: role,
      enteredPin: enteredPin,
      credentials: _credentials,
    );
  }

  @override
  Future<bool> checkStaffPin(UserRole role, String enteredPin) => verifyStaffPin(role, enteredPin);

  @override
  Future<void> updateStaffCredential(String id, String pin, String fullName) async {
    int index = _credentials.indexWhere((c) => c.id == id);
    if (index == -1) {
      index = _credentials.indexWhere((c) =>
          c.role.name.toLowerCase() == id.toLowerCase() ||
          id.toLowerCase().contains(c.role.name.toLowerCase()) ||
          c.username.toLowerCase() == id.toLowerCase());
    }
    if (index != -1) {
      _credentials[index] = _credentials[index].copyWith(
        pin: pin,
        fullName: fullName,
      );
      _persistLocalCredentials();
    }
  }

  @override
  Future<void> addStaffCredential(StaffCredential cred) async {
    _credentials.add(cred);
    _persistLocalCredentials();
  }

  @override
  Future<void> deleteStaffCredential(String id) async {
    _credentials.removeWhere((c) => c.id == id);
    _persistLocalCredentials();
  }

  final List<DailyFinancialClosing> _dailyClosings = [];

  // In-memory repository (tests / prototypes): no Supabase session, no queue.
  @override
  StaffSession? get currentStaffSession => null;

  @override
  String? get lastAuthFailure => null;

  @override
  int get pendingWriteCount => 0;

  @override
  Future<int> flushPendingWrites() async => 0;

  @override
  Future<void> signOutStaff() async {}

  @override
  Future<List<WashBooking>?> getPublicQueueSnapshot() async => null;

  @override
  Future<WashBooking?> findCustomerBooking({required String code, String plate = ''}) async => null;

  @override
  Future<void> saveTrackCode(String bookingId, String code) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    if (i != -1) _bookings[i] = _bookings[i].copyWith(trackCode: code);
  }

  @override
  String? get lastClosingSyncError => null;

  @override
  void clearClosingSyncError() {}

  @override
  Future<List<DailyFinancialClosing>> getDailyFinancialClosings() async {
    return List.unmodifiable(_dailyClosings);
  }

  @override
  Future<void> saveDailyFinancialClosing(DailyFinancialClosing closing) async {
    _dailyClosings.removeWhere((c) => c.id == closing.id);
    _dailyClosings.insert(0, closing);
  }

  @override
  Future<void> deleteDailyFinancialClosing(String id) async {
    _dailyClosings.removeWhere((c) => c.id == id);
  }

  final List<CommissionDisbursement> _commissionDisbursements = [];

  @override
  Future<List<CommissionDisbursement>> getCommissionDisbursements(DateTime day) async {
    final key = CommissionDisbursement.dateKey(day);
    return _commissionDisbursements.where((d) => CommissionDisbursement.dateKey(d.shiftDate) == key).toList();
  }

  @override
  Future<void> saveCommissionDisbursement(CommissionDisbursement record) async {
    _commissionDisbursements.removeWhere((d) => d.id == record.id);
    _commissionDisbursements.add(record);
  }

  @override
  Future<void> saveBookingTeam(WashBooking booking) async {
    final i = _bookings.indexWhere((b) => b.id == booking.id);
    if (i == -1) return;
    _bookings[i] = _bookings[i].copyWith(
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
  }

  @override
  Future<void> savePaymentCorrection(WashBooking booking) async {
    final i = _bookings.indexWhere((b) => b.id == booking.id);
    if (i == -1 || !_bookings[i].payment.isPaid) return;
    _bookings[i] = _bookings[i].copyWith(payment: booking.payment.copyWith(amount: _bookings[i].payment.amount));
  }

  final List<MissedCarRequest> _missedCars = [];

  @override
  Future<List<MissedCarRequest>> getMissedCarRequests() async {
    final list = List<MissedCarRequest>.from(_missedCars);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<void> addMissedCarRequest(MissedCarRequest request) async {
    _missedCars.removeWhere((r) => r.id == request.id);
    _missedCars.add(request);
  }

  @override
  Future<void> updateMissedCarRequest(MissedCarRequest request) async {
    _missedCars.removeWhere((r) => r.id == request.id);
    _missedCars.add(request);
  }

  final Map<String, WasherShiftAttendance> _shiftAttendance = {};

  @override
  Future<List<WasherShiftAttendance>> getWasherShiftAttendance(DateTime day) async {
    final key = WasherShiftAttendance.dateKey(day);
    return _shiftAttendance.values.where((a) => WasherShiftAttendance.dateKey(a.shiftDate) == key).toList();
  }

  @override
  Future<void> saveWasherShiftAttendance(List<WasherShiftAttendance> records) async {
    for (final r in records) {
      _shiftAttendance[r.id] = r;
    }
  }

  // --- Helper state management methods ---

  void _occupyBay(BayType bayType, WashBooking booking) {
    final index = _bays.indexWhere((b) => b.type == bayType);
    if (index != -1) {
      _bays[index] = _bays[index].copyWith(
        status: BayStatus.occupied,
        activeBookingId: booking.id,
        activeLicensePlate: booking.licensePlate,
        assignedWasherName: booking.assignedWasherName,
        startedAt: DateTime.now(),
      );
    }
  }

  void _freeBay(BayType bayType) {
    final index = _bays.indexWhere((b) => b.type == bayType);
    if (index != -1) {
      _bays[index] = _bays[index].copyWith(
        status: BayStatus.vacant,
        clearActive: true,
      );
    }
  }

  void _setWasherBusy(String staffId, bool isBusy) {
    final index = _staff.indexWhere((s) => s.id == staffId);
    if (index != -1) {
      _staff[index] = _staff[index].copyWith(isAvailable: !isBusy);
    }
  }

  void _triggerCommissionLog(WashBooking booking) {
    final staffIndex = booking.assignedWasherId != null
        ? _staff.indexWhere((s) => s.id == booking.assignedWasherId)
        : -1;
    final washerId = booking.assignedWasherId ?? 'team-pool';
    final washerName = (booking.assignedWasherName != null && booking.assignedWasherName!.trim().isNotEmpty)
        ? booking.assignedWasherName!.trim()
        : (staffIndex != -1 ? _staff[staffIndex].name : 'Washer Team Pool');
    final commissionRate = staffIndex != -1 ? _staff[staffIndex].commissionRate : 0.15;
    // Deduct 15% VAT before calculating washer commission
    final commissionEarned = (booking.totalPrice * 0.85) * commissionRate;

    final log = CommissionLog(
      id: 'COM-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      bookingId: booking.id,
      washerId: washerId,
      washerName: washerName,
      carPlate: booking.licensePlate,
      carType: booking.carType,
      servicePackageName: booking.package.name,
      totalWashPriceETB: booking.totalPrice,
      commissionRate: commissionRate,
      commissionEarnedETB: commissionEarned,
      completedAt: DateTime.now(),
    );

    _commissionLogs.insert(0, log);

    // Update staff stats
    if (staffIndex != -1) {
      final staff = _staff[staffIndex];
      _staff[staffIndex] = staff.copyWith(
        isAvailable: true,
        completedWashesCount: staff.completedWashesCount + 1,
        totalCommissionEarnedETB: staff.totalCommissionEarnedETB + commissionEarned,
      );
    }
  }

  Map<String, dynamic> _pricingConfig = {};

  Map<String, dynamic> _adminNoted = {};

  @override
  Future<Map<String, dynamic>> getAdminNoted() async => Map<String, dynamic>.from(_adminNoted);

  @override
  Future<void> saveAdminNoted(Map<String, dynamic> noted) async {
    _adminNoted = Map<String, dynamic>.from(noted);
  }

  @override
  Future<Map<String, dynamic>> getPricingAndCommissionConfig() async {
    return Map<String, dynamic>.from(_pricingConfig);
  }

  @override
  Future<void> savePricingAndCommissionConfig(Map<String, dynamic> config) async {
    _pricingConfig = Map<String, dynamic>.from(config);
  }

  String _customerPhoneBookingNumber = '0910046553';
  List<CustomerFeedback> _customerFeedback = [];

  @override
  Future<List<TikTokAdVideo>> getTikTokReels() async {
    return List.unmodifiable(_tiktokReels);
  }

  @override
  Future<void> saveTikTokReels(List<TikTokAdVideo> reels) async {
    _tiktokReels = List.from(reels);
  }

  @override
  Future<String> getCustomerPhoneBookingNumber() async {
    return _customerPhoneBookingNumber;
  }

  @override
  Future<void> saveCustomerPhoneBookingNumber(String phone) async {
    _customerPhoneBookingNumber = phone.trim();
  }

  @override
  Future<List<CustomerFeedback>> getCustomerFeedback() async {
    return List.unmodifiable(_customerFeedback);
  }

  @override
  Future<void> saveCustomerFeedback(List<CustomerFeedback> feedbackList) async {
    _customerFeedback = List.from(feedbackList);
  }

  /// No AI server in the in-memory repository: the local engine answers.
  @override
  Future<Map<String, dynamic>?> askAiServer(Map<String, dynamic> request) async => null;

  @override
  Future<List<FixedAsset>> getFixedAssets() async {
    return List.unmodifiable(_fixedAssets);
  }

  @override
  Future<void> saveFixedAsset(FixedAsset asset) async {
    final idx = _fixedAssets.indexWhere((a) => a.id == asset.id);
    if (idx != -1) {
      _fixedAssets[idx] = asset;
    } else {
      _fixedAssets.add(asset);
    }
  }

  @override
  Future<void> deleteFixedAsset(String id) async {
    _fixedAssets.removeWhere((a) => a.id == id);
  }

  @override
  Future<List<ConsumableItem>> getConsumables() async {
    return List.unmodifiable(_consumables);
  }

  @override
  Future<void> saveConsumable(ConsumableItem item) async {
    final idx = _consumables.indexWhere((c) => c.id == item.id);
    if (idx != -1) {
      _consumables[idx] = item;
    } else {
      _consumables.add(item);
    }
  }

  @override
  Future<void> deleteConsumable(String id) async {
    _consumables.removeWhere((c) => c.id == id);
  }

  @override
  Future<List<DailyHandover>> getDailyHandovers() async {
    return List.unmodifiable(_dailyHandovers);
  }

  @override
  Future<void> saveDailyHandover(DailyHandover handover) async {
    final idx = _dailyHandovers.indexWhere((h) => h.id == handover.id);
    if (idx != -1) {
      _dailyHandovers[idx] = handover;
    } else {
      _dailyHandovers.insert(0, handover);
    }
  }

  @override
  Future<List<StockTransaction>> getStockTransactions() async {
    return List.unmodifiable(StockTransaction.withoutUndone(_stockTransactions));
  }

  @override
  Future<void> recordStockTransaction(StockTransaction tx) async {
    _stockTransactions.insert(0, tx);
  }

  String? _supplyRecipesJson;

  @override
  Future<String?> getSupplyRecipesJson() async => _supplyRecipesJson;

  @override
  Future<void> saveSupplyRecipesJson(String json) async {
    _supplyRecipesJson = json;
  }

  @override
  Future<String?> getSupplyRealUseJson() async => null;

  final List<RetailSaleRecord> _retailSales = [];

  @override
  Future<List<RetailSaleRecord>> getRetailSales() async {
    return List.unmodifiable(_retailSales);
  }

  @override
  Future<void> saveRetailSales(List<RetailSaleRecord> sales) async {
    _retailSales
      ..clear()
      ..addAll(sales);
  }

  final List<ShowerRecord> _showerRecords = [];

  @override
  Future<List<ShowerRecord>> getShowerRecords() async {
    return List.unmodifiable(_showerRecords);
  }

  @override
  Future<void> saveShowerRecords(List<ShowerRecord> records) async {
    _showerRecords
      ..clear()
      ..addAll(records);
  }

  @override
  Future<void> upsertRetailSale(RetailSaleRecord sale) async {
    final i = _retailSales.indexWhere((r) => r.id == sale.id);
    if (i == -1) {
      _retailSales.insert(0, sale);
    } else {
      _retailSales[i] = sale;
    }
  }

  @override
  Future<bool> deleteRetailSaleRecord(String id) async {
    final before = _retailSales.length;
    _retailSales.removeWhere((r) => r.id == id);
    return _retailSales.length < before;
  }

  @override
  Future<void> upsertShowerRecord(ShowerRecord record) async {
    final i = _showerRecords.indexWhere((r) => r.id == record.id);
    if (i == -1) {
      _showerRecords.insert(0, record);
    } else {
      _showerRecords[i] = record;
    }
  }

  @override
  Future<bool> deleteShowerRecordById(String id) async {
    final before = _showerRecords.length;
    _showerRecords.removeWhere((r) => r.id == id);
    return _showerRecords.length < before;
  }

  @override
  Future<bool> deleteBookingCompletely(String bookingId) async {
    await deleteBooking(bookingId);
    return true;
  }

  final List<PettyCashExpense> _pettyCashExpenses = [];

  @override
  Future<List<PettyCashExpense>> getPettyCashExpenses() async => List.unmodifiable(_pettyCashExpenses);

  @override
  Future<void> addPettyCashExpense(PettyCashExpense expense) async {
    _pettyCashExpenses.removeWhere((e) => e.id == expense.id);
    _pettyCashExpenses.insert(0, expense);
  }

  /// Local copy of the server list (cache for offline use).
  Future<void> replacePettyCashExpenses(List<PettyCashExpense> list) async {
    _pettyCashExpenses
      ..clear()
      ..addAll(list);
  }

  final List<DeletedRecord> _deletedRecords = [];

  @override
  Future<List<DeletedRecord>> getDeletedRecords() async => List.unmodifiable(_deletedRecords);

  @override
  Future<void> addDeletedRecord(DeletedRecord record) async {
    _deletedRecords.removeWhere((r) => r.id == record.id);
    _deletedRecords.insert(0, record);
  }

  final List<PendingApprovalRequest> _pendingApprovals = [];

  @override
  Future<List<PendingApprovalRequest>> getPendingApprovals() async => List.unmodifiable(_pendingApprovals);

  @override
  Future<void> addPendingApproval(PendingApprovalRequest request) async {
    _pendingApprovals.removeWhere((r) => r.id == request.id);
    _pendingApprovals.insert(0, request);
  }

  @override
  Future<bool> decidePendingApproval(String id, {required bool approved, required String decidedBy}) async {
    final before = _pendingApprovals.length;
    _pendingApprovals.removeWhere((r) => r.id == id);
    return _pendingApprovals.length < before;
  }

  /// Local copy of the server list (cache for offline use).
  Future<void> replacePendingApprovals(List<PendingApprovalRequest> list) async {
    _pendingApprovals
      ..clear()
      ..addAll(list);
  }

  final List<SalaryPayment> _salaryPayments = [];

  @override
  Future<List<SalaryPayment>> getSalaryPayments(DateTime fromMonth, DateTime toMonth) async {
    final a = SalaryPayment.monthStart(fromMonth);
    final b = SalaryPayment.monthStart(toMonth);
    return _salaryPayments.where((p) {
      final m = SalaryPayment.monthStart(p.payMonth);
      return !m.isBefore(a) && !m.isAfter(b);
    }).toList();
  }

  @override
  Future<bool> saveSalaryPayment(SalaryPayment payment) async {
    _salaryPayments.removeWhere((p) => p.id == payment.id);
    _salaryPayments.add(payment);
    return true;
  }

  /// Local copy of the server list for some months (cache for offline use).
  Future<void> replaceSalaryPayments(DateTime fromMonth, DateTime toMonth, List<SalaryPayment> list) async {
    final a = SalaryPayment.monthStart(fromMonth);
    final b = SalaryPayment.monthStart(toMonth);
    _salaryPayments
      ..removeWhere((p) {
        final m = SalaryPayment.monthStart(p.payMonth);
        return !m.isBefore(a) && !m.isAfter(b);
      })
      ..addAll(list);
  }

  @override
  Future<Map<String, int>> getStaffAbsentDays(DateTime from, DateTime toExclusive) async {
    final days = <String, Set<String>>{};
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(toExclusive.year, toExclusive.month, toExclusive.day);
    for (final a in _shiftAttendance.values) {
      final d = DateTime(a.shiftDate.year, a.shiftDate.month, a.shiftDate.day);
      if (a.isPresent || d.isBefore(start) || !d.isBefore(end)) continue;
      days.putIfAbsent(a.washerId, () => <String>{}).add(WasherShiftAttendance.dateKey(d));
    }
    return {for (final e in days.entries) e.key: e.value.length};
  }

  @override
  Future<List<CommissionDisbursement>> getCommissionDisbursementsInRange(DateTime from, DateTime toExclusive) async {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(toExclusive.year, toExclusive.month, toExclusive.day);
    return _commissionDisbursements.where((d) {
      final day = DateTime(d.shiftDate.year, d.shiftDate.month, d.shiftDate.day);
      return !day.isBefore(start) && day.isBefore(end);
    }).toList();
  }

  @override
  Future<List<WashBooking>> getPaidBookingsInRange(DateTime from, DateTime toInclusive) async =>
      _bookings.where((b) {
        final t = b.payment.paidAt ?? b.completedAt ?? b.createdAt;
        return b.payment.isPaid && !t.isBefore(from) && !t.isAfter(toInclusive);
      }).toList();

  final List<AccountTransfer> _accountTransfers = [];

  @override
  Future<List<AccountTransfer>> getAccountTransfersInRange(DateTime from, DateTime toExclusive) async =>
      _accountTransfers.where((t) => !t.at.isBefore(from) && t.at.isBefore(toExclusive)).toList();

  @override
  Future<void> insertAccountTransfer(AccountTransfer transfer) async {
    _accountTransfers.removeWhere((t) => t.id == transfer.id);
    _accountTransfers.add(transfer);
  }

  @override
  Future<List<AccountTransfer>> getPendingAccountTransfers() async =>
      (_accountTransfers.where((t) => t.isPending).toList()..sort((a, b) => b.at.compareTo(a.at)));

  @override
  Future<void> confirmAccountTransfer(AccountTransfer confirmed) async {
    final i = _accountTransfers.indexWhere((t) => t.id == confirmed.id);
    if (i == -1) {
      _accountTransfers.add(confirmed);
    } else {
      _accountTransfers[i] = confirmed;
    }
  }

  final List<MonthlyExpense> _monthlyExpenses = [];
  final List<TipPayoutSheet> _tipSheets = [];
  final List<HeldCash> _heldCash = [];
  final List<RetailDeskLine> _retailDeskLines = [];

  @override
  Future<List<RetailDeskLine>> getRetailDeskLines(DateTime since) async =>
      _retailDeskLines.where((l) => !l.isConfirmed || !(l.confirmedAt ?? l.issuedAt).isBefore(since)).toList();

  @override
  Future<void> upsertRetailDeskLine(RetailDeskLine line) async {
    _retailDeskLines.removeWhere((l) => l.id == line.id);
    _retailDeskLines.add(line);
  }

  @override
  Future<void> updateRetailDeskLine(RetailDeskLine line) => upsertRetailDeskLine(line);

  @override
  Future<bool> claimRetailReturn(String lineId) async {
    final i = _retailDeskLines.indexWhere((l) => l.id == lineId);
    if (i == -1) return true; // a line only this device knows
    if (_retailDeskLines[i].returnApplied) return false;
    _retailDeskLines[i] = _retailDeskLines[i].copyWith(returnApplied: true);
    return true;
  }

  final List<StockPurchase> _purchases = [];
  final Map<String, String> _purchaseInvoices = {};
  final List<StockWriteOff> _writeOffs = [];

  @override
  Future<List<StockPurchase>> getStockPurchases(DateTime since) async =>
      _purchases.where((p) => p.isPending || !p.createdAt.isBefore(since)).toList();

  @override
  Future<void> insertStockPurchase(StockPurchase purchase, {String? invoicePhoto}) async {
    _purchases.removeWhere((p) => p.id == purchase.id);
    _purchases.insert(0, purchase);
    if (invoicePhoto != null) _purchaseInvoices[purchase.id] = invoicePhoto;
  }

  @override
  Future<void> updateStockPurchase(StockPurchase purchase) async {
    final i = _purchases.indexWhere((p) => p.id == purchase.id);
    if (i == -1) {
      _purchases.insert(0, purchase);
    } else {
      _purchases[i] = purchase;
    }
  }

  @override
  Future<String?> getStockPurchaseInvoice(String id) async => _purchaseInvoices[id];

  @override
  Future<List<StockWriteOff>> getStockWriteOffs(DateTime since) async =>
      _writeOffs.where((w) => w.isPending || !(w.decidedAt ?? w.requestedAt).isBefore(since)).toList();

  @override
  Future<void> insertStockWriteOff(StockWriteOff w) async {
    _writeOffs.removeWhere((x) => x.id == w.id);
    _writeOffs.insert(0, w);
  }

  @override
  Future<void> updateStockWriteOff(StockWriteOff w) => insertStockWriteOff(w);

  final List<StorekeeperClosing> _skClosings = [];
  final Map<String, String> _skSheets = {};

  @override
  Future<List<StorekeeperClosing>> getStorekeeperClosings(DateTime since) async =>
      _skClosings.where((c) => !c.closedAt.isBefore(since)).toList();

  @override
  Future<void> insertStorekeeperClosing(StorekeeperClosing c, {String? sheetPhoto}) async {
    _skClosings.removeWhere((x) => x.id == c.id);
    _skClosings.insert(0, c);
    if (sheetPhoto != null) _skSheets[c.id] = sheetPhoto;
  }

  @override
  Future<void> attachStorekeeperClosingSheet(StorekeeperClosing c, String sheetPhoto) async {
    _skSheets[c.id] = sheetPhoto;
    final i = _skClosings.indexWhere((x) => x.id == c.id);
    if (i != -1) _skClosings[i] = c;
  }

  final List<StoreRequest> _storeRequests = [];

  @override
  Future<List<StoreRequest>> getStoreRequests() async => List.of(_storeRequests);

  @override
  Future<void> saveStoreRequest(StoreRequest r) async {
    _storeRequests.removeWhere((x) => x.id == r.id);
    _storeRequests.insert(0, r);
  }

  final List<CreditCustomer> _creditCustomers = [];
  final List<CreditWash> _creditWashes = [];
  final List<CreditPayment> _creditPayments = [];

  @override
  Future<List<CreditCustomer>> getCreditCustomers() async => List.of(_creditCustomers);

  @override
  Future<void> saveCreditCustomer(CreditCustomer c) async {
    final i = _creditCustomers.indexWhere((x) => x.id == c.id);
    if (i == -1) {
      _creditCustomers.add(c);
    } else {
      _creditCustomers[i] = c;
    }
  }

  @override
  Future<String?> creditCouponUsedBy(String customerId, int couponNo) async =>
      _creditWashes.where((w) => w.customerId == customerId && w.couponNo == couponNo).firstOrNull?.bookingId;

  @override
  Future<String?> saveCreditWash(CreditWash w) async {
    _creditWashes.removeWhere((x) => x.customerId == w.customerId && x.couponNo == w.couponNo);
    _creditWashes.insert(0, w);
    return w.couponPhoto;
  }

  @override
  Future<List<CreditWash>> getCreditWashes({String? customerId, DateTime? from, DateTime? to, int limit = 200}) async {
    return _creditWashes
        .where((w) =>
            (customerId == null || w.customerId == customerId) &&
            (from == null || !w.washedAt.isBefore(from)) &&
            (to == null || w.washedAt.isBefore(to)))
        .take(limit)
        .toList();
  }

  @override
  Future<void> saveCreditPayment(CreditPayment p) async {
    _creditPayments.removeWhere((x) => x.id == p.id);
    _creditPayments.insert(0, p);
  }

  @override
  Future<List<CreditPayment>> getCreditPayments({String? customerId, int limit = 200}) async =>
      _creditPayments.where((p) => customerId == null || p.customerId == customerId).take(limit).toList();

  @override
  Future<Map<String, CreditBalance>?> getCreditBalances() async {
    final out = <String, CreditBalance>{};
    for (final c in _creditCustomers) {
      final w = _creditWashes.where((x) => x.customerId == c.id);
      final paid = _creditPayments.where((x) => x.customerId == c.id).fold<double>(0, (s, x) => s + x.amount);
      out[c.id] = CreditBalance(washed: w.fold<double>(0, (s, x) => s + x.amount), cars: w.length, paid: paid);
    }
    return out;
  }

  @override
  Future<({Map<String, dynamic>? rules, List<LoyaltyVisit> visits})?> getCarLoyalty(String plate) async {
    String norm(String p) => p.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final key = norm(plate);
    final visits = _bookings
        .where((b) =>
            norm(b.licensePlate) == key &&
            b.payment.isPaid &&
            !b.isCarpet &&
            b.status != WashStatus.cancelled &&
            !b.payment.isCredit &&
            !b.payment.isRefunded)
        .map((b) => LoyaltyVisit(b.createdAt, b.totalPrice))
        .toList();
    final rules = _pricingConfig['loyalty'];
    return (rules: rules is Map ? Map<String, dynamic>.from(rules) : null, visits: visits);
  }

  @override
  Future<List<({String plate, String name, String phone, List<LoyaltyVisit> visits})>?> getLoyaltyCars(DateTime since) async {
    String norm(String p) => p.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final counted = _bookings.where((b) =>
        norm(b.licensePlate).length >= 3 &&
        b.payment.isPaid &&
        !b.isCarpet &&
        b.status != WashStatus.cancelled &&
        !b.payment.isCredit &&
        !b.payment.isRefunded);
    final byPlate = <String, List<WashBooking>>{};
    for (final b in counted) {
      byPlate.putIfAbsent(norm(b.licensePlate), () => []).add(b);
    }
    return [
      for (final e in byPlate.entries)
        if (e.value.any((b) => !b.createdAt.isBefore(since)))
          (() {
            final latest = e.value.reduce((a, b) => a.createdAt.isAfter(b.createdAt) ? a : b);
            return (
              plate: latest.licensePlate,
              name: latest.customerName,
              phone: latest.customerPhone,
              visits: [for (final b in e.value) LoyaltyVisit(b.createdAt, b.totalPrice)],
            );
          })(),
    ];
  }

  @override
  Future<void> saveOnAccountPayment(WashBooking booking) async {
    final i = _bookings.indexWhere((b) => b.id == booking.id);
    if (i == -1 || _bookings[i].payment.isPaid) return;
    _bookings[i] = _bookings[i].copyWith(payment: booking.payment);
  }

  @override
  Future<void> updateStorekeeperClosing(StorekeeperClosing c, {String? sheetPhoto}) =>
      insertStorekeeperClosing(c, sheetPhoto: sheetPhoto);

  @override
  Future<String?> getStorekeeperClosingSheet(String id) async => _skSheets[id];

  // Shop items table: on this device the app's own list is the record (the server table
  // is used only when signed in to Supabase), so these keep nothing.
  @override
  Future<List<RetailItem>?> getRetailItems() async => null;

  @override
  Future<void> saveRetailItem(RetailItem item, {int sortOrder = 0}) async {}

  @override
  Future<void> deleteRetailItemRow(String id) async {}

  @override
  Future<int?> adjustRetailStock(String itemId, int delta, {double? unitCost}) async => null;

  @override
  Future<Map<String, int>?> getStationChanges() async => null;

  @override
  Future<BookingChanges?> getBookingChanges() async => null;

  @override
  Future<List<WashBooking>> getPaidTippedBookings(DateTime since) async => _bookings
      .where((b) => b.payment.isPaid && b.payment.tipAmount > 0 && !(b.payment.paidAt ?? b.createdAt).isBefore(since))
      .toList();

  @override
  Future<BankIncomingTransaction?> getBankSmsByRef(String ref) async {
    final r = ref.trim().toLowerCase();
    return (await getBankIncomingTransactions()).where((t) => t.refNo.trim().toLowerCase() == r).firstOrNull;
  }

  @override
  List<PendingWrite> get refusedSaves => const [];

  @override
  Future<bool> retryRefusedSave(int index) async => false;

  @override
  void dismissRefusedSave(int index) {}

  @override
  Future<List<ShowerRecord>> getShowerRecordsInRange(DateTime from, DateTime to) async =>
      _showerRecords.where((r) => !r.recordedAt.isBefore(from) && !r.recordedAt.isAfter(to)).toList();

  @override
  Future<List<RetailSaleRecord>> getRetailSalesInRange(DateTime from, DateTime to) async =>
      _retailSales.where((r) => !r.recordedAt.isBefore(from) && !r.recordedAt.isAfter(to)).toList();

  @override
  Future<List<PettyCashExpense>> getPettyCashInRange(DateTime from, DateTime to) async =>
      _pettyCashExpenses.where((e) => !e.loggedAt.isBefore(from) && !e.loggedAt.isAfter(to)).toList();

  final List<ShowerBatch> _showerBatches = [];

  @override
  Future<List<ShowerBatch>> getShowerBatches() async {
    // Same count as the server: shower persons of the desk (and all desks for soaps)
    // recorded since an open batch was given.
    return [
      for (final b in _showerBatches)
        if (!b.isOpen)
          b
        else
          () {
            final recs = _showerRecords.where((r) =>
                !r.recordedAt.isBefore(b.issuedAt) &&
                (b.holder == ShowerBatch.storekeeper || ShowerBatch.deskOfRole(r.recordedByRole) == b.holder));
            return b.copyWith(
              usedPersons: recs.fold<int>(0, (s, r) => s + r.userCount),
              usedAmount: recs.fold<double>(0, (s, r) => s + r.totalAmount),
            );
          }(),
    ];
  }

  @override
  Future<void> insertShowerBatch(ShowerBatch batch) async {
    if (_showerBatches.any((b) => b.isOpen && b.holder == batch.holder)) {
      throw StateError('open batch exists');
    }
    _showerBatches.insert(0, batch);
  }

  @override
  Future<void> closeShowerBatch(ShowerBatch batch) async {
    final i = _showerBatches.indexWhere((b) => b.id == batch.id);
    if (i != -1) _showerBatches[i] = batch;
  }
  final List<BankDepositRecord> _deposits = [];

  @override
  Future<List<BankDepositRecord>> getBankDeposits(DateTime since) async =>
      _deposits.where((d) => !d.depositedAt.isBefore(since)).toList();

  @override
  Future<String?> getBankDepositPhoto(String id) async => _deposits.where((d) => d.id == id).firstOrNull?.receiptScreenshot;

  @override
  Future<void> insertBankDeposit(BankDepositRecord deposit) async {
    _deposits.removeWhere((d) => d.id == deposit.id);
    _deposits.add(deposit);
  }

  @override
  Future<List<HeldCash>> getHeldCash(DateTime since) async =>
      _heldCash.where((h) => !h.settled || !(h.settledAt ?? h.heldSince).isBefore(since)).toList();

  @override
  Future<String?> getHeldCashProof(String id) async => _heldCash.where((h) => h.id == id).firstOrNull?.proofImage;

  @override
  Future<void> upsertHeldCash(HeldCash held) async {
    _heldCash.removeWhere((h) => h.id == held.id);
    _heldCash.add(held);
  }

  @override
  Future<List<TipPayoutSheet>> getTipPayoutSheets(DateTime from) async =>
      _tipSheets.where((t) => !t.paidAt.isBefore(from)).toList();

  @override
  Future<String?> getTipPayoutSheetImage(String id) async =>
      _tipSheets.where((t) => t.id == id).firstOrNull?.sheetImage;

  @override
  Future<void> insertTipPayoutSheet(TipPayoutSheet sheet) async {
    _tipSheets.removeWhere((t) => t.id == sheet.id);
    _tipSheets.add(sheet);
  }

  @override
  Future<List<MonthlyExpense>> getMonthlyExpenses(DateTime fromMonth, DateTime toMonth) async {
    final a = MonthlyExpense.monthStart(fromMonth);
    final b = MonthlyExpense.monthStart(toMonth);
    return _monthlyExpenses.where((e) => !e.month.isBefore(a) && !e.month.isAfter(b)).toList();
  }

  @override
  Future<void> upsertMonthlyExpense(MonthlyExpense expense) async {
    _monthlyExpenses.removeWhere((e) => e.month == expense.month && e.category == expense.category);
    _monthlyExpenses.add(expense);
  }

  /// Local copy of the server list (cache for offline use).
  Future<void> replaceDeletedRecords(List<DeletedRecord> list) async {
    _deletedRecords
      ..clear()
      ..addAll(list);
  }

  @override
  Future<void> unmatchBankSmsForBooking(String bookingId) async {}

  final List<StaffActionEvent> _staffActions = [];

  @override
  Future<List<StaffActionEvent>> getStaffActions() async {
    return List.unmodifiable(_staffActions);
  }

  @override
  Future<void> saveStaffActions(List<StaffActionEvent> actions) async {
    _staffActions
      ..clear()
      ..addAll(actions);
  }

  @override
  Future<Map<String, dynamic>> checkStationSyncTimestamps() async {
    final latestClosing = _dailyClosings.isNotEmpty ? _dailyClosings.first : null;
    final latestBooking = _bookings.isNotEmpty ? _bookings.first : null;
    return {
      'closingId': latestClosing?.id,
      'closingClosedAt': latestClosing?.closedAt.toIso8601String(),
      'closingNotes': latestClosing?.notes,
      'bookingId': latestBooking?.id,
      'bookingStatus': latestBooking?.status.name,
      'bookingUpdatedAt': DateTime.now().toIso8601String(),
    };
  }

  // --- DIGITAL PAYMENTS & SENTINEL ---
  final List<BankIncomingTransaction> _bankIncomingTransactions = [];
  SentinelConfig _sentinelConfig = const SentinelConfig();
  final List<PayGuardPhone> _payGuardPhones = [];

  @override
  Future<List<PayGuardPhone>> getPayGuardPhones() async => List.unmodifiable(_payGuardPhones);

  @override
  Future<String?> setPayGuardToken(String phoneId, String token) async {
    if (token.trim().length < 12) return 'token_too_short';
    final idx = _payGuardPhones.indexWhere((p) => p.id == phoneId);
    if (idx == -1) return 'unknown_phone';
    final p = _payGuardPhones[idx];
    final t = token.trim();
    _payGuardPhones[idx] = PayGuardPhone(
      id: p.id,
      displayName: p.displayName,
      telebirrPhone: p.telebirrPhone,
      cbeAccount: p.cbeAccount,
      reportedName: p.reportedName,
      batteryLevel: p.batteryLevel,
      appVersion: p.appVersion,
      lastHeartbeat: p.lastHeartbeat,
      lastSmsAt: p.lastSmsAt,
      tokenHint: t.substring(t.length - 4),
    );
    return null;
  }

  @override
  Future<List<BankIncomingTransaction>> getBankIncomingTransactions() async {
    return List.unmodifiable(_bankIncomingTransactions);
  }

  @override
  Future<void> deleteBankIncomingTransaction(String id) async {
    _bankIncomingTransactions.removeWhere((t) => t.id == id);
  }

  @override
  Future<void> clearAllBankIncomingTransactions() async {
    _bankIncomingTransactions.clear();
  }

  @override
  Future<void> deleteStationReceipt(String bookingId) async {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx != -1) {
      final b = _bookings[idx];
      _bookings[idx] = b.copyWith(
        payment: b.payment.copyWith(
          clearReceiptScreenshot: true,
          verificationStatus: 'unverified',
        ),
      );
    }
  }

  @override
  Future<void> clearAllStationReceipts() async {
    for (int i = 0; i < _bookings.length; i++) {
      final b = _bookings[i];
      if (b.payment.receiptScreenshot != null) {
        _bookings[i] = b.copyWith(
          payment: b.payment.copyWith(
            clearReceiptScreenshot: true,
            verificationStatus: 'unverified',
          ),
        );
      }
    }
  }

  @override
  Future<SentinelConfig> getSentinelConfig() async {
    return _sentinelConfig;
  }

  @override
  Future<void> updateSentinelConfig(SentinelConfig config) async {
    _sentinelConfig = config;
  }

  @override
  Future<Map<String, dynamic>> ingestBankSms({
    required String provider,
    required String rawSms,
    String? secretToken,
  }) async {
    final cleanProvider = provider.toLowerCase().trim();
    final cleanSms = rawSms.trim();

    String? extractedRef;
    double? extractedAmount;
    String? extractedPayer;
    String? extractedPhone;

    if (cleanProvider == 'telebirr') {
      final amountMatch = RegExp(r'received ETB\s*([0-9,]+\.?[0-9]*)', caseSensitive: false).firstMatch(cleanSms);
      if (amountMatch != null) {
        extractedAmount = double.tryParse(amountMatch.group(1)?.replaceAll(',', '') ?? '');
      }
      final refMatch = RegExp(r'transaction number is\s+([A-Za-z0-9]+)', caseSensitive: false).firstMatch(cleanSms);
      if (refMatch != null) {
        extractedRef = refMatch.group(1);
      }
      final payerMatch = RegExp(r'from\s+([^(]+)\((2519[0-9*]+)\)', caseSensitive: false).firstMatch(cleanSms);
      if (payerMatch != null) {
        extractedPayer = payerMatch.group(1)?.trim();
        extractedPhone = payerMatch.group(2);
      }
    } else if (cleanProvider == 'cbe') {
      final amountMatch = RegExp(r'received ETB\s*([0-9,]+\.?[0-9]*)', caseSensitive: false).firstMatch(cleanSms);
      if (amountMatch != null) {
        extractedAmount = double.tryParse(amountMatch.group(1)?.replaceAll(',', '') ?? '');
      }
      final refMatch = RegExp(r'\b(FT[0-9A-Za-z]{8,14})\b', caseSensitive: false).firstMatch(cleanSms);
      if (refMatch != null) {
        extractedRef = refMatch.group(1);
      } else {
        final urlMatch = RegExp(r'mbreciept\.cbe\.com\.et/([A-Za-z0-9_-]+)', caseSensitive: false).firstMatch(cleanSms);
        if (urlMatch != null) {
          extractedRef = urlMatch.group(1);
        }
      }
      final payerMatch = RegExp(r'\(([A-Za-z\s]+)\)\s+to your account', caseSensitive: false).firstMatch(cleanSms);
      if (payerMatch != null) {
        extractedPayer = payerMatch.group(1)?.trim();
      }
    }

    if (extractedRef == null || extractedAmount == null) {
      return {'success': false, 'error': 'Could not parse SMS'};
    }

    // Check duplicate
    if (_bankIncomingTransactions.any((t) => t.provider == cleanProvider && t.refNo.toLowerCase() == extractedRef!.toLowerCase())) {
      return {'success': true, 'is_duplicate': true, 'ref_no': extractedRef, 'amount': extractedAmount};
    }

    // Match with pending booking
    String? matchedBookingId;
    final bIndex = _bookings.indexWhere((b) =>
        b.payment.transactionRef != null &&
        b.payment.transactionRef!.trim().toLowerCase() == extractedRef!.toLowerCase());

    if (bIndex != -1) {
      matchedBookingId = _bookings[bIndex].id;
      final existingBooking = _bookings[bIndex];
      _bookings[bIndex] = existingBooking.copyWith(
        payment: existingBooking.payment.copyWith(verificationStatus: 'verified'),
      );
    }

    final tx = BankIncomingTransaction(
      id: 'tx-${DateTime.now().millisecondsSinceEpoch}',
      provider: cleanProvider,
      refNo: extractedRef,
      amount: extractedAmount,
      payerName: extractedPayer,
      payerPhone: extractedPhone,
      rawSms: cleanSms,
      matchedBookingId: matchedBookingId,
      matchStatus: matchedBookingId != null ? 'matched' : 'unmatched',
      receivedAt: DateTime.now(),
    );

    _bankIncomingTransactions.insert(0, tx);
    _sentinelConfig = SentinelConfig(
      status: 'online',
      batteryLevel: _sentinelConfig.batteryLevel,
      targetCbeAccount: _sentinelConfig.targetCbeAccount,
      targetTelebirrPhone: _sentinelConfig.targetTelebirrPhone,
      securityMode: _sentinelConfig.securityMode,
      lastHeartbeat: DateTime.now(),
    );

    return {
      'success': true,
      'id': tx.id,
      'provider': cleanProvider,
      'ref_no': extractedRef,
      'amount': extractedAmount,
      'matched_booking_id': matchedBookingId,
      'is_matched': matchedBookingId != null,
    };
  }
}
