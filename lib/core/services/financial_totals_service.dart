import 'package:bishe_car_wash/core/utils/station_time.dart';
import 'package:bishe_car_wash/features/admin/domain/models/bank_deposit_record.dart';
import 'package:bishe_car_wash/features/admin/domain/models/petty_cash_expense.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_booking.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/retail_sale_record.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_record.dart';

/// Whose money: the whole station, the day cashier, or the night (operational) manager.
enum MoneyScope { station, cashier, manager }

/// One set of money numbers. Every screen reads these; no screen adds money up itself.
class FinancialTotals {
  // Counts
  final int carsWashed;
  final int carpetsCleaned;
  final int showerUsers;
  final int retailItems;
  final int paidTransactions;

  // Revenue (ETB)
  final double carWashRevenue; // car wash price, VAT included
  final double carpetRevenue; // VAT exempt
  final double showerRevenue; // VAT exempt
  final double retailRevenue; // VAT exempt
  final double retailCost;
  final double tips; // 100% to washers
  final double grossRevenue; // all money taken: services + tips + shower + retail

  // How it was paid
  final double cash;
  final double digital;
  final Map<PaymentMethod, double> byMethod;
  final Map<PaymentMethod, int> countByMethod;

  // Tax and commission
  final double vat; // 15% of car wash only
  final double netServiceRevenue; // car wash after VAT + carpet
  final double netRevenue; // net service + shower + retail (tips excluded)
  final double commissionRate;
  final double commissionPool; // rate × net service revenue (tips NOT included)

  // Cash drawer
  final double pettyCash;
  final double bankDeposits;
  final double cashHandedOver;
  final double drawerRemaining; // cash − petty cash − bank deposits − cash handed over

  const FinancialTotals({
    required this.carsWashed,
    required this.carpetsCleaned,
    required this.showerUsers,
    required this.retailItems,
    required this.paidTransactions,
    required this.carWashRevenue,
    required this.carpetRevenue,
    required this.showerRevenue,
    required this.retailRevenue,
    required this.retailCost,
    required this.tips,
    required this.grossRevenue,
    required this.cash,
    required this.digital,
    required this.byMethod,
    required this.countByMethod,
    required this.vat,
    required this.netServiceRevenue,
    required this.netRevenue,
    required this.commissionRate,
    required this.commissionPool,
    required this.pettyCash,
    required this.bankDeposits,
    required this.cashHandedOver,
    required this.drawerRemaining,
    this.tipsPaidOut = 0.0,
    double? drawerBalance,
    this.creditSales = 0.0,
    this.creditCars = 0,
  }) : drawerBalance = drawerBalance ?? drawerRemaining;

  /// Credit car wash settled on account (signed coupons): part of the car wash sales, but
  /// neither cash nor digital money (the institutions pay later).
  final double creditSales;
  final int creditCars;

  /// The drawer's change from what it started with, which can be below 0: tips or petty cash
  /// paid out of the Cashier's float before any cash came in. [drawerRemaining] never shows
  /// below 0; the closing's cash count uses this one (no false shortage).
  final double drawerBalance;

  /// Tips the desk pays the washers in cash at closing (new pay rules), already taken
  /// out of [drawerRemaining].
  final double tipsPaidOut;

  /// Pool plus tips: what the washers receive in total.
  double get commissionPoolWithTips => commissionPool + tips;
  double get serviceRevenue => carWashRevenue + carpetRevenue;
  int get digitalReceiptsCount =>
      countByMethod.entries.where((e) => e.key != PaymentMethod.cash).fold<int>(0, (s, e) => s + e.value);
}

/// The single place where BISHE money is calculated.
///
/// Rules (plain words):
/// - A booking's money belongs to the station day it was PAID (paidAt), falling back
///   to completion, then creation. Cars are counted on that same day, so the car count
///   and the money always describe the same cars.
/// - Booking amount = amount actually charged (payment.amount), else the booking price.
/// - Cash = cash payments + their tips, plus the cash half of split payments.
///   Digital = everything else (tips on split payments are counted as digital).
/// - VAT = 15% of the car wash amount only. Carpet, shower and retail have no VAT.
/// - Net service revenue = car wash − VAT + carpet. Net revenue = that + shower + retail.
/// - Commission pool = commission rate (default 15%) × net service revenue. Tips are
///   added on top and go to the washer who served the car.
/// - Drawer remaining = cash − petty cash − bank deposits − cash handed over (never below 0).
///
/// New pay rules, for money paid from [payRulesV2From]:
/// - Each car / carpet's price is shared equally by the washers assigned to it: each
///   washer's "share". Monthly commission (payroll) = (the washer's shares in the month −
///   the washer's part of the washers' 25% of the month's expenses) × the washer's own
///   rate (20% / 25%). VAT is one of those expenses (15% of money paid into Brighten's
///   accounts), so the share is always the full price.
/// - A tip (paid above the negotiated price) is shared equally by the washers ticked for
///   it at payment and paid to them in cash from the drawer at closing.
class FinancialTotalsService {
  FinancialTotalsService._();

  static const double vatRate = 0.15;

  /// First station day of the new pay rules.
  static final DateTime defaultPayRulesV2From = DateTime(2026, 12, 15);
  static DateTime payRulesV2From = defaultPayRulesV2From;

  static bool usesPayRulesV2(WashBooking b) => !revenueMoment(b).isBefore(payRulesV2From);

  /// New rules: each assigned washer's share of one car / carpet (full price ÷ washers).
  static Map<String, double> shareByWasherV2(WashBooking b) {
    final assigned = b.assignedWasherIdList;
    if (assigned.isEmpty) return const {};
    final each = bookingAmount(b) / assigned.length;
    return {for (final id in assigned) id: each};
  }

  /// New rules, before expenses: share × the washer's own rate (an estimate; the
  /// monthly payroll takes the washers' part of the expenses off the shares first).
  static Map<String, double> commissionByWasherV2(WashBooking b, double Function(String washerId) rateOf) {
    return {for (final e in shareByWasherV2(b).entries) e.key: e.value * rateOf(e.key)};
  }

  static double bookingAmount(WashBooking b) => b.payment.amount > 0 ? b.payment.amount : b.totalPrice;

  static DateTime revenueMoment(WashBooking b) => b.payment.paidAt ?? b.completedAt ?? b.createdAt;

  static bool _isManagerRole(String? role) {
    final r = (role ?? '').toLowerCase();
    return r == 'operationalmanager' || r == 'manager';
  }

  static bool inScope(MoneyScope scope, String? role) {
    switch (scope) {
      case MoneyScope.station:
        return true;
      case MoneyScope.manager:
        return _isManagerRole(role);
      case MoneyScope.cashier:
        return !_isManagerRole(role);
    }
  }

  static double cashPart(WashBooking b) {
    if (!b.payment.isPaid || b.payment.isOnAccount) return 0;
    if (b.payment.isSplit) return b.payment.splitCashAmount;
    return b.payment.method == PaymentMethod.cash ? bookingAmount(b) + b.payment.tipAmount : 0;
  }

  static double digitalPart(WashBooking b) {
    if (!b.payment.isPaid || b.payment.isOnAccount) return 0;
    if (b.payment.isSplit) return b.payment.splitDigitalAmount + b.payment.tipAmount;
    return b.payment.method != PaymentMethod.cash ? bookingAmount(b) + b.payment.tipAmount : 0;
  }

  /// [inPeriod] decides which moments count (e.g. "this station day").
  static FinancialTotals compute({
    required bool Function(DateTime moment) inPeriod,
    required List<WashBooking> bookings,
    List<ShowerRecord> showers = const [],
    List<RetailSaleRecord> retail = const [],
    List<PettyCashExpense> pettyCash = const [],
    List<BankDepositRecord> deposits = const [],
    MoneyScope scope = MoneyScope.station,
    double commissionRate = 0.15,
    double cashHandedOver = 0,
    String? Function(PettyCashExpense e)? pettyRole,
    String? Function(BankDepositRecord d)? depositRole,
    double Function(WashBooking b)? commissionOf,
    double extraBrightenVatBase = 0,
  }) {
    final paid = bookings
        .where((b) =>
            b.payment.isPaid &&
            b.status != WashStatus.cancelled &&
            inScope(scope, b.payment.collectedByRole) &&
            inPeriod(revenueMoment(b)))
        .toList();
    final cars = paid.where((b) => !b.isCarpet).toList();
    final carpets = paid.where((b) => b.isCarpet).toList();
    final showerRows = showers.where((s) => inScope(scope, s.recordedByRole) && inPeriod(s.recordedAt)).toList();
    final retailRows = retail.where((r) => inScope(scope, r.recordedByRole) && inPeriod(r.recordedAt)).toList();

    final carWash = cars.fold<double>(0, (s, b) => s + bookingAmount(b));
    final carpet = carpets.fold<double>(0, (s, b) => s + bookingAmount(b));
    final tips = paid.fold<double>(0, (s, b) => s + b.payment.tipAmount);
    final shower = showerRows.fold<double>(0, (s, r) => s + r.totalAmount);
    final retailRev = retailRows.fold<double>(0, (s, r) => s + r.totalAmount);
    final retailCost = retailRows.fold<double>(0, (s, r) => s + r.totalCost);

    final byMethod = <PaymentMethod, double>{for (final m in PaymentMethod.values) m: 0};
    final countByMethod = <PaymentMethod, int>{for (final m in PaymentMethod.values) m: 0};
    var cash = 0.0;
    var digital = 0.0;
    for (final b in paid) {
      // Credit cars on account: no money came in (counted in creditSales below).
      if (b.payment.isOnAccount) continue;
      final c = cashPart(b);
      final d = digitalPart(b);
      cash += c;
      digital += d;
      if (b.payment.isSplit) {
        byMethod[PaymentMethod.cash] = byMethod[PaymentMethod.cash]! + c;
        // The digital part goes to the method it was paid with (saved as splitDigitalMethod;
        // earlier every split digital part showed as Telebirr).
        final dm = b.payment.splitDigitalMethod ??
            (b.payment.method == PaymentMethod.cash ? PaymentMethod.telebirr : b.payment.method);
        byMethod[dm] = byMethod[dm]! + d;
      } else {
        byMethod[b.payment.method] = byMethod[b.payment.method]! + c + d;
      }
      countByMethod[b.payment.method] = countByMethod[b.payment.method]! + 1;
    }
    for (final s in showerRows) {
      if (s.paymentMethod == PaymentMethod.cash) {
        cash += s.totalAmount;
      } else {
        digital += s.totalAmount;
      }
      byMethod[s.paymentMethod] = byMethod[s.paymentMethod]! + s.totalAmount;
      countByMethod[s.paymentMethod] = countByMethod[s.paymentMethod]! + 1;
    }
    for (final r in retailRows) {
      if (r.paymentMethod == PaymentMethod.cash) {
        cash += r.totalAmount;
      } else {
        digital += r.totalAmount;
      }
      byMethod[r.paymentMethod] = byMethod[r.paymentMethod]! + r.totalAmount;
      countByMethod[r.paymentMethod] = countByMethod[r.paymentMethod]! + 1;
    }

    // VAT. Old rules (before the pay-rules date): 15% of each car wash. New rules: 15% of
    // the station money paid into Brighten's accounts (cars, carpets, showers, shop; tips
    // excluded) plus [extraBrightenVatBase] (the Manager's transfers and deposits of kept
    // cash into Brighten, added by the app state).
    final oldCarVat = cars.where((b) => !usesPayRulesV2(b)).fold<double>(0, (s, b) => s + bookingAmount(b)) * vatRate;
    var brightenBase = extraBrightenVatBase;
    for (final b in paid.where(usesPayRulesV2)) {
      if ((b.payment.paidToPhone ?? '').toLowerCase() == 'brighten') {
        final part = digitalPart(b) - b.payment.tipAmount;
        if (part > 0) brightenBase += part;
      }
    }
    for (final r in showerRows) {
      if (!r.recordedAt.isBefore(payRulesV2From) && r.isDigital && (r.paidToPhone ?? '').toLowerCase() == 'brighten') {
        brightenBase += r.totalAmount;
      }
    }
    for (final r in retailRows) {
      if (!r.recordedAt.isBefore(payRulesV2From) && r.isDigital && (r.paidToPhone ?? '').toLowerCase() == 'brighten') {
        brightenBase += r.totalAmount;
      }
    }
    final brightenVat = brightenBase * vatRate;
    final vat = oldCarVat + brightenVat;
    final netService = carWash - oldCarVat + carpet;
    final petty = pettyCash
        .where((e) => inPeriod(e.loggedAt) && inScope(scope, pettyRole?.call(e)))
        .fold<double>(0, (s, e) => s + e.amount);
    final deposited = deposits
        .where((d) => inPeriod(d.depositedAt) && inScope(scope, depositRole?.call(d)))
        .fold<double>(0, (s, d) => s + d.amount);
    // New rules: tips are paid to the washers in cash from the drawer at closing.
    final tipsPaidOut = paid.where(usesPayRulesV2).fold<double>(0, (s, b) => s + b.payment.tipAmount);
    final drawer = cash - petty - deposited - cashHandedOver - tipsPaidOut;
    final commissionPool = commissionOf != null
        ? paid.fold<double>(0, (s, b) => s + commissionOf(b))
        : netService * commissionRate;

    return FinancialTotals(
      carsWashed: cars.length,
      carpetsCleaned: carpets.length,
      showerUsers: showerRows.fold<int>(0, (s, r) => s + r.userCount),
      retailItems: retailRows.fold<int>(0, (s, r) => s + r.quantity),
      paidTransactions: paid.length + showerRows.length + retailRows.length,
      carWashRevenue: carWash,
      carpetRevenue: carpet,
      showerRevenue: shower,
      retailRevenue: retailRev,
      retailCost: retailCost,
      tips: tips,
      grossRevenue: carWash + carpet + tips + shower + retailRev,
      cash: cash,
      digital: digital,
      byMethod: byMethod,
      countByMethod: countByMethod,
      vat: vat,
      netServiceRevenue: netService,
      netRevenue: netService + shower + retailRev - brightenVat,
      commissionRate: commissionRate,
      commissionPool: commissionPool,
      pettyCash: petty,
      bankDeposits: deposited,
      cashHandedOver: cashHandedOver,
      drawerRemaining: drawer < 0 ? 0 : drawer,
      drawerBalance: drawer,
      tipsPaidOut: tipsPaidOut,
      creditSales: paid.where((b) => b.payment.isOnAccount).fold<double>(0, (s, b) => s + bookingAmount(b)),
      creditCars: paid.where((b) => b.payment.isOnAccount).length,
    );
  }

  /// Convenience: one station calendar day.
  static FinancialTotals forStationDay(
    DateTime day, {
    required List<WashBooking> bookings,
    List<ShowerRecord> showers = const [],
    List<RetailSaleRecord> retail = const [],
    List<PettyCashExpense> pettyCash = const [],
    List<BankDepositRecord> deposits = const [],
    MoneyScope scope = MoneyScope.station,
    double commissionRate = 0.15,
    double cashHandedOver = 0,
    String? Function(PettyCashExpense e)? pettyRole,
    String? Function(BankDepositRecord d)? depositRole,
  }) {
    return compute(
      inPeriod: (m) => StationTime.isSameDay(m, day),
      bookings: bookings,
      showers: showers,
      retail: retail,
      pettyCash: pettyCash,
      deposits: deposits,
      scope: scope,
      commissionRate: commissionRate,
      cashHandedOver: cashHandedOver,
      pettyRole: pettyRole,
      depositRole: depositRole,
    );
  }

  /// Washer shares. Each present washer has a share % (seniority tier). When the shares
  /// of the washers on duty do not add up to 100%, they are scaled so they do (and the
  /// admin sees a warning). Returns washerId -> fraction of the pool (0..1).
  static Map<String, double> normalisedShares(Map<String, double> sharePercentByWasher) {
    final total = sharePercentByWasher.values.fold<double>(0, (s, v) => s + (v > 0 ? v : 0));
    if (total <= 0) {
      final n = sharePercentByWasher.length;
      return {for (final k in sharePercentByWasher.keys) k: n == 0 ? 0 : 1 / n};
    }
    return {for (final e in sharePercentByWasher.entries) e.key: (e.value > 0 ? e.value : 0) / total};
  }
}
