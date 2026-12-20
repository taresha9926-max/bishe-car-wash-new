import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_desk_line.dart';

void main() {
  group('Audit fixes (sync)', () {
    test('A shop return can be put back in the store only once', () async {
      final repo = WashRepositoryImpl();
      final line = RetailDeskLine(
        id: 'RDC-1',
        desk: 'cashier',
        itemId: 'RTL-1',
        itemName: 'Perfume',
        qtyTaken: 3,
        unitCost: 100,
        issuedAt: DateTime.now(),
        issuedBy: 'Storekeeper',
      );
      await repo.upsertRetailDeskLine(line);
      expect(await repo.claimRetailReturn('RDC-1'), isTrue);
      expect(await repo.claimRetailReturn('RDC-1'), isFalse); // a second phone gets nothing
    });

    test('Editing a shower entry sets or clears the account it was paid to', () async {
      final state = AppStateNotifier(repository: WashRepositoryImpl());
      await state.loadData();
      state.switchRole(UserRole.cashier);
      await state.recordShowerEntry(userCount: 1, paymentMethod: PaymentMethod.cash, cashierName: 'Cashier');
      final id = state.showerRecords.first.id;
      await state.updateShowerRecord(id: id, paymentMethod: PaymentMethod.telebirr, paidToPhone: 'brighten');
      expect(state.showerRecords.firstWhere((x) => x.id == id).paidToPhone, 'brighten');
      await state.updateShowerRecord(id: id, paymentMethod: PaymentMethod.cash);
      expect(state.showerRecords.firstWhere((x) => x.id == id).paidToPhone, isNull);
    });

    test('Manager custody can show below zero', () async {
      final state = AppStateNotifier(repository: WashRepositoryImpl());
      await state.loadData();
      state.switchRole(UserRole.manager);
      // A petty cash payment larger than the cash held shows as a minus, not as 0.
      final before = state.managerCustodyCashETB;
      await state.recordPettyCashExpense(
          amount: before + 150, category: 'Other', reason: 'Test', cashierName: 'Manager');
      expect(state.managerCustodyCashETB, closeTo(-150, 0.01));
    });
  });
}
