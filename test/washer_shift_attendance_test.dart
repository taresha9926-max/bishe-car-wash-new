import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_member.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/bay_station.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_booking.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  group('Washer crew per car (Start Wash) and several assigned washers', () {
    late AppStateNotifier state;
    late List<StaffMember> washers;
    late StaffMember a, b, c;

    setUp(() async {
      state = AppStateNotifier(repository: WashRepositoryImpl());
      await state.loadData();
      state.switchRole(UserRole.cashier);
      washers = state.availableWashers;
      expect(washers.length, greaterThanOrEqualTo(3));
      a = washers[0];
      b = washers[1];
      c = washers[2];
      // Only A, B and C are at work.
      for (final w in washers) {
        state.setWasherAttendance(w.id, w.id == a.id || w.id == b.id || w.id == c.id);
      }
    });

    double rateOf(StaffMember w) => w.commissionRate > 0 ? w.commissionRate : 1.0 / washers.length;

    Future<WashBooking> register(String plate, double price, {List<StaffMember>? assigned}) =>
        state.registerWalkIn(
          customerName: 'Driver $plate',
          licensePlate: plate,
          customerPhone: '0911000000',
          carType: CarType.automobile,
          package: state.packages.first,
          paymentMethod: PaymentMethod.cash,
          customTotalPrice: price,
          assignedWasherId: assigned?.first.id,
          assignedWasherName: assigned?.map((w) => w.name).join(', '),
          assignedWasherIds: assigned?.map((w) => w.id).toList(),
        );

    Future<void> finishAndPay(WashBooking bk, double price, {double tip = 0}) async {
      await state.updateWashStatus(bk.id, WashStatus.completed);
      await state.processPayment(bookingId: bk.id, method: PaymentMethod.cash, amount: price, tipAmount: tip);
    }

    WashBooking byId(String id) => state.bookings.firstWhere((x) => x.id == id);

    test('Each car is shared by the washers present at its Start Wash', () async {
      final car1 = await register('CR-10001', 1000);
      await state.updateWashStatus(car1.id, WashStatus.washing); // Start Wash: A, B, C
      expect(byId(car1.id).crewWasherIds!.toSet(), {a.id, b.id, c.id});

      state.setWasherAttendance(c.id, false); // C leaves after car 1 started

      final car2 = await register('CR-10002', 1000);
      await state.updateWashStatus(car2.id, WashStatus.washing); // Start Wash: A, B
      expect(byId(car2.id).crewWasherIds!.toSet(), {a.id, b.id});
      // Car 1 keeps its crew.
      expect(byId(car1.id).crewWasherIds!.toSet(), {a.id, b.id, c.id});

      await finishAndPay(byId(car1.id), 1000);
      await finishAndPay(byId(car2.id), 1000);

      const perCar = 127.5; // 1000 x 85% (after VAT) x 15%
      final w3 = rateOf(a) + rateOf(b) + rateOf(c);
      final w2 = rateOf(a) + rateOf(b);
      final div = state.washerDividendsThisShift;
      expect(div[a.id]!.earnedETB, closeTo(perCar * rateOf(a) / w3 + perCar * rateOf(a) / w2, 0.01));
      expect(div[b.id]!.earnedETB, closeTo(perCar * rateOf(b) / w3 + perCar * rateOf(b) / w2, 0.01));
      expect(div[c.id]!.earnedETB, closeTo(perCar * rateOf(c) / w3, 0.01)); // car 1 only
      for (final w in washers.skip(3)) {
        expect(div[w.id]?.earnedETB ?? 0.0, 0.0);
      }
      final total = div.values.fold<double>(0.0, (s, d) => s + d.earnedETB);
      expect(total, closeTo(state.shiftCommissionPoolTodayETB, 0.01));

      // Admin / Accountant matrix: C left after car 1 but still shows what he earned today.
      final today = DateTime.now();
      expect(state.isWasherPresentOnDate(c.id, today), isTrue);
      expect(state.getWasherCommissionForDate(c.id, today), closeTo(perCar * rateOf(c) / w3, 0.01));
      // Crew log lists both cars with who shared each.
      final log = state.todayCrewLog;
      expect(log.map((x) => x.id).toSet(), {car1.id, car2.id});
      expect(state.washerNamesFor(state.washCrewOf(byId(car2.id))).contains(c.name), isFalse);

      // Paying out credits each washer exactly that.
      state.markDailyCommissionDisbursed();
      final now = DateTime.now();
      expect(state.getWasherAttendanceForDate(c.id, now)!.commissionEarnedETB,
          closeTo(perCar * rateOf(c) / w3, 0.01));
    });

    test('Carpets are VAT exempt: commission on the full price', () async {
      final carpet = await state.registerWalkIn(
        customerName: 'Carpet client',
        licensePlate: 'CPT-TEST',
        customerPhone: '0911000000',
        carType: CarType.automobile,
        package: state.packages.first,
        paymentMethod: PaymentMethod.cash,
        isCarpet: true,
        carpetType: 'type_a',
        customTotalPrice: 1000,
      );
      await state.updateWashStatus(carpet.id, WashStatus.washing);
      await finishAndPay(byId(carpet.id), 1000);
      expect(state.bookingCommissionETB(byId(carpet.id)), closeTo(150.0, 0.01)); // 1000 x 15%
      final total = state.washerDividendsThisShift.values.fold<double>(0.0, (s, d) => s + d.earnedETB);
      expect(total, closeTo(150.0, 0.01));
    });

    test('A tip is shared equally by the washers assigned to the car', () async {
      final car = await register('CR-20001', 1000, assigned: [a, b]);
      expect(byId(car.id).assignedWasherIdList, [a.id, b.id]);
      await state.updateWashStatus(car.id, WashStatus.washing);
      await finishAndPay(byId(car.id), 1000, tip: 100);

      expect(state.getTodayDirectTipsForWasher(a.id), closeTo(50.0, 0.01));
      expect(state.getTodayDirectTipsForWasher(b.id), closeTo(50.0, 0.01));
      expect(state.getTodayDirectTipsForWasher(c.id), 0.0);

      const perCar = 127.5;
      final w3 = rateOf(a) + rateOf(b) + rateOf(c);
      final div = state.washerDividendsThisShift;
      expect(div[a.id]!.earnedETB, closeTo(perCar * rateOf(a) / w3 + 50, 0.01));
      expect(div[b.id]!.earnedETB, closeTo(perCar * rateOf(b) / w3 + 50, 0.01));
      expect(div[c.id]!.earnedETB, closeTo(perCar * rateOf(c) / w3, 0.01));
    });

    test('Assign Bay: several washers can be ticked; the crew is recorded when the wash starts', () async {
      final car = await register('CR-30001', 800);
      await state.assignBayAndWasher(bookingId: car.id, bay: BayType.bay1, washers: [b, c]);
      if (byId(car.id).status != WashStatus.washing) {
        await state.updateWashStatus(car.id, WashStatus.washing); // Start Wash
      }
      final saved = byId(car.id);
      expect(saved.status, WashStatus.washing);
      expect(saved.assignedWasherIdList, [b.id, c.id]);
      expect(saved.assignedWasherName, '${b.name}, ${c.name}');
      expect(saved.crewWasherIds!.toSet(), {a.id, b.id, c.id});
    });

    test('A car paid without Start Wash is shared by the washers present at payment', () async {
      final car = await register('CR-40001', 1000);
      state.setWasherAttendance(c.id, false);
      await finishAndPay(car, 1000);
      expect(byId(car.id).crewWasherIds!.toSet(), {a.id, b.id});
      state.setWasherAttendance(c.id, true); // C comes back later: no share of that car
      expect(state.washerDividendsThisShift[c.id]?.earnedETB ?? 0.0, 0.0);
    });
  });

  test('Attendance marked on one desk is seen on another device', () async {
    final repo = WashRepositoryImpl();
    final desk1 = AppStateNotifier(repository: repo);
    await desk1.loadData();
    desk1.switchRole(UserRole.cashier);
    final washer = desk1.availableWashers.first;
    desk1.setWasherAttendance(washer.id, false);
    await Future<void>.delayed(Duration.zero);

    // A second staff device (signed in as the Manager) opens the app.
    final desk2 = AppStateNotifier(repository: repo);
    desk2.switchRole(UserRole.manager);
    await desk2.loadData();
    expect(desk2.isWasherPresentToday(washer.id), isFalse);
    expect(desk2.presentWashersToday.any((w) => w.id == washer.id), isFalse);
  });
}
