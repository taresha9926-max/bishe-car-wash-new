import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/core/utils/station_time.dart';
import 'package:bishe_car_wash/features/admin/domain/models/bank_deposit_record.dart';
import 'package:bishe_car_wash/features/admin/domain/models/petty_cash_expense.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/service_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_booking.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_package.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_record.dart';

/// Prompt 3: one set of money numbers. Fixed inputs, exact expected outputs.
void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  const pkg = WashPackage(
    id: 'p1',
    name: 'Body',
    description: '',
    durationMinutes: 25,
    pricingByCarType: {CarType.automobile: 500, CarType.minibus: 700, CarType.truck: 1000},
    features: [],
  );

  // 30 Nov 2026, 10:00 in Bishoftu = 07:00 UTC.
  final day = DateTime.utc(2026, 11, 30, 7);

  WashBooking car({
    required double amount,
    PaymentMethod method = PaymentMethod.cash,
    double tip = 0,
    bool carpet = false,
    DateTime? paidAtUtc,
    String role = 'cashier',
    double splitCash = 0,
    double splitDigital = 0,
  }) =>
      WashBooking(
        id: 'b-${amount.toInt()}-${method.name}-$carpet-${paidAtUtc?.millisecondsSinceEpoch}',
        customerName: 'x',
        customerPhone: '',
        serviceType: ServiceType.walkInStation,
        carType: CarType.automobile,
        licensePlate: 'AA1',
        package: pkg,
        status: WashStatus.completed,
        isCarpet: carpet,
        payment: PaymentInfo(
          isPaid: true,
          method: method,
          amount: amount,
          tipAmount: tip,
          paidAt: paidAtUtc ?? day,
          collectedByRole: role,
          splitCashAmount: splitCash,
          splitDigitalAmount: splitDigital,
        ),
        createdAt: paidAtUtc ?? day,
      );

  PettyCashExpense petty(double amount, {String role = 'cashier'}) => PettyCashExpense(
        id: 'pc-$amount',
        amount: amount,
        category: 'Supplies',
        reason: 'test',
        loggedByCashier: 'c',
        loggedAt: day,
        loggedByRole: role,
      );

  test('Drawer remaining = cash − petty cash − bank deposits (3,600 − 555 = 3,045)', () {
    final t = FinancialTotalsService.forStationDay(
      day,
      bookings: [car(amount: 2000), car(amount: 1600)],
      pettyCash: [petty(555)],
      scope: MoneyScope.cashier,
      pettyRole: (e) => e.loggedByRole,
    );
    expect(t.cash, 3600);
    expect(t.pettyCash, 555);
    expect(t.drawerRemaining, 3045);
  });

  test('Bank deposits and cash handed over also come out of the drawer', () {
    final t = FinancialTotalsService.forStationDay(
      day,
      bookings: [car(amount: 5000)],
      pettyCash: [petty(200)],
      deposits: [
        BankDepositRecord(
          id: 'd1',
          amount: 1000,
          accountKey: 'account_a',
          accountName: 'A',
          accountNumber: '1',
          bankName: 'CBE',
          referenceSlipNumber: 'r',
          depositedAt: day,
          cashierName: 'c',
          depositedByRole: 'cashier',
        ),
      ],
      cashHandedOver: 300,
      pettyRole: (e) => e.loggedByRole,
      depositRole: (d) => d.depositedByRole,
    );
    expect(t.drawerRemaining, 5000 - 200 - 1000 - 300);
  });

  test('VAT is 15% of car wash only; pool is 15% of net service revenue; tips on top', () {
    final t = FinancialTotalsService.forStationDay(
      day,
      bookings: [car(amount: 1000, tip: 50), car(amount: 500, carpet: true)],
      showers: [
        ShowerRecord(id: 's1', userCount: 2, unitPrice: 50, totalAmount: 100, recordedAt: day, recordedBy: 'c'),
      ],
    );
    expect(t.vat, 150);
    expect(t.netServiceRevenue, 1350);
    expect(t.netRevenue, 1450);
    expect(t.commissionPool, closeTo(202.5, 0.001));
    expect(t.commissionPoolWithTips, closeTo(252.5, 0.001));
    expect(t.grossRevenue, 1000 + 500 + 50 + 100);
    expect(t.carsWashed, 1);
    expect(t.carpetsCleaned, 1);
  });

  test('Cash and digital: split payments and tips', () {
    final t = FinancialTotalsService.forStationDay(
      day,
      bookings: [
        car(amount: 700, method: PaymentMethod.telebirr, tip: 30),
        car(amount: 1000, method: PaymentMethod.cash, splitCash: 400, splitDigital: 600, tip: 20),
      ],
    );
    expect(t.cash, 400);
    expect(t.digital, 730 + 600 + 20);
    expect(t.cash + t.digital, t.grossRevenue);
  });

  test('"Today" is the Bishoftu day (UTC+3), whatever the device time zone', () {
    // 22:30 on 29 Nov in Bishoftu = 19:30 UTC 29 Nov.
    final lateEvening = DateTime.utc(2026, 11, 29, 19, 30);
    // 00:30 on 30 Nov in Bishoftu = 21:30 UTC 29 Nov.
    final afterMidnight = DateTime.utc(2026, 11, 29, 21, 30);
    expect(StationTime.isSameDay(lateEvening, DateTime.utc(2026, 11, 29, 12)), isTrue);
    expect(StationTime.isSameDay(afterMidnight, day), isTrue);

    final t = FinancialTotalsService.forStationDay(
      day,
      bookings: [car(amount: 500, paidAtUtc: lateEvening), car(amount: 700, paidAtUtc: afterMidnight)],
    );
    expect(t.carWashRevenue, 700);
    expect(t.carsWashed, 1);
  });

  test('Cashier and manager money are kept apart', () {
    final bookings = [car(amount: 1000), car(amount: 400, role: 'operationalManager')];
    final cashier = FinancialTotalsService.forStationDay(day, bookings: bookings, scope: MoneyScope.cashier);
    final manager = FinancialTotalsService.forStationDay(day, bookings: bookings, scope: MoneyScope.manager);
    final station = FinancialTotalsService.forStationDay(day, bookings: bookings);
    expect(cashier.cash, 1000);
    expect(manager.cash, 400);
    expect(station.cash, cashier.cash + manager.cash);
  });

  test('Washer shares that do not add up to 100% are scaled (8 × 25% → 12.5% each)', () {
    final shares = FinancialTotalsService.normalisedShares({for (var i = 0; i < 8; i++) 'w$i': 25});
    expect(shares.values.every((v) => (v - 0.125).abs() < 1e-9), isTrue);
    expect(shares.values.fold<double>(0, (s, v) => s + v), closeTo(1, 1e-9));
  });
}
