import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/features/admin/domain/models/missed_car_request.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

void main() {
  group('Batch 1 money fixes', () {
    late AppStateNotifier state;

    setUp(() async {
      state = AppStateNotifier(repository: WashRepositoryImpl());
      await state.loadData();
    });

    test('A missed car paid by Telebirr keeps the phone it was paid to', () async {
      state.switchRole(UserRole.cashier);
      final w = state.availableWashers.first;
      final r = await state.reportMissedCar(
        plate: 'MC-PHONE1',
        isCarpet: false,
        package: state.packages.first,
        carType: CarType.automobile,
        price: 800,
        washedAt: DateTime.now().subtract(const Duration(minutes: 20)),
        method: PaymentMethod.telebirr,
        receivedBy: MissedCarRequest.toCashier,
        transactionRef: 'TB12345',
        paidToPhone: 'brighten',
        washerIds: [w.id],
        reason: 'Forgot to register',
      );
      expect(r.paidToPhone, 'brighten');
      expect(r.toJson()['paid_to_phone'], 'brighten');

      state.switchRole(UserRole.admin);
      state.setSuperAdminStatus(true); // a Secondary Admin's approval waits for the Super Admin
      await state.approveMissedCar(r.id, note: 'ok');
      final car = state.bookings.firstWhere((b) => b.licensePlate == 'MC-PHONE1');
      expect(car.payment.isPaid, isTrue);
      expect(car.payment.paidToPhone, 'brighten');
    });

    test('A cash missed car sends no phone column', () async {
      state.switchRole(UserRole.cashier);
      final r = await state.reportMissedCar(
        plate: 'MC-CASH1',
        isCarpet: false,
        package: state.packages.first,
        carType: CarType.automobile,
        price: 500,
        washedAt: DateTime.now().subtract(const Duration(minutes: 10)),
        method: PaymentMethod.cash,
        receivedBy: MissedCarRequest.toCashier,
        paidToPhone: 'brighten',
        washerIds: [state.availableWashers.first.id],
        reason: 'Forgot',
      );
      expect(r.paidToPhone, isNull);
      expect(r.toJson().containsKey('paid_to_phone'), isFalse);
      expect(MissedCarRequest.fromJson(r.toJson())!.paidToPhone, isNull);
    });

    test('A desk can delete its own shower entry before the closing', () async {
      state.switchRole(UserRole.cashier);
      await state.recordShowerEntry(userCount: 2, paymentMethod: PaymentMethod.cash, cashierName: 'Cashier');
      final rec = state.showerRecords.first;
      expect(state.isMomentInClosedShift(rec.recordedAt, rec.recordedByRole), isFalse);
      await state.deleteShowerRecord(rec.id);
      expect(state.showerRecords.any((s) => s.id == rec.id), isFalse);
    });
  });
}
