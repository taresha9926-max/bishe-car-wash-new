import 'package:bishe_car_wash/features/booking_service/domain/models/loyalty.dart';
import 'package:bishe_car_wash/features/auth_roles/data/pending_write_queue.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_batch.dart';
import 'package:bishe_car_wash/features/admin/domain/models/commission_log.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_desk_line.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_purchase.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_item.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_write_off.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/storekeeper_closing.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/store_request.dart';
import 'package:bishe_car_wash/features/admin/domain/models/credit_customer.dart';
import 'package:bishe_car_wash/features/admin/domain/models/commission_disbursement.dart';
import 'package:bishe_car_wash/features/admin/domain/models/washer_shift_attendance.dart';
import 'package:bishe_car_wash/features/admin/domain/models/missed_car_request.dart';
import 'package:bishe_car_wash/features/admin/domain/models/daily_financial_closing.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_credential.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_member.dart';
import 'package:bishe_car_wash/features/auth_roles/data/staff_session_store.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/bay_station.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_wash_service_item.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_booking.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_package.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/welcome/domain/models/customer_feedback.dart';
import 'package:bishe_car_wash/features/welcome/domain/models/tiktok_ad_video.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/fixed_asset.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/consumable_item.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/daily_handover.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_transaction.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/bank_incoming_transaction.dart';
import 'package:bishe_car_wash/features/admin/domain/models/petty_cash_expense.dart';
import 'package:bishe_car_wash/features/admin/domain/models/deleted_record.dart';
import 'package:bishe_car_wash/features/admin/domain/models/salary_payment.dart';
import 'package:bishe_car_wash/features/admin/domain/models/account_transfer.dart';
import 'package:bishe_car_wash/features/admin/domain/models/monthly_expense.dart';
import 'package:bishe_car_wash/features/admin/domain/models/tip_payout_sheet.dart';
import 'package:bishe_car_wash/features/admin/domain/models/held_cash.dart';
import 'package:bishe_car_wash/features/admin/domain/models/bank_deposit_record.dart';
import 'package:bishe_car_wash/features/admin/domain/models/pending_approval_request.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/retail_sale_record.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/payguard_phone.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/sentinel_config.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_record.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_action_event.dart';

/// Domain port for active bookings, washing bay allocations, and payment processing.
abstract class IBookingRepository {
  Future<List<WashBooking>> getBookings();
  Future<List<WashBooking>> getPendingOnlineAlerts();
  Future<List<WashBooking>> getOlderBookings({required int offset, int limit = 50});
  Future<List<WashBooking>> getBookingsForDateRange(DateTime start, DateTime end);
  Future<WashBooking?> getBookingById(String id);
  Future<WashBooking> createBooking(WashBooking booking);
  Future<WashBooking> updateWashStatus(String bookingId, WashStatus newStatus);
  Future<WashBooking> assignBayAndWasher({
    required String bookingId,
    required BayType bay,
    required String washerId,
    required String washerName,
  });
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
    String? paidToPhone, // account the customer paid to: 'manager', 'brighten' or 'owner'
    PaymentMethod? splitDigitalMethod, // split payment: channel of the digital part
    DateTime? paidAt, // when the money was taken (a missed car approved later); default now
  });

  /// Manual check of a digital payment by the account owner: 'pending', 'confirmed', 'notReceived'.
  Future<WashBooking?> setBookingPaymentConfirmation({
    required String bookingId,
    required String status,
    required String confirmedBy,
    required DateTime confirmedAt,
  });
  Future<WashBooking> postponeBooking({
    required String bookingId,
    required DateTime nextScheduledTime,
    String? reason,
    String? postponedByRole,
  });
  Future<WashBooking> handoverBookingToManager({
    required String bookingId,
    required String handedOverBy,
    String? note,
  });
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
  });
  Future<void> deleteBooking(String bookingId);
  Future<void> clearAllBookings();
  Future<List<StationBay>> getBays();

  /// Customer (not signed in): today's waiting queue without names or phones,
  /// for the "cars ahead" card. Null when staff is signed in or not supported.
  Future<List<WashBooking>?> getPublicQueueSnapshot();

  /// Customer (not signed in): find one booking by plate or phone (status only).
  /// Customer tracking: the car in progress with this 4-digit [code] (sent by SMS at
  /// Start Wash); when [plate] is given it must match too. Null when none.
  Future<WashBooking?> findCustomerBooking({required String code, String plate = ''});
  /// Saves the car's tracking code (set at Start Wash).
  Future<void> saveTrackCode(String bookingId, String code);
}

/// Domain port for wash service catalog and dynamic pricing configuration.
abstract class IPricingRepository {
  Future<List<WashPackage>> getPackages();
  Future<void> updatePackagePrice(String packageId, CarType carType, double newPrice);
  Future<List<CarWashServiceItem>> getServiceItems();
  Future<void> saveServiceItems(List<CarWashServiceItem> items);
  Future<Map<String, dynamic>> getPricingAndCommissionConfig();
  Future<void> savePricingAndCommissionConfig(Map<String, dynamic> config);
}

/// Domain port for staff personnel, commission ledgers, and role credentials.
abstract class IStaffRepository {
  Future<List<StaffMember>> getStaffMembers();
  Future<void> updateStaffSalary(String staffId, double baseSalary, double commissionRate);
  Future<void> addStaffMember(StaffMember staff);
  Future<void> deleteStaffMember(String staffId);
  Future<List<CommissionLog>> getCommissionLogs();

  // Staff Credentials & Authentication
  Future<List<StaffCredential>> getStaffCredentials();
  Future<bool> verifyStaffPin(UserRole role, String enteredPin);

  /// Checks a staff PIN (e.g. Manager/Admin approval on a desk) WITHOUT signing in
  /// as that person: the signed-in session on this device stays as it is.
  Future<bool> checkStaffPin(UserRole role, String enteredPin);
  Future<void> updateStaffCredential(String id, String pin, String fullName);
  Future<void> addStaffCredential(StaffCredential cred);
  Future<void> deleteStaffCredential(String id);

  // Signed-in staff session (Supabase Auth) and saves waiting for internet.
  StaffSession? get currentStaffSession;
  String? get lastAuthFailure;
  int get pendingWriteCount;
  /// Saves the server refused (not a network drop): shown to staff, with retry / dismiss.
  List<PendingWrite> get refusedSaves;
  /// Sends a refused save again; true when the server took it (then it leaves the list).
  Future<bool> retryRefusedSave(int index);
  void dismissRefusedSave(int index);
  Future<int> flushPendingWrites();
  Future<void> signOutStaff();

  // Daily Financial Closings & Audit Broadcast
  String? get lastClosingSyncError => null;
  void clearClosingSyncError() {}
  Future<List<DailyFinancialClosing>> getDailyFinancialClosings();
  Future<void> saveDailyFinancialClosing(DailyFinancialClosing closing);
  Future<void> deleteDailyFinancialClosing(String id);

  // Per-shift washer commission payout records (one per station day per shift)
  Future<List<CommissionDisbursement>> getCommissionDisbursements(DateTime day);
  Future<void> saveCommissionDisbursement(CommissionDisbursement record);

  /// Missed cars (washed and paid, never registered): newest first.
  Future<List<MissedCarRequest>> getMissedCarRequests();
  /// A desk reports a missed car (new request).
  Future<void> addMissedCarRequest(MissedCarRequest request);
  /// The Admin's decision (approve / reject) on a request.
  Future<void> updateMissedCarRequest(MissedCarRequest request);

  /// Saves a car's assigned washers and its Start Wash crew (who share its commission).
  Future<void> saveBookingTeam(WashBooking booking);

  /// Saves a correction to a paid car's payment record (method / paid-to account, or the
  /// Admin's refund); the amount stays as it is.
  Future<void> savePaymentCorrection(WashBooking booking);

  /// Washer attendance for one station day.
  Future<List<WasherShiftAttendance>> getWasherShiftAttendance(DateTime day);
  Future<void> saveWasherShiftAttendance(List<WasherShiftAttendance> records);
}

/// Domain port for commercial marketing assets and TikTok reel configurations.
abstract class IMarketingRepository {
  Future<List<TikTokAdVideo>> getTikTokReels();
  Future<void> saveTikTokReels(List<TikTokAdVideo> reels);
  Future<String> getCustomerPhoneBookingNumber();
  Future<void> saveCustomerPhoneBookingNumber(String phone);
  Future<List<CustomerFeedback>> getCustomerFeedback();

  /// Admin "Needs your action": what the Admin marked as noted (shared by the Admin's devices).
  Future<Map<String, dynamic>> getAdminNoted();
  Future<void> saveAdminNoted(Map<String, dynamic> noted);
  Future<void> saveCustomerFeedback(List<CustomerFeedback> feedbackList);
  /// Sends one Gemini request to the `ai-executive` server function. The Gemini key
  /// lives only on the server. Returns Gemini's answer, `{'error': ...}` when the
  /// server refused, or null when the server cannot be used here (signed out / no server).
  Future<Map<String, dynamic>?> askAiServer(Map<String, dynamic> request);
}

/// Domain port for fixed assets, consumables stock, and washer team daily handovers.
abstract class IInventoryRepository {
  Future<List<FixedAsset>> getFixedAssets();
  Future<void> saveFixedAsset(FixedAsset asset);
  Future<void> deleteFixedAsset(String id);
  Future<List<ConsumableItem>> getConsumables();
  Future<void> saveConsumable(ConsumableItem item);
  Future<void> deleteConsumable(String id);
  Future<List<DailyHandover>> getDailyHandovers();
  Future<void> saveDailyHandover(DailyHandover handover);
  Future<List<StockTransaction>> getStockTransactions();
  Future<void> recordStockTransaction(StockTransaction tx);
  Future<List<RetailSaleRecord>> getRetailSales();
  Future<void> saveRetailSales(List<RetailSaleRecord> sales);
  Future<List<ShowerRecord>> getShowerRecords();
  Future<void> saveShowerRecords(List<ShowerRecord> records);
  // One row per entry (tables retail_sales / shower_records / petty_cash_expenses):
  // a desk saving never overwrites another desk's entries.
  Future<void> upsertRetailSale(RetailSaleRecord sale);
  /// True when the row was really deleted on the server.
  Future<bool> deleteRetailSaleRecord(String id);
  Future<void> upsertShowerRecord(ShowerRecord record);
  Future<bool> deleteShowerRecordById(String id);
  Future<List<PettyCashExpense>> getPettyCashExpenses();
  Future<void> addPettyCashExpense(PettyCashExpense expense);
  // Super Admin deletes a record made by mistake: a note is kept (table deleted_records).
  Future<List<DeletedRecord>> getDeletedRecords();
  Future<void> addDeletedRecord(DeletedRecord record);

  // Secondary Admin changes waiting for the Super Admin (table pending_approvals).
  Future<List<PendingApprovalRequest>> getPendingApprovals();
  Future<void> addPendingApproval(PendingApprovalRequest request);
  /// Marks a waiting request approved / rejected. False when it was not waiting any
  /// more (e.g. already decided on another device).
  Future<bool> decidePendingApproval(String id, {required bool approved, required String decidedBy});

  // Monthly payroll for all staff (table salary_payments).
  /// Payments for the months [fromMonth]..[toMonth] (both included).
  Future<List<SalaryPayment>> getSalaryPayments(DateTime fromMonth, DateTime toMonth);
  /// Saves one payment; true only when the server (or the in-memory store) kept it.
  Future<bool> saveSalaryPayment(SalaryPayment payment);
  /// Days each staff member was marked absent in [from, toExclusive): staffId -> days.
  Future<Map<String, int>> getStaffAbsentDays(DateTime from, DateTime toExclusive);
  /// Desk commission payout records in [from, toExclusive).
  Future<List<CommissionDisbursement>> getCommissionDisbursementsInRange(DateTime from, DateTime toExclusive);
  /// Paid bookings of a period, for the month cards (several pages when needed).
  Future<List<WashBooking>> getPaidBookingsInRange(DateTime from, DateTime toInclusive);
  /// Money the Manager sent on from his account in [from, toExclusive).
  Future<List<AccountTransfer>> getAccountTransfersInRange(DateTime from, DateTime toExclusive);
  Future<void> insertAccountTransfer(AccountTransfer transfer);
  /// Transfers the Admin has not confirmed yet (any month), newest first.
  Future<List<AccountTransfer>> getPendingAccountTransfers();
  /// The Admin marks a transfer received or not received.
  Future<void> confirmAccountTransfer(AccountTransfer confirmed);
  /// The Admin's monthly expenses for the months fromMonth..toMonth (first days).
  Future<List<MonthlyExpense>> getMonthlyExpenses(DateTime fromMonth, DateTime toMonth);
  Future<void> upsertMonthlyExpense(MonthlyExpense expense);
  /// Signed tips payroll sheets since [from] (without the photos).
  Future<List<TipPayoutSheet>> getTipPayoutSheets(DateTime from);
  /// The photo of one sheet (loaded only when opened).
  Future<String?> getTipPayoutSheetImage(String id);
  Future<void> insertTipPayoutSheet(TipPayoutSheet sheet);
  /// Cash kept by a desk after closing: all open ones, and settled ones since [since]
  /// (without the deposit photos).
  Future<List<HeldCash>> getHeldCash(DateTime since);
  /// Retail desk stock cards: every open line, and confirmed ones since [since].
  Future<List<RetailDeskLine>> getRetailDeskLines(DateTime since);
  /// Saves a new line (the Storekeeper hands items out).
  Future<void> upsertRetailDeskLine(RetailDeskLine line);
  /// Changes an existing line (sign, sell, confirm, return applied).
  Future<void> updateRetailDeskLine(RetailDeskLine line);

  /// Marks a confirmed line's return as put back in the store, only if no other phone did it
  /// first. True when this call won (the caller then adds the items to the stock).
  Future<bool> claimRetailReturn(String lineId);
  /// Purchases: every pending one and the ones recorded since [since] (without invoice photos).
  Future<List<StockPurchase>> getStockPurchases(DateTime since);
  Future<void> insertStockPurchase(StockPurchase purchase, {String? invoicePhoto});
  Future<void> updateStockPurchase(StockPurchase purchase);
  Future<String?> getStockPurchaseInvoice(String id);
  /// Write-off requests: every pending one and the ones decided since [since].
  Future<List<StockWriteOff>> getStockWriteOffs(DateTime since);
  Future<void> insertStockWriteOff(StockWriteOff w);
  Future<void> updateStockWriteOff(StockWriteOff w);
  /// Storekeeper daily closings since [since] (without the signed sheet photos).
  Future<List<StorekeeperClosing>> getStorekeeperClosings(DateTime since);
  Future<void> insertStorekeeperClosing(StorekeeperClosing c, {String? sheetPhoto});
  /// Adds the photo of the stock card the head washer signed.
  Future<void> attachStorekeeperClosingSheet(StorekeeperClosing c, String sheetPhoto);

  /// The Storekeeper's low stock requests: open ones and those of the last 30 days.
  Future<List<StoreRequest>> getStoreRequests();

  /// Adds or updates a low stock request.
  Future<void> saveStoreRequest(StoreRequest r);

  // --- Credit car wash (institutions that pay later) ---
  Future<List<CreditCustomer>> getCreditCustomers();
  /// The Admin adds or changes an institution.
  Future<void> saveCreditCustomer(CreditCustomer c);
  /// The booking a coupon number of an institution was already used for, or null.
  Future<String?> creditCouponUsedBy(String customerId, int couponNo);
  /// A credit car settled with its signed coupon. Returns the coupon photo as stored
  /// (a storage reference once uploaded), so the booking can point to the same picture.
  Future<String?> saveCreditWash(CreditWash w);
  /// Credit washes, newest first (one institution and/or a date range; [limit] rows at most).
  Future<List<CreditWash>> getCreditWashes({String? customerId, DateTime? from, DateTime? to, int limit = 200});
  Future<void> saveCreditPayment(CreditPayment p);
  Future<List<CreditPayment>> getCreditPayments({String? customerId, int limit = 200});
  /// Total washed / paid per institution (null when it cannot be read).
  Future<Map<String, CreditBalance>?> getCreditBalances();

  /// Loyalty: one car's counted washes (paid, not cancelled, refunded, credit or carpet) and the
  /// rules set by the Super Admin. Null when it cannot be read (offline).
  Future<({Map<String, dynamic>? rules, List<LoyaltyVisit> visits})?> getCarLoyalty(String plate);

  /// Loyalty list (staff): every car with a counted wash since [since], all its counted washes and
  /// the name and phone of its latest booking. Null when it cannot be read.
  Future<List<({String plate, String name, String phone, List<LoyaltyVisit> visits})>?> getLoyaltyCars(DateTime since);
  /// Saves a credit car as settled on account (only while it is still unpaid on the server).
  Future<void> saveOnAccountPayment(WashBooking booking);

  /// Replaces a day's closing (reopened, or closed again after a reopen).
  Future<void> updateStorekeeperClosing(StorekeeperClosing c, {String? sheetPhoto});
  Future<String?> getStorekeeperClosingSheet(String id);
  /// Shop items from their own table (null when the table cannot be read; then the app
  /// keeps the list it has).
  Future<List<RetailItem>?> getRetailItems();
  /// The Admin adds or edits a shop item (name, prices, minimum, stock count).
  Future<void> saveRetailItem(RetailItem item, {int sortOrder = 0});
  Future<void> deleteRetailItemRow(String id);
  /// Adds [delta] (negative = takes out) to the stock on the server in one step and
  /// returns the new stock (null when unknown). [unitCost] > 0 also sets the cost.
  Future<int?> adjustRetailStock(String itemId, int delta, {double? unitCost});
  /// The change counters of each area (cars, closings, desk_cards, store, money, settings,
  /// approvals), or null when they cannot be read (then the app checks the old way).
  Future<Map<String, int>?> getStationChanges();
  /// Cars changed since the last booking read (needs the updated_at column) plus the ids of
  /// every car still in the working window (to drop deleted ones); null = read them all again.
  Future<BookingChanges?> getBookingChanges();
  /// Paid cars with a tip since [since] (any book date), for the tips still to pay.
  Future<List<WashBooking>> getPaidTippedBookings(DateTime since);
  /// One bank SMS by its reference (any age), or null.
  Future<BankIncomingTransaction?> getBankSmsByRef(String ref);
  /// Shower ticket / soap batches: open ones and the last reconciled ones.
  /// Showers and shop sales of a period (without photos), for history ranges older than
  /// the money lists the app keeps.
  Future<List<ShowerRecord>> getShowerRecordsInRange(DateTime from, DateTime to);
  Future<List<RetailSaleRecord>> getRetailSalesInRange(DateTime from, DateTime to);
  Future<List<PettyCashExpense>> getPettyCashInRange(DateTime from, DateTime to);
  Future<List<ShowerBatch>> getShowerBatches();
  Future<void> insertShowerBatch(ShowerBatch batch);
  /// Saves the reconciliation (status, closed_at/by, counted_left, note) only, never the
  /// counts the server keeps.
  Future<void> closeShowerBatch(ShowerBatch batch);
  Future<String?> getHeldCashProof(String id);
  Future<void> upsertHeldCash(HeldCash held);
  /// Bank deposits since [since] (without slip photos), the photo of one, and saving one.
  Future<List<BankDepositRecord>> getBankDeposits(DateTime since);
  Future<String?> getBankDepositPhoto(String id);
  Future<void> insertBankDeposit(BankDepositRecord deposit);
  /// Super Admin delete of a booking with its commission entries; true when really deleted.
  Future<bool> deleteBookingCompletely(String bookingId);
  /// A bank SMS matched to a deleted booking goes back to "unmatched".
  Future<void> unmatchBankSmsForBooking(String bookingId);
  Future<List<StaffActionEvent>> getStaffActions();
  Future<void> saveStaffActions(List<StaffActionEvent> actions);
  Future<Map<String, dynamic>> checkStationSyncTimestamps();

  /// Supplies used per service (Admin recipes), saved as JSON text. Null when never saved.
  Future<String?> getSupplyRecipesJson();
  Future<void> saveSupplyRecipesJson(String json);

  /// Real supply use learned by the laptop Super AI (read only for the app). Null when none yet.
  Future<String?> getSupplyRealUseJson();
}

/// Domain port for digital payments, bank incoming credit verification, and sentinel health.
abstract class IDigitalPaymentRepository {
  Future<List<BankIncomingTransaction>> getBankIncomingTransactions();
  Future<void> deleteBankIncomingTransaction(String id);
  Future<void> clearAllBankIncomingTransactions();
  Future<void> deleteStationReceipt(String bookingId);
  Future<void> clearAllStationReceipts();
  Future<SentinelConfig> getSentinelConfig();
  Future<void> updateSentinelConfig(SentinelConfig config);
  Future<Map<String, dynamic>> ingestBankSms({
    required String provider,
    required String rawSms,
    String? secretToken,
  });

  /// Every PayGuard phone with what it last reported (signed-in staff only).
  Future<List<PayGuardPhone>> getPayGuardPhones();

  /// Admin sets a phone's token. Returns null on success, else an error code
  /// (not_allowed, token_too_short, unknown_phone, token_in_use, network).
  Future<String?> setPayGuardToken(String phoneId, String token);
}

/// Unified repository interface combining booking, pricing, staff, marketing, inventory, and digital payment ports.
abstract class IWashRepository
    implements
        IBookingRepository,
        IPricingRepository,
        IStaffRepository,
        IMarketingRepository,
        IInventoryRepository,
        IDigitalPaymentRepository {}

/// What changed in the cars since the last read: the changed rows and the ids of all cars
/// still in the working window (today, yesterday and every unpaid car).
class BookingChanges {
  final List<WashBooking> changed;
  final Set<String> windowIds;
  const BookingChanges(this.changed, this.windowIds);
}

/// The car was already paid on another phone; [booking] is the server's record.
class PaymentAlreadyRecordedException implements Exception {
  final WashBooking booking;
  const PaymentAlreadyRecordedException(this.booking);
  @override
  String toString() => 'Payment already recorded for ${booking.licensePlate}';
}
