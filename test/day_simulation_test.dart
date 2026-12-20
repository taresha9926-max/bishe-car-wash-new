import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// Whole-app workflow check: a station day on the Cashier and Manager desks (cars, digital
/// payments, tips, showers, petty cash, deposit, closing), then the rules every screen must
/// agree on: each payment counts once and for one desk, the drawer adds up, the closing
/// shows the desk's numbers, the washers' pay and the VAT follow the new rules.
void main() {
  setUp(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  Future<String> car(AppStateNotifier s, String plate, double price) async {
    final w = s.availableWashers.first;
    final b = await s.registerWalkIn(
      licensePlate: plate, customerPhone: '0911000090', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: price, assignedWasherIds: [w.id],
    );
    await s.updateWashStatus(b.id, WashStatus.washing);
    await s.updateWashStatus(b.id, WashStatus.completed);
    return b.id;
  }

  test('a full desk day adds up the same on every screen', () async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    final price = s.showerPricePerPerson;

    // --- Day: Cashier ---
    s.switchRole(UserRole.cashier);
    final a = await car(s, 'DAY-A', 400);
    await s.processPayment(bookingId: a, method: PaymentMethod.cash, amount: 400);
    final b = await car(s, 'DAY-B', 600);
    final washerB = s.bookings.firstWhere((x) => x.id == b).assignedWasherIdList.first;
    await s.setTipRecipients(b, [washerB]);
    await s.processPayment(
      bookingId: b, method: PaymentMethod.telebirr, amount: 600, tipAmount: 50,
      transactionRef: 'TB-DAY-1', paidToPhone: 'brighten',
    );
    await s.recordShowerEntry(userCount: 3, paymentMethod: PaymentMethod.cash, cashierName: 'Cashier');
    await s.recordPettyCashExpense(amount: 100, category: 'Water', reason: 'Bottled water', cashierName: 'Cashier');

    // --- Night: Manager ---
    s.switchRole(UserRole.manager);
    final c = await car(s, 'DAY-C', 500);
    await s.processPayment(bookingId: c, method: PaymentMethod.cash, amount: 500);
    await s.recordShowerEntry(
      userCount: 2, paymentMethod: PaymentMethod.telebirr, cashierName: 'Manager',
      transactionRef: 'TB-DAY-2', paidToPhone: 'brighten',
    );

    final station = s.todayTotals;
    final cashier = s.cashierTodayTotals;
    final manager = s.managerTodayTotals;

    // 1. Each payment counts once, for one desk.
    expect(cashier.grossRevenue + manager.grossRevenue, closeTo(station.grossRevenue, 0.01));
    expect(station.carsWashed, 3);
    expect(cashier.carsWashed, 2);
    expect(manager.carsWashed, 1);

    // 2. Money by kind, per desk.
    expect(cashier.cash, closeTo(400 + 3 * price, 0.01));
    expect(cashier.digital, closeTo(600 + 50, 0.01)); // the tip came in by Telebirr
    expect(cashier.tips, closeTo(50, 0.01));
    expect(manager.cash, closeTo(500, 0.01));
    expect(manager.digital, closeTo(2 * price, 0.01));
    expect(station.showerUsers, 5);

    // 3. The Cashier's drawer: her cash minus her petty cash minus the tips she paid the
    //    washers in cash (her float is kept apart).
    expect(cashier.pettyCash, closeTo(100, 0.01));
    expect(s.cashierDrawerBalanceETB, closeTo(400 + 3 * price - 100 - 50, 0.01));

    // 4. Washers: each paid car's share x the washer's own rate; tips are not commission.
    final commission = s.bookingCommissionETB(s.bookings.firstWhere((x) => x.id == a)) +
        s.bookingCommissionETB(s.bookings.firstWhere((x) => x.id == b)) +
        s.bookingCommissionETB(s.bookings.firstWhere((x) => x.id == c));
    expect(commission, greaterThan(0));
    expect(station.commissionPool, closeTo(commission, 0.01));

    // 5. VAT: 15% of station money into Brighten, tips left out (600 car + shower).
    expect(station.vat, closeTo(0.15 * (600 + 2 * price), 0.01));
  });

  test('the Cashier\'s closing shows her own numbers and empties her drawer', () async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    s.switchRole(UserRole.cashier);
    final a = await car(s, 'CLS-A', 400);
    await s.processPayment(bookingId: a, method: PaymentMethod.cash, amount: 400);
    s.switchRole(UserRole.manager);
    final c = await car(s, 'CLS-C', 900);
    await s.processPayment(bookingId: c, method: PaymentMethod.cash, amount: 900);

    s.switchRole(UserRole.cashier);
    final expected = s.cashierDrawerBalanceETB;
    final closing = await s.confirmDailyClosing(
      cashierName: 'Cashier', countedCash: expected + s.cashierFloatETB,
    );
    expect(closing.grossRevenue, closeTo(400, 0.01)); // not the Manager's 900
    expect(closing.cashRevenue, closeTo(400, 0.01));
    expect(closing.handoverCashAmount, closeTo(expected, 0.01));
  });
}
