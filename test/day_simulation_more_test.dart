import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/service_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_purchase.dart';

/// Whole-app workflow checks, part 2: the cash handover chain to the end of the day, online
/// bookers, a Super Admin correction, the shop desk card, and the store into the month's
/// expenses and the washers' pay. Each one ends with the rules every screen must agree on.
void main() {
  setUp(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  Future<String> paidCar(AppStateNotifier s, String plate, double price) async {
    final w = s.availableWashers.first;
    final b = await s.registerWalkIn(
      licensePlate: plate, customerPhone: '0911000091', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: price, assignedWasherIds: [w.id],
    );
    await s.updateWashStatus(b.id, WashStatus.washing);
    await s.updateWashStatus(b.id, WashStatus.completed);
    await s.processPayment(bookingId: b.id, method: PaymentMethod.cash, amount: price);
    return b.id;
  }

  test('cash handover chain: Cashier -> Manager (code) -> night closing -> Super Admin', () async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    s.switchRole(UserRole.cashier);
    await paidCar(s, 'HO-A', 400);
    final drawer = s.cashierDrawerBalanceETB;
    expect(drawer, closeTo(400, 0.01));
    final day = await s.confirmDailyClosing(cashierName: 'Cashier', countedCash: drawer + s.cashierFloatETB);
    expect(day.handoverOtp, isNotNull);
    expect(s.cashierDrawerBalanceETB, 0); // handed over

    s.switchRole(UserRole.manager);
    expect(await s.acceptCashierHandover(managerName: 'Manager', enteredOtp: '0000'), isFalse); // wrong code
    expect(await s.acceptCashierHandover(managerName: 'Manager', enteredOtp: day.handoverOtp), isTrue);
    expect(s.managerCarriedCashETB, closeTo(400, 0.01));
    await paidCar(s, 'HO-C', 500);
    expect(s.managerCustodyCashETB, closeTo(900, 0.01)); // carried + his own

    final night = await s.confirmDailyClosing(
      cashierName: 'Manager', shiftType: 'night', closedByRole: 'operationalManager',
      // His drawer holds his float (1000) too; it stays, everything above is handed over.
      countedCash: s.managerCustodyCashETB + s.floatStartFor('manager'),
    );
    expect(night.grossRevenue, closeTo(500, 0.01)); // his own money only
    expect(night.handoverCashAmount, closeTo(900, 0.01)); // everything he holds

    s.switchRole(UserRole.admin);
    s.setSuperAdminStatus(true);
    expect(await s.acceptAdminHandover(adminName: 'Owner', enteredOtp: night.handoverOtp, shiftType: 'night'), isTrue);
    expect(s.isTodayFullyClosed, isTrue);
    // The day's totals did not change by being handed on.
    expect(s.todayTotals.grossRevenue, closeTo(900, 0.01));
  });

  test('online booker: not counted until paid; paid at the approving desk; no-show cleared at night', () async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    final arrived = await s.bookNewWash(
      customerName: 'Online A', customerPhone: '0911000092', serviceType: ServiceType.walkInStation,
      carType: CarType.automobile, licensePlate: 'ON-A', package: s.packages.first,
    );
    final noShow = await s.bookNewWash(
      customerName: 'Online B', customerPhone: '0911000093', serviceType: ServiceType.walkInStation,
      carType: CarType.automobile, licensePlate: 'ON-B', package: s.packages.first,
    );
    s.switchRole(UserRole.manager);
    await s.approveOnlineBookingArrival(arrived.id);
    await s.updateWashStatus(arrived.id, WashStatus.washing);
    await s.updateWashStatus(arrived.id, WashStatus.completed);
    expect(s.todayTotals.grossRevenue, 0); // nothing paid yet
    final price = FinancialTotalsService.bookingAmount(s.bookings.firstWhere((b) => b.id == arrived.id));
    await s.processPayment(bookingId: arrived.id, method: PaymentMethod.cash, amount: price);
    expect(s.managerTodayTotals.grossRevenue, closeTo(price, 0.01));
    expect(s.cashierTodayTotals.grossRevenue, 0);

    await s.confirmDailyClosing(
      cashierName: 'Manager', shiftType: 'night', closedByRole: 'operationalManager',
      countedCash: s.managerCustodyCashETB,
    );
    expect(s.bookings.any((b) => b.id == noShow.id), isFalse); // the no-show is cleared
    expect(s.bookings.any((b) => b.id == arrived.id), isTrue); // the paid car stays
  });

  test('Super Admin deletes a paid car: every total, the commission and the VAT follow', () async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    s.switchRole(UserRole.cashier);
    final keep = await paidCar(s, 'DEL-K', 400);
    final gone = await paidCar(s, 'DEL-G', 600);
    final commissionBefore = s.todayTotals.commissionPool;
    final goneCommission = s.bookingCommissionETB(s.bookings.firstWhere((b) => b.id == gone));

    s.switchRole(UserRole.admin);
    s.setSuperAdminStatus(true);
    expect(await s.superAdminDeleteBooking(gone, reason: 'registered twice'), isNull);
    expect(s.todayTotals.grossRevenue, closeTo(400, 0.01));
    expect(s.cashierTodayTotals.grossRevenue, closeTo(400, 0.01));
    expect(s.todayTotals.carsWashed, 1);
    expect(s.todayTotals.commissionPool, closeTo(commissionBefore - goneCommission, 0.01));
    expect(s.bookings.any((b) => b.id == keep), isTrue);
  });

  test('shop desk card: issued 10, sold 8, 1 back, 1 short; stock and desk money agree', () async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    // The Admin restocks the first shop item so there are enough to hand out.
    s.switchRole(UserRole.admin);
    final first = s.retailItems.first;
    await s.restockRetailItem(itemId: first.id, addedQuantity: 20);
    final item = s.allRetailItems.firstWhere((r) => r.id == first.id);
    final stockBefore = item.currentStock;
    expect(stockBefore, greaterThanOrEqualTo(10));

    s.switchRole(UserRole.storekeeper);
    final line = await s.issueRetailToDesk(desk: 'cashier', itemId: item.id, qty: 10);
    expect(line, isNotNull);
    s.switchRole(UserRole.cashier);
    expect(await s.signRetailLine(line!.id), isTrue);
    await s.recordRetailSale(item: item, quantity: 8, paymentMethod: PaymentMethod.cash, cashierName: 'Cashier');
    expect(s.cashierTodayTotals.retailItems, 8);
    expect(s.cashierTodayTotals.retailRevenue, closeTo(8 * item.sellingPriceEtb, 0.01));
    expect(s.todayTotals.retailRevenue, closeTo(8 * item.sellingPriceEtb, 0.01));

    s.switchRole(UserRole.storekeeper);
    final code = await s.generateRetailCardOtp('cashier', received: {line.id: 1});
    expect(code, isNotNull);
    s.switchRole(UserRole.cashier);
    expect(await s.confirmRetailCard(enteredOtp: code!), isTrue);
    final done = s.retailDeskLines.firstWhere((l) => l.id == line.id);
    expect(done.qtySold, 8);
    expect(done.qtyReturned, 1);
    expect(done.shortage, 1);
    final after = s.allRetailItems.firstWhere((r) => r.id == item.id).currentStock;
    expect(after, stockBefore - 10 + 1); // 9 left the store for good: 8 sold, 1 missing
  });

  test('store into the month: counted purchase, float, exchange -> chemicals expense -> washers 25%', () async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    final shampoo = s.consumables.firstWhere((c) => c.id == 'CS-009');
    final start = shampoo.currentStock;

    s.switchRole(UserRole.admin);
    final p = await s.recordStockPurchase(supplier: 'Supplier', lines: [
      StockPurchaseLine(kind: StockPurchaseLine.consumable, itemId: 'CS-009', itemName: shampoo.name,
          unit: shampoo.unit, qtyOrdered: 30, unitCost: 150),
    ]);
    expect(p, isNotNull);
    // Not in stock until the Storekeeper counts and signs.
    expect(s.consumables.firstWhere((c) => c.id == 'CS-009').currentStock, start);

    s.switchRole(UserRole.storekeeper);
    expect(await s.receivePurchase(purchaseId: p!.id, signedBy: 'Storekeeper'), isTrue);
    expect(s.consumables.firstWhere((c) => c.id == 'CS-009').currentStock, start + 30);
    await s.issueInitialFloat(itemId: 'CS-009', quantity: 15, receiverName: 'Head washer');
    await s.exchangeConsumableEmptyForNew(itemId: 'CS-009', quantity: 5, washerTeamLeaderName: 'Head washer');
    expect(s.consumables.firstWhere((c) => c.id == 'CS-009').currentStock, start + 30 - 15 - 5);

    // Only the exchange is the month's chemicals (the float is still held by the head washer).
    final unitCost = s.consumables.firstWhere((c) => c.id == 'CS-009').unitCostEtb;
    expect(s.autoChemicalsExpense, closeTo(5 * unitCost, 0.01));
    s.switchRole(UserRole.admin);
    expect(s.washersExpensePart, closeTo(s.monthExpensesTotal * 0.25, 0.01));
  });
}
