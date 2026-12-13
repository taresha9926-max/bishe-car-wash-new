import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/customer/presentation/screens/live_tracking_screen.dart';

/// A customer can track a wash by plate until the desk marks it Completed;
/// after that tracking is closed.
void main() {
  test('a completed wash can no longer be found by plate', () async {
    final state = AppStateNotifier(repository: WashRepositoryImpl());
    await state.loadData();
    state.switchRole(UserRole.cashier);
    final b = await state.registerWalkIn(
      licensePlate: 'TRK-123', customerPhone: '0911000777', carType: CarType.automobile,
      package: state.packages.first, paymentMethod: PaymentMethod.cash,
    );
    expect(state.findBookingByPhoneOrPlate('TRK-123')?.id, b.id);
    await state.updateWashStatus(b.id, WashStatus.completed);
    expect(state.findBookingByPhoneOrPlate('TRK-123'), isNull);
  });

  test('Start Wash gives a 4-digit code; tracking needs it (plate optional) until Completed', () async {
    final state = AppStateNotifier(repository: WashRepositoryImpl());
    await state.loadData();
    state.switchRole(UserRole.cashier);
    final b = await state.registerWalkIn(
      licensePlate: 'TRK-789', customerPhone: '0911000999', carType: CarType.automobile,
      package: state.packages.first, paymentMethod: PaymentMethod.cash,
    );
    expect(state.bookings.firstWhere((x) => x.id == b.id).trackCode, isNull);

    await state.updateWashStatus(b.id, WashStatus.washing);
    final code = state.bookings.firstWhere((x) => x.id == b.id).trackCode!;
    expect(RegExp(r'^\d{4}$').hasMatch(code), isTrue);
    expect(state.getTrackCodeSmsText(state.bookings.firstWhere((x) => x.id == b.id)), contains(code));

    // The plate alone is not enough; the code is required.
    expect(await state.searchCustomerBooking('', plate: 'TRK-789'), isNull);
    expect((await state.searchCustomerBooking(code))?.id, b.id);
    expect((await state.searchCustomerBooking(code, plate: 'trk 789'))?.id, b.id);
    expect(await state.searchCustomerBooking(code, plate: 'OTHER-1'), isNull);
    final wrong = code == '1234' ? '4321' : '1234';
    expect(await state.searchCustomerBooking(wrong), isNull);

    // The code stays the same through drying; tracking stops at Completed.
    await state.updateWashStatus(b.id, WashStatus.drying);
    expect(state.bookings.firstWhere((x) => x.id == b.id).trackCode, code);
    expect((await state.searchCustomerBooking(code))?.id, b.id);
    await state.updateWashStatus(b.id, WashStatus.completed);
    expect(await state.searchCustomerBooking(code), isNull);
  });

  testWidgets('the tracking page of a completed wash shows that tracking is closed', (tester) async {
    final state = AppStateNotifier(repository: WashRepositoryImpl());
    await state.loadData();
    state.switchRole(UserRole.cashier);
    final b = await state.registerWalkIn(
      licensePlate: 'TRK-456', customerPhone: '0911000888', carType: CarType.automobile,
      package: state.packages.first, paymentMethod: PaymentMethod.cash,
    );
    await state.updateWashStatus(b.id, WashStatus.completed);
    state.setActiveTrackingBooking(b.id);

    await tester.pumpWidget(AppStateProvider(
      notifier: state,
      child: const MaterialApp(home: LiveTrackingScreen()),
    ));
    await tester.pump();
    expect(find.byKey(const ValueKey('tracking_closed_notice')), findsOneWidget);
  });
}
