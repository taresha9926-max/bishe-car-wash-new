import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/service_type.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// Online bookers: the desk that approves the arrival owns the car (and transfers it
/// with "Transfer all" when leaving); before arrival, or approved by the Admin, any desk.
void main() {
  setUp(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  Future<(AppStateNotifier, String)> onlineCar() async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    final b = await s.bookNewWash(
      customerName: 'Online Booker',
      customerPhone: '0911000070',
      serviceType: ServiceType.walkInStation,
      carType: CarType.automobile,
      licensePlate: 'ONL-1',
      package: s.packages.first,
    );
    return (s, b.id);
  }

  test('not arrived yet: belongs to no desk', () async {
    final (s, id) = await onlineCar();
    expect(s.ownerDeskOf(s.bookings.firstWhere((b) => b.id == id)), isNull);
  });

  test('approved by the Cashier: hers, and moves to the Manager with Transfer all', () async {
    final (s, id) = await onlineCar();
    s.switchRole(UserRole.cashier);
    await s.approveOnlineBookingArrival(id);
    expect(s.ownerDeskOf(s.bookings.firstWhere((b) => b.id == id)), 'cashier');
    expect(s.unpaidCarsOfDesk('cashier').any((b) => b.id == id), isTrue);

    expect(await s.transferMyUnpaidCarsToOtherDesk(), greaterThanOrEqualTo(1));
    expect(s.ownerDeskOf(s.bookings.firstWhere((b) => b.id == id)), 'manager');
  });

  test('approved by the Manager: his', () async {
    final (s, id) = await onlineCar();
    s.switchRole(UserRole.manager);
    await s.approveOnlineBookingArrival(id);
    expect(s.ownerDeskOf(s.bookings.firstWhere((b) => b.id == id)), 'manager');
  });

  test('approved by the Admin: still any desk', () async {
    final (s, id) = await onlineCar();
    s.switchRole(UserRole.admin);
    await s.approveOnlineBookingArrival(id);
    expect(s.ownerDeskOf(s.bookings.firstWhere((b) => b.id == id)), isNull);
  });
}
