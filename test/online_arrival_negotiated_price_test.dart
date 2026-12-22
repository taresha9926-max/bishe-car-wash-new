import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/bay_station.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/service_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// An online booking's car arrives: the desk agrees the price, the services, the bay and
/// the washers on the same booking; the Admin sees the preset and the agreed price.
void main() {
  test('arrival keeps the same booking; preset of the final services vs agreed price', () async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    final online = await s.bookNewWash(
      customerName: 'Online Customer',
      customerPhone: '+251911111111',
      serviceType: ServiceType.walkInStation,
      carType: CarType.automobile,
      licensePlate: 'ON-500',
      package: s.packages.first,
      customTotalPrice: 500,
      standardPrice: 500,
      selectedServices: const ['Body Wash'],
    );
    expect(online.isOnlineBooking, isTrue);
    final countBefore = s.bookings.length;

    s.switchRole(UserRole.cashier);
    final washer = s.availableWashers.first;
    final done = await s.approveArrivalWithDetails(
      bookingId: online.id,
      customerName: 'Online Customer',
      customerPhone: '+251911111111',
      licensePlate: 'on-500',
      carType: CarType.automobile,
      package: s.packages.first,
      selectedServices: const ['Body Wash', 'Tire Clean'],
      standardPrice: 650, // a service was added at the station
      price: 400,
      bay: BayType.bay2,
      washers: [washer],
    );

    expect(s.bookings.length, countBefore); // no second booking
    expect(done, isNotNull);
    expect(done!.id, online.id);
    expect(done.isOnlineBooking, isTrue);
    expect(done.status, isIn([WashStatus.confirmed, WashStatus.assignedToBay]));
    expect(done.totalPrice, 400);
    expect(done.standardPrice, 650);
    expect(s.hasNegotiatedPrice(done), isTrue);
    expect(done.priceSetBy, contains('Cashier'));
    expect(done.selectedServices, ['Body Wash', 'Tire Clean']);
    expect(done.assignedBay, BayType.bay2);
    expect(done.assignedWasherIds, contains(washer.id));
  });
}
