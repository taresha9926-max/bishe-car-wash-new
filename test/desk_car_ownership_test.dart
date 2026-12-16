import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// Cashier and Manager working together: each collects only the cars it booked,
/// unless a car is transferred; both see every car.
void main() {
  setUp(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  Future<(AppStateNotifier, String)> cashierCar() async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    s.switchRole(UserRole.cashier);
    final w = s.availableWashers.first;
    final b = await s.registerWalkIn(
      licensePlate: 'OWN-1', customerPhone: '0911000060', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 400, assignedWasherIds: [w.id],
    );
    return (s, b.id);
  }

  test("the Manager cannot collect the Cashier's car; the Cashier can", () async {
    final (s, id) = await cashierCar();
    final car = s.bookings.firstWhere((b) => b.id == id);
    expect(s.ownerDeskOf(car), 'cashier');
    s.switchRole(UserRole.manager);
    expect(s.canCollectPayment(car), isFalse);
    await s.processPayment(bookingId: id, method: PaymentMethod.cash, amount: 400);
    expect(s.bookings.firstWhere((b) => b.id == id).payment.isPaid, isFalse);
    s.switchRole(UserRole.cashier);
    expect(s.canCollectPayment(car), isTrue);
  });

  test('transferred to the Manager: he collects it and it counts for him', () async {
    final (s, id) = await cashierCar();
    expect(await s.transferMyUnpaidCarsToOtherDesk(), 1);
    final moved = s.bookings.firstWhere((b) => b.id == id);
    expect(s.ownerDeskOf(moved), 'manager');
    expect(s.canCollectPayment(moved), isFalse); // the Cashier no longer can
    s.switchRole(UserRole.manager);
    await s.processPayment(bookingId: id, method: PaymentMethod.cash, amount: 400);
    final paid = s.bookings.firstWhere((b) => b.id == id);
    expect(paid.payment.isPaid, isTrue);
    expect(paid.payment.collectedByRole, 'operationalManager');
  });

  test('the owner desk is saved with the booking', () {
    final tag = SupabaseWashRepositoryImpl.encodeDeliveryLocationWithMeta(
      baseText: null, isOnlineBooking: false, isPostponed: false, ownerDesk: 'manager',
    );
    expect(SupabaseWashRepositoryImpl.decodeBookingMeta(tag)['owner'], 'manager');
  });
}
