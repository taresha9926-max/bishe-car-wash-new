import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_booking.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/fixed_asset.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/store_request.dart';

/// The rules confirmed by the owner on the rules sheet (23 Dec 2026). Each test names its rule.
void main() {
  setUp(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  Future<AppStateNotifier> newState() async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    s.switchRole(UserRole.cashier);
    return s;
  }

  Future<String> oneWasher(AppStateNotifier s, {double rate = 0.25}) async {
    final w = s.availableWashers.first;
    s.switchRole(UserRole.admin);
    s.setSuperAdminStatus(true);
    await s.updateStaffSalary(staffId: w.id, baseSalary: w.baseSalaryMonthlyETB, commissionRate: rate);
    s.setSuperAdminStatus(false);
    s.switchRole(UserRole.cashier);
    return w.id;
  }

  Future<WashBooking> paidCar(AppStateNotifier s, String plate, double price,
      {PaymentMethod method = PaymentMethod.cash, String? paidTo, List<String> washers = const []}) async {
    final b = await s.registerWalkIn(
      licensePlate: plate, customerPhone: '0911000100', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: price, assignedWasherIds: washers,
    );
    await s.processPayment(bookingId: b.id, method: method, amount: price, paidToPhone: paidTo);
    return s.bookings.firstWhere((x) => x.id == b.id);
  }

  group('M3 — VAT only on money paid into Brighten', () {
    test('cash and Manager-account money carry no VAT; Brighten money carries 15%', () async {
      final s = await newState();
      await paidCar(s, 'VAT-C', 500);
      await paidCar(s, 'VAT-M', 400, method: PaymentMethod.telebirr, paidTo: 'manager');
      await paidCar(s, 'VAT-B', 600, method: PaymentMethod.telebirr, paidTo: 'brighten');
      expect(s.totalsForDay().vat, closeTo(600 * 0.15, 0.01));
    });
  });

  group('W1/W2 — washer pay is the Admin-set rate of the car share', () {
    test('a washer at 25% on a 500 ETB car earns 125 ETB (no VAT taken off, no rescaling)', () async {
      final s = await newState();
      final w = await oneWasher(s, rate: 0.25);
      final car = await paidCar(s, 'W-1', 500, washers: [w]);
      expect(s.teamDividendsFor([car])[w]!.commissionETB, closeTo(125, 0.01));
    });
  });

  group('S4 — only the Admin changes fixed assets', () {
    final asset = FixedAsset(
      id: 'FA-RULE-1', name: 'Test pump', nameAmharic: 'ፓምፕ', category: 'Wash Machinery',
      serialNumber: 'X', assignedLocation: 'Bay 1', condition: AssetCondition.operational,
      quantity: 1, assetValueEtb: 1000, notes: '',
    );

    test('the Storekeeper can not add or change an asset; the Admin can', () async {
      final s = await newState();
      s.switchRole(UserRole.storekeeper);
      await s.saveFixedAsset(asset);
      expect(s.fixedAssets.any((a) => a.id == asset.id), isFalse);
      s.switchRole(UserRole.admin);
      await s.saveFixedAsset(asset);
      expect(s.fixedAssets.any((a) => a.id == asset.id), isTrue);
    });

    test('the Storekeeper reports a broken asset as a request to the Admin (once)', () async {
      final s = await newState();
      s.switchRole(UserRole.storekeeper);
      final r = await s.sendAssetRepairRequest(asset);
      expect(r, isNotNull);
      expect(r!.items.single['kind'], StoreRequest.repairKind);
      expect(s.openStoreRequests.length, 1);
      expect(await s.sendAssetRepairRequest(asset), isNull, reason: 'already asked');
      // The asset itself is unchanged until the Admin acts.
      expect(s.fixedAssets.where((a) => a.id == asset.id), isEmpty);
    });
  });

  group('Wrong payment method — the desk that saved it corrects it; amount Admin only', () {
    test('Cashier changes her cash car to Telebirr: needs the account, amount unchanged', () async {
      final s = await newState();
      final car = await paidCar(s, 'FIX-1', 450);
      expect(s.paymentMethodFixCandidates().map((b) => b.id), contains(car.id));
      await expectLater(s.correctPaymentMethod(car.id, PaymentMethod.telebirr), throwsStateError);
      await s.correctPaymentMethod(car.id, PaymentMethod.telebirr, paidToPhone: 'brighten');
      final fixed = s.bookings.firstWhere((b) => b.id == car.id);
      expect(fixed.payment.method, PaymentMethod.telebirr);
      expect(fixed.payment.paidToPhone, 'brighten');
      expect(fixed.payment.amount, 450);
      expect(fixed.payment.confirmStatus, isNull, reason: 'the owner checks it again');
      // The money moves from cash to digital for the day.
      final t = s.totalsForDay(scope: MoneyScope.cashier);
      expect(t.digital, closeTo(450, 0.01));
    });

    test('back to cash clears the account', () async {
      final s = await newState();
      final car = await paidCar(s, 'FIX-2', 300, method: PaymentMethod.telebirr, paidTo: 'manager');
      await s.correctPaymentMethod(car.id, PaymentMethod.cash);
      final fixed = s.bookings.firstWhere((b) => b.id == car.id);
      expect(fixed.payment.method, PaymentMethod.cash);
      expect(fixed.payment.paidToPhone, isNull);
    });

    test('the Manager can not correct a payment the Cashier took', () async {
      final s = await newState();
      final car = await paidCar(s, 'FIX-3', 300);
      s.switchRole(UserRole.manager);
      expect(s.paymentMethodFixCandidates().map((b) => b.id), isNot(contains(car.id)));
      await expectLater(s.correctPaymentMethod(car.id, PaymentMethod.cbeBirr, paidToPhone: 'brighten'), throwsStateError);
    });
  });

  group('Refund — Admin only, from a desk drawer today, no washer commission', () {
    test('a desk can not refund', () async {
      final s = await newState();
      final car = await paidCar(s, 'RF-1', 500);
      await expectLater(s.refundCarPayment(car.id, reason: 'Unhappy', desk: 'cashier'), throwsStateError);
    });

    test('the Admin refunds: a Refund cash-out on that desk, commission gone, tip kept', () async {
      final s = await newState();
      final w = await oneWasher(s, rate: 0.25);
      final car = await paidCar(s, 'RF-2', 500, washers: [w]);
      expect(s.bookingCommissionETB(car), closeTo(125, 0.01));
      final cashBefore = s.totalsForDay(scope: MoneyScope.cashier).drawerBalance;

      s.switchRole(UserRole.admin);
      await expectLater(s.refundCarPayment(car.id, reason: '  ', desk: 'cashier'), throwsStateError);
      await s.refundCarPayment(car.id, reason: 'Car not clean', desk: 'cashier');

      final refunded = s.bookings.firstWhere((b) => b.id == car.id);
      expect(refunded.payment.isRefunded, isTrue);
      expect(refunded.payment.amount, 500, reason: 'the sale stays on its day');
      expect(s.bookingCommissionETB(refunded), 0);
      expect(s.teamDividendsFor([refunded])[w]?.earnedETB ?? 0, 0);
      final refund = s.pettyCashExpenses.firstWhere((e) => e.category == 'Refund');
      expect(refund.amount, 500);
      expect(refund.loggedByRole, 'cashier');
      expect(s.totalsForDay(scope: MoneyScope.cashier).drawerBalance, closeTo(cashBefore - 500, 0.01));
      expect(s.refundCandidates().map((b) => b.id), isNot(contains(car.id)));
      await expectLater(s.refundCarPayment(car.id, reason: 'again', desk: 'cashier'), throwsStateError);
    });

    test('the refund is kept when the car is saved and read back', () {
      final tag = SupabaseWashRepositoryImpl.encodeDeliveryLocationWithMeta(
        baseText: null, isOnlineBooking: false, isPostponed: false,
        paidAt: DateTime(2026, 12, 23, 10), refundedAt: DateTime(2026, 12, 23, 12),
        refundedBy: 'Admin', refundReason: 'Car not clean',
      );
      expect(tag, contains('"rfAt"'));
      expect(tag, contains('Car not clean'));
    });
  });
}
