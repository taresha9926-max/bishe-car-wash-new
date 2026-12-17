import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/constants/app_theme.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/storekeeper_closing.dart';
import 'package:bishe_car_wash/features/inventory/presentation/widgets/storekeeper_closing_panel.dart';
import 'helpers/retail_desk_helper.dart';

void main() {
  late AppStateNotifier state;

  setUp(() async {
    state = AppStateNotifier(repository: WashRepositoryImpl());
    await state.loadData();
  });

  test('the closing lists what the head washer took, the soap used and what is still open', () async {
    await state.exchangeConsumableEmptyForNew(itemId: 'CS-009', quantity: 2, washerTeamLeaderName: 'Dawit');
    await state.exchangeConsumableEmptyForNew(itemId: 'CS-009', quantity: 1, washerTeamLeaderName: 'Dawit');
    await state.issueInitialFloat(itemId: 'CS-013', quantity: 5, receiverName: 'Dawit');
    await state.recordShowerEntry(userCount: 3, paymentMethod: PaymentMethod.cash, cashierName: 'Chaltu');
    await stockDesk(state, 'RTL-002', 2); // the Cashier's card has a signed line
    await stockDesk(state, 'RTL-001', 1, desk: 'manager'); // the Manager's card (night)

    final washer = state.washerTakenToday;
    expect(washer.length, 2);
    expect(washer.firstWhere((w) => w.name.contains('Shampoo')).qty, 3);
    expect(state.showerSoapUsedToday, 3);
    expect(state.cashierCardOpenLines, 1);
    expect(state.managerCardOpenLines, 1);

    // Only the Storekeeper (or Admin) closes.
    state.switchRole(UserRole.cashier);
    expect(await state.closeStorekeeperDay(headWasher: 'Dawit'), isNull);

    state.switchRole(UserRole.storekeeper);
    final c = await state.closeStorekeeperDay(headWasher: 'Dawit', note: 'ok');
    expect(c, isNotNull);
    // Not blocked: the open items are recorded (the Manager's card is not one of them).
    expect(c!.issues, containsAll([StorekeeperClosing.issueCashierOpen, StorekeeperClosing.issueNoSheet]));
    expect(c.issues.length, 2);
    expect(c.summary['manager_open'], 1);
    expect(c.summary['soap_used'], 3);
    expect((c.summary['washer_items'] as List).length, 2);
    expect(state.recentStaffActions.any((a) => a.anomalyWarning?.contains('Storekeeper closing left open') == true), isTrue);

    // Once per day.
    expect(await state.closeStorekeeperDay(headWasher: 'Dawit'), isNull);
    expect(state.storekeeperClosingToday?.id, c.id);

    // The signed card photo can come later; the missing-photo item goes away.
    expect(await state.attachStorekeeperSheet(c.id, 'data:image/png;base64,AAAA'), isTrue);
    expect(state.storekeeperClosingToday!.hasSheet, isTrue);
    expect(state.storekeeperClosingToday!.issues, [StorekeeperClosing.issueCashierOpen]);
    expect(await state.storekeeperClosingSheet(c.id), 'data:image/png;base64,AAAA');
  });

  test('a clean day closes with nothing open', () async {
    await state.exchangeConsumableEmptyForNew(itemId: 'CS-009', quantity: 1, washerTeamLeaderName: 'Dawit');
    state.switchRole(UserRole.storekeeper);
    final c = await state.closeStorekeeperDay(headWasher: 'Dawit', sheetPhoto: 'data:image/png;base64,AAAA');
    expect(c!.issues, isEmpty);
    expect(c.hasSheet, isTrue);
  });

  testWidgets('the Storekeeper closes her day from the closing panel', (tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    state.switchRole(UserRole.storekeeper);
    await tester.pumpWidget(AppStateProvider(
      notifier: state,
      child: MaterialApp(theme: AppTheme.lightTheme, home: Scaffold(body: StorekeeperClosingPanel(state: state))),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('skc_cashier')), findsOneWidget);
    expect(find.byKey(const Key('skc_soap')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('skc_washer_name')), 'Dawit');
    await tester.tap(find.byKey(const Key('skc_close_btn')));
    await tester.pumpAndSettle();
    expect(state.storekeeperClosingToday, isNotNull);
    expect(find.byKey(const Key('skc_closed_banner')), findsOneWidget);
    expect(find.byKey(const Key('skc_close_btn')), findsNothing);
  });
}
