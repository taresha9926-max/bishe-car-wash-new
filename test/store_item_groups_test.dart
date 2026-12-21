import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/consumable_item.dart';

/// Store items by use: washing and wear items go by the head washer's exchange and are
/// shared 25/75; maintenance supplies are issued on request and are the Admin's own cost.
void main() {
  test('Group defaults: shower soap is shower, others washing; saved group is kept', () {
    const soap = ConsumableItem(id: 'CS-018', name: 'Soap for Shower', nameAmharic: '', category: '', unit: 'Bars', currentStock: 5);
    const shampoo = ConsumableItem(id: 'CS-009', name: 'Car Shampoo', nameAmharic: '', category: '', unit: 'Liters', currentStock: 5);
    expect(soap.group, ConsumableItem.groupShower);
    expect(shampoo.group, ConsumableItem.groupWash);
    final oil = shampoo.copyWith(usageGroup: ConsumableItem.groupMaintenance);
    expect(oil.isMaintenance, isTrue);
    expect(ConsumableItem.fromJson(oil.toJson()).group, ConsumableItem.groupMaintenance);
  });

  test('Maintenance item: issued on request, not exchanged, not in the shared chemicals', () async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    s.switchRole(UserRole.storekeeper);
    final base = s.consumables.firstWhere((c) => !c.isDecommissioned && c.group == ConsumableItem.groupWash);
    final item = base.copyWith(currentStock: 10, unitCostEtb: 100, usageGroup: ConsumableItem.groupMaintenance);
    await s.saveConsumable(item);
    final chemicalsBefore = s.autoChemicalsExpense;

    // The exchange refuses a maintenance item.
    await s.exchangeConsumableEmptyForNew(itemId: item.id, quantity: 2, washerTeamLeaderName: 'Head washer');
    expect(s.consumables.firstWhere((c) => c.id == item.id).currentStock, 10);

    // Issued on request instead.
    expect(await s.issueMaintenanceItem(itemId: item.id, quantity: 2, receiverName: 'Guard', purpose: 'Generator'), isTrue);
    expect(s.consumables.firstWhere((c) => c.id == item.id).currentStock, 8);
    expect(s.stockTransactions.first.type, 'maintenanceIssue');
    expect(s.autoChemicalsExpense, closeTo(chemicalsBefore, 0.01));
    expect(s.maintenanceIssuedInPeriod, greaterThanOrEqualTo(200));
  });

  test('Wear item goes by the exchange and counts in the shared chemicals', () async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    s.switchRole(UserRole.storekeeper);
    final base = s.consumables.firstWhere((c) => !c.isDecommissioned && c.group == ConsumableItem.groupWash);
    final towels = base.copyWith(currentStock: 10, unitCostEtb: 50, usageGroup: ConsumableItem.groupWear);
    await s.saveConsumable(towels);
    final before = s.autoChemicalsExpense;
    await s.exchangeConsumableEmptyForNew(itemId: towels.id, quantity: 2, washerTeamLeaderName: 'Head washer');
    expect(s.consumables.firstWhere((c) => c.id == towels.id).currentStock, 8);
    expect(s.autoChemicalsExpense, closeTo(before + 100, 0.01));
    expect(await s.issueMaintenanceItem(itemId: towels.id, quantity: 1, receiverName: 'x'), isFalse);
  });
}
