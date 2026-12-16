import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/features/admin/domain/models/bank_deposit_record.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// Bank deposits are saved through the repository and come back after a reload.
void main() {
  test('a deposit is saved and loaded again on a new start (same repository)', () async {
    final repo = WashRepositoryImpl();
    final a = AppStateNotifier(repository: repo);
    await a.loadData();
    a.switchRole(UserRole.cashier);
    await a.recordBankDeposit(
      amount: 2500, accountKey: 'account_a', referenceSlipNumber: 'SLIP-77',
      receiptScreenshot: 'data:image/png;base64,AA', cashierName: 'Hana',
    );
    final saved = await repo.getBankDeposits(DateTime.now().subtract(const Duration(days: 1)));
    expect(saved.where((d) => d.referenceSlipNumber == 'SLIP-77'), hasLength(1));

    final b = AppStateNotifier(repository: repo);
    await b.loadData();
    final d = b.bankDeposits.firstWhere((x) => x.referenceSlipNumber == 'SLIP-77');
    expect(d.amount, 2500);
    expect(d.hasPhoto, isTrue);
    expect(await b.bankDepositPhoto(d), 'data:image/png;base64,AA');
  });

  test('server row mapping keeps amount, account, reference and photo flag', () {
    final d = BankDepositRecord(
      id: 'dep-1', amount: 900, accountKey: 'account_b', accountName: 'Owner B', accountNumber: '1000',
      bankName: 'Awash Bank', referenceSlipNumber: 'R-9', depositedAt: DateTime(2026, 12, 16, 10),
      cashierName: 'Hana', depositedByRole: 'cashier',
    );
    final back = BankDepositRecord.fromDbRow({...d.toDbRow(), 'bank_slip_photo_url': null});
    expect(back.amount, 900);
    expect(back.accountKey, 'account_b');
    expect(back.referenceSlipNumber, 'R-9');
    expect(back.hasPhoto, isFalse);
  });
}
