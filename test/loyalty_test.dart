import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/features/admin/presentation/widgets/loyalty_report_card.dart';
import 'package:bishe_car_wash/features/customer/presentation/widgets/customer_loyalty_card.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/loyalty.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// Loyalty levels (owner's rules, 24 Dec 2026): Silver / Gold / Platinum at a number of washes OR
/// money paid, whichever first; one level lower for every full 3 weeks away, charged on the return
/// visit; after a drop the car earns the higher levels again; discount on the price paid.
void main() {
  setUp(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  const rules = LoyaltyRules(enabled: true); // 10/20/21 washes, 5000/7500/10000 ETB, 10/15/20 %
  final day0 = DateTime(2027, 1, 1, 10);
  List<LoyaltyVisit> weekly(int n, {double amount = 300, int everyDays = 7}) =>
      [for (var i = 0; i < n; i++) LoyaltyVisit(day0.add(Duration(days: i * everyDays)), amount)];
  DateTime after(List<LoyaltyVisit> v, int days) => v.last.at.add(Duration(days: days));

  group('engine', () {
    test('a new car has no level and no discount', () {
      final s = LoyaltyStatus.compute(rules, const [], asOf: day0);
      expect(s.level, LoyaltyLevel.none);
      expect(s.percent, 0);
      expect(s.washesToNext, 10);
      expect(s.moneyToNext, 5000);
    });

    test('Silver after 10 washes; the 11th wash gets 10%', () {
      final v = weekly(10);
      final s = LoyaltyStatus.compute(rules, v, asOf: after(v, 7));
      expect(s.level, LoyaltyLevel.silver);
      expect(s.percent, 10);
      expect(s.discounted(1000), 900);
      expect(s.washesToNext, 10); // 20 for Gold
    });

    test('money first: 5000 ETB in 4 washes is Silver', () {
      final v = weekly(4, amount: 1250);
      expect(LoyaltyStatus.compute(rules, v, asOf: after(v, 3)).level, LoyaltyLevel.silver);
    });

    test('Gold at 20 washes, Platinum at 21', () {
      final v20 = weekly(20);
      expect(LoyaltyStatus.compute(rules, v20, asOf: after(v20, 7)).level, LoyaltyLevel.gold);
      final v21 = weekly(21);
      final p = LoyaltyStatus.compute(rules, v21, asOf: after(v21, 7));
      expect(p.level, LoyaltyLevel.platinum);
      expect(p.nextLevel, isNull);
      expect(p.percent, 20);
    });

    test('a Gold car away 4 weeks pays the Silver discount and must earn Gold again', () {
      final v = weekly(20);
      final s = LoyaltyStatus.compute(rules, v, asOf: after(v, 28));
      expect(s.dropped, isTrue);
      expect(s.levelBeforeDrop, LoyaltyLevel.gold);
      expect(s.level, LoyaltyLevel.silver);
      expect(s.percent, 10);
      // Starts again from Silver's threshold: 10 more washes (or 2,500 ETB) to Gold.
      expect(s.washes, 10);
      expect(s.money, 5000);
      expect(s.washesToNext, 10);
      expect(s.moneyToNext, 2500);
    });

    test('one level lower for every full 3 weeks away', () {
      final v = weekly(21); // Platinum
      expect(LoyaltyStatus.compute(rules, v, asOf: after(v, 20)).level, LoyaltyLevel.platinum);
      expect(LoyaltyStatus.compute(rules, v, asOf: after(v, 21)).level, LoyaltyLevel.gold);
      expect(LoyaltyStatus.compute(rules, v, asOf: after(v, 49)).level, LoyaltyLevel.silver);
      final gone = LoyaltyStatus.compute(rules, v, asOf: after(v, 70));
      expect(gone.level, LoyaltyLevel.none);
      expect(gone.washes, 0);
      expect(gone.percent, 0);
    });

    test('a Silver car away 3 weeks starts from zero; the late visit counts as wash 1', () {
      final v = weekly(10);
      final late = LoyaltyVisit(after(v, 25), 300);
      final s = LoyaltyStatus.compute(rules, [...v, late], asOf: late.at.add(const Duration(days: 2)));
      expect(s.level, LoyaltyLevel.none);
      expect(s.washes, 1);
    });

    test('the paying visit tells the new level (for the SMS)', () {
      final v = weekly(9);
      final s = LoyaltyStatus.compute(rules, v, asOf: after(v, 7));
      expect(s.level, LoyaltyLevel.none);
      expect(s.afterPaying(300), LoyaltyLevel.silver);
      expect(s.keepUntil, isNull);
    });

    test('programme off: no discount', () {
      final v = weekly(15);
      final s = LoyaltyStatus.compute(const LoyaltyRules(), v, asOf: after(v, 1));
      expect(s.percent, 0);
      expect(s.discounted(1000), 1000);
    });
  });

  group('rules', () {
    test('saved and read back; bad numbers refused', () {
      final r = LoyaltyRules.fromJson(rules.copyWith(percent: [5, 10, 12], keepDays: 28).toJson());
      expect(r.enabled, isTrue);
      expect(r.percent, [5, 10, 12]);
      expect(r.keepDays, 28);
      expect(LoyaltyRules.fromJson(null).enabled, isFalse);
      expect(rules.copyWith(washes: [10, 5, 21]).problem, 'loyaltyRuleOrder');
      expect(rules.copyWith(percent: [10, 15, 95]).problem, 'loyaltyRulePercent');
      expect(rules.copyWith(money: [0, 7500, 10000]).problem, 'loyaltyRulePositive');
      expect(rules.problem, isNull);
    });

    test('the booking keeps the loyalty details', () {
      final tag = SupabaseWashRepositoryImpl.encodeDeliveryLocationWithMeta(
        baseText: 'Gate',
        isOnlineBooking: false,
        isPostponed: false,
        loyaltyLevel: 'gold',
        loyaltyPercent: 15,
        loyaltyBase: 1000,
        loyaltyWashes: 20,
        loyaltyMoney: 6000,
      );
      final meta = SupabaseWashRepositoryImpl.decodeBookingMeta(tag);
      expect(meta['loyLvl'], 'gold');
      expect(meta['loyPct'], 15);
      expect(meta['loyBase'], 1000);
      expect(meta['loyW'], 20);
    });
  });

  group('desk', () {
    Future<AppStateNotifier> newState({bool enabled = true}) async {
      final s = AppStateNotifier(repository: WashRepositoryImpl());
      await s.loadData();
      s.switchRole(UserRole.admin);
      s.setSuperAdminStatus(true);
      await s.saveLoyaltyRules(LoyaltyRules(enabled: enabled, washes: const [3, 5, 6], money: const [100000, 200000, 300000]));
      s.switchRole(UserRole.cashier);
      return s;
    }

    Future<String> paidWash(AppStateNotifier s, String plate, {double? price}) async {
      final b = await s.registerWalkIn(
        licensePlate: plate,
        customerPhone: '0911000000',
        carType: CarType.automobile,
        package: s.packages.first,
        paymentMethod: PaymentMethod.cash,
        customTotalPrice: price,
      );
      await s.processPayment(bookingId: b.id, method: PaymentMethod.cash, amount: s.bookings.firstWhere((x) => x.id == b.id).totalPrice);
      return b.id;
    }

    test('only the Super Admin changes the rules', () async {
      final s = await newState();
      s.switchRole(UserRole.admin);
      s.setSuperAdminStatus(false);
      expect(() => s.saveLoyaltyRules(const LoyaltyRules(enabled: false)), throwsStateError);
    });

    test('Silver after 3 washes: level-up offered, then 10% off the negotiated price', () async {
      final s = await newState();
      await paidWash(s, 'LOY-101');
      await paidWash(s, 'LOY 101'); // same car, written differently
      final third = await paidWash(s, 'loy-101');
      expect(s.loyaltyLevelUp(third), LoyaltyLevel.silver);

      final b = await s.registerWalkIn(
        licensePlate: 'LOY-101',
        customerPhone: '0911000000',
        carType: CarType.automobile,
        package: s.packages.first,
        paymentMethod: PaymentMethod.cash,
        customTotalPrice: 800, // negotiated
      );
      expect(b.loyaltyLevel, 'silver');
      expect(b.loyaltyPercent, 10);
      expect(b.loyaltyBase, 800);
      expect(b.totalPrice, 720);
      expect(b.loyaltyDiscount, 80);
      expect(s.getLoyaltyLevelSmsText(b, LoyaltyLevel.silver), contains('LOY-101 is now SILVER'));
      expect(s.getLoyaltyLevelSmsText(b, LoyaltyLevel.silver), contains('every 3 weeks'));
    });

    testWidgets('report: discounts given; customer card: level and progress', (tester) async {
      final s = await tester.runAsync(() async {
        final st = await newState();
        for (var i = 0; i < 3; i++) {
          await paidWash(st, 'REP-7');
        }
        await paidWash(st, 'REP-7', price: 1000); // Silver: 10% off → 100 ETB discount
        return st;
      });
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(children: [
              LoyaltyReportCard(state: s!, inPeriod: (_) => true),
              LoyalCarsCard(state: s),
              CustomerLoyaltyCard(state: s, plate: 'REP-7'),
            ]),
          ),
        ),
      ));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
      expect(find.textContaining(CurrencyFormatter.format(100)), findsWidgets);
      expect(find.byKey(const ValueKey('loyal_car_REP-7')), findsOneWidget);
      expect(find.byKey(const ValueKey('customer_loyalty_card')), findsOneWidget);
      expect(find.textContaining(s.tr('loyaltyLevelSilver')), findsWidgets);
      // History badge: the 4th visit was charged as Silver.
      final fourth = s.bookings.where((b) => b.licensePlate == 'REP-7').reduce((a, b) => a.createdAt.isAfter(b.createdAt) ? a : b);
      expect(s.loyaltyLevelOf(fourth), LoyaltyLevel.silver);
    });

    test('a programme switched off gives no discount', () async {
      final s = await newState(enabled: false);
      for (var i = 0; i < 4; i++) {
        await paidWash(s, 'OFF-1');
      }
      final b = await s.registerWalkIn(
        licensePlate: 'OFF-1',
        customerPhone: '0911000000',
        carType: CarType.automobile,
        package: s.packages.first,
        paymentMethod: PaymentMethod.cash,
        customTotalPrice: 800,
      );
      expect(b.loyaltyLevel, isNull);
      expect(b.totalPrice, 800);
    });
  });
}
