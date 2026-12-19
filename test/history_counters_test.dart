import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/core/utils/station_time.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/widgets/history_service_counters.dart';

/// Wash history: a counter per service (cars, carpets, showers, shop) and the total for
/// the picked period, with "My desk only" on the desks.
void main() {
  setUp(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  Future<AppStateNotifier> dayWithSales() async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    s.switchRole(UserRole.cashier);
    final w = s.availableWashers.first;
    final b = await s.registerWalkIn(
      licensePlate: 'HIS-1', customerPhone: '0911000080', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 400, assignedWasherIds: [w.id],
    );
    await s.processPayment(bookingId: b.id, method: PaymentMethod.cash, amount: 400);
    await s.recordShowerEntry(userCount: 3, paymentMethod: PaymentMethod.cash, cashierName: 'Cashier');
    s.switchRole(UserRole.manager);
    await s.recordShowerEntry(userCount: 2, paymentMethod: PaymentMethod.cash, cashierName: 'Manager');
    return s;
  }

  testWidgets('counters show every service for the station; My desk only keeps the desk\'s own', (tester) async {
    final s = await dayWithSales();
    bool deskOnly = false;
    Widget build() => MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (ctx, set) => HistoryServiceCounters(
                state: s,
                inPeriod: StationTime.isToday,
                myDeskOnly: deskOnly,
                onMyDeskOnly: (v) => set(() => deskOnly = v),
              ),
            ),
          ),
        );
    // Signed in as the Manager.
    await tester.pumpWidget(build());
    String count(String k) => (tester.widget(find.byKey(ValueKey('history_count_${k}_n'))) as Text).data!;
    expect(count('cars'), '1');
    expect(count('showers'), '5');

    await tester.tap(find.byKey(const ValueKey('history_my_desk_only')));
    await tester.pumpAndSettle();
    expect(count('showers'), '2'); // the Manager's own
    expect(count('cars'), '0'); // the car was the Cashier's

    // The shower list opens with the desk's entries.
    await tester.tap(find.byKey(const ValueKey('history_count_showers')));
    await tester.pumpAndSettle();
    expect(find.textContaining('×2'), findsOneWidget);
  });

  test('a fetched history range stays through live updates', () async {
    final s = await dayWithSales();
    final day = DateTime.now();
    await s.fetchHistoryRange(DateTime(day.year, day.month, day.day), DateTime(day.year, day.month, day.day, 23, 59, 59));
    final before = s.bookings.length;
    await s.syncStationState(force: true);
    expect(s.bookings.length, greaterThanOrEqualTo(before));
    expect(s.showerRecordsIn(StationTime.isToday).fold<int>(0, (a, r) => a + r.userCount), 5);
  });
}
