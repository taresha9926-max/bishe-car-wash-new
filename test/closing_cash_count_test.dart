import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// Daily closing cash count: the Cashier keeps her 1000 ETB float and hands over the
/// rest; the counted cash and any over/short (with its reason) are saved on the closing.
void main() {
  setUp(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  Future<AppStateNotifier> cashierWith500Cash() async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    s.switchRole(UserRole.cashier);
    final w = s.availableWashers.first;
    final b = await s.registerWalkIn(
      licensePlate: 'CNT-1', customerPhone: '0911000050', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 500, assignedWasherIds: [w.id],
    );
    await s.processPayment(bookingId: b.id, method: PaymentMethod.cash, amount: 500);
    return s;
  }

  test('counted cash matches: float kept, the rest handed over', () async {
    final s = await cashierWith500Cash();
    final drawer = s.cashierDrawerBalanceETB;
    final c = await s.confirmDailyClosing(
      cashierName: 'Cashier', shiftType: 'day', closedByRole: 'cashier',
      countedCash: drawer + 1000,
    );
    expect(c.expectedCash, closeTo(drawer + 1000, 0.01));
    expect(c.floatKept, 1000);
    expect(c.cashVariance, closeTo(0, 0.01));
    expect(c.handoverCashAmount, closeTo(drawer, 0.01));
    expect(c.cashRemaining, closeTo(drawer, 0.01));
  });

  test('short by 50: saved with the reason, hands over what is there above the float', () async {
    final s = await cashierWith500Cash();
    final drawer = s.cashierDrawerBalanceETB;
    final c = await s.confirmDailyClosing(
      cashierName: 'Cashier', shiftType: 'day', closedByRole: 'cashier',
      countedCash: drawer + 1000 - 50, varianceReason: 'Change given twice',
    );
    expect(c.cashVariance, closeTo(-50, 0.01));
    expect(c.varianceReason, 'Change given twice');
    expect(c.handoverCashAmount, closeTo(drawer - 50, 0.01));
    // Saved and read back with the closing's details.
    final tag = SupabaseWashRepositoryImpl.encodeClosingNotesWithMeta(c);
    final back = SupabaseWashRepositoryImpl.applyHandoverMetaToClosing(c.copyWith(), tag);
    expect(back.countedCash, closeTo(drawer + 950, 0.01));
    expect(back.floatKept, 1000);
    expect(back.varianceReason, 'Change given twice');
  });

  test('night closing: only the Super Admin accepts it (the day is then closed)', () async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    s.switchRole(UserRole.manager);
    final night = await s.confirmDailyClosing(cashierName: 'Manager', shiftType: 'night', closedByRole: 'manager');
    s.switchRole(UserRole.admin);
    s.setSuperAdminStatus(false);
    expect(await s.acceptAdminHandover(adminName: 'Second', enteredOtp: night.handoverOtp, shiftType: 'night'), isFalse);
    s.setSuperAdminStatus(true);
    expect(await s.acceptAdminHandover(adminName: 'Owner', enteredOtp: night.handoverOtp, shiftType: 'night'), isTrue);
    expect(s.isTodayFullyClosed, isTrue);
  });

  test("'Keep with me': held until deposited with a photo; Brighten deposits count for VAT", () async {
    final s = await cashierWith500Cash();
    final drawer = s.cashierDrawerBalanceETB;
    await s.confirmDailyClosing(
      cashierName: 'Hana', shiftType: 'day', closedByRole: 'cashier',
      handoverMethod: 'keep_with_me', countedCash: drawer + 1000, notes: 'Manager absent',
    );
    expect(s.openHeldCashFor('cashier').length, 1);
    final held = s.openHeldCashFor('cashier').first;
    expect(held.amount, closeTo(drawer, 0.01));
    expect(held.reason, 'Manager absent');
    expect(s.hasOpenHeldCash, isTrue);
    // Not overdue the same day; overdue two station days later.
    expect(s.isHeldCashOverdue(held), isFalse);
    expect(s.isHeldCashOverdue(held, now: DateTime.now().add(const Duration(days: 2))), isTrue);
    // No photo: refused.
    expect(await s.settleHeldCashByDeposit(held.id, toAccount: 'brighten', reference: 'FT1', proofImage: ''), isFalse);
    expect(await s.settleHeldCashByDeposit(held.id, toAccount: 'brighten', reference: 'FT1', proofImage: 'data:image/png;base64,AA'), isTrue);
    expect(s.hasOpenHeldCash, isFalse);
    expect(await s.heldCashProof(held.id), 'data:image/png;base64,AA');
    expect(s.monthAccountSummary.brightenFromCustomers, closeTo(drawer, 0.01));
  });

  test('held cash brought to the next closing: added to expected cash, then settled', () async {
    final s = await cashierWith500Cash();
    final drawer = s.cashierDrawerBalanceETB;
    await s.confirmDailyClosing(
      cashierName: 'Hana', shiftType: 'day', closedByRole: 'cashier',
      handoverMethod: 'keep_with_me', countedCash: drawer + 1000,
    );
    final c2 = await s.confirmDailyClosing(
      cashierName: 'Hana', shiftType: 'day', closedByRole: 'cashier',
      handoverMethod: 'manager_otp', includeHeldCash: true,
    );
    // The first closing emptied the drawer (above the float): expected = float + held cash.
    expect(c2.expectedCash, closeTo(s.cashierFloatETB + drawer, 0.01));
    expect(c2.handoverCashAmount, closeTo(drawer, 0.01));
    expect(s.hasOpenHeldCash, isFalse);
    expect(s.heldCash.first.settledHow, 'next_closing');
  });
}
