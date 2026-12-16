import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/admin/domain/models/missed_car_request.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_member.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/service_type.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  group('Missed cars (washed and paid, never registered)', () {
    late AppStateNotifier state;
    late StaffMember a, b;

    setUp(() async {
      state = AppStateNotifier(repository: WashRepositoryImpl());
      await state.loadData();
      a = state.availableWashers[0];
      b = state.availableWashers[1];
    });

    Future<MissedCarRequest> report({
      required DateTime washedAt,
      String receivedBy = MissedCarRequest.toCashier,
      PaymentMethod method = PaymentMethod.cash,
      String plate = 'MC-10001',
    }) =>
        state.reportMissedCar(
          plate: plate,
          isCarpet: false,
          package: state.packages.first,
          carType: CarType.automobile,
          price: 1000,
          washedAt: washedAt,
          method: method,
          receivedBy: receivedBy,
          washerIds: [a.id, b.id],
          reason: 'Forgot to register',
        );

    test('A desk report waits for the Admin and counts nothing until approved', () async {
      state.switchRole(UserRole.cashier);
      final poolBefore = state.shiftCommissionPoolTodayETB;
      final r = await report(washedAt: DateTime.now().subtract(const Duration(minutes: 30)));
      expect(r.status, MissedCarRequest.pending);
      expect(state.pendingMissedCars.length, 1);
      expect(state.bookings.any((x) => x.licensePlate == 'MC-10001'), isFalse);
      expect(state.shiftCommissionPoolTodayETB, poolBefore);

      state.switchRole(UserRole.admin);
      state.setSuperAdminStatus(true); // Admin decisions are the Super Admin's
      final decided = await state.approveMissedCar(r.id, note: 'Seen on CCTV');
      expect(decided.status, MissedCarRequest.approved);
      expect(state.pendingMissedCars, isEmpty);

      final car = state.bookings.firstWhere((x) => x.licensePlate == 'MC-10001');
      expect(car.payment.isPaid, isTrue);
      expect(car.payment.collectedByRole, 'cashier');
      expect(car.crewWasherIds!.toSet(), {a.id, b.id});
      expect(car.lateCommissionDay, isNull); // washed today: today's normal pool

      state.switchRole(UserRole.cashier);
      expect(state.shiftCommissionPoolTodayETB, closeTo(poolBefore + 127.5, 0.01));
      final div = state.washerDividendsThisShift;
      expect(div[a.id]!.earnedETB, greaterThanOrEqualTo(63.75 - 0.01));
    });

    test('Desks can report any earlier day; it counts on that day, commission paid today', () async {
      state.switchRole(UserRole.cashier);
      final poolBefore = state.shiftCommissionPoolTodayETB;
      final aBefore = state.washerDividendsThisShift[a.id]?.earnedETB ?? 0.0;
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      await expectLater(
        report(washedAt: DateTime.now().add(const Duration(hours: 2)), plate: 'MC-FUTURE'),
        throwsA(isA<StateError>()),
      );

      final pendingReport = await report(washedAt: yesterday, plate: 'MC-20002');
      expect(pendingReport.status, MissedCarRequest.pending); // desk reports wait for the Admin

      state.switchRole(UserRole.admin);
      state.setSuperAdminStatus(true); // Admin decisions are the Super Admin's
      final r = await state.approveMissedCar(pendingReport.id);
      expect(r.status, MissedCarRequest.approved);

      final car = state.bookings.firstWhere((x) => x.licensePlate == 'MC-20002');
      // Money counts on the day it was washed ...
      final moment = FinancialTotalsService.revenueMoment(car);
      expect(moment.day, yesterday.day);
      expect(car.lateCommissionDay, isNotNull);

      // ... and the commission goes into the Cashier's payout today.
      state.switchRole(UserRole.cashier);
      expect(state.shiftCommissionPoolTodayETB, closeTo(poolBefore + 127.5, 0.01));
      expect(state.washerDividendsThisShift[a.id]!.earnedETB, closeTo(aBefore + 63.75, 0.01));
      state.markDailyCommissionDisbursed();
      expect(state.requiresDailyCommissionDisbursementBeforeClosing, isFalse);
    });

    test('Paid into the Admin bank: the reporting desk pays the commission', () async {
      state.switchRole(UserRole.manager);
      final poolBefore = state.shiftCommissionPoolTodayETB;
      final r = await report(
        washedAt: DateTime.now(),
        receivedBy: MissedCarRequest.toAdminBank,
        method: PaymentMethod.telebirr,
        plate: 'MC-30003',
      );
      expect(r.collectingRole, 'manager');
      state.switchRole(UserRole.admin);
      state.setSuperAdminStatus(true); // Admin decisions are the Super Admin's
      await state.approveMissedCar(r.id);
      state.switchRole(UserRole.manager);
      expect(state.shiftCommissionPoolTodayETB, closeTo(poolBefore + 127.5, 0.01));
    });

    test('A rejected report counts nothing', () async {
      state.switchRole(UserRole.cashier);
      final r = await report(washedAt: DateTime.now(), plate: 'MC-40004');
      state.switchRole(UserRole.admin);
      state.setSuperAdminStatus(true); // Admin decisions are the Super Admin's
      await state.rejectMissedCar(r.id, note: 'Not on CCTV');
      expect(state.missedCarRequests.first.status, MissedCarRequest.rejected);
      expect(state.bookings.any((x) => x.licensePlate == 'MC-40004'), isFalse);
    });

    test('Custom services and delivery mode carry onto the approved booking', () async {
      state.switchRole(UserRole.cashier);
      final r = await state.reportMissedCar(
        plate: 'MC-50005',
        isCarpet: false,
        package: state.packages.first,
        carType: CarType.minibus,
        price: 1500,
        washedAt: DateTime.now(),
        method: PaymentMethod.cash,
        receivedBy: MissedCarRequest.toCashier,
        washerIds: [a.id],
        reason: 'Forgot to register',
        serviceType: ServiceType.atHomeMobile,
        selectedServices: ['Body Wash', 'Tire Clean'],
      );
      expect(r.selectedServices, ['Body Wash', 'Tire Clean']);
      expect(MissedCarRequest.fromJson(r.toJson())!.selectedServices, ['Body Wash', 'Tire Clean']);
      state.switchRole(UserRole.admin);
      state.setSuperAdminStatus(true); // Admin decisions are the Super Admin's
      await state.approveMissedCar(r.id);
      final car = state.bookings.firstWhere((x) => x.licensePlate == 'MC-50005');
      expect(car.carType, CarType.minibus);
      expect(car.serviceType, ServiceType.atHomeMobile);
      expect(car.selectedServices, ['Body Wash', 'Tire Clean']);
      expect(car.payment.amount, 1500);
    });

    test('A missed carpet keeps its type and size', () async {
      state.switchRole(UserRole.cashier);
      final r = await state.reportMissedCar(
        plate: 'CPT-6006',
        isCarpet: true,
        package: state.packages.first,
        carType: CarType.automobile,
        price: 900,
        washedAt: DateTime.now(),
        method: PaymentMethod.cash,
        receivedBy: MissedCarRequest.toCashier,
        washerIds: [a.id, b.id],
        reason: 'Forgot to register',
        carpetType: 'type_b',
        carpetAreaSqMeters: 6.0,
        carpetDimensions: '3.0m x 2.0m',
        selectedServices: ['ignored for carpets'],
      );
      final back = MissedCarRequest.fromJson(r.toJson())!;
      expect(back.carpetType, 'type_b');
      expect(back.carpetAreaSqMeters, 6.0);
      expect(back.selectedServices, isNull);
      state.switchRole(UserRole.admin);
      state.setSuperAdminStatus(true); // Admin decisions are the Super Admin's
      await state.approveMissedCar(r.id);
      final carpet = state.bookings.firstWhere((x) => x.licensePlate == 'CPT-6006');
      expect(carpet.isCarpet, isTrue);
      expect(carpet.carpetType, 'type_b');
      expect(carpet.carpetAreaSqMeters, 6.0);
      expect(carpet.carpetDimensions, '3.0m x 2.0m');
    });
  });
}
