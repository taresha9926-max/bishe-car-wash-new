import 'package:flutter/material.dart';
import 'helpers/retail_desk_helper.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/core/constants/app_theme.dart';
import 'package:bishe_car_wash/core/localization/app_strings.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:bishe_car_wash/features/admin/presentation/screens/pricing_management_screen.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/cashier/presentation/screens/cashier_dashboard_screen.dart';
import 'package:bishe_car_wash/features/customer/presentation/screens/customer_home_screen.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_item.dart';
import 'package:bishe_car_wash/features/inventory/presentation/screens/storekeeper_dashboard_screen.dart';
import 'package:bishe_car_wash/features/manager/presentation/screens/operational_manager_dashboard_screen.dart';

void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  late AppStateNotifier state;

  setUp(() async {
    state = AppStateNotifier(repository: WashRepositoryImpl());
    await state.loadData();
  });

  group('Bishe Retail Merchandise Sales End-to-End Tests', () {
    test('Seeds exact 7 official retail items and starts with 0 fake sales', () {
      expect(state.retailSales, isEmpty);
      expect(state.retailItems.length, equals(7));

      final byName = {for (final i in state.retailItems) i.name: i};
      expect(byName['Dash board cream']?.sellingPriceEtb, equals(1800.0));
      expect(byName['Dash board cream']?.nameAmharic, equals('ዳሽ ቦርድ ክሬም'));
      expect(byName['Car Perfume Gold Infusion']?.sellingPriceEtb, equals(1000.0));
      expect(byName['Foaming Tire Cleaner Darkener spray']?.sellingPriceEtb, equals(1200.0));
      expect(byName['Dog skin (Wsha koda)']?.sellingPriceEtb, equals(1000.0));
      expect(byName['Microfiber towel/dryer big']?.sellingPriceEtb, equals(1200.0));
      expect(byName['Microfiber towel medium']?.sellingPriceEtb, equals(1100.0));
      expect(byName['Microfiber towel small']?.sellingPriceEtb, equals(900.0));
    });

    test('Storekeeper restock & Cashier/Manager retail sales update drawer, custody, closing & exclude wash commission', () async {
      final perfume = state.retailItems.firstWhere((i) => i.id == 'RTL-002');
      await state.restockRetailItem(
        itemId: perfume.id,
        addedQuantity: 10,
        unitCostEtb: 450.0,
        supplier: 'Addis Auto Supply',
      );
      expect(state.retailItems.firstWhere((i) => i.id == 'RTL-002').currentStock, equals(10));

      // Day Shift Cashier takes 2x Perfume from the Storekeeper, signs, and sells them for Cash (2,000 ETB)
      await stockDesk(state, 'RTL-002', 2, restock: false);
      state.switchRole(UserRole.cashier);
      final cashSale = await state.recordRetailSale(
        item: state.retailItems.firstWhere((i) => i.id == 'RTL-002'),
        quantity: 2,
        paymentMethod: PaymentMethod.cash,
        cashierName: 'Chaltu Cashier',
      );
      expect(cashSale.totalAmount, equals(2000.0));
      expect(cashSale.totalCost, equals(900.0));
      expect(state.retailItems.firstWhere((i) => i.id == 'RTL-002').currentStock, equals(8));
      expect(state.cashierTodayCashETB, equals(2000.0));
      expect(state.cashierDrawerBalanceETB, equals(2000.0));
      // 0% washer wash commission & 0% VAT on retail merchandise
      expect(state.teamCommissionPoolTodayETB, equals(0.0));
      expect(state.vatDeductedTodayETB, equals(0.0));

      final dayClosing = await state.confirmDailyClosing(
        cashierName: 'Chaltu Cashier',
        shiftType: 'day',
        closedByRole: 'cashier',
        handoverTo: 'Operational Manager',
        handoverMethod: 'manager_otp',
      );
      expect(dayClosing.retailSalesCount, equals(2));
      expect(dayClosing.retailRevenue, equals(2000.0));
      expect(dayClosing.retailCogs, equals(900.0));
      expect(dayClosing.grossRevenue, equals(2000.0));
      expect(dayClosing.netStationProfit, equals(1100.0));

      // Manager accepts custody OTP and makes a Night Shift Telebirr sale of Dash board cream (1,800 ETB)
      await state.acceptCashierHandover(managerName: 'Gedion Manager', enteredOtp: dayClosing.handoverOtp);
      state.switchRole(UserRole.manager);
      final cream = state.retailItems.firstWhere((i) => i.id == 'RTL-001');
      await stockDesk(state, 'RTL-001', 1, desk: 'manager');
      await state.recordRetailSale(
        item: cream,
        quantity: 1,
        paymentMethod: PaymentMethod.telebirr,
        cashierName: 'Gedion Manager',
        role: 'operationalManager',
      );
      expect(state.managerTodayDigitalETB, equals(1800.0));
      expect(state.managerCustodyCashETB, equals(2000.0));
      expect(state.todayRetailRevenueETB, equals(3800.0));
      expect(state.todayRetailSalesCount, equals(3));
    });

    testWidgets('Cashier and Operational Manager top Retail cards use expandable list with digital photo verification and zero mobile overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      // Items the desks took from the Storekeeper and signed for (sales come only from the card).
      await stockDesk(state, 'RTL-002', 2);
      await stockDesk(state, 'RTL-007', 1, desk: 'manager');

      // Cashier Desk test: Retail Item Sales lives in Top 4 Service Cards (removed from Money tab)
      state.switchRole(UserRole.cashier);
      await tester.pumpWidget(
        AppStateProvider(
          notifier: state,
          child: MaterialApp(theme: AppTheme.lightTheme, home: const CashierDashboardScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('station_bottom_tab_1')));
      await tester.pumpAndSettle();
      expect(find.text(state.tr('tapItemToSellHint')), findsNothing);

      // Tap Top Retail Item Sales Card
      await tester.tap(find.byKey(const ValueKey('desk_service_card_retail')));
      await tester.pumpAndSettle();
      expect(find.text(state.tr('newWalkIn')), findsNothing);
      expect(find.text('Dash board cream'), findsOneWidget);
      expect(find.text(CurrencyFormatter.format(1800.0)), findsOneWidget);

      // Expand Car Perfume Gold Infusion accordion row, increment qty, inspect digital photo proof controls, then record Cash sale
      await tester.ensureVisible(find.byKey(const ValueKey('retail_item_row_RTL-002')));
      await tester.tap(find.byKey(const ValueKey('retail_item_row_RTL-002')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byIcon(PhosphorIconsRegular.plusCircle).first);
      await tester.tap(find.byIcon(PhosphorIconsRegular.plusCircle).first);
      await tester.pumpAndSettle();

      // Switch briefly to Telebirr to verify Take Photo / Upload Photo / Transaction Ref controls appear inside expanded row
      await tester.ensureVisible(find.text(state.tr('payTelebirr')));
      await tester.tap(find.text(state.tr('payTelebirr')));
      await tester.pumpAndSettle();
      expect(find.text(state.tr('takePhoto')), findsOneWidget);
      expect(find.text(state.tr('uploadPhoto')), findsOneWidget);
      expect(find.text(state.tr('transactionRef')), findsOneWidget);

      await tester.ensureVisible(find.text(state.tr('payCash')));
      await tester.tap(find.text(state.tr('payCash')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.textContaining(state.tr('recordRetailSale')));
      await tester.tap(find.textContaining(state.tr('recordRetailSale')));
      await tester.pumpAndSettle();
      expect(state.cashierDrawerBalanceETB, equals(2000.0));
      expect(find.text('2× Car Perfume Gold Infusion'), findsOneWidget);

      // Operational Manager symmetry check
      state.switchRole(UserRole.manager);
      await tester.pumpWidget(
        AppStateProvider(
          notifier: state,
          child: MaterialApp(theme: AppTheme.lightTheme, home: const OperationalManagerDashboardScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('desk_service_card_retail')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('retail_item_row_RTL-007')));
      await tester.tap(find.byKey(const ValueKey('retail_item_row_RTL-007')));
      await tester.pumpAndSettle();
      // The Cashier's "sale recorded" message is still showing; clear it so it does not cover the button.
      for (final m in tester.stateList<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))) {
        m.removeCurrentSnackBar();
        m.clearSnackBars();
      }
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.textContaining(state.tr('recordRetailSale')));
      await tester.tap(find.textContaining(state.tr('recordRetailSale')));
      await tester.pumpAndSettle();
      expect(state.todayRetailRevenueETB, equals(2900.0));
    });

    testWidgets('Admin can add, edit, and delete retail items and EN/OM/AM language switches item names cleanly', (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      // Regular Admin can add/edit/delete retail items & navigate from Admin Pricing tab
      state.switchRole(UserRole.admin);
      state.setSuperAdminStatus(false);

      await tester.pumpWidget(
        AppStateProvider(
          notifier: state,
          child: MaterialApp(theme: AppTheme.lightTheme, home: const AdminDashboardScreen()),
        ),
      );
      await tester.pumpAndSettle();
      final catalogTile = find.byKey(const ValueKey('admin_section_catalog'));
      await tester.ensureVisible(catalogTile);
      await tester.pumpAndSettle();
      await tester.tap(catalogTile);
      await tester.pumpAndSettle();
      // First tap shows what is inside the tile; the second tap opens it.
      await tester.tap(catalogTile);
      await tester.pumpAndSettle();
      expect(find.text(state.tr('manageRetailItemsCard')), findsOneWidget);

      const customItem = RetailItem(
        id: 'RTL-TEST-CUSTOM',
        name: 'Glass Cleaner Spray',
        nameAmharic: 'የመስታወት ማጽጃ',
        nameOromoo: 'Qulqulleessaa Daawitii',
        sellingPriceEtb: 750.0,
      );
      // A Secondary Admin's change waits for the Super Admin's approval.
      await state.addOrUpdateRetailItem(customItem);
      expect(state.allRetailItems.any((r) => r.id == 'RTL-TEST-CUSTOM'), isFalse);
      expect(state.pendingApprovals.length, 1);
      state.setSuperAdminStatus(true);
      await state.approveRequest(state.pendingApprovals.first.id);
      expect(state.pendingApprovals, isEmpty);
      expect(state.allRetailItems.any((r) => r.id == 'RTL-TEST-CUSTOM'), isTrue);

      await state.addOrUpdateRetailItem(customItem.copyWith(sellingPriceEtb: 800.0));
      expect(state.allRetailItems.firstWhere((r) => r.id == 'RTL-TEST-CUSTOM').sellingPriceEtb, equals(800.0));
      expect(await state.deleteRetailItem('RTL-TEST-CUSTOM'), isTrue);
      expect(state.allRetailItems.any((r) => r.id == 'RTL-TEST-CUSTOM'), isFalse);

      // Language toggle EN -> AM -> OM switches item labels without hardcoded EN+AM stacking
      await tester.pumpWidget(
        AppStateProvider(
          notifier: state,
          child: MaterialApp(theme: AppTheme.lightTheme, home: const PricingManagementScreen(initialTabIndex: 5)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Dash board cream'), findsOneWidget);
      expect(find.text('ዳሽ ቦርድ ክሬም'), findsNothing);
      expect(find.text(CurrencyFormatter.format(1800.0)), findsOneWidget);
      expect(find.byIcon(PhosphorIconsRegular.trash), findsNWidgets(7));

      state.setLanguage('AM');
      await tester.pumpAndSettle();
      expect(find.text('ዳሽ ቦርድ ክሬም'), findsOneWidget);
      expect(find.text('Dash board cream'), findsNothing);

      state.setLanguage('OM');
      await tester.pumpAndSettle();
      expect(find.text('Kireemii Daashboordii'), findsOneWidget);
      expect(find.text('ዳሽ ቦርድ ክሬም'), findsNothing);
      state.setLanguage('EN');
      await tester.pumpAndSettle();

      // Customer Portal Station Tab (Tab 2)
      state.switchRole(UserRole.customer);
      await tester.pumpWidget(
        AppStateProvider(
          notifier: state,
          child: MaterialApp(theme: AppTheme.lightTheme, home: const CustomerHomeScreen(initialTabIndex: 2)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(state.tr('stationShopTitle')));
      expect(find.text(state.tr('stationShopTitle')), findsOneWidget);
      expect(find.text('Dog skin (Wsha koda)'), findsOneWidget);

      // Storekeeper Retail Shop Stock section
      tester.view.physicalSize = const Size(900, 900);
      await tester.pumpAndSettle();
      state.switchRole(UserRole.storekeeper);
      await tester.pumpWidget(
        AppStateProvider(
          notifier: state,
          child: MaterialApp(theme: AppTheme.lightTheme, home: const StorekeeperDashboardScreen()),
        ),
      );
      await tester.pumpAndSettle();
      final sectionTile = find.byKey(const ValueKey('store_section_stock'));
      await tester.ensureVisible(sectionTile);
      await tester.pumpAndSettle();
      await tester.tap(sectionTile);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.textContaining(state.tr('retailStockSection')));
      await tester.tap(find.textContaining(state.tr('retailStockSection')));
      await tester.pumpAndSettle();
      // Stock comes in through purchases; each shop row hands items out to a desk card.
      expect(find.text(state.tr('rdHandOut')), findsNWidgets(7));
      expect(find.text(state.tr('restockRetailItem')), findsNothing);
    });

    test('All new retail localization keys have distinct EN / OM / AM translations', () {
      const keys = [
        'retailSalesTitle',
        'retailSalesSub',
        'retailSalesSubtotal',
        'retailUnitsLabel',
        'recordRetailSale',
        'retailSaleRecordedToast',
        'recentRetailSales',
        'retailSalesTab',
        'addRetailItem',
        'retailStockSection',
        'restockRetailItem',
        'sellingPriceLabel',
        'stationShopTitle',
        'availableAtCashierDesk',
        'buyerOptionalHint',
        'qtyLabel',
        'inStockLabel',
        'retailTxRefHint',
        'noRetailItemsAvailable',
        'lowStockLabel',
        'retailValueLabel',
        'unitCostEtbLabel',
        'unitPriceLabel',
        'costShortLabel',
        'itemNameEnLabel',
        'itemNameAmLabel',
        'itemNameOmLabel',
        'activeForSaleLabel',
        'deleteRetailItemTitle',
        'manageRetailItemsCard',
        'manageRetailItemsSub',
        'phoneCarpetIntakeSub',
        'duplicateReceiptNotice',
        'strictSentinelRequiredNotice',
        'tapItemToSellHint',
        'cancelRetailPurchase',
        'cancelRetailPurchaseTitle',
        'cancellationReason',
        'confirmCancellation',
        'retailSaleCancelledToast',
        'cancelBookingCustomerLeft',
        'cancelBookingConfirmTitle',
        'retailLowStockAlertTitle',
        'minThresholdLabel',
        'editRetailItem',
      ];
      for (final key in keys) {
        final en = AppStrings.get(key, AppLanguage.en);
        final om = AppStrings.get(key, AppLanguage.om);
        final am = AppStrings.get(key, AppLanguage.am);
        expect(en, isNot(equals(key)), reason: 'Missing EN for $key');
        expect(om, isNot(equals(key)), reason: 'Missing OM for $key');
        expect(om, isNot(equals(en)), reason: 'Untranslated OM for $key');
        expect(am, isNot(equals(key)), reason: 'Missing AM for $key');
        expect(am, isNot(equals(en)), reason: 'Untranslated AM for $key');
      }
    });

    test('Retail sale cancellation puts the items back on the desk card and logs audit trail', () async {
      final item = state.retailItems.firstWhere((i) => i.id == 'RTL-002');
      await state.restockRetailItem(itemId: item.id, addedQuantity: 10);
      expect(state.retailItems.firstWhere((i) => i.id == 'RTL-002').currentStock, equals(10));
      await stockDesk(state, item.id, 3, restock: false);

      final sale = await state.recordRetailSale(
        item: state.retailItems.firstWhere((i) => i.id == 'RTL-002'),
        quantity: 3,
        paymentMethod: PaymentMethod.cash,
        cashierName: 'Chaltu Cashier',
      );
      expect(state.retailItems.firstWhere((i) => i.id == 'RTL-002').currentStock, equals(7));
      expect(state.retailSales.length, equals(1));

      // Customer cancels purchase with reason
      await state.cancelRetailSale(
        saleId: sale.id,
        reason: 'Customer changed mind before leaving station',
        cancelledByStaff: 'Chaltu Cashier',
        cancelledByRole: UserRole.cashier,
      );

      // The 3 items are back on the cashier's card (the store stock stays 7)
      expect(state.retailOnDesk('cashier', 'RTL-002'), equals(3));
      expect(state.retailItems.firstWhere((i) => i.id == 'RTL-002').currentStock, equals(7));
      expect(state.retailSales.where((s) => s.id == sale.id), isEmpty);

      // Staff action event logged
      final lastAction = state.recentStaffActions.first;
      expect(lastAction.title, contains('Retail Sale Cancelled'));
      expect(lastAction.stepTrail.any((s) => s.contains('Customer changed mind')), isTrue);
    });

    test('Storekeeper adds sellable retail item in English and Amharic with stock and threshold', () async {
      final newItem = const RetailItem(
        id: 'ret_test_100',
        name: 'Windshield Wiper Blades 24 inch',
        nameAmharic: 'የፊት መስታወት መጥረጊያ 24 ኢንች',
        nameOromoo: 'Qulqulleessaa Fuulduraa 24 inch',
        sellingPriceEtb: 750.0,
        unitCostEtb: 400.0,
        currentStock: 15,
        minThreshold: 4,
      );

      await state.addOrUpdateRetailItem(newItem);

      final fetched = state.allRetailItems.firstWhere((i) => i.id == 'ret_test_100');
      expect(fetched.name, equals('Windshield Wiper Blades 24 inch'));
      expect(fetched.nameAmharic, equals('የፊት መስታወት መጥረጊያ 24 ኢንች'));
      expect(fetched.nameOromoo, equals('Qulqulleessaa Fuulduraa 24 inch'));
      expect(fetched.sellingPriceEtb, equals(750.0));
      expect(fetched.unitCostEtb, equals(400.0));
      expect(fetched.currentStock, equals(15));
      expect(fetched.minThreshold, equals(4));
      expect(fetched.isLowStock, isFalse);
    });

    test('Alert triggers when a retail sale empties the desk card of an item', () async {
      final item = const RetailItem(
        id: 'ret_low_test',
        name: 'Air Freshener Card',
        nameAmharic: 'የመኪና ሽቶ ካርድ',
        sellingPriceEtb: 200.0,
        unitCostEtb: 80.0,
        currentStock: 4,
        minThreshold: 3,
      );
      await state.addOrUpdateRetailItem(item);

      // The cashier takes 2 units (store keeps 2, which is <= minThreshold 3) and sells both
      await stockDesk(state, 'ret_low_test', 2, restock: false);
      await state.recordRetailSale(
        item: state.allRetailItems.firstWhere((i) => i.id == 'ret_low_test'),
        quantity: 2,
        paymentMethod: PaymentMethod.cash,
        cashierName: 'Cashier Test',
      );

      final updated = state.allRetailItems.firstWhere((i) => i.id == 'ret_low_test');
      expect(updated.currentStock, equals(2));
      expect(updated.isLowStock, isTrue);

      // Verifies low stock audit action was dispatched
      final alertAction = state.recentStaffActions.firstWhere(
        (a) => a.title.contains('LOW STOCK ALERT') && a.title.contains('Air Freshener Card'),
      );
      expect(alertAction.stepTrail.any((s) => s.contains('0 units')), isTrue);
      expect(state.retailOnDesk('cashier', 'ret_low_test'), equals(0));
    });
  });
}
