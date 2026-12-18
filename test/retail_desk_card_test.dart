import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/constants/app_theme.dart';
import 'package:bishe_car_wash/core/widgets/retail_stock_overview_card.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/admin/domain/models/monthly_expense.dart';
import 'package:bishe_car_wash/features/cashier/presentation/widgets/retail_desk_card_widgets.dart';
import 'helpers/retail_desk_helper.dart';

void main() {
  late AppStateNotifier state;

  setUp(() async {
    state = AppStateNotifier(repository: WashRepositoryImpl());
    await state.loadData();
  });

  RetailSaleCall sell(String itemId, int qty, {String role = 'cashier'}) => RetailSaleCall(state, itemId, qty, role);

  group('Retail desk stock card', () {
    test('a desk cannot sell an item that is not on its signed card', () async {
      state.switchRole(UserRole.cashier);
      // Nothing handed over: blocked.
      await expectLater(sell('RTL-002', 1).run(), throwsA(isA<RetailStockException>()));
      expect(state.retailSales, isEmpty);

      // Handed over but not signed yet: still blocked.
      await state.restockRetailItem(itemId: 'RTL-002', addedQuantity: 5);
      state.switchRole(UserRole.storekeeper);
      final line = await state.issueRetailToDesk(desk: 'cashier', itemId: 'RTL-002', qty: 3);
      expect(line, isNotNull);
      expect(state.retailStoreStock('RTL-002'), 2);
      state.switchRole(UserRole.cashier);
      await expectLater(sell('RTL-002', 1).run(), throwsA(isA<RetailStockException>()));

      // After the signature: allowed, but only up to what is on the card.
      expect(await state.signRetailLine(line!.id), isTrue);
      expect(state.retailAvailableForMe('RTL-002'), 3);
      await sell('RTL-002', 2).run();
      expect(state.retailAvailableForMe('RTL-002'), 1);
      await expectLater(sell('RTL-002', 2).run(), throwsA(isA<RetailStockException>()));
    });

    test('the Storekeeper cannot hand out more than the store has; the Cashier cannot sign for the Manager', () async {
      await state.restockRetailItem(itemId: 'RTL-003', addedQuantity: 2);
      state.switchRole(UserRole.storekeeper);
      expect(await state.issueRetailToDesk(desk: 'cashier', itemId: 'RTL-003', qty: 3), isNull);
      final line = await state.issueRetailToDesk(desk: 'manager', itemId: 'RTL-003', qty: 2);
      expect(line, isNotNull);
      state.switchRole(UserRole.cashier);
      expect(await state.signRetailLine(line!.id), isFalse);
      state.switchRole(UserRole.manager);
      expect(await state.signRetailLine(line.id), isTrue);
      // Only the Storekeeper / Admin hands items out.
      state.switchRole(UserRole.cashier);
      expect(await state.issueRetailToDesk(desk: 'cashier', itemId: 'RTL-003', qty: 1), isNull);
    });

    test('closing: the Storekeeper code confirms the list, unsold items return, a difference is a shortage', () async {
      await stockDesk(state, 'RTL-002', 5);
      state.switchRole(UserRole.cashier);
      await sell('RTL-002', 2).run();
      expect(state.retailCardNeedsConfirm, isTrue);

      // No code made yet / wrong code: not confirmed.
      expect(await state.confirmRetailCard(enteredOtp: '1234'), isFalse);
      state.switchRole(UserRole.storekeeper);
      // The Storekeeper counts 2 of the 3 unsold items back when she makes the code.
      final code = await state.generateRetailCardOtp('cashier', received: {state.retailDeskLinesOf('cashier').first.id: 2});
      expect(code, isNotNull);
      state.switchRole(UserRole.cashier);
      expect(await state.confirmRetailCard(enteredOtp: '0000'), isFalse);

      // 5 taken, 2 sold, 2 given back -> 1 missing.
      expect(await state.confirmRetailCard(enteredOtp: code!), isTrue);
      expect(state.retailCardNeedsConfirm, isFalse);
      final done = state.retailDeskLinesOf('cashier').first;
      expect(done.isConfirmed, isTrue);
      expect(done.shortage, 1);
      expect(state.retailShortages.length, 1);
      // The 2 returned items count as store stock at once (0 left after hand-out + 2 back).
      expect(state.retailStoreStock('RTL-002'), 2);
      // And the card cannot sell any more.
      await expectLater(sell('RTL-002', 1).run(), throwsA(isA<RetailStockException>()));

      // The next Storekeeper action folds the return into the shop stock.
      await state.restockRetailItem(itemId: 'RTL-002', addedQuantity: 1);
      expect(state.retailItems.firstWhere((i) => i.id == 'RTL-002').currentStock, 3);
      expect(state.retailStoreStock('RTL-002'), 3);
    });

    test('the Storekeeper counts what comes back (10 taken, 8 sold, 2 back); the desk only confirms', () async {
      await stockDesk(state, 'RTL-005', 10);
      state.switchRole(UserRole.cashier);
      await sell('RTL-005', 8).run();
      state.switchRole(UserRole.storekeeper);
      final line = state.retailDeskLinesOf('cashier').first;
      final code = await state.generateRetailCardOtp('cashier', received: {line.id: 2});
      // Her count is on the card at once, and those items can no longer be sold from it.
      final counted = state.retailDeskLinesOf('cashier').first;
      expect(counted.qtyTaken, 10);
      expect(counted.qtySold, 8);
      expect(counted.qtyReturned, 2);
      expect(state.retailOnDesk('cashier', 'RTL-005'), 0);
      state.switchRole(UserRole.cashier);
      expect(await state.confirmRetailCard(enteredOtp: code!), isTrue);
      final done = state.retailDeskLinesOf('cashier').first;
      expect(done.isConfirmed, isTrue);
      expect(done.qtyReturned, 2);
      expect(done.shortage, 0);
      // She can never count more back than is unsold.
      await stockDesk(state, 'RTL-005', 3);
      state.switchRole(UserRole.storekeeper);
      final l2 = state.retailDeskLinesOf('cashier').firstWhere((l) => !l.isConfirmed);
      await state.generateRetailCardOtp('cashier', received: {l2.id: 9});
      expect(state.retailDeskLinesOf('cashier').firstWhere((l) => l.id == l2.id).qtyReturned, 3);
    });

    testWidgets('the desk sees the Storekeeper\'s count and cannot confirm before she makes the code', (tester) async {
      await stockDesk(state, 'RTL-005', 10);
      state.switchRole(UserRole.cashier);
      await RetailSaleCall(state, 'RTL-005', 8, 'cashier').run();
      Future<void> pump() => tester.pumpWidget(AppStateProvider(
            notifier: state,
            child: MaterialApp(theme: AppTheme.lightTheme, home: const Scaffold(body: SingleChildScrollView(child: RetailCardConfirmSection()))),
          ));
      await pump();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('retail_wait_count')), findsOneWidget);
      expect(tester.widget<FilledButton>(find.byKey(const Key('retail_card_confirm_btn'))).onPressed, isNull);

      state.switchRole(UserRole.storekeeper);
      final line = state.retailDeskLinesOf('cashier').first;
      final code = await state.generateRetailCardOtp('cashier', received: {line.id: 2});
      state.switchRole(UserRole.cashier);
      await pump();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('retail_wait_count')), findsNothing);
      expect(find.textContaining('${state.tr('rdReturned')} 2'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('retail_card_otp')), code!);
      await tester.tap(find.byKey(const Key('retail_card_confirm_btn')));
      await tester.pumpAndSettle();
      expect(state.retailDeskLinesOf('cashier').first.isConfirmed, isTrue);
    });

    test('a Manager desk works the same and keeps its own card', () async {
      await stockDesk(state, 'RTL-001', 2, desk: 'manager');
      state.switchRole(UserRole.cashier);
      expect(state.retailAvailableForMe('RTL-001'), 0);
      state.switchRole(UserRole.manager);
      expect(state.retailAvailableForMe('RTL-001'), 2);
      await RetailSaleCall(state, 'RTL-001', 1, 'operationalManager').run();
      expect(state.retailAvailableForMe('RTL-001'), 1);
    });

    testWidgets('the shop stock overview shows store and desk quantities', (tester) async {
      await stockDesk(state, 'RTL-002', 4);
      await tester.pumpWidget(AppStateProvider(
        notifier: state,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: SingleChildScrollView(child: RetailStockOverviewCard(state: state, initiallyExpanded: true))),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('retail_overview_RTL-002')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('retail_overview_RTL-002')), matching: find.text('4')), findsOneWidget);
    });
  });

  group('Shower soap', () {
    double soap() => state.consumables.firstWhere((c) => c.name.toLowerCase().startsWith('soap for shower')).currentStock;

    test('one soap bar is used for each person booked, and put back when the shower is removed', () async {
      final before = soap();
      await state.recordShowerEntry(userCount: 3, paymentMethod: PaymentMethod.cash, cashierName: 'Chaltu');
      expect(soap(), before - 3);
      final id = state.showerRecords.first.id;
      await state.updateShowerRecord(id: id, userCount: 2);
      expect(soap(), before - 2);
      await state.deleteShowerRecord(id);
      expect(soap(), before);
    });

    test('a shower is still recorded when the soap is finished; the stock stays at 0', () async {
      final item = state.consumables.firstWhere((c) => c.name.toLowerCase().startsWith('soap for shower'));
      await state.saveConsumable(item.copyWith(currentStock: 1));
      await state.recordShowerEntry(userCount: 3, paymentMethod: PaymentMethod.cash, cashierName: 'Chaltu');
      expect(state.showerRecords.length, 1);
      expect(soap(), 0);
    });
  });

  group('Monthly expenses: automatic figures and the Admin\'s own lines', () {
    setUp(() async {
      state.switchRole(UserRole.admin);
      state.setSuperAdminStatus(true);
      await state.loadPayrollMonth(DateTime.now(), force: true);
    });

    test('chemicals = cost of the empty-for-full exchanges this month, until the Admin changes it', () async {
      final item = state.consumables.firstWhere((c) => c.id == 'CS-009');
      expect(item.unitCostEtb, greaterThan(0));
      await state.exchangeConsumableEmptyForNew(itemId: item.id, quantity: 2, washerTeamLeaderName: 'Leader');
      expect(state.monthExpenseIsAuto(MonthlyExpense.chemicals), isTrue);
      expect(state.monthExpenseAmount(MonthlyExpense.chemicals), closeTo(2 * item.unitCostEtb, 0.01));
      expect(state.monthExpensesTotal, closeTo(2 * item.unitCostEtb, 0.01));

      // The Admin overrides it.
      expect(await state.saveMonthlyExpense(MonthlyExpense.chemicals, 777), isTrue);
      expect(state.monthExpenseIsAuto(MonthlyExpense.chemicals), isFalse);
      expect(state.monthExpenseAmount(MonthlyExpense.chemicals), 777);
    });

    test('misc = the petty cash paid this month', () async {
      await state.recordPettyCashExpense(amount: 120, category: 'Supplies', reason: 'Bucket', cashierName: 'Chaltu');
      await state.recordPettyCashExpense(amount: 80, category: 'Supplies', reason: 'Sponge', cashierName: 'Chaltu');
      expect(state.monthExpenseAmount(MonthlyExpense.misc), closeTo(200, 0.01));
    });

    test('the VAT can be edited and the Admin can add lines of his own', () async {
      expect(await state.saveMonthlyExpense(MonthlyExpense.vat, 250), isTrue);
      expect(state.monthExpenseAmount(MonthlyExpense.vat), 250);
      expect(await state.addCustomMonthlyExpense('Generator repair', 500), isTrue);
      expect(state.monthCustomExpenses.length, 1);
      expect(state.monthCustomExpenses.first.note, 'Generator repair');
      expect(state.monthExpensesTotal, closeTo(750, 0.01));
      // Washers carry 25% of the total, VAT and own lines included.
      expect(state.washersExpensePart, closeTo(187.5, 0.01));
      // An empty label or a zero amount is refused.
      expect(await state.addCustomMonthlyExpense('  ', 100), isFalse);
      expect(await state.addCustomMonthlyExpense('X', 0), isFalse);
    });
  });
}

/// Small helper so the tests read like the desk: a retail sale paid in cash.
class RetailSaleCall {
  final AppStateNotifier state;
  final String itemId;
  final int qty;
  final String role;
  RetailSaleCall(this.state, this.itemId, this.qty, this.role);
  Future<void> run() async {
    await state.recordRetailSale(
      item: state.allRetailItems.firstWhere((i) => i.id == itemId),
      quantity: qty,
      paymentMethod: PaymentMethod.cash,
      cashierName: 'Desk',
      role: role,
    );
  }
}
