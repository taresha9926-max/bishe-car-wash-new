import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/admin/domain/models/credit_customer.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/bay_station.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/service_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_booking.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// Credit car wash: institutions that pay later. Rules confirmed by the owner (23 Dec 2026):
/// own credit prices set by the Admin, numbered coupon books, sale on the day it is washed,
/// washers earn that day, never cash or digital, no credit limit, cars only, the Admin and
/// the Accountant record the institutions' payments.
void main() {
  setUp(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  const photo = 'data:image/jpeg;base64,AAAA';

  Future<AppStateNotifier> newState() async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    return s;
  }

  /// The Admin adds "Bishoftu Town Office": coupons 1–50, credit price 400 ETB for the
  /// first service on an automobile (normal price may differ), optional plate list.
  Future<CreditCustomer> addInstitution(AppStateNotifier s, {List<String> plates = const []}) async {
    s.switchRole(UserRole.admin);
    final service = s.activeServiceItems.first;
    final c = CreditCustomer(
      id: s.newCreditCustomerId(),
      name: 'Bishoftu Town Office',
      tin: '0012345678',
      terms: 'End of month',
      plates: plates,
      couponRanges: const [CreditCouponRange(1, 50)],
      prices: {
        service.id: {CarType.automobile: 400},
      },
      createdAt: DateTime.now(),
    );
    await s.saveCreditCustomer(c);
    return c;
  }

  Future<WashBooking> washedCreditCar(AppStateNotifier s, CreditCustomer c, {String plate = 'AA-1-11111'}) async {
    s.switchRole(UserRole.cashier);
    final b = await s.registerCreditWash(
      customerId: c.id,
      licensePlate: plate,
      carType: CarType.automobile,
      serviceIds: [s.activeServiceItems.first.id],
    );
    await s.updateWashStatus(b.id, WashStatus.completed);
    return s.bookings.firstWhere((x) => x.id == b.id);
  }

  test('only the Admin adds or changes an institution', () async {
    final s = await newState();
    s.switchRole(UserRole.cashier);
    final c = CreditCustomer(id: 'CRC-X', name: 'X', createdAt: DateTime.now());
    await expectLater(s.saveCreditCustomer(c), throwsStateError);
    expect(s.creditCustomers, isEmpty);
    final added = await addInstitution(s);
    expect(s.creditCustomers.map((x) => x.id), contains(added.id));
  });

  test('a credit car is booked at the institution credit price (the desk can not change it)', () async {
    final s = await newState();
    final c = await addInstitution(s);
    final car = await washedCreditCar(s, c);
    expect(car.payment.isCredit, isTrue);
    expect(car.payment.creditCustomerName, 'Bishoftu Town Office');
    expect(car.totalPrice, 400);
    expect(car.payment.isPaid, isFalse);
  });

  test('a preset package can be booked on credit at its own credit price', () async {
    final s = await newState();
    final c = await addInstitution(s);
    final pkg = s.packages.first;
    final withPackage = c.copyWith(prices: {
      ...c.prices,
      CreditCustomer.packageKey(pkg.id): {CarType.automobile: 900},
    });
    await s.saveCreditCustomer(withPackage);
    expect(s.creditPackagesFor(s.creditCustomerById(c.id)!, CarType.automobile).map((p) => p.id), [pkg.id]);
    expect(s.creditPackagesFor(s.creditCustomerById(c.id)!, CarType.truck), isEmpty);
    s.switchRole(UserRole.cashier);
    final b = await s.registerCreditWash(
        customerId: c.id, licensePlate: 'PK-1', carType: CarType.automobile, packageId: pkg.id);
    expect(b.totalPrice, 900);
    expect(b.package.id, pkg.id);
    expect(b.payment.isCredit, isTrue);
    // No credit price for that package on a truck.
    await expectLater(
      s.registerCreditWash(customerId: c.id, licensePlate: 'PK-2', carType: CarType.truck, packageId: pkg.id),
      throwsStateError,
    );
  });

  test('plates outside the institution list, and services without a credit price, are refused', () async {
    final s = await newState();
    final c = await addInstitution(s, plates: ['ET 3-B12345']);
    s.switchRole(UserRole.cashier);
    await expectLater(
      s.registerCreditWash(customerId: c.id, licensePlate: 'OTHER-1', carType: CarType.automobile, serviceIds: [s.activeServiceItems.first.id]),
      throwsStateError,
    );
    // Same plate written differently is accepted.
    final ok = await s.registerCreditWash(
        customerId: c.id, licensePlate: 'et3-b12345', carType: CarType.automobile, serviceIds: [s.activeServiceItems.first.id]);
    expect(ok.payment.isCredit, isTrue);
    // No credit price for a minibus.
    await expectLater(
      s.registerCreditWash(customerId: c.id, licensePlate: 'ET3B12345', carType: CarType.minibus, serviceIds: [s.activeServiceItems.first.id]),
      throwsStateError,
    );
  });

  test('credit cars are washed at the station only (no mobile van)', () async {
    final s = await newState();
    final c = await addInstitution(s);
    s.switchRole(UserRole.cashier);
    await expectLater(
      s.registerCreditWash(
          customerId: c.id,
          licensePlate: 'VAN-1',
          carType: CarType.automobile,
          serviceIds: [s.activeServiceItems.first.id],
          bay: BayType.mobileVan),
      throwsStateError,
    );
    final b = await s.registerCreditWash(
        customerId: c.id,
        licensePlate: 'BAY-2',
        carType: CarType.automobile,
        serviceIds: [s.activeServiceItems.first.id],
        bay: BayType.bay2);
    expect(b.serviceType, ServiceType.walkInStation);
    expect(b.assignedBay, BayType.bay2);
  });

  test('settling needs a finished wash, a coupon from the book, the driver and the photo', () async {
    final s = await newState();
    final c = await addInstitution(s);
    s.switchRole(UserRole.cashier);
    final unfinished = await s.registerCreditWash(
        customerId: c.id, licensePlate: 'AA-2', carType: CarType.automobile, serviceIds: [s.activeServiceItems.first.id]);
    await expectLater(
        s.settleCreditWash(bookingId: unfinished.id, couponText: '1', driverName: 'Abebe', couponPhoto: photo), throwsStateError);

    final car = await washedCreditCar(s, c);
    await expectLater(s.settleCreditWash(bookingId: car.id, couponText: '51', driverName: 'Abebe', couponPhoto: photo),
        throwsStateError, reason: 'outside the 1–50 book');
    await expectLater(s.settleCreditWash(bookingId: car.id, couponText: '7', driverName: ' ', couponPhoto: photo), throwsStateError);
    await expectLater(s.settleCreditWash(bookingId: car.id, couponText: '7', driverName: 'Abebe', couponPhoto: ''), throwsStateError);

    await s.settleCreditWash(bookingId: car.id, couponText: '7', driverName: 'Abebe', couponPhoto: photo);
    final settled = s.bookings.firstWhere((b) => b.id == car.id);
    expect(settled.payment.isOnAccount, isTrue);
    expect(settled.payment.couponNo, '0007');
    expect(settled.payment.driverName, 'Abebe');
  });

  test('a coupon is used only once', () async {
    final s = await newState();
    final c = await addInstitution(s);
    final first = await washedCreditCar(s, c, plate: 'AA-3');
    await s.settleCreditWash(bookingId: first.id, couponText: '12', driverName: 'Abebe', couponPhoto: photo);
    final second = await washedCreditCar(s, c, plate: 'AA-4');
    await expectLater(s.settleCreditWash(bookingId: second.id, couponText: '12', driverName: 'Kebede', couponPhoto: photo),
        throwsStateError);
    expect(await s.creditCouponProblem(c.id, '12'), isNotNull);
    expect(await s.creditCouponProblem(c.id, '13'), isNull);
  });

  test('on account: a sale of the day, never cash or digital; the closing still balances', () async {
    final s = await newState();
    final c = await addInstitution(s);
    final car = await washedCreditCar(s, c);
    await s.settleCreditWash(bookingId: car.id, couponText: '3', driverName: 'Abebe', couponPhoto: photo);
    final t = s.totalsForDay(scope: MoneyScope.cashier);
    expect(t.cash, 0);
    expect(t.digital, 0);
    expect(t.creditSales, 400);
    expect(t.creditCars, 1);
    expect(t.carWashRevenue, 400, reason: 'counted as a sale on the day it is washed');
    expect(t.vat, 0, reason: 'no money went into Brighten yet');
    expect(s.cashierTodayRevenueETB, 400, reason: 'cash + digital + on account');
  });

  test('washers earn on a credit car the day it is washed', () async {
    final s = await newState();
    final c = await addInstitution(s);
    final w = s.availableWashers.first;
    s.switchRole(UserRole.admin);
    s.setSuperAdminStatus(true);
    await s.updateStaffSalary(staffId: w.id, baseSalary: w.baseSalaryMonthlyETB, commissionRate: 0.25);
    s.setSuperAdminStatus(false);
    s.switchRole(UserRole.cashier);
    final b = await s.registerCreditWash(
      customerId: c.id,
      licensePlate: 'AA-5',
      carType: CarType.automobile,
      serviceIds: [s.activeServiceItems.first.id],
      washers: [w],
    );
    await s.updateWashStatus(b.id, WashStatus.completed);
    await s.settleCreditWash(bookingId: b.id, couponText: '9', driverName: 'Abebe', couponPhoto: photo);
    final settled = s.bookings.firstWhere((x) => x.id == b.id);
    expect(s.teamDividendsFor([settled])[w.id]!.commissionETB, closeTo(100, 0.01));
  });

  test('the Admin and the Accountant record payments; the balance goes down; desks can not', () async {
    final s = await newState();
    final c = await addInstitution(s);
    final car = await washedCreditCar(s, c);
    await s.settleCreditWash(bookingId: car.id, couponText: '4', driverName: 'Abebe', couponPhoto: photo);
    await expectLater(
      s.recordCreditPayment(customerId: c.id, amount: 100, paidAt: DateTime.now(), account: 'brighten'),
      throwsStateError,
    );
    s.switchRole(UserRole.accountant);
    await s.loadCreditData();
    expect(s.creditBalanceOf(c.id).balance, 400);
    await s.recordCreditPayment(customerId: c.id, amount: 250, paidAt: DateTime.now(), account: 'brighten', reference: 'FT123');
    expect(s.creditBalanceOf(c.id).balance, 150);
    s.switchRole(UserRole.admin);
    await s.loadCreditData();
    expect(s.creditBalanceOf(c.id).paid, 250);
    final (washes, pays) = await s.creditStatement(
        c.id, DateTime.now().subtract(const Duration(days: 1)), DateTime.now().add(const Duration(days: 1)));
    expect(washes.single.couponNo, 4);
    expect(pays.single.amount, 250);
  });

  test('the Credit car wash screen data: every institution, washes and payments of the period', () async {
    final s = await newState();
    final c = await addInstitution(s);
    final car = await washedCreditCar(s, c);
    await s.settleCreditWash(bookingId: car.id, couponText: '21', driverName: 'Abebe', couponPhoto: photo);
    s.switchRole(UserRole.admin);
    await s.recordCreditPayment(customerId: c.id, amount: 100, paidAt: DateTime.now(), account: 'owner');
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final (washes, pays) = await s.creditActivity(today, today.add(const Duration(days: 1)));
    expect(washes.single.plate, 'AA-1-11111');
    expect(washes.single.amount, 400);
    expect(pays.single.amount, 100);
    final (none, _) = await s.creditActivity(today.subtract(const Duration(days: 3)), today);
    expect(none, isEmpty, reason: 'nothing before today');
  });

  test('a credit car on account can not get a method fix or a refund', () async {
    final s = await newState();
    final c = await addInstitution(s);
    final car = await washedCreditCar(s, c);
    await s.settleCreditWash(bookingId: car.id, couponText: '5', driverName: 'Abebe', couponPhoto: photo);
    expect(s.paymentMethodFixCandidates().map((b) => b.id), isNot(contains(car.id)));
    s.switchRole(UserRole.admin);
    expect(s.refundCandidates().map((b) => b.id), isNot(contains(car.id)));
  });

  test('the credit details are kept when the car is saved and read back', () {
    final tag = SupabaseWashRepositoryImpl.encodeDeliveryLocationWithMeta(
      baseText: null,
      isOnlineBooking: false,
      isPostponed: false,
      creditCustomerId: 'CRC-1',
      creditCustomerName: 'Bishoftu Town Office',
    );
    expect(tag, contains('"crId":"CRC-1"'));
    final settled = SupabaseWashRepositoryImpl.encodeDeliveryLocationWithMeta(
      baseText: null,
      isOnlineBooking: false,
      isPostponed: false,
      paidAt: DateTime(2027, 1, 2, 10),
      creditCustomerId: 'CRC-1',
      onAccount: true,
      couponNo: '0007',
      driverName: 'Abebe',
    );
    expect(settled, contains('"onAcct":true'));
    expect(settled, contains('"coupon":"0007"'));
  });

  test('a credit car on account shows as "On account • Coupon", never as cash', () async {
    final s = await newState();
    final c = await addInstitution(s);
    final car = await washedCreditCar(s, c);
    await s.settleCreditWash(bookingId: car.id, couponText: '8', driverName: 'Abebe', couponPhoto: photo);
    final p = s.bookings.firstWhere((b) => b.id == car.id).payment;
    expect(p.methodLabelEn, 'ON ACCOUNT (COUPON 0008)');
    expect(p.localizedMethodName('EN'), contains('0008'));
    expect(p.localizedMethodName('EN'), isNot(contains(PaymentMethod.cash.localizedName('EN'))));
    // A normal cash car keeps its usual name.
    expect(const PaymentInfo(isPaid: true, amount: 300).localizedMethodName('EN'), PaymentMethod.cash.localizedName('EN'));
  });

  test('institution rules: plates compared loosely, coupon books, totals', () {
    final c = CreditCustomer(
      id: 'C',
      name: 'C',
      plates: const ['ET 3-B98124'],
      couponRanges: const [CreditCouponRange(1, 100), CreditCouponRange(201, 250)],
      prices: const {
        'a': {CarType.automobile: 300},
        'b': {CarType.automobile: 150},
      },
      createdAt: DateTime(2027),
    );
    expect(c.allowsPlate('et3b98124'), isTrue);
    expect(c.allowsPlate('ET3B98125'), isFalse);
    expect(c.couponInRange(150), isFalse);
    expect(c.couponInRange(201), isTrue);
    expect(c.totalFor(['a', 'b'], CarType.automobile), 450);
    expect(c.totalFor(['a'], CarType.truck), isNull);
    final back = CreditCustomer.fromDbRow({...c.toDbRow(), 'created_at': '2027-01-01T00:00:00Z'});
    expect(back.priceFor('a', CarType.automobile), 300);
    expect(back.couponRanges.length, 2);
    expect(PaymentMethod.cash.isDigital, isFalse);
  });
}
