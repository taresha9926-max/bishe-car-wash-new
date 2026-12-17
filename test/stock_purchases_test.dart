import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/constants/app_theme.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/consumable_item.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_item.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_purchase.dart';
import 'package:bishe_car_wash/features/inventory/presentation/widgets/stock_purchase_dialogs.dart';

void main() {
  late AppStateNotifier state;

  setUp(() async {
    state = AppStateNotifier(repository: WashRepositoryImpl());
    await state.loadData();
  });

  double shampoo() => state.consumables.firstWhere((c) => c.id == 'CS-009').currentStock;
  int perfumeShop() => state.allRetailItems.firstWhere((i) => i.id == 'RTL-002').currentStock;

  Future<StockPurchase> recordPurchase() async {
    state.switchRole(UserRole.admin);
    final p = await state.recordStockPurchase(
      supplier: 'Oromia Chemicals',
      lines: const [
        StockPurchaseLine(kind: StockPurchaseLine.consumable, itemId: 'CS-009', itemName: 'Car Shampoo', unit: 'Liters', qtyOrdered: 20, unitCost: 220),
        StockPurchaseLine(kind: StockPurchaseLine.retail, itemId: 'RTL-002', itemName: 'Perfume', unit: 'pcs', qtyOrdered: 10, unitCost: 600),
      ],
      invoicePhoto: 'data:image/png;base64,AAAA',
    );
    expect(p, isNotNull);
    return p!;
  }

  group('The Storekeeper cannot change the stock on her own', () {
    test('no direct receive, restock, new store item or new shop item', () async {
      state.switchRole(UserRole.storekeeper);
      final s0 = shampoo();
      final r0 = perfumeShop();
      await state.receiveStock(itemId: 'CS-009', quantity: 5, unitCostEtb: 220, supplier: 'X');
      await state.restockRetailItem(itemId: 'RTL-002', addedQuantity: 5);
      expect(shampoo(), s0);
      expect(perfumeShop(), r0);

      final count = state.consumables.length;
      await state.saveConsumable(const ConsumableItem(
        id: 'CS-NEW', name: 'New', nameAmharic: 'New', category: 'X', unit: 'pcs', currentStock: 50, minThreshold: 1,
      ));
      expect(state.consumables.length, count);

      final shop = state.allRetailItems.length;
      await state.addOrUpdateRetailItem(const RetailItem(
        id: 'RTL-NEW', name: 'New', nameAmharic: 'New', nameOromoo: 'New', category: 'X', sellingPriceEtb: 1, unitCostEtb: 1, currentStock: 9, minThreshold: 1,
      ));
      expect(state.allRetailItems.length, shop);

      // Nor take an item out of use.
      await state.decommissionConsumable('CS-009', 'no');
      expect(state.consumables.firstWhere((c) => c.id == 'CS-009').isDecommissioned, isFalse);
    });

    test('only the Admin records a purchase', () async {
      state.switchRole(UserRole.storekeeper);
      expect(
        await state.recordStockPurchase(supplier: 'X', lines: const [
          StockPurchaseLine(kind: StockPurchaseLine.consumable, itemId: 'CS-009', itemName: 'S', unit: 'L', qtyOrdered: 1, unitCost: 1),
        ]),
        isNull,
      );
      expect(state.stockPurchases, isEmpty);
    });
  });

  group('Purchase -> Storekeeper counts and signs', () {
    test('the stock rises only when she signs, by what she counted; a difference is flagged', () async {
      final s0 = shampoo();
      final r0 = perfumeShop();
      final p = await recordPurchase();
      expect(state.pendingPurchases.length, 1);
      expect(p.totalCost, 20 * 220 + 10 * 600);
      expect(shampoo(), s0); // nothing yet
      expect(perfumeShop(), r0);
      expect(await state.stockPurchaseInvoice(p.id), 'data:image/png;base64,AAAA');

      state.switchRole(UserRole.storekeeper);
      // A signature is required.
      expect(await state.receivePurchase(purchaseId: p.id, signedBy: '  '), isFalse);
      // She counts 18 L instead of 20, and all 10 perfumes.
      expect(await state.receivePurchase(purchaseId: p.id, signedBy: 'Almaz', counted: {0: 18}), isTrue);
      expect(shampoo(), s0 + 18);
      expect(perfumeShop(), r0 + 10);
      expect(state.retailStoreStock('RTL-002'), r0 + 10);

      final done = state.stockPurchases.firstWhere((x) => x.id == p.id);
      expect(done.isReceived, isTrue);
      expect(done.receivedBy, 'Almaz');
      expect(done.hasDifference, isTrue);
      expect(done.lines.first.difference, -2);
      expect(state.pendingPurchases, isEmpty);
      expect(state.recentStaffActions.any((a) => a.anomalyWarning?.contains('differs') == true), isTrue);

      // Signed once only.
      expect(await state.receivePurchase(purchaseId: p.id, signedBy: 'Almaz'), isFalse);
      expect(shampoo(), s0 + 18);
      // And after signing she still cannot add stock by hand.
      await state.receiveStock(itemId: 'CS-009', quantity: 5, unitCostEtb: 220, supplier: 'X');
      expect(shampoo(), s0 + 18);
    });

    test('a desk cannot sign for a delivery', () async {
      final p = await recordPurchase();
      state.switchRole(UserRole.cashier);
      expect(await state.receivePurchase(purchaseId: p.id, signedBy: 'Chaltu'), isFalse);
      expect(state.pendingPurchases.length, 1);
    });

    testWidgets('the Storekeeper signs from the incoming deliveries dialog', (tester) async {
      final s0 = shampoo();
      await recordPurchase();
      state.switchRole(UserRole.storekeeper);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(onPressed: () => showIncomingDeliveriesDialog(ctx, state), child: const Text('open')),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final p = state.pendingPurchases.first;
      await tester.tap(find.byKey(Key('count_sign_${p.id}')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('purchase_sign_name')), 'Almaz');
      await tester.tap(find.byKey(const Key('purchase_sign_btn')));
      await tester.pumpAndSettle();
      expect(shampoo(), s0 + 20);
      expect(find.byKey(const Key('no_incoming')), findsOneWidget);
    });
  });

  group('Write-offs: only the Super Admin decides', () {
    test('a request changes nothing until the Super Admin approves it', () async {
      state.switchRole(UserRole.storekeeper);
      final s0 = shampoo();
      final w = await state.requestWriteOff(itemId: 'CS-009', qty: 3, reason: 'Container leaked');
      expect(w, isNotNull);
      expect(shampoo(), s0);
      expect(state.writeOffPendingFor('CS-009'), isTrue);
      // Neither the Storekeeper nor a Secondary Admin can decide.
      expect(await state.decideWriteOff(w!.id, approve: true), isFalse);
      state.switchRole(UserRole.admin);
      state.setSuperAdminStatus(false);
      expect(await state.decideWriteOff(w.id, approve: true), isFalse);
      expect(shampoo(), s0);
      // The Super Admin approves: the stock goes down.
      state.setSuperAdminStatus(true);
      expect(await state.decideWriteOff(w.id, approve: true), isTrue);
      expect(shampoo(), s0 - 3);
      expect(state.writeOffPendingFor('CS-009'), isFalse);
      expect(state.stockTransactions.first.type, 'writeOff');
    });

    test('a rejected request leaves the stock; out of use happens only on approval', () async {
      state.switchRole(UserRole.storekeeper);
      final s0 = shampoo();
      final w1 = await state.requestWriteOff(itemId: 'CS-009', qty: 2, reason: 'Expired');
      final w2 = await state.requestWriteOff(itemId: 'CS-013', qty: 0, reason: 'Worn out', takeOutOfUse: true);
      // No reason / nothing to do: refused.
      expect(await state.requestWriteOff(itemId: 'CS-009', qty: 1, reason: ' '), isNull);
      expect(await state.requestWriteOff(itemId: 'CS-009', qty: 0, reason: 'x'), isNull);
      state.switchRole(UserRole.admin);
      state.setSuperAdminStatus(true);
      expect(await state.decideWriteOff(w1!.id, approve: false), isTrue);
      expect(shampoo(), s0);
      expect(await state.decideWriteOff(w2!.id, approve: true), isTrue);
      expect(state.consumables.firstWhere((c) => c.id == 'CS-013').isDecommissioned, isTrue);
    });

    test("the Super Admin's own write-off is done at once", () async {
      state.switchRole(UserRole.admin);
      state.setSuperAdminStatus(true);
      final s0 = shampoo();
      final w = await state.requestWriteOff(itemId: 'CS-009', qty: 1, reason: 'Spilled');
      expect(w, isNotNull);
      expect(shampoo(), s0 - 1);
      expect(state.pendingWriteOffs, isEmpty);
    });
  });
}
