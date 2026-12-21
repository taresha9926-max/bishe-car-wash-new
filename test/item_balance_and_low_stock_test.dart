import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/consumable_item.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/store_request.dart';
import 'package:bishe_car_wash/features/inventory/presentation/widgets/item_balance_panel.dart';

const _af = ConsumableItem(
  id: 'TST-AF', name: 'Air freshener test', nameAmharic: '', category: '', unit: 'Bottles',
  currentStock: 50, minThreshold: 5, unitCostEtb: 100,
);

Future<AppStateNotifier> _store() async {
  final s = AppStateNotifier(repository: WashRepositoryImpl());
  await s.loadData();
  s.switchRole(UserRole.admin);
  await s.saveConsumable(_af); // new items are added by the Admin
  s.switchRole(UserRole.storekeeper);
  return s;
}

/// Item balance: full in the store + full with the head washer + empties kept.
void main() {
  test('50 received, float 10, exchange 5 → 35 in store, 10 with washer, 5 empties', () async {
    final s = await _store();
    await s.issueInitialFloat(itemId: 'TST-AF', quantity: 10, receiverName: 'Head washer');
    await s.exchangeConsumableEmptyForNew(itemId: 'TST-AF', quantity: 5, washerTeamLeaderName: 'Head washer');
    final b = s.itemBalances().firstWhere((x) => x.item.id == 'TST-AF');
    expect(b.inStore, 35);
    expect(b.withWasher, 10);
    expect(b.emptiesHeld, 5);
    expect(b.usedInRange, 5);
    expect(b.accounted, 50);

    // History, newest first, with the balances after each movement.
    final l = s.itemLedger('TST-AF');
    expect(l.first.tx.type, 'emptyExchangeConsumption');
    expect([l.first.store, l.first.washer, l.first.empties], [35, 10, 5]);
    expect([l[1].store, l[1].washer, l[1].empties], [40, 10, 0]);

    // Empties handed over after an audit: never more than kept, and the name is needed.
    expect(await s.clearEmpties(itemId: 'TST-AF', quantity: 9, auditedBy: 'Accountant'), isTrue);
    final after = s.itemBalances().firstWhere((x) => x.item.id == 'TST-AF');
    expect(after.emptiesHeld, 0);
    expect(s.stockTransactions.first.type, 'emptiesCleared');
    expect(s.stockTransactions.first.quantity, 5);
    expect(await s.clearEmpties(itemId: 'TST-AF', quantity: 1, auditedBy: 'Accountant'), isFalse);
  });

  test('Low stock request: Storekeeper sends, Admin sees it and marks it done', () async {
    final s = await _store();
    await s.exchangeConsumableEmptyForNew(itemId: 'TST-AF', quantity: 46, washerTeamLeaderName: 'Head washer');
    expect(s.lowStoreItems.any((c) => c.id == 'TST-AF'), isTrue);
    final r = await s.sendStoreRequest(['TST-AF'], note: 'Before Saturday');
    expect(r, isNotNull);
    expect(r!.items.single['stock'], 4);
    expect(s.requestedItemIds, contains('TST-AF'));

    // Only the Admin closes it.
    await s.closeStoreRequest(r.id);
    expect(s.openStoreRequests, hasLength(1));
    s.switchRole(UserRole.admin);
    await s.closeStoreRequest(r.id);
    expect(s.openStoreRequests, isEmpty);
    expect(s.storeRequests.first.status, StoreRequest.done);
  });

  testWidgets('Item balance panel shows the figures and sends selected low items', (tester) async {
    final s = await _store();
    await s.exchangeConsumableEmptyForNew(itemId: 'TST-AF', quantity: 46, washerTeamLeaderName: 'Head washer');
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ItemBalancePanel(state: s, onAction: (_) {})),
    ));
    await tester.tap(find.byKey(const ValueKey('ib_filter_low')));
    await tester.pump();
    expect(find.byKey(const ValueKey('ib_row_TST-AF')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('ib_empties_TST-AF')), matching: find.text('46')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('ib_select_mode')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ls_send_selected')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ls_send_confirm')));
    await tester.pumpAndSettle();
    expect(s.requestedItemIds, contains('TST-AF'));
    expect(find.byKey(const ValueKey('ls_requested_TST-AF')), findsOneWidget);
  });
}
