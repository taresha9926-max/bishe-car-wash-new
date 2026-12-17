import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_item.dart';

/// Records what the app sends for shop items (the server table and its one-step stock update).
class _RecordingRepo extends WashRepositoryImpl {
  final stockCalls = <String>[];
  final savedItems = <String>[];
  int configSaves = 0;
  List<RetailItem>? tableRows;

  @override
  Future<List<RetailItem>?> getRetailItems() async => tableRows;

  final serverStock = <String, int>{};

  @override
  Future<int?> adjustRetailStock(String itemId, int delta, {double? unitCost}) async {
    stockCalls.add('$itemId:$delta${(unitCost ?? 0) > 0 ? '@${unitCost!.toStringAsFixed(0)}' : ''}');
    final n = (serverStock[itemId] ?? 0) + delta;
    serverStock[itemId] = n < 0 ? 0 : n;
    return serverStock[itemId];
  }

  @override
  Future<void> saveRetailItem(RetailItem item, {int sortOrder = 0}) async => savedItems.add(item.id);

  @override
  Future<void> savePricingAndCommissionConfig(Map<String, dynamic> config) async {
    configSaves++;
    await super.savePricingAndCommissionConfig(config);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every shop stock change is one server step; the shared settings record is not re-saved', () async {
    final repo = _RecordingRepo();
    final state = AppStateNotifier(repository: repo);
    await state.loadData();
    final saves0 = repo.configSaves;

    state.switchRole(UserRole.admin);
    await state.restockRetailItem(itemId: 'RTL-002', addedQuantity: 5, unitCostEtb: 600);
    state.switchRole(UserRole.storekeeper);
    final line = await state.issueRetailToDesk(desk: 'cashier', itemId: 'RTL-002', qty: 3);
    state.switchRole(UserRole.cashier);
    await state.signRetailLine(line!.id);
    await state.recordRetailSale(
      item: state.allRetailItems.firstWhere((i) => i.id == 'RTL-002'),
      quantity: 1,
      paymentMethod: PaymentMethod.cash,
      cashierName: 'Chaltu',
    );
    state.switchRole(UserRole.storekeeper);
    final code = await state.generateRetailCardOtp('cashier');
    state.switchRole(UserRole.cashier);
    expect(await state.confirmRetailCard(enteredOtp: code!, returned: {line.id: 2}), isTrue);
    expect(state.retailDeskLinesOf('cashier').first.qtyReturned, 2);
    expect(state.retailStoreStock('RTL-002'), 4); // 2 in the store + 2 given back
    state.switchRole(UserRole.storekeeper);
    await state.issueRetailToDesk(desk: 'manager', itemId: 'RTL-002', qty: 1); // folds the 2 returned first

    expect(repo.stockCalls, ['RTL-002:5@600', 'RTL-002:-3', 'RTL-002:2', 'RTL-002:-1']);
    expect(repo.configSaves, saves0);
    expect(state.allRetailItems.firstWhere((i) => i.id == 'RTL-002').currentStock, 3);
  });

  test('the Admin saves an item to the table; the table, when there, is the list', () async {
    final repo = _RecordingRepo();
    final state = AppStateNotifier(repository: repo);
    await state.loadData();
    state.switchRole(UserRole.admin);
    state.setSuperAdminStatus(true);
    final item = state.allRetailItems.first.copyWith(sellingPriceEtb: 1234);
    await state.addOrUpdateRetailItem(item);
    expect(repo.savedItems, [item.id]);

    final repo2 = _RecordingRepo()
      ..tableRows = const [
        RetailItem(id: 'RTL-T1', name: 'From table', nameAmharic: 'T', sellingPriceEtb: 50, currentStock: 7),
      ];
    final state2 = AppStateNotifier(repository: repo2);
    await state2.loadData();
    expect(state2.allRetailItems.map((i) => i.id), ['RTL-T1']);
    expect(state2.allRetailItems.first.currentStock, 7);
  });
}
