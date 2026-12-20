import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// Shop items kept by a desk for the next day, the Manager's card left open overnight,
/// and the Storekeeper reopening her closing with her PIN.
void main() {
  setUp(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  Future<AppStateNotifier> withStock() async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    s.switchRole(UserRole.admin);
    await s.restockRetailItem(itemId: s.retailItems.first.id, addedQuantity: 20);
    return s;
  }

  test('Cashier keeps 2 for tomorrow: no shortage, a new line on her card, closing not blocked', () async {
    final s = await withStock();
    final item = s.allRetailItems.firstWhere((r) => r.id == s.retailItems.first.id);
    s.switchRole(UserRole.storekeeper);
    final line = await s.issueRetailToDesk(desk: 'cashier', itemId: item.id, qty: 5);
    s.switchRole(UserRole.cashier);
    expect(await s.signRetailLine(line!.id), isTrue);
    await s.recordRetailSale(item: item, quantity: 3, paymentMethod: PaymentMethod.cash, cashierName: 'Cashier');

    s.switchRole(UserRole.storekeeper);
    final code = await s.generateRetailCardOtp('cashier', received: {line.id: 0}, kept: {line.id: 2});
    s.switchRole(UserRole.cashier);
    expect(s.retailCardNeedsConfirm, isTrue);
    expect(await s.confirmRetailCard(enteredOtp: code!), isTrue);

    final done = s.retailDeskLines.firstWhere((l) => l.id == line.id);
    expect(done.shortage, 0);
    expect(done.qtyKept, 2);
    final carry = s.retailDeskLines.firstWhere((l) => l.carriedFrom == line.id);
    expect(carry.onHand, 2); // still hers, can be sold tomorrow
    expect(s.retailAvailableForMe(item.id), 2);
    expect(s.retailCardNeedsConfirm, isFalse); // the kept line is for the next closing
    expect(s.retailKeptTonight('cashier'), 2);
  });

  test("The Manager's closing is not blocked by items still on his card", () async {
    final s = await withStock();
    final item = s.allRetailItems.firstWhere((r) => r.id == s.retailItems.first.id);
    s.switchRole(UserRole.storekeeper);
    final line = await s.issueRetailToDesk(desk: 'manager', itemId: item.id, qty: 4);
    s.switchRole(UserRole.manager);
    expect(await s.signRetailLine(line!.id), isTrue);
    expect(s.retailCardNeedsConfirm, isFalse); // counted with the Storekeeper next morning
  });

  test('Storekeeper reopens her closing with her PIN and closes again (same day, same row)', () async {
    final s = await withStock();
    s.switchRole(UserRole.storekeeper);
    final first = await s.closeStorekeeperDay(headWasher: 'Head washer');
    expect(first, isNotNull);
    expect(s.storekeeperDayClosed, isTrue);
    expect(await s.closeStorekeeperDay(headWasher: 'x'), isNull); // closed: reopen first

    expect(await s.reopenStorekeeperDay('0000-wrong'), 'wrongPin');
    expect(s.storekeeperDayClosed, isTrue);

    // A storekeeper login with a known PIN (in-memory test credentials).
    s.switchRole(UserRole.admin);
    s.setSuperAdminStatus(true);
    await s.addStaffCredential(username: 'sk_test', pin: '483726', role: UserRole.storekeeper, fullName: 'Test Storekeeper');
    s.setSuperAdminStatus(false);
    s.switchRole(UserRole.storekeeper);
    expect(await s.reopenStorekeeperDay('483726'), isNull);
    expect(s.storekeeperDayClosed, isFalse);
    expect(s.storekeeperClosingToday!.isReopened, isTrue);

    final again = await s.closeStorekeeperDay(headWasher: 'Head washer');
    expect(again, isNotNull);
    expect(again!.id, first!.id); // same day, same closing replaced
    expect(again.reopenCount, 1);
    expect(s.storekeeperDayClosed, isTrue);
    expect(s.storekeeperClosings.where((c) => c.day == first!.day).length, 1);
  });
}
