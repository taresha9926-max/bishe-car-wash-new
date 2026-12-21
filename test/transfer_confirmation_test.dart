import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:bishe_car_wash/features/admin/domain/models/account_transfer.dart';
import 'package:bishe_car_wash/features/auth_roles/data/pending_write_queue.dart';
import 'package:bishe_car_wash/features/auth_roles/data/staff_session_store.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// The Manager's money sent to the owner / Brighten shows "Needs confirmation" until the
/// Admin (owner) marks it Received or Not received; a Not received one leaves the totals.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    StaffSessionStore.memoryStorageForTests = {};
    PendingWriteQueue.memoryStorageForTests = {};
  });
  tearDown(() {
    StaffSessionStore.memoryStorageForTests = null;
    PendingWriteQueue.memoryStorageForTests = null;
  });

  test('transfers wait for the Admin; received counts, not received leaves the totals and the VAT', () async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    s.switchRole(UserRole.manager);
    await s.loadMonthMoney(force: true);
    // All of it to Brighten (the other field may stay empty).
    await s.recordAccountTransfers(toOwner: 0, toBrighten: 1000, method: 'telebirr', photo: 'data:image/png;base64,AAAA');
    await s.recordAccountTransfers(toOwner: 400, toBrighten: 0, method: 'cbe');
    expect(s.monthTransfers, hasLength(2));
    expect(s.monthTransfers.every((t) => t.isPending), isTrue);
    expect(s.monthTransfers.firstWhere((t) => t.toAccount == AccountTransfer.toBrighten).photo, isNotNull);
    final vatBefore = s.monthAccountSummary.vat;
    expect(s.monthAccountSummary.sentToBrighten, 1000);
    expect(s.monthAccountSummary.sentToOwner, 400);

    // Only the Admin confirms.
    final brightenId = s.monthTransfers.firstWhere((t) => t.toAccount == AccountTransfer.toBrighten).id;
    final ownerId = s.monthTransfers.firstWhere((t) => t.toAccount == AccountTransfer.toOwner).id;
    expect(await s.confirmAccountTransfer(brightenId, received: true), isFalse);

    s.switchRole(UserRole.admin);
    await s.loadPendingTransfers();
    expect(s.transfersToConfirm, hasLength(2));
    expect(await s.confirmAccountTransfer(brightenId, received: true), isTrue);
    expect(await s.confirmAccountTransfer(ownerId, received: false), isTrue);
    expect(s.transfersToConfirm, isEmpty);
    expect(s.monthTransfers.firstWhere((t) => t.id == brightenId).isReceived, isTrue);
    expect(s.monthTransfers.firstWhere((t) => t.id == ownerId).isNotReceived, isTrue);
    expect(s.monthAccountSummary.sentToBrighten, 1000);
    expect(s.monthAccountSummary.sentToOwner, 0);
    expect(s.monthAccountSummary.vat, closeTo(vatBefore, 0.01));
  });

  test('server: status and photo sent; the Admin patches only the confirmation', () async {
    final posts = <Map<String, dynamic>>[];
    final patches = <String, Map<String, dynamic>>{};
    var uploads = 0;
    final client = MockClient((r) async {
      if (r.url.path.contains('/storage/v1/object/photos/')) {
        uploads++;
        return http.Response('{}', 200);
      }
      if (r.url.path.endsWith('/rest/v1/account_transfers')) {
        if (r.method == 'POST') posts.add(jsonDecode(r.body) as Map<String, dynamic>);
        if (r.method == 'PATCH') patches[r.url.query] = jsonDecode(r.body) as Map<String, dynamic>;
        if (r.method == 'GET') {
          return http.Response(jsonEncode([
            {'id': 'T1', 'transfer_at': '2026-12-21T10:00:00Z', 'to_account': 'brighten', 'amount': 500, 'method': 'cbe',
             'recorded_by': 'Manager', 'recorded_by_role': 'manager', 'confirm_status': 'pending', 'proof_photo': 'sb://photos/x.jpg'},
          ]), 200);
        }
        return http.Response('', 201);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('manager-token');
    final photo = 'data:image/jpeg;base64,${base64Encode(List.filled(300, 7))}';
    final now = DateTime.now();
    for (final to in [AccountTransfer.toOwner, AccountTransfer.toBrighten]) {
      await repo.insertAccountTransfer(AccountTransfer(
        id: 'N-$to', at: now, toAccount: to, amount: 100, method: 'telebirr',
        recordedBy: 'Manager', recordedByRole: 'manager', photo: photo,
      ));
    }
    expect(posts, hasLength(2));
    expect(posts.every((p) => p['confirm_status'] == 'pending'), isTrue);
    expect(posts.every((p) => (p['proof_photo'] as String).startsWith('sb://photos/')), isTrue);
    expect(uploads, 1); // one photo for both transfers of the same send

    final pending = await repo.getPendingAccountTransfers();
    expect(pending.single.photo, 'sb://photos/x.jpg');
    await repo.confirmAccountTransfer(pending.single.confirm(AccountTransfer.received, 'Admin', now));
    final patch = patches.values.single;
    expect(patch['confirm_status'], 'received');
    expect(patch['confirmed_by'], 'Admin');
    expect(patch.containsKey('amount'), isFalse);
  });
}
