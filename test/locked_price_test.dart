import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/core/constants/app_theme.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/cashier/presentation/screens/payment_process_dialog.dart';

/// The price agreed at booking is final at payment; after washing starts only the Admin may change it.
void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  Future<AppStateNotifier> newState() async {
    final state = AppStateNotifier(repository: WashRepositoryImpl());
    await state.loadData();
    state.switchRole(UserRole.cashier);
    return state;
  }

  test('negotiated price keeps the standard price and who set it', () async {
    final state = await newState();
    final b = await state.registerWalkIn(
      customerName: 'Nego',
      licensePlate: 'NG-1',
      customerPhone: '0911000000',
      carType: CarType.automobile,
      package: state.packages.first,
      paymentMethod: PaymentMethod.cash,
      customTotalPrice: 400,
      standardPrice: 500,
    );
    final saved = state.bookings.firstWhere((x) => x.id == b.id);
    expect(saved.totalPrice, 400);
    expect(state.standardPriceFor(saved), 500);
    expect(state.hasNegotiatedPrice(saved), isTrue);
    expect(saved.priceSetBy, contains('Cashier'));

    final std = await state.registerWalkIn(
      customerName: 'Std',
      licensePlate: 'NG-2',
      customerPhone: '0911000000',
      carType: CarType.automobile,
      package: state.packages.first,
      paymentMethod: PaymentMethod.cash,
      customTotalPrice: 500,
      standardPrice: 500,
    );
    final s2 = state.bookings.firstWhere((x) => x.id == std.id);
    expect(state.hasNegotiatedPrice(s2), isFalse);
    expect(s2.priceSetBy, isNull);
  });

  test('booking metadata keeps the standard price and who negotiated', () {
    final tag = SupabaseWashRepositoryImpl.encodeDeliveryLocationWithMeta(
      baseText: null,
      isOnlineBooking: false,
      isPostponed: false,
      standardPrice: 500,
      priceSetBy: 'Cashier • Chaltu',
    );
    final meta = SupabaseWashRepositoryImpl.decodeBookingMeta(tag);
    expect(meta['stdPrice'], 500);
    expect(meta['priceBy'], 'Cashier • Chaltu');
  });

  test('after washing starts the desk cannot change the price; the Admin can', () async {
    final state = await newState();
    final b = await state.registerWalkIn(
      customerName: 'Lock',
      licensePlate: 'LK-1',
      customerPhone: '0911000000',
      carType: CarType.automobile,
      package: state.packages.first,
      paymentMethod: PaymentMethod.cash,
      customTotalPrice: 500,
      standardPrice: 500,
    );
    // Before washing: the desk may still change it (and who changed it is kept).
    expect(state.isPriceLocked(state.bookings.firstWhere((x) => x.id == b.id)), isFalse);
    final edited = await state.updateBookingDetails(bookingId: b.id, customTotalPrice: 450);
    expect(edited.totalPrice, 450);
    expect(edited.priceSetBy, contains('Cashier'));

    await state.updateWashStatus(b.id, WashStatus.completed);
    final done = state.bookings.firstWhere((x) => x.id == b.id);
    expect(state.isPriceLocked(done), isTrue);
    await expectLater(
      state.updateBookingDetails(bookingId: b.id, customTotalPrice: 300),
      throwsA(isA<StateError>()),
    );

    state.switchRole(UserRole.admin);
    expect(state.isPriceLocked(done), isFalse);
    final byAdmin = await state.updateBookingDetails(bookingId: b.id, customTotalPrice: 420);
    expect(byAdmin.totalPrice, 420);
  });

  testWidgets('payment dialog shows the price read only, with standard and negotiated prices', (tester) async {
    final state = await newState();
    final b = await state.registerWalkIn(
      customerName: 'Pay',
      licensePlate: 'PY-1',
      customerPhone: '0911000000',
      carType: CarType.automobile,
      package: state.packages.first,
      paymentMethod: PaymentMethod.cash,
      customTotalPrice: 400,
      standardPrice: 500,
    );
    await state.updateWashStatus(b.id, WashStatus.completed);
    final booking = state.bookings.firstWhere((x) => x.id == b.id);

    await tester.pumpWidget(
      AppStateProvider(
        notifier: state,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: Builder(builder: (context) {
            return Center(
              child: ElevatedButton(
                onPressed: () => PaymentProcessDialog.show(context, booking),
                child: const Text('open'),
              ),
            );
          })),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('payment_final_price_box')), findsOneWidget);
    expect(find.text(state.tr('finalNegotiatedPriceEtb')), findsNothing);
    expect(find.textContaining(state.tr('negotiatedPriceLabel')), findsOneWidget);
    expect(find.textContaining(state.tr('standardPriceLabel')), findsOneWidget);
  });
}
