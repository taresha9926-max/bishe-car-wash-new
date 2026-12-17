import 'package:flutter_test/flutter_test.dart';
import 'helpers/retail_desk_helper.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// The Super Admin deletes a car, carpet, shower or retail record made by mistake:
/// it leaves every total, related entries are undone, and a note is kept.
void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  Future<AppStateNotifier> newState() async {
    final state = AppStateNotifier(repository: WashRepositoryImpl());
    await state.loadData();
    state.switchRole(UserRole.cashier);
    return state;
  }

  void asSuperAdmin(AppStateNotifier s, {bool superAdmin = true}) {
    s.switchRole(UserRole.admin);
    s.setSuperAdminStatus(superAdmin);
  }

  test('only the Super Admin can delete, and a reason is required', () async {
    final state = await newState();
    final b = await state.registerWalkIn(
      licensePlate: 'DEL-1', customerPhone: '0911000000', carType: CarType.automobile,
      package: state.packages.first, paymentMethod: PaymentMethod.cash, markPaid: true, customTotalPrice: 500,
    );
    expect(await state.superAdminDeleteBooking(b.id, reason: 'twice'), 'deleteSuperAdminOnly'); // cashier
    asSuperAdmin(state, superAdmin: false);
    expect(await state.superAdminDeleteBooking(b.id, reason: 'twice'), 'deleteSuperAdminOnly'); // plain admin
    asSuperAdmin(state);
    expect(await state.superAdminDeleteBooking(b.id, reason: '   '), 'deleteReasonRequired');
    expect(state.bookings.any((x) => x.id == b.id), isTrue);
  });

  test('deleting a paid car removes it from the desk totals and keeps a note', () async {
    final state = await newState();
    final b = await state.registerWalkIn(
      licensePlate: 'DEL-2', customerPhone: '0911000000', carType: CarType.automobile,
      package: state.packages.first, paymentMethod: PaymentMethod.cash, markPaid: true, customTotalPrice: 700,
    );
    final cashBefore = state.cashierTodayTotals.cash;
    asSuperAdmin(state);
    expect(await state.superAdminDeleteBooking(b.id, reason: 'Recorded twice by mistake'), isNull);
    expect(state.bookings.any((x) => x.id == b.id), isFalse);
    expect(state.cashierTodayTotals.cash, closeTo(cashBefore - 700, 0.01));
    final note = state.deletedRecords.single;
    expect(note.kind, 'car');
    expect(note.label, 'DEL-2');
    expect(note.amount, 700);
    expect(note.reason, 'Recorded twice by mistake');
    expect(await state.superAdminDeleteBooking(b.id, reason: 'again'), 'deleteNotFound');
  });

  test('deleting a retail sale returns its quantity to stock; a shower entry leaves the totals', () async {
    final state = await newState();
    // Give the item some stock first (a sale cannot take stock below 0).
    final itemId = state.retailItems.first.id;
    await state.restockRetailItem(itemId: itemId, addedQuantity: 10);
    int stock() => state.retailItems.firstWhere((i) => i.id == itemId).currentStock;
    final before = stock();
    await stockDesk(state, itemId, 2, restock: false);
    final sale = await state.recordRetailSale(
      item: state.retailItems.firstWhere((i) => i.id == itemId),
      quantity: 2, paymentMethod: PaymentMethod.cash, cashierName: 'Chaltu',
    );
    expect(stock(), before - 2);
    await state.recordShowerEntry(userCount: 3, paymentMethod: PaymentMethod.cash, cashierName: 'Chaltu');
    final shower = state.showerRecords.first;
    final showersBefore = state.cashierTodayTotals.showerUsers;

    asSuperAdmin(state);
    expect(await state.superAdminDeleteRetailSale(sale.id, reason: 'Wrong item'), isNull);
    // The 2 items go back on the cashier's card (the store handed them out).
    expect(state.retailOnDesk('cashier', itemId), 2);
    expect(stock(), before - 2);
    expect(state.retailSales.any((r) => r.id == sale.id), isFalse);
    expect(await state.superAdminDeleteShower(shower.id, reason: 'Test entry'), isNull);
    expect(state.showerRecords.any((r) => r.id == shower.id), isFalse);
    expect(state.cashierTodayTotals.showerUsers, showersBefore - 3);
    expect(state.deletedRecords.map((n) => n.kind).toSet(), {'retail', 'shower'});
  });

  test('a carpet can be named with a language code and deleted', () async {
    final state = await newState();
    final c = await state.registerWalkIn(
      licensePlate: 'CPT-DEL', customerPhone: '0911000000', carType: CarType.automobile,
      package: state.packages.first, paymentMethod: PaymentMethod.cash, markPaid: true,
      isCarpet: true, carpetType: 'type_a', carpetAreaSqMeters: 6, carpetDimensions: '2m x 3m', customTotalPrice: 720,
    );
    final saved = state.bookings.firstWhere((x) => x.id == c.id);
    // Screens pass the language as a code ('EN'); this used to crash for carpets.
    expect(saved.localizedServiceDisplayName('EN'), contains('2m x 3m'));
    expect(saved.localizedServiceDisplayName('AM'), isNotEmpty);
    asSuperAdmin(state);
    expect(await state.superAdminDeleteBooking(c.id, reason: 'Test carpet'), isNull);
    expect(state.bookings.any((x) => x.id == c.id), isFalse);
    expect(state.deletedRecords.first.kind, 'carpet');
  });
}
