import 'package:flutter/material.dart';
import 'helpers/retail_desk_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/admin/presentation/widgets/admin_glance_widgets.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/bay_station.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/service_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_booking.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_dispatcher.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_package.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// Bays are busy only while washing (drying frees them), the customer wait counts
/// two bays side by side, and each desk lists its own money for today.
void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  const pkg = WashPackage(
    id: 'pkg-35',
    name: 'Standard',
    description: 'Standard wash',
    durationMinutes: 35,
    pricingByCarType: {CarType.automobile: 300},
    features: [],
  );
  final now = DateTime(2026, 12, 10, 12, 0);

  WashBooking car(String id, WashStatus status, {DateTime? started, int createdMinAgo = 0}) => WashBooking(
        id: id,
        customerName: id,
        customerPhone: '0911000000',
        serviceType: ServiceType.walkInStation,
        carType: CarType.automobile,
        licensePlate: id,
        package: pkg,
        status: status,
        payment: const PaymentInfo(amount: 300),
        createdAt: now.subtract(Duration(minutes: createdMinAgo)),
        washStartedAt: started,
      );

  group('Customer waiting time (two bays side by side)', () {
    int wait(List<WashBooking> q) =>
        WashDispatcher.estimateStationWaitMinutes(availableBaysCount: 0, queue: q, now: now);

    test('one car washing leaves the other bay free', () {
      expect(wait([car('A', WashStatus.washing, started: now)]), 0);
    });

    test('two cars washing: about one wash', () {
      expect(wait([car('A', WashStatus.washing, started: now), car('B', WashStatus.washing, started: now)]), 35);
    });

    test('three cars ahead: still about one wash (4th car takes the 2nd bay)', () {
      expect(
        wait([
          car('A', WashStatus.washing, started: now),
          car('B', WashStatus.washing, started: now),
          car('C', WashStatus.pending),
        ]),
        35,
      );
    });

    test('four cars ahead: about two washes', () {
      expect(
        wait([
          car('A', WashStatus.washing, started: now),
          car('B', WashStatus.washing, started: now),
          car('C', WashStatus.pending),
          car('D', WashStatus.pending),
        ]),
        70,
      );
    });

    test('remaining time counts from the wash start, not the booking time', () {
      final started = now.subtract(const Duration(minutes: 20));
      expect(
        wait([
          car('A', WashStatus.washing, started: started, createdMinAgo: 60),
          car('B', WashStatus.washing, started: started, createdMinAgo: 60),
        ]),
        15,
      );
    });

    test('drying cars are out of the bays and do not add waiting time', () {
      expect(WashDispatcher.occupiesWashBay(WashStatus.drying), isFalse);
      expect(WashDispatcher.needsWashBay(WashStatus.drying), isFalse);
      expect(
        wait([
          car('A', WashStatus.drying, started: now),
          car('B', WashStatus.drying, started: now),
        ]),
        0,
      );
    });
  });

  Future<AppStateNotifier> newState() async {
    final state = AppStateNotifier(repository: WashRepositoryImpl());
    await state.loadData();
    state.switchRole(UserRole.cashier);
    return state;
  }

  test('a bay is busy while washing and available once the car is drying', () async {
    final state = await newState();
    final b = await state.registerWalkIn(
      licensePlate: 'BAY-1',
      customerPhone: '0911000000',
      carType: CarType.automobile,
      package: state.packages.first,
      paymentMethod: PaymentMethod.cash,
      assignedBay: BayType.bay1,
    );
    StationBay bay1() => state.bays.firstWhere((x) => x.type == BayType.bay1);

    await state.updateWashStatus(b.id, WashStatus.washing);
    expect(bay1().isOccupied, isTrue);
    expect(bay1().activeLicensePlate, 'BAY-1');

    await state.updateWashStatus(b.id, WashStatus.drying);
    expect(bay1().isVacant, isTrue);
    expect(state.customerQueueAhead.any((x) => x.id == b.id), isFalse);
  });

  test('each desk lists only its own payments, cash and digital', () async {
    final state = await newState();
    await state.registerWalkIn(
      licensePlate: 'CASH-1',
      customerPhone: '0911000000',
      carType: CarType.automobile,
      package: state.packages.first,
      paymentMethod: PaymentMethod.cash,
      markPaid: true,
      customTotalPrice: 2500,
    );
    await state.registerWalkIn(
      licensePlate: 'TELE-1',
      customerPhone: '0911000000',
      carType: CarType.automobile,
      package: state.packages.first,
      paymentMethod: PaymentMethod.telebirr,
      markPaid: true,
      customTotalPrice: 300,
    );

    final rows = state.deskMoneyRows(manager: false);
    final cash = rows.where((r) => r.title == 'CASH-1').single;
    expect(cash.isCash, isTrue);
    expect(cash.amount, 2500);
    final digital = rows.where((r) => r.title == 'TELE-1').single;
    expect(digital.isCash, isFalse);
    expect(digital.method, PaymentMethod.telebirr);
    expect(digital.amount, 300);

    expect(state.deskMoneyRows(manager: true).any((r) => r.title == 'CASH-1' || r.title == 'TELE-1'), isFalse);
  });

  testWidgets('Admin/Accountant card shows each desk and the station total', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: GlanceByDeskCard(
          title: 'Collected by desk',
          headers: ['Collected by', 'Revenue', 'Cash', 'Digital', 'Cars', 'Carpets', 'Showers', 'Retail'],
          totalLabel: 'Station total',
          rows: [
            GlanceDeskRow(label: 'Cashier', revenue: 9905, cash: 4100, digital: 5805, cars: 6, carpets: 1, showerUsers: 11, retailItems: 3),
            GlanceDeskRow(label: 'Manager', revenue: 2150, cash: 1300, digital: 850, cars: 2, carpets: 2, showerUsers: 5, retailItems: 1),
          ],
        ),
      ),
    ));
    expect(find.text('Cashier'), findsOneWidget);
    expect(find.text('Manager'), findsOneWidget);
    expect(find.text('Station total'), findsOneWidget);
    expect(find.text('8'), findsOneWidget); // cars 6 + 2
    expect(find.text('16'), findsOneWidget); // shower users 11 + 5
    expect(find.text('4'), findsOneWidget); // retail 3 + 1
    expect(tester.takeException(), isNull);
  });

  test('desk lists: each desk sees only its own retail sales today', () async {
    final state = await newState();
    final item = state.retailItems.firstWhere((i) => i.id == 'RTL-002');
    await stockDesk(state, item.id, 1);
    await state.recordRetailSale(item: item, quantity: 1, paymentMethod: PaymentMethod.cash, cashierName: 'Chaltu');
    expect(state.myDeskRetailSalesToday.length, 1);
    expect(state.myDeskTodayTotals.retailItems, 1);

    state.switchRole(UserRole.manager);
    expect(state.myDeskRetailSalesToday, isEmpty);
    expect(state.myDeskTodayTotals.retailItems, 0);
  });
}
