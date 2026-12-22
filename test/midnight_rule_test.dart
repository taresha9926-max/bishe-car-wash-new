import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/service_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// The Manager never works after midnight: cars of an earlier day that were not finished
/// and paid move to this morning's queue; today's cars and finished paid cars stay.
void main() {
  test('cars left unfinished before midnight move to this morning', () async {
    final repo = WashRepositoryImpl();
    final s = AppStateNotifier(repository: repo);
    await s.loadData();
    s.switchRole(UserRole.cashier);
    final yesterday = DateTime.now().subtract(const Duration(days: 1));

    final today = await s.registerWalkIn(
      licensePlate: 'TODAY-1', customerPhone: '0911000001', carType: CarType.automobile,
      package: s.packages.first, paymentMethod: PaymentMethod.cash, customTotalPrice: 500,
    );
    final template = s.bookings.firstWhere((b) => b.id == today.id);
    await repo.createBooking(template.copyWith(id: 'OLD-WAIT', licensePlate: 'OLD-WAIT', createdAt: yesterday));
    await repo.createBooking(template.copyWith(
        id: 'OLD-DONE', licensePlate: 'OLD-DONE', createdAt: yesterday, status: WashStatus.completed,
        payment: template.payment.copyWith(isPaid: true, paidAt: yesterday)));
    await repo.createBooking(template.copyWith(
        id: 'OLD-ONLINE', licensePlate: 'OLD-ONLINE', createdAt: yesterday, isOnlineBooking: true,
        serviceType: ServiceType.walkInStation));
    await s.loadData();
    s.switchRole(UserRole.cashier);

    final moved = await s.postponeUnfinishedFromEarlierDays();
    expect(moved, 1);
    final old = s.bookings.firstWhere((b) => b.id == 'OLD-WAIT');
    expect(old.isPostponed, isTrue);
    expect(old.postponedReason, s.tr('postponedMidnightReason'));
    expect(old.scheduledTime!.hour, 8);
    expect(s.bookings.firstWhere((b) => b.id == today.id).isPostponed, isFalse);
    expect(s.bookings.firstWhere((b) => b.id == 'OLD-DONE').isPostponed, isFalse);
    expect(s.bookings.firstWhere((b) => b.id == 'OLD-ONLINE').isPostponed, isFalse);

    // Running again the same day moves nothing more.
    expect(await s.postponeUnfinishedFromEarlierDays(), 0);
  });

  test('during the day the Manager works on today; no late-closing banner', () async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    s.switchRole(UserRole.manager);
    // Nothing of yesterday to close: his shift is today.
    expect(s.managerYesterdayShiftOpen, isFalse);
    final c = await s.confirmDailyClosing(cashierName: 'Manager', shiftType: 'night', closedByRole: 'manager');
    final now = DateTime.now();
    expect(c.closingDate.day, now.day);
    expect(s.isTodayNightShiftClosed, isTrue);
  });
}
