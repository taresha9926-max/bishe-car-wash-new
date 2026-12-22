import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/features/admin/domain/models/daily_financial_closing.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// Both desks keep a float (1000 ETB emergency cash). What was kept at the last closing is
/// the next day's start; at closing it is refilled from the cash first, the rest handed over.
void main() {
  final originalFrom = AppStateNotifier.floatCarryFrom;
  setUp(() => AppStateNotifier.floatCarryFrom = DateTime.utc(2000));
  tearDown(() => AppStateNotifier.floatCarryFrom = originalFrom);

  DailyFinancialClosing yesterday(String role, double kept) {
    final y = DateTime.now().subtract(const Duration(days: 1));
    return DailyFinancialClosing(
      id: 'closing-y-$role',
      closingDate: y,
      closedAt: y,
      cashierName: role,
      grossRevenue: 0,
      cashRevenue: 0,
      digitalRevenue: 0,
      providerBreakdown: const {},
      carsWashedCount: 0,
      commissionPool: 0,
      netStationProfit: 0,
      cashDeposited: 0,
      pettyCashExpenses: 0,
      cashRemaining: 0,
      washerDividends: const {},
      isConfirmed: true,
      shiftType: role == 'manager' ? 'night' : 'day',
      closedByRole: role,
      expectedCash: kept,
      countedCash: kept,
      floatKept: kept,
    );
  }

  test('no earlier closing: both desks start with the full 1000', () async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    expect(s.floatStartFor('cashier'), 1000);
    expect(s.floatStartFor('manager'), 1000);
  });

  test('a float spent yesterday carries over, and is refilled from cash at closing', () async {
    final repo = WashRepositoryImpl();
    await repo.saveDailyFinancialClosing(yesterday('cashier', 700));
    await repo.saveDailyFinancialClosing(yesterday('manager', 400));
    final s = AppStateNotifier(repository: repo);
    await s.loadData();
    expect(s.floatStartFor('cashier'), 700);
    expect(s.floatStartFor('manager'), 400);
    expect(s.cashierFloatETB, 700);

    // Cashier: no cash today; she counts the 700 left → keeps 700, hands over nothing.
    s.switchRole(UserRole.cashier);
    final drawer = s.cashierDrawerBalanceETB;
    final c = await s.confirmDailyClosing(
      cashierName: 'Cashier', shiftType: 'day', closedByRole: 'cashier', countedCash: drawer + 700);
    expect(c.expectedCash, closeTo(drawer + 700, 0.01));
    expect(c.floatKept, closeTo((drawer + 700).clamp(0, 1000), 0.01));
    expect(s.floatNowFor('cashier'), c.floatKept);
  });

  test('closing with enough cash refills the float to 1000', () async {
    final repo = WashRepositoryImpl();
    await repo.saveDailyFinancialClosing(yesterday('manager', 400));
    final s = AppStateNotifier(repository: repo);
    await s.loadData();
    s.switchRole(UserRole.manager);
    final custody = s.managerCustodyCashETB;
    // He counts 2000 more than his float start: 1000 stays as float, the rest goes.
    final c = await s.confirmDailyClosing(
      cashierName: 'Manager', shiftType: 'night', closedByRole: 'manager', countedCash: custody + 400 + 2000);
    expect(c.expectedCash, closeTo(custody + 400, 0.01));
    expect(c.floatKept, 1000);
    expect(c.handoverCashAmount, closeTo(custody + 400 + 2000 - 1000, 0.01));
  });
}
