import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/constants/app_theme.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/admin/domain/models/credit_customer.dart';
import 'package:bishe_car_wash/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/consumable_item.dart';

/// Admin front page (23 Dec 2026): five tiles (Money, Staff, Stock & prices, Customers &
/// credit, History), no "Station now" and no "Lists & records" tiles; each merged tile opens
/// its tabs, and History lists car wash, carpet, shop, shower and credit car wash.
void main() {
  setUp(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  Future<AppStateNotifier> newState() async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    s.switchRole(UserRole.admin);
    return s;
  }

  Future<void> pumpAdmin(WidgetTester tester, AppStateNotifier s) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AppStateProvider(
        notifier: s,
        child: MaterialApp(theme: AppTheme.lightTheme, home: const AdminDashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(ValueKey(key));
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  /// A front-page tile: the first tap shows its list, the second opens it.
  Future<void> openTile(WidgetTester tester, String id) async {
    await tapKey(tester, 'admin_section_$id');
    await tapKey(tester, 'admin_section_$id');
  }

  testWidgets('front page: five tiles, no Station now, no Lists & records', (tester) async {
    final s = await newState();
    await pumpAdmin(tester, s);

    for (final id in ['money', 'team', 'catalog', 'customers', 'history']) {
      expect(find.byKey(ValueKey('admin_section_$id')), findsOneWidget);
    }
    for (final gone in ['payments', 'credit']) {
      expect(find.byKey(ValueKey('admin_section_$gone')), findsNothing);
    }
    expect(find.text(s.tr('glanceStationNow')), findsNothing);
    expect(find.text(s.tr('glanceRecordsHeading')), findsNothing);
    expect(find.text(s.tr('sectionHistory')), findsOneWidget);
  });

  testWidgets('each merged tile opens its tabs', (tester) async {
    final s = await newState();
    await pumpAdmin(tester, s);

    const tabs = {
      'money': ['reports', 'payments', 'petty', 'deleted'],
      'team': ['staff', 'payroll'],
      'catalog': ['prices', 'store', 'showerShop'],
      'customers': ['credit', 'reviews', 'hotline', 'reels'],
      'history': ['cars', 'carpets', 'shop', 'shower', 'credit'],
    };
    for (final entry in tabs.entries) {
      await openTile(tester, entry.key);
      for (final t in entry.value) {
        await tapKey(tester, 'admin_tab_${entry.key}_$t');
        expect(tester.takeException(), isNull);
      }
      await tapKey(tester, 'admin_back_to_overview');
    }
  });

  testWidgets('History → Credit car wash lists the institution cars', (tester) async {
    final s = await newState();
    final service = s.activeServiceItems.first;
    final c = CreditCustomer(
      id: s.newCreditCustomerId(),
      name: 'Bishoftu Town Office',
      tin: '0012345678',
      terms: 'End of month',
      plates: const [],
      couponRanges: const [CreditCouponRange(1, 50)],
      prices: {
        service.id: {CarType.automobile: 400},
      },
      createdAt: DateTime.now(),
    );
    await s.saveCreditCustomer(c);
    s.switchRole(UserRole.cashier);
    final b = await s.registerCreditWash(
      customerId: c.id,
      licensePlate: 'CR-HIST-1',
      carType: CarType.automobile,
      serviceIds: [service.id],
    );
    s.switchRole(UserRole.admin);
    await pumpAdmin(tester, s);

    await openTile(tester, 'history');
    await tapKey(tester, 'admin_tab_history_credit');
    expect(find.byKey(ValueKey('credit_history_${b.id}')), findsOneWidget);
    expect(find.textContaining('CR-HIST-1'), findsOneWidget);
  });

  testWidgets('first tap shows what is inside a tile; a line opens that tab', (tester) async {
    final s = await newState();
    await pumpAdmin(tester, s);
    await tapKey(tester, 'admin_section_money');
    // Still on the front page, with the list of the Money tabs and what each holds.
    expect(find.byKey(const ValueKey('admin_back_to_overview')), findsNothing);
    expect(find.text(s.tr('pvMoneyPayments')), findsOneWidget);
    expect(find.text(s.tr('pvMoneyReports')), findsOneWidget);
    await tester.tap(find.text(s.tr('pvMoneyPayments')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('admin_back_to_overview')), findsOneWidget);
    expect(find.byKey(const ValueKey('admin_digital_payments_card')), findsOneWidget);
    // The list closed when the tab opened.
    expect(find.text(s.tr('pvMoneyReports')), findsNothing);
  });

  testWidgets('tapping another tile closes the first list and shows its own', (tester) async {
    final s = await newState();
    await pumpAdmin(tester, s);
    await tapKey(tester, 'admin_section_history');
    expect(find.text(s.tr('pvHistoryCars')), findsOneWidget);
    await tapKey(tester, 'admin_section_money');
    expect(find.text(s.tr('pvHistoryCars')), findsNothing);
    expect(find.text(s.tr('pvMoneyReports')), findsOneWidget);
    expect(find.byKey(const ValueKey('admin_back_to_overview')), findsNothing);
  });

  testWidgets('needs-your-action payments opens Money → Digital payments', (tester) async {
    final s = await newState();
    await pumpAdmin(tester, s);
    await openTile(tester, 'money');
    await tapKey(tester, 'admin_tab_money_payments');
    expect(find.byKey(const ValueKey('admin_digital_payments_card')), findsOneWidget);
    expect(find.text(s.tr('digitalReceiptsTitle')), findsOneWidget);
  });

  testWidgets('item below its minimum: tap opens Store with the purchase ready; Noted hides it', (tester) async {
    final s = await newState();
    await s.saveConsumable(const ConsumableItem(
      id: 'LOW-1', name: 'Low soap test', nameAmharic: '', category: '', unit: 'L',
      currentStock: 2, minThreshold: 10, unitCostEtb: 150,
    ));
    await pumpAdmin(tester, s);

    // Tap the item: Stock & prices → Store, purchase form with the item filled in.
    await tapKey(tester, 'admin_action_low_LOW-1');
    expect(find.byKey(const ValueKey('admin_back_to_overview')), findsOneWidget);
    expect(find.byKey(const Key('purchase_item_0')), findsOneWidget);
    expect(find.text('150'), findsWidgets); // unit cost filled in
    await tester.tap(find.text(s.tr('cancel')).last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'admin_back_to_overview');

    // Noted: the line disappears until the stock drops further.
    await tapKey(tester, 'admin_action_low_LOW-1_noted');
    expect(find.byKey(const ValueKey('admin_action_low_LOW-1')), findsNothing);
    final item = s.consumables.firstWhere((c) => c.id == 'LOW-1');
    expect(s.adminNotedLowItem(item), isTrue);
    await s.saveConsumable(item.copyWith(currentStock: 1));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('admin_action_low_LOW-1')), findsOneWidget);
  });
}
