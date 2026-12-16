import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// New pay rules (from 15 Dec 2026): each car's price is shared by its assigned washers
/// (their "car share"; commission = share × own rate before the monthly expenses);
/// VAT is a monthly expense, so the share is the full price; the tip goes to the washers
/// ticked for it, shared equally, paid in cash from the drawer.
void main() {
  setUp(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  Future<AppStateNotifier> newState() async {
    final state = AppStateNotifier(repository: WashRepositoryImpl());
    await state.loadData();
    state.switchRole(UserRole.cashier);
    return state;
  }

  /// Two washers with the Admin's rates 25% and 20%.
  Future<(String, String)> twoWashers(AppStateNotifier s) async {
    final w = s.availableWashers;
    s.switchRole(UserRole.admin);
    s.setSuperAdminStatus(true);
    await s.updateStaffSalary(staffId: w[0].id, baseSalary: w[0].baseSalaryMonthlyETB, commissionRate: 0.25);
    await s.updateStaffSalary(staffId: w[1].id, baseSalary: w[1].baseSalaryMonthlyETB, commissionRate: 0.20);
    s.switchRole(UserRole.cashier);
    return (w[0].id, w[1].id);
  }

  test('500 ETB cash, two washers 25% / 20%: each gets their rate of half the price', () async {
    final s = await newState();
    final (tare, abebe) = await twoWashers(s);
    final b = await s.registerWalkIn(
      licensePlate: '123456', customerPhone: '0911000001', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 500, assignedWasherIds: [tare, abebe],
    );
    await s.processPayment(bookingId: b.id, method: PaymentMethod.cash, amount: 500);
    final paid = s.bookings.firstWhere((x) => x.id == b.id);
    final d = s.teamDividendsFor([paid]);
    expect(d[tare]!.shareETB, closeTo(250, 0.01));
    expect(d[abebe]!.shareETB, closeTo(250, 0.01));
    expect(d[tare]!.commissionETB, closeTo(62.5, 0.01));
    expect(d[abebe]!.commissionETB, closeTo(50.0, 0.01));
    // Washers who were not assigned earn nothing from this car.
    final others = s.availableWashers.where((w) => w.id != tare && w.id != abebe);
    expect(others.every((w) => (d[w.id]?.earnedETB ?? 0) == 0), isTrue);
    expect(s.bookingCommissionETB(paid), closeTo(112.5, 0.01));
  });

  test("paid into Brighten's account: the share is still the full price (VAT is a monthly expense)", () async {
    final s = await newState();
    final (tare, abebe) = await twoWashers(s);
    final b = await s.registerWalkIn(
      licensePlate: 'BR-1', customerPhone: '0911000002', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 500, assignedWasherIds: [tare, abebe],
    );
    await s.processPayment(bookingId: b.id, method: PaymentMethod.telebirr, amount: 500, paidToPhone: 'brighten');
    final d = s.teamDividendsFor([s.bookings.firstWhere((x) => x.id == b.id)]);
    expect(d[tare]!.shareETB, closeTo(250, 0.01));
    expect(d[abebe]!.shareETB, closeTo(250, 0.01));
  });

  test("paid into the Manager's account: no VAT, full price", () async {
    final s = await newState();
    final (tare, _) = await twoWashers(s);
    final b = await s.registerWalkIn(
      licensePlate: 'MG-1', customerPhone: '0911000003', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 600, assignedWasherIds: [tare],
    );
    await s.processPayment(bookingId: b.id, method: PaymentMethod.telebirr, amount: 600, paidToPhone: 'manager');
    final d = s.teamDividendsFor([s.bookings.firstWhere((x) => x.id == b.id)]);
    expect(d[tare]!.commissionETB, closeTo(600 * 0.25, 0.01));
  });

  test('three washers: price ÷ 3, each at their own rate', () async {
    final s = await newState();
    final (tare, abebe) = await twoWashers(s);
    final third = s.availableWashers.firstWhere((w) => w.id != tare && w.id != abebe);
    final b = await s.registerWalkIn(
      licensePlate: 'TR-3', customerPhone: '0911000004', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 600, assignedWasherIds: [tare, abebe, third.id],
    );
    await s.processPayment(bookingId: b.id, method: PaymentMethod.cash, amount: 600);
    final d = s.teamDividendsFor([s.bookings.firstWhere((x) => x.id == b.id)]);
    expect(d[tare]!.commissionETB, closeTo(200 * 0.25, 0.01));
    expect(d[abebe]!.commissionETB, closeTo(200 * 0.20, 0.01));
    expect(d[third.id]!.commissionETB, closeTo(200 * s.washerOwnRate(third.id), 0.01));
  });

  test('a tip is shared equally and paid in cash from the drawer', () async {
    final s = await newState();
    final (tare, abebe) = await twoWashers(s);
    final b = await s.registerWalkIn(
      licensePlate: 'TIP-1', customerPhone: '0911000005', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 1000, assignedWasherIds: [tare, abebe],
    );
    final drawerBefore = s.cashierTodayTotals.drawerRemaining;
    await s.processPayment(bookingId: b.id, method: PaymentMethod.cash, amount: 1000, tipAmount: 200);
    final d = s.teamDividendsFor([s.bookings.firstWhere((x) => x.id == b.id)]);
    expect(d[tare]!.tipETB, closeTo(100, 0.01));
    expect(d[abebe]!.tipETB, closeTo(100, 0.01));
    // 1200 came in, 200 goes back out to the washers: 1000 stays in the drawer.
    expect(s.cashierTodayTotals.tipsPaidOut, closeTo(200, 0.01));
    expect(s.cashierTodayTotals.drawerRemaining, closeTo(drawerBefore + 1000, 0.01));
  });

  test('a car without an assigned washer cannot be paid', () async {
    final s = await newState();
    final b = await s.registerWalkIn(
      licensePlate: 'NOW-1', customerPhone: '0911000006', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 500,
    );
    expect(s.needsWasherBeforePayment(s.bookings.firstWhere((x) => x.id == b.id)), isTrue);
  });

  test('the tip goes only to the washers ticked for it at payment', () async {
    final s = await newState();
    final (tare, abebe) = await twoWashers(s);
    final b = await s.registerWalkIn(
      licensePlate: 'TIP-2', customerPhone: '0911000007', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 1000, assignedWasherIds: [tare, abebe],
    );
    await s.setTipRecipients(b.id, [tare]);
    await s.processPayment(bookingId: b.id, method: PaymentMethod.cash, amount: 1000, tipAmount: 200);
    final paid = s.bookings.firstWhere((x) => x.id == b.id);
    expect(paid.tipWasherIds, [tare]);
    final d = s.teamDividendsFor([paid]);
    expect(d[tare]!.tipETB, closeTo(200, 0.01));
    expect(d[abebe]!.tipETB, closeTo(0, 0.01));
    // The car share is not affected by the tip.
    expect(d[tare]!.shareETB, closeTo(500, 0.01));
    expect(d[abebe]!.shareETB, closeTo(500, 0.01));
  });

  test('edit booking: washers can be changed before payment, and only they appear in the crew', () async {
    final s = await newState();
    final (tare, abebe) = await twoWashers(s);
    final b = await s.registerWalkIn(
      licensePlate: 'ED-1', customerPhone: '0911000010', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 400, assignedWasherIds: [tare],
    );
    expect(s.washCrewOf(s.bookings.firstWhere((x) => x.id == b.id)), [tare]);
    await s.updateAssignedWashers(b.id, [tare, abebe]);
    final edited = s.bookings.firstWhere((x) => x.id == b.id);
    expect(edited.assignedWasherIdList.toSet(), {tare, abebe});
    expect(s.washCrewOf(edited).toSet(), {tare, abebe});
    await s.processPayment(bookingId: b.id, method: PaymentMethod.cash, amount: 400);
    // After payment the washers are locked.
    await s.updateAssignedWashers(b.id, [abebe]);
    expect(s.bookings.firstWhere((x) => x.id == b.id).assignedWasherIdList.toSet(), {tare, abebe});
  });

  test('daily washer pool table: one line per washer per car with price, share, tip, total', () async {
    final s = await newState();
    final (tare, abebe) = await twoWashers(s);
    final b = await s.registerWalkIn(
      licensePlate: 'PL-1', customerPhone: '0911000011', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 1000, assignedWasherIds: [tare, abebe],
    );
    await s.setTipRecipients(b.id, [abebe]);
    await s.processPayment(bookingId: b.id, method: PaymentMethod.telebirr, amount: 1000, tipAmount: 100, paidToPhone: 'manager');
    final rows = s.washerPoolRowsToday().where((r) => r.plate == 'PL-1').toList();
    expect(rows.length, 2);
    final t = rows.firstWhere((r) => r.washerId == tare);
    final a = rows.firstWhere((r) => r.washerId == abebe);
    expect(t.pricePaid, closeTo(1000, 0.01));
    expect(t.share, closeTo(500, 0.01));
    expect(t.tip, 0);
    expect(a.tip, closeTo(100, 0.01));
    expect(a.total, closeTo(600, 0.01));
  });

  test('the tip and its washers are saved with the booking (so they show after reloading)', () {
    final tag = SupabaseWashRepositoryImpl.encodeDeliveryLocationWithMeta(
      baseText: null, isOnlineBooking: false, isPostponed: false,
      tipAmount: 200, tipIds: ['w1'], paidAt: DateTime(2026, 12, 15, 10),
    );
    final meta = SupabaseWashRepositoryImpl.decodeBookingMeta(tag);
    expect(meta['tip'], 200);
    expect(meta['tipIds'], ['w1']);
  });

  test("digital tip: listed for the desk to pay in cash, owed back by the Manager's account; Paid is kept", () async {
    final s = await newState();
    final (tare, abebe) = await twoWashers(s);
    final b = await s.registerWalkIn(
      licensePlate: 'TP-1', customerPhone: '0911000012', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 1000, assignedWasherIds: [tare, abebe],
    );
    await s.setTipRecipients(b.id, [tare, abebe]);
    await s.processPayment(bookingId: b.id, method: PaymentMethod.telebirr, amount: 1000, tipAmount: 200, paidToPhone: 'manager');
    var lines = s.tipPayoutLines(inPeriod: (_) => true).where((l) => l.plate == 'TP-1').toList();
    expect(lines.length, 2);
    expect(lines.every((l) => l.amount == 100 && l.receivedIn == 'manager' && l.desk == 'cashier' && !l.paid), isTrue);
    // Only this desk's tips on the Manager filter: none.
    expect(s.tipPayoutLines(inPeriod: (_) => true, desk: 'manager').where((l) => l.plate == 'TP-1'), isEmpty);
    await s.markTipPaid(b.id, tare);
    lines = s.tipPayoutLines(inPeriod: (_) => true).where((l) => l.plate == 'TP-1').toList();
    expect(lines.firstWhere((l) => l.washerId == tare).paid, isTrue);
    expect(lines.firstWhere((l) => l.washerId == abebe).paid, isFalse);
  });

  test('tips paid marker is saved with the booking', () {
    final tag = SupabaseWashRepositoryImpl.encodeDeliveryLocationWithMeta(
      baseText: null, isOnlineBooking: false, isPostponed: false, tipPaidIds: ['w1'],
    );
    expect(SupabaseWashRepositoryImpl.decodeBookingMeta(tag)['tipPaid'], ['w1']);
  });

  test('washer shares of the month: car list for the payroll range', () async {
    final s = await newState();
    final (tare, abebe) = await twoWashers(s);
    final b = await s.registerWalkIn(
      licensePlate: 'MO-1', customerPhone: '0911000013', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 800, assignedWasherIds: [tare, abebe],
    );
    await s.processPayment(bookingId: b.id, method: PaymentMethod.cash, amount: 800);
    await s.loadWasherMonthRows(force: true);
    final mine = s.washerMonthRows.where((r) => r.plate == 'MO-1').toList();
    expect(mine.length, 2);
    expect(mine.every((r) => r.share == 400), isTrue);
  });

  test("VAT = 15% of station money into Brighten (customers + Manager's transfers), tips excluded", () async {
    final s = await newState();
    final (tare, abebe) = await twoWashers(s);
    final br = await s.registerWalkIn(
      licensePlate: 'VAT-1', customerPhone: '0911000020', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 1000, assignedWasherIds: [tare, abebe],
    );
    await s.setTipRecipients(br.id, [tare]);
    await s.processPayment(bookingId: br.id, method: PaymentMethod.telebirr, amount: 1000, tipAmount: 100, paidToPhone: 'brighten');
    final mg = await s.registerWalkIn(
      licensePlate: 'VAT-2', customerPhone: '0911000021', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 500, assignedWasherIds: [abebe],
    );
    await s.processPayment(bookingId: mg.id, method: PaymentMethod.cbeBirr, amount: 500, paidToPhone: 'manager');
    await s.loadMonthMoney(force: true);
    var sum = s.monthAccountSummary;
    expect(sum.brightenFromCustomers, closeTo(1000, 0.01));
    expect(sum.brightenTips, closeTo(100, 0.01));
    expect(sum.managerReceived, closeTo(500, 0.01));
    expect(sum.managerNotSent, closeTo(500, 0.01));
    expect(sum.vat, closeTo(150, 0.01));

    // The Manager sends 300 to Brighten (VAT) and 200 to the owner (no VAT).
    s.switchRole(UserRole.manager);
    await s.recordAccountTransfers(toOwner: 200, toBrighten: 300, method: 'telebirr', reference: 'FT123');
    sum = s.monthAccountSummary;
    expect(sum.sentToOwner, closeTo(200, 0.01));
    expect(sum.sentToBrighten, closeTo(300, 0.01));
    expect(sum.managerNotSent, closeTo(0, 0.01));
    expect(sum.brightenVatBase, closeTo(1300, 0.01));
    expect(sum.vat, closeTo(195, 0.01));
    expect(s.monthTransfers.length, 2);
  });

  test("monthly expenses: washers carry 25%, shared equally, off their car shares before their rate", () async {
    final s = await newState();
    final (tare, abebe) = await twoWashers(s);
    final b = await s.registerWalkIn(
      licensePlate: 'EXP-1', customerPhone: '0911000030', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 1000, assignedWasherIds: [tare, abebe],
    );
    await s.processPayment(bookingId: b.id, method: PaymentMethod.cash, amount: 1000);
    s.switchRole(UserRole.admin);
    s.setSuperAdminStatus(true);
    await s.loadPayrollMonth(DateTime.now(), force: true);
    // Cash only: no VAT. Expenses 300 -> washers' part 75 -> shared by all washers.
    expect(await s.saveMonthlyExpense('rent', 300), isTrue);
    final n = s.expenseSharingWasherCount;
    expect(s.monthExpensesTotal, closeTo(300, 0.01));
    expect(s.washersExpensePart, closeTo(75, 0.01));
    expect(s.washerExpenseShare(abebe), closeTo(75 / n, 0.01));
    final shares = s.payrollLines.firstWhere((l) => l.staffId == tare).carShares;
    expect(shares, closeTo(500, 0.01));
    expect(s.washerPayrollCommission(tare), closeTo((500 - 75 / n) * 0.25, 0.01));
    expect(s.washerPayrollCommission(abebe), closeTo((500 - 75 / n) * 0.20, 0.01));
  });

  test('a Secondary Admin cannot change expenses directly: the change waits for the Super Admin', () async {
    final s = await newState();
    s.switchRole(UserRole.admin);
    s.setSuperAdminStatus(false);
    await s.loadPayrollMonth(DateTime.now(), force: true);
    expect(await s.saveMonthlyExpense('chemicals', 900), isTrue);
    expect(s.monthExpenseAmount('chemicals'), 0);
  });

  test("tips stay 'To pay' after closing; paid only with the signed sheet uploaded", () async {
    final s = await newState();
    final (tare, abebe) = await twoWashers(s);
    final b = await s.registerWalkIn(
      licensePlate: 'TPC-1', customerPhone: '0911000040', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 1000, assignedWasherIds: [tare, abebe],
    );
    await s.setTipRecipients(b.id, [tare, abebe]);
    await s.processPayment(bookingId: b.id, method: PaymentMethod.telebirr, amount: 1000, tipAmount: 150, paidToPhone: 'manager');
    await s.confirmDailyClosing(cashierName: 'Cashier', shiftType: 'day', closedByRole: 'cashier');
    var lines = s.tipPayoutLines(inPeriod: (_) => true).where((l) => l.plate == 'TPC-1').toList();
    expect(lines.every((l) => !l.paid), isTrue);
    expect(s.unpaidTipsByWasher('cashier')[tare], closeTo(75, 0.01));
    // No photo, no payment.
    expect(await s.markTipsPaidWithSheet(desk: 'cashier', sheetImage: ''), isNull);
    final sheet = await s.markTipsPaidWithSheet(desk: 'cashier', sheetImage: 'data:image/png;base64,AAAA');
    expect(sheet, isNotNull);
    expect(sheet!.total, closeTo(150, 0.01));
    expect(sheet.washerTips[abebe], closeTo(75, 0.01));
    lines = s.tipPayoutLines(inPeriod: (_) => true).where((l) => l.plate == 'TPC-1').toList();
    expect(lines.every((l) => l.paid && l.sheetId == sheet.id), isTrue);
    expect(s.unpaidTipsByWasher('cashier'), isEmpty);
    expect(await s.tipSheetImage(sheet.id), 'data:image/png;base64,AAAA');
  });
}
