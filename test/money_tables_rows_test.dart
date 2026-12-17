import 'package:flutter_test/flutter_test.dart';
import 'helpers/retail_desk_helper.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/admin/domain/models/petty_cash_expense.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/retail_sale_record.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_record.dart';

/// Petty cash, retail sales and shower entries are saved one row per entry
/// (tables petty_cash_expenses / retail_sales / shower_records).
void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  test('table rows keep every field and the station time', () {
    final at = DateTime(2026, 12, 10, 9, 30);
    final petty = PettyCashExpense(
      id: 'PCE-1', amount: 150, category: 'Water', reason: 'Bottled water',
      loggedByCashier: 'Chaltu', loggedAt: at, loggedByRole: 'operationalManager',
    );
    final pRow = petty.toDbRow();
    expect(pRow['logged_by_role'], 'manager');
    expect(pRow['logged_at'], at.toUtc().toIso8601String());
    final pBack = PettyCashExpense.fromDbRow({...pRow, 'amount': '150.00'});
    expect(pBack.amount, 150);
    expect(pBack.loggedAt, at);
    expect(pBack.reason, 'Bottled water');

    final sale = RetailSaleRecord(
      id: 'RS-1', itemId: 'RTL-002', itemName: 'Car Perfume', quantity: 2, unitPrice: 1000, unitCost: 450,
      totalAmount: 2000, paymentMethod: PaymentMethod.telebirr, recordedAt: at, recordedBy: 'Chaltu',
      paidToPhone: 'manager', confirmStatus: 'confirmed', confirmedBy: 'Abebe', confirmedAt: at,
    );
    final sBack = RetailSaleRecord.fromDbRow(sale.toDbRow());
    expect(sBack.totalAmount, 2000);
    expect(sBack.paymentMethod, PaymentMethod.telebirr);
    expect(sBack.recordedAt, at);
    expect(sBack.confirmStatus, 'confirmed');
    expect(sBack.paidToPhone, 'manager');

    final shower = ShowerRecord(
      id: 'SHW-1', userCount: 3, unitPrice: 50, totalAmount: 150, paymentMethod: PaymentMethod.cash,
      recordedAt: at, recordedBy: 'Abebe', recordedByRole: 'operationalManager',
    );
    final shBack = ShowerRecord.fromDbRow(shower.toDbRow());
    expect(shBack.userCount, 3);
    expect(shBack.recordedByRole, 'operationalManager');
    expect(shBack.recordedAt, at);
  });

  test('petty cash is saved through the repository and loads on another session', () async {
    final repo = WashRepositoryImpl();
    final desk = AppStateNotifier(repository: repo);
    await desk.loadData();
    desk.switchRole(UserRole.cashier);
    await desk.recordPettyCashExpense(amount: 120, category: 'Soap', reason: 'Hand soap', cashierName: 'Chaltu');

    // Another screen (e.g. the Manager or Admin) reading the same storage.
    final other = AppStateNotifier(repository: repo);
    await other.loadData();
    final found = other.pettyCashExpenses.where((e) => e.reason == 'Hand soap').toList();
    expect(found, hasLength(1));
    expect(found.single.loggedByRole, 'cashier');
  });

  test('retail sale and shower entry are saved one by one, edits and deletes too', () async {
    final repo = WashRepositoryImpl();
    final state = AppStateNotifier(repository: repo);
    await state.loadData();
    state.switchRole(UserRole.cashier);

    await stockDesk(state, 'RTL-002', 1);
    final sale = await state.recordRetailSale(
      item: state.retailItems.firstWhere((i) => i.id == 'RTL-002'),
      quantity: 1,
      paymentMethod: PaymentMethod.cash,
      cashierName: 'Chaltu',
    );
    expect((await repo.getRetailSales()).any((r) => r.id == sale.id), isTrue);
    await state.deleteRetailSale(sale.id);
    expect((await repo.getRetailSales()).any((r) => r.id == sale.id), isFalse);

    await state.recordShowerEntry(userCount: 2, paymentMethod: PaymentMethod.cash, cashierName: 'Chaltu');
    final shower = (await repo.getShowerRecords()).first;
    await state.updateShowerRecord(id: shower.id, userCount: 3);
    expect((await repo.getShowerRecords()).firstWhere((s) => s.id == shower.id).userCount, 3);
    await state.deleteShowerRecord(shower.id);
    expect((await repo.getShowerRecords()).any((s) => s.id == shower.id), isFalse);
  });
}
