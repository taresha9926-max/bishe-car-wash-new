import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// Customer adds or drops services while the car is washing (Cashier and Manager).
void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  late AppStateNotifier state;

  setUp(() async {
    state = AppStateNotifier(repository: WashRepositoryImpl());
    await state.loadData();
    state.switchRole(UserRole.cashier);
  });

  Future<String> washingCar(String plate, {List<String>? services, double? price}) async {
    final pkg = state.packages.first;
    final std = price ?? pkg.getPriceFor(CarType.automobile);
    final b = await state.registerWalkIn(
      customerName: 'C $plate',
      licensePlate: plate,
      customerPhone: '0911000000',
      carType: CarType.automobile,
      package: pkg,
      paymentMethod: PaymentMethod.cash,
      customTotalPrice: std,
      standardPrice: std,
      selectedServices: services,
    );
    await state.updateWashStatus(b.id, WashStatus.washing);
    return b.id;
  }

  double priceOf(String name) =>
      state.activeServiceItems.firstWhere((i) => i.name == name).getPriceFor(CarType.automobile);

  test('package car: an extra service is added on top, at the standard price', () async {
    final id = await washingCar('OC-1');
    final before = state.bookings.firstWhere((b) => b.id == id);
    final extra = state.activeServiceItems.first.name;

    final q = state.quoteOrderChange(before, services: {extra});
    expect(q.added, [extra]);
    expect(q.removed, isEmpty);
    expect(q.standardDelta, priceOf(extra));

    final after = await state.changeOrderDuringWash(
      bookingId: id,
      services: {extra},
      changeAmount: q.standardDelta,
    );
    expect(after.totalPrice, before.totalPrice + priceOf(extra));
    expect(after.addOnServices, [extra]);
    expect(after.package.id, before.package.id);
    expect(after.orderChanges, hasLength(1));
    expect(after.orderChanges!.first, contains('+$extra'));
    expect(state.hasNegotiatedPrice(after), isFalse);
    expect(after.localizedServiceDisplayName('EN'), contains('+'));
  });

  test('the desk can negotiate the price of the change; Admin sees who agreed it', () async {
    final id = await washingCar('OC-2');
    final before = state.bookings.firstWhere((b) => b.id == id);
    final extra = state.activeServiceItems.first.name;
    final std = priceOf(extra);

    final after = await state.changeOrderDuringWash(bookingId: id, services: {extra}, changeAmount: std - 50);
    expect(after.totalPrice, before.totalPrice + std - 50);
    expect(state.standardPriceFor(after), before.totalPrice + std);
    expect(state.hasNegotiatedPrice(after), isTrue);
    expect(after.priceSetBy, contains('Cashier'));
    expect(after.orderChanges!.first, contains('standard +${std.toStringAsFixed(0)}'));
  });

  test('package upgrade adds the difference between the two packages', () async {
    final id = await washingCar('OC-3');
    final before = state.bookings.firstWhere((b) => b.id == id);
    final gold = state.packages.last;
    final diff = gold.getPriceFor(CarType.automobile) - before.package.getPriceFor(CarType.automobile);

    final q = state.quoteOrderChange(before, package: gold, services: {});
    expect(q.toPackage?.id, gold.id);
    expect(q.standardDelta, diff);

    final after = await state.changeOrderDuringWash(
      bookingId: id,
      package: gold,
      services: {},
      changeAmount: q.standardDelta,
    );
    expect(after.package.id, gold.id);
    expect(after.totalPrice, before.totalPrice + diff);
  });

  test('checklist car: removed and added services update the service list and the price', () async {
    final items = state.activeServiceItems;
    final a = items[0].name, b = items[1].name, c = items[2].name;
    final start = priceOf(a) + priceOf(b);
    final id = await washingCar('OC-4', services: [a, b], price: start);
    final before = state.bookings.firstWhere((x) => x.id == id);

    final q = state.quoteOrderChange(before, services: {a, c});
    expect(q.added, [c]);
    expect(q.removed, [b]);
    expect(q.standardDelta, priceOf(c) - priceOf(b));

    final after = await state.changeOrderDuringWash(bookingId: id, services: {a, c}, changeAmount: q.standardDelta);
    expect(after.selectedServices!.toSet(), {a, c});
    expect(after.totalPrice, start + priceOf(c) - priceOf(b));
    expect(after.orderChanges!.first, contains('-$b'));
  });

  test('only while washing and before payment', () async {
    final pkg = state.packages.first;
    final waiting = await state.registerWalkIn(
      customerName: 'W',
      licensePlate: 'OC-5',
      customerPhone: '0911000000',
      carType: CarType.automobile,
      package: pkg,
      paymentMethod: PaymentMethod.cash,
      customTotalPrice: 500,
      standardPrice: 500,
    );
    expect(state.canChangeOrderDuringWash(state.bookings.firstWhere((b) => b.id == waiting.id)), isFalse);

    final id = await washingCar('OC-6');
    expect(state.canChangeOrderDuringWash(state.bookings.firstWhere((b) => b.id == id)), isTrue);
    final car = state.bookings.firstWhere((b) => b.id == id);
    await state.processPayment(bookingId: id, method: PaymentMethod.cash, amount: car.totalPrice);
    final paid = state.bookings.firstWhere((b) => b.id == id);
    expect(state.canChangeOrderDuringWash(paid), isFalse);
    await expectLater(
      state.changeOrderDuringWash(bookingId: id, services: {state.activeServiceItems.first.name}, changeAmount: 100),
      throwsA(isA<StateError>()),
    );
  });

  test('order change is kept in the booking metadata', () {
    final tag = SupabaseWashRepositoryImpl.encodeDeliveryLocationWithMeta(
      baseText: null,
      isOnlineBooking: false,
      isPostponed: false,
      services: const ['Body wash', 'Engine wash'],
      addOnServices: const ['Engine wash'],
      orderChanges: const ['10:15 Cashier • Chaltu: +Engine wash • change +200 ETB'],
    );
    final meta = SupabaseWashRepositoryImpl.decodeBookingMeta(tag);
    expect(meta['svc'], ['Body wash', 'Engine wash']);
    expect(meta['addOns'], ['Engine wash']);
    expect((meta['orderLog'] as List).single, contains('+Engine wash'));
  });
}
