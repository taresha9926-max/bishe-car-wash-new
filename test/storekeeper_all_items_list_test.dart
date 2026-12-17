import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/constants/app_theme.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/inventory/presentation/screens/storekeeper_dashboard_screen.dart';

void main() {
  testWidgets('Rapid refill: fast and slow items in one searchable list, each with its icon', (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final state = AppStateNotifier(repository: WashRepositoryImpl());
    await state.loadData();
    state.switchRole(UserRole.storekeeper);
    await tester.pumpWidget(AppStateProvider(
      notifier: state,
      child: MaterialApp(theme: AppTheme.lightTheme, home: const StorekeeperDashboardScreen()),
    ));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('store_section_refill')));
    await tester.tap(find.byKey(const ValueKey('store_section_refill')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('all_items_list')), findsOneWidget);
    // A fast item (shampoo) and a slow item (shower soap) are in the same list, each with its icon.
    expect(find.byKey(const Key('exchange_row_CS-009')), findsOneWidget);
    expect(find.byKey(const Key('exchange_row_CS-018')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('exchange_row_CS-009')), matching: find.byKey(const Key('fast_icon'))), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('exchange_row_CS-018')), matching: find.byKey(const Key('slow_icon'))), findsOneWidget);

    // The search narrows the list.
    await tester.enterText(find.byKey(const Key('exchange_search')), 'soap for shower');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('exchange_row_CS-018')), findsOneWidget);
    expect(find.byKey(const Key('exchange_row_CS-009')), findsNothing);
  });
}
