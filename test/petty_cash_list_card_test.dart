import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/widgets/petty_cash_list_card.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';

/// Manager, Admin and Accountant see petty cash with who paid it (Cashier / Manager).
void main() {
  testWidgets('petty cash list shows both desks and filters by who paid', (tester) async {
    final state = AppStateNotifier(repository: WashRepositoryImpl());
    await state.loadData();
    state.switchRole(UserRole.cashier);
    await state.recordPettyCashExpense(amount: 150, category: 'Water', reason: 'Bottled water', cashierName: 'Chaltu');
    state.switchRole(UserRole.manager);
    await state.recordPettyCashExpense(amount: 400, category: 'Fuel', reason: 'Generator fuel', cashierName: 'Abebe');

    await tester.pumpWidget(AppStateProvider(
      notifier: state,
      child: const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: PettyCashListCard(inPeriod: _always))),
      ),
    ));
    await tester.pumpAndSettle();

    // Collapsed: totals per desk.
    expect(find.textContaining('Petty cash expenses'), findsOneWidget);
    expect(find.text('Bottled water'), findsNothing);

    await tester.tap(find.byKey(const Key('petty_cash_list_toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Bottled water'), findsOneWidget);
    expect(find.text('Generator fuel'), findsOneWidget);

    await tester.tap(find.byKey(const Key('petty_filter_manager')));
    await tester.pumpAndSettle();
    expect(find.text('Bottled water'), findsNothing);
    expect(find.text('Generator fuel'), findsOneWidget);

    await tester.tap(find.byKey(const Key('petty_filter_cashier')));
    await tester.pumpAndSettle();
    expect(find.text('Bottled water'), findsOneWidget);
    expect(find.text('Generator fuel'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Cashier desk sees only her own petty cash', (tester) async {
    final state = AppStateNotifier(repository: WashRepositoryImpl());
    await state.loadData();
    state.switchRole(UserRole.cashier);
    await state.recordPettyCashExpense(amount: 150, category: 'Water', reason: 'Bottled water', cashierName: 'Chaltu');
    state.switchRole(UserRole.manager);
    await state.recordPettyCashExpense(amount: 400, category: 'Fuel', reason: 'Generator fuel', cashierName: 'Abebe');

    await tester.pumpWidget(AppStateProvider(
      notifier: state,
      child: const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: PettyCashListCard(inPeriod: _always, onlyRole: 'cashier')),
        ),
      ),
    ));
    await tester.tap(find.byKey(const Key('petty_cash_list_toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Bottled water'), findsOneWidget);
    expect(find.text('Generator fuel'), findsNothing);
    expect(find.byKey(const Key('petty_filter_manager')), findsNothing);
  });
}

bool _always(DateTime _) => true;
