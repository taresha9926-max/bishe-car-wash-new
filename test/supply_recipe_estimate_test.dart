import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/core/constants/app_theme.dart';
import 'package:bishe_car_wash/features/admin/presentation/screens/supply_recipes_screen.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/datasources/mock_wash_datasource.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/service_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_booking.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_package.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/inventory/data/datasources/initial_inventory_seed.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/consumable_item.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/supply_recipe.dart';
import 'package:bishe_car_wash/features/inventory/presentation/screens/storekeeper_dashboard_screen.dart';

WashPackage _pkg(String key) =>
    MockWashDataSource.getInitialPackages().firstWhere((p) => p.packageKey == key);

WashBooking _booking({
  String id = 'B1',
  CarType carType = CarType.automobile,
  WashPackage? package,
  List<String>? services,
  bool isCarpet = false,
  String? carpetType,
  double? area,
  double price = 500,
}) =>
    WashBooking(
      id: id,
      customerName: 'Test',
      customerPhone: '',
      serviceType: ServiceType.walkInStation,
      carType: carType,
      licensePlate: 'AA-$id',
      package: package ?? _pkg('pkg_silver'),
      status: WashStatus.completed,
      payment: PaymentInfo(amount: price, isPaid: true),
      createdAt: DateTime.now(),
      completedAt: DateTime.now(),
      selectedServices: services,
      isCarpet: isCarpet,
      carpetType: carpetType,
      carpetAreaSqMeters: area,
    );

class _RealUseRepository extends WashRepositoryImpl {
  @override
  Future<String?> getSupplyRealUseJson() async => jsonEncode({
        'v': 1,
        'computedAt': '2026-12-04T12:00:00Z',
        'days': 30,
        'minDays': 21,
        'cars': 100,
        'items': {
          'CS-009': {'used': 6.0, 'expected': 5.0, 'exchanges': 6, 'ratio': 1.2, 'ready': true},
          'CS-013': {'used': 1.0, 'expected': 6.0, 'exchanges': 1, 'ratio': 0.17, 'ready': false},
        },
        'suggestions': {
          'srv_body_wash': {'CS-009': 0.06},
        },
      });
}

void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  final consumables = InitialInventorySeed.getConsumables();
  final book = SupplyRecipeBook.defaults();
  final est = SupplyEstimator(book: book, consumables: consumables);

  group('Supply recipes (starting estimates)', () {
    test('every package maps to known services and every recipe item is stocked or a placeholder', () {
      final stocked = consumables.map((c) => c.id).toSet();
      final placeholders = SupplyRecipeBook.placeholders.map((p) => p.id).toSet();
      for (final key in SupplyRecipeBook.packageOrder) {
        for (final sid in SupplyRecipeBook.packageServices[key]!) {
          expect(SupplyRecipeBook.defaultServices.containsKey(sid), isTrue, reason: '$key uses $sid');
        }
        for (final item in book.packageRecipe(key).keys) {
          expect(stocked.contains(item) || placeholders.contains(item), isTrue, reason: '$key uses $item');
        }
      }
      for (final p in MockWashDataSource.getInitialPackages()) {
        expect(SupplyRecipeBook.packageServices.containsKey(p.packageKey), isTrue, reason: p.name);
      }
    });

    test('Basic wash uses 5 items; Diamond Full uses 17; cost per Automobile is 39 ETB for Basic', () {
      expect(book.packageRecipe('pkg_silver').length, 5);
      expect(book.packageRecipe('pkg_diamond_full').length, 17);
      expect(est.costOf(book.packageRecipe('pkg_silver')).round(), 39);
    });

    test('Minibus and Truck use 1.6x and 2.2x the Automobile amounts', () {
      final (auto, _, _) = est.forBooking(_booking(), packageKey: 'pkg_silver');
      final (mini, _, _) = est.forBooking(_booking(carType: CarType.minibus), packageKey: 'pkg_silver');
      final (truck, _, _) = est.forBooking(_booking(carType: CarType.truck), packageKey: 'pkg_silver');
      expect(mini['CS-009'], closeTo(auto['CS-009']! * 1.6, 1e-9));
      expect(truck['CS-009'], closeTo(auto['CS-009']! * 2.2, 1e-9));
    });

    test('custom checklist uses the ticked services by name', () {
      final (use, group, _) = est.forBooking(
        _booking(services: ['Body Hand Wash with Shampoo & Fiber Towel', 'Headlight Restoration']),
      );
      expect(group, 'custom');
      expect(use['CS-009'], closeTo(0.05, 1e-9));
      expect(use['CS-008'], closeTo(0.2, 1e-9));
    });

    test('carpet is per square metre; deep clean uses more', () {
      final (a, groupA, countA) = est.forBooking(_booking(isCarpet: true, carpetType: 'type_a', area: 6));
      final (b, _, _) = est.forBooking(_booking(isCarpet: true, carpetType: 'type_b', area: 6));
      expect(groupA, 'carpet');
      expect(countA, 6);
      expect(a['NEW-CARPET'], closeTo(0.09, 1e-9));
      expect(b['NEW-CARPET']!, greaterThan(a['NEW-CARPET']!));
    });

    test('shower uses one soap bar per person; groups add revenue and cost', () {
      final e = est.estimate(
        bookings: [_booking(id: 'X1'), _booking(id: 'X2', carType: CarType.minibus)],
        packageKeyOf: (b) => b.package.packageKey,
        showers: [(3, 300.0)],
      );
      expect(e.cars, 2);
      expect(e.showerUsers, 3);
      expect(e.expectedUse['CS-018'], closeTo(3, 1e-9));
      expect(e.groups['pkg_silver']!.jobs, 2);
      expect(e.revenue, closeTo(1300, 1e-9));
      expect(e.estimatedCost, greaterThan(0));
    });

    test('a placeholder becomes the real item once the Storekeeper adds it', () {
      final withGlass = [
        ...consumables,
        const ConsumableItem(
          id: 'CS-GLASS',
          name: 'Glass Cleaner 1L',
          nameAmharic: 'የመስታወት ማጽጃ',
          category: 'Wash Station Core',
          unit: 'Liters',
          currentStock: 4,
          unitCostEtb: 280,
        ),
      ];
      final e2 = SupplyEstimator(book: book, consumables: withGlass);
      final info = e2.info('NEW-GLASS');
      expect(info.inStock, isTrue);
      expect(info.id, 'CS-GLASS');
      expect(info.unitCostEtb, 280);
      expect(est.info('NEW-GLASS').inStock, isFalse);
    });

    test('saved corrections survive a JSON round trip and unsaved recipes keep defaults', () {
      final changed = book.copyWith(
        services: {...book.services, 'srv_body_wash': {'CS-009': 0.07, 'CS-013': 0.06, 'CS-016': 0.005}},
        minibusFactor: 1.5,
        corrected: {'srv_body_wash'},
      );
      final back = SupplyRecipeBook.fromJson(jsonDecode(jsonEncode(changed.toJson())) as Map<String, dynamic>);
      expect(back.services['srv_body_wash']!['CS-009'], 0.07);
      expect(back.services['srv_tire_clean'], SupplyRecipeBook.defaultServices['srv_tire_clean']);
      expect(back.minibusFactor, 1.5);
      expect(back.isStartingEstimate('srv_body_wash'), isFalse);
      expect(back.isStartingEstimate('srv_tire_clean'), isTrue);
    });
  });

  group('Supply screens', () {
    late AppStateNotifier state;

    setUp(() async {
      state = AppStateNotifier(repository: WashRepositoryImpl());
      await state.loadData();
    });

    testWidgets('Admin edits a recipe and saves it; the state uses it', (tester) async {
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      state.switchRole(UserRole.admin);
      state.setSuperAdminStatus(true); // a Secondary Admin's recipe change waits for approval
      await tester.pumpWidget(AppStateProvider(
        notifier: state,
        child: MaterialApp(theme: AppTheme.lightTheme, home: const SupplyRecipesScreen()),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Supplies used per service'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('sup_amt_srv_body_wash_CS-009')), '0.08');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('sup_save')));
      await tester.pumpAndSettle();
      expect(state.supplyRecipes.services['srv_body_wash']!['CS-009'], 0.08);
      expect(state.supplyRecipes.isStartingEstimate('srv_body_wash'), isFalse);

      await tester.tap(find.byKey(const ValueKey('sup_tab_pkg')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('sup_pick_pkg_diamond_full')), findsOneWidget);
    });

    testWidgets('Admin sees the Super AI real use and copies it with Use real', (tester) async {
      final realState = AppStateNotifier(repository: _RealUseRepository());
      await realState.loadData();
      expect(realState.supplyRealUse?.cars, 100);
      expect(realState.supplyRealUse?.items['CS-009']?.ready, isTrue);
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      realState.switchRole(UserRole.admin);
      realState.setSuperAdminStatus(true); // a Secondary Admin's recipe change waits for approval
      await tester.pumpWidget(AppStateProvider(
        notifier: realState,
        child: MaterialApp(theme: AppTheme.lightTheme, home: const SupplyRecipesScreen()),
      ));
      await tester.pumpAndSettle();
      final useReal = find.byKey(const ValueKey('sup_use_real_srv_body_wash_CS-009'));
      expect(useReal, findsOneWidget);
      await tester.ensureVisible(useReal);
      await tester.tap(useReal);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('sup_save')));
      await tester.pumpAndSettle();
      expect(realState.supplyRecipes.services['srv_body_wash']!['CS-009'], closeTo(0.06, 1e-9));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Storekeeper opens the supplies check', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      state.switchRole(UserRole.storekeeper);
      await tester.pumpWidget(AppStateProvider(
        notifier: state,
        child: MaterialApp(theme: AppTheme.lightTheme, home: const StorekeeperDashboardScreen()),
      ));
      await tester.pumpAndSettle();
      final tile = find.byKey(const ValueKey('store_section_supplies'));
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.text(state.tr('supPerItem')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
