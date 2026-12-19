import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_transaction.dart';
import 'package:bishe_car_wash/features/inventory/presentation/widgets/washer_holdings_panel.dart';

/// "With the head washer": the float he holds per item, its exchanges, when a check is due,
/// the weekly reminder and the Storekeeper's spot check.
void main() {
  final now = DateTime.now();
  StockTransaction tx(String id, String type, int daysAgo, double qty, {double hours = 0}) => StockTransaction(
        id: id,
        date: now.subtract(Duration(days: daysAgo, minutes: (hours * 60).round())),
        itemId: 'CS-009',
        itemName: 'Shampoo',
        type: type,
        quantity: qty,
        unit: 'Liters',
        unitCostEtb: 150,
        totalCostEtb: qty * 150,
        supplier: 'Abebe (head washer)',
        recordedBy: 'Storekeeper',
      );

  Future<AppStateNotifier> withHistory(List<StockTransaction> list) async {
    final repo = WashRepositoryImpl();
    for (final t in list) {
      await repo.recordStockTransaction(t);
    }
    final s = AppStateNotifier(repository: repo);
    await s.loadData();
    s.switchRole(UserRole.storekeeper);
    return s;
  }

  test('the float stays what he holds; exchanges are counted with the usual days between', () async {
    final s = await withHistory([
      tx('F1', 'initialFloatIssue', 30, 20),
      tx('E1', 'emptyExchangeConsumption', 20, 20),
      tx('E2', 'emptyExchangeConsumption', 16, 20),
      tx('E3', 'emptyExchangeConsumption', 12, 20),
      tx('E4', 'emptyExchangeConsumption', 8, 20),
    ]);
    final h = (s.washerHoldingsAt(now)).single;
    expect(h.holding, 20);
    expect(h.exchanges.length, 4);
    expect(h.usualDays, closeTo(4, 0.01));
    expect(h.lastFloat.supplier, 'Abebe (head washer)');
    expect(h.checkReason, isNull); // 8 days, not more than 2 x 4
    // Three more days without an exchange: much longer than usual.
    expect(s.washerHoldingsAt(now.add(const Duration(days: 3))).single.checkReason, 'slow');
  });

  test('an exchange much sooner than usual asks for a check', () async {
    final s = await withHistory([
      tx('F1', 'initialFloatIssue', 30, 20),
      tx('E1', 'emptyExchangeConsumption', 20, 20),
      tx('E2', 'emptyExchangeConsumption', 16, 20),
      tx('E3', 'emptyExchangeConsumption', 12, 20),
      tx('E4', 'emptyExchangeConsumption', 8, 20),
      tx('E5', 'emptyExchangeConsumption', 7, 20, hours: 12),
    ]);
    expect(s.washerHoldingsAt(now).single.checkReason, 'fast');
  });

  test('a float never exchanged for two weeks asks for a check', () async {
    final s = await withHistory([tx('F1', 'initialFloatIssue', 15, 10)]);
    expect(s.washerHoldings.single.checkReason, 'slow');
  });

  test('weekly reminder, then a spot check: a difference needs a reason and leaves the store stock alone', () async {
    final s = await withHistory([tx('F1', 'initialFloatIssue', 8, 10)]);
    expect(s.washerSpotCheckDue, isTrue);
    final storeBefore = s.consumables.map((c) => c.currentStock).toList();
    await expectLater(
      s.recordWasherSpotCheck(itemId: 'CS-009', counted: 9, headWasherName: 'Abebe'),
      throwsA(isA<StateError>()),
    );
    final diff = await s.recordWasherSpotCheck(itemId: 'CS-009', counted: 9, headWasherName: 'Abebe', reason: 'one bottle lost');
    expect(diff, -1);
    expect(s.washerSpotCheckDue, isFalse);
    expect(s.washerHoldings.single.lastSpotCheck!.notes, contains('one bottle lost'));
    expect(s.consumables.map((c) => c.currentStock).toList(), storeBefore);
    // Saved as a store movement.
    final saved = s.stockTransactions.where((t) => t.type == 'washerSpotCheck');
    expect(saved.single.quantity, 9);
  });

  test('only the Storekeeper or the Admin records a spot check', () async {
    final s = await withHistory([tx('F1', 'initialFloatIssue', 3, 10)]);
    s.switchRole(UserRole.cashier);
    await expectLater(
      s.recordWasherSpotCheck(itemId: 'CS-009', counted: 10, headWasherName: 'Abebe'),
      throwsA(isA<StateError>()),
    );
  });

  testWidgets('the panel lists what he holds', (tester) async {
    final s = await withHistory([tx('F1', 'initialFloatIssue', 3, 10)]);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: WasherHoldingsPanel(state: s))));
    expect(find.byKey(const ValueKey('wh_item_CS-009')), findsOneWidget);
    expect(find.text('10 Liters'), findsOneWidget);
  });
}
