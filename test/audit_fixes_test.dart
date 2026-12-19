import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_action_event.dart';
import 'package:bishe_car_wash/features/auth_roles/data/pending_write_queue.dart';
import 'package:bishe_car_wash/features/auth_roles/data/staff_session_store.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_record.dart';

/// Audit 19 Dec: month money from capped lists, the activity log and store items as one list
/// written whole by each phone, refused saves lost silently, old bank SMS missed.
class _CappedRepo extends WashRepositoryImpl {
  final List<ShowerRecord> month;
  _CappedRepo(this.month);
  // The phone's own list (newest 300 in real life): here nothing.
  @override
  Future<List<ShowerRecord>> getShowerRecords() async => const [];
  @override
  Future<List<ShowerRecord>> getShowerRecordsInRange(DateTime from, DateTime to) async =>
      month.where((r) => !r.recordedAt.isBefore(from) && !r.recordedAt.isAfter(to)).toList();
}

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

  test('the month VAT counts the month\'s showers read from the server, not only the phone\'s list', () async {
    final now = DateTime.now();
    final shower = ShowerRecord(
      id: 'SHW-M1', userCount: 2, unitPrice: 50, totalAmount: 100, paymentMethod: PaymentMethod.telebirr,
      recordedAt: now, recordedBy: 'Cashier', paidToPhone: 'brighten',
    );
    final s = AppStateNotifier(repository: _CappedRepo([shower]));
    await s.loadData();
    s.switchRole(UserRole.admin);
    expect(s.monthAccountSummary.brightenFromCustomers, 0);
    await s.loadMonthMoney(force: true);
    expect(s.monthAccountSummary.brightenFromCustomers, 100);
  });

  test('activity log: each action is its own row, sent once', () async {
    final posts = <Map<String, dynamic>>[];
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/rest/v1/staff_actions')) {
        if (r.method == 'POST') {
          posts.add(jsonDecode(r.body) as Map<String, dynamic>);
          return http.Response('', 201);
        }
        return http.Response('[]', 200);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('cashier-token');
    await repo.getStaffActions(); // finds the table
    StaffActionEvent ev(String id) => StaffActionEvent(
          id: id, timestamp: DateTime.now(), staffName: 'Cashier', role: UserRole.cashier,
          category: StaffActionCategory.paymentProcessing, title: 'Paid', stepTrail: const [],
        );
    final list = [ev('A1')];
    await repo.saveStaffActions(list);
    list.insert(0, ev('A2'));
    await repo.saveStaffActions(list);
    expect(posts.map((p) => p['id']), ['A1', 'A2']);
    expect(posts.first['event'], isA<Map>());
    expect((posts.first['event'] as Map).containsKey('devStatePayload'), isFalse);
  });

  test('store items: a stock change is sent as +/- on the server, details only when changed', () async {
    final calls = <String>[];
    Map<String, dynamic>? rpcBody;
    final client = MockClient((r) async {
      final path = r.url.path;
      if (path.endsWith('/rest/v1/consumables') && r.method == 'GET') {
        return http.Response(jsonEncode([
          {'id': 'CS-009', 'name': 'Car Shampoo', 'name_amharic': '', 'category': 'Chemicals', 'unit': 'Liters',
           'current_stock': 30, 'min_threshold': 5, 'unit_cost': 150, 'is_daily_handover_item': true,
           'is_decommissioned': false, 'decommission_reason': null},
        ]), 200);
      }
      if (path.endsWith('/rest/v1/rpc/adjust_consumable_stock')) {
        calls.add('rpc');
        rpcBody = jsonDecode(r.body) as Map<String, dynamic>;
        return http.Response('15', 200);
      }
      if (path.endsWith('/rest/v1/consumables')) {
        calls.add(r.method);
        return http.Response('[]', 200);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('storekeeper-token');
    final shampoo = (await repo.getConsumables()).single;
    // 15 L given as a float: only "-15" goes to the server.
    await repo.saveConsumable(shampoo.copyWith(currentStock: 15));
    expect(calls, ['rpc']);
    expect(rpcBody, {'p_id': 'CS-009', 'p_delta': -15.0});
    // A new price: the details are saved (never the stock).
    calls.clear();
    await repo.saveConsumable(shampoo.copyWith(currentStock: 15, unitCostEtb: 160));
    expect(calls, ['PATCH']);
  });

  test('a save the server refuses is kept as "not saved", and can be sent again', () async {
    var refuse = true;
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/rest/v1/petty_cash_expenses') && r.method == 'POST') {
        return refuse ? http.Response('{"message":"violates row-level security"}', 403) : http.Response('', 201);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('cashier-token');
    final s = AppStateNotifier(repository: repo);
    s.switchRole(UserRole.cashier);
    await s.recordPettyCashExpense(amount: 120, category: 'Water', reason: 'Bottled water', cashierName: 'Cashier');
    expect(s.refusedSaveCount, 1);
    expect(s.refusedSaves.single.endpoint, startsWith('petty_cash_expenses'));
    refuse = false;
    expect(await s.retryRefusedSave(0), isTrue);
    expect(s.refusedSaveCount, 0);
  });

  test('an older bank SMS is looked up on the server by its reference', () async {
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/rest/v1/bank_incoming_transactions') && r.url.query.contains('ref_no=ilike.')) {
        return http.Response(jsonEncode([
          {'id': 'sms-old', 'provider': 'telebirr', 'ref_no': 'ABC123', 'amount': 500, 'received_at': '2026-12-01T08:00:00Z'},
        ]), 200);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('cashier-token');
    final s = AppStateNotifier(repository: repo);
    await s.lookupBankSms('ABC123');
    expect(s.bankIncomingTransactions.any((t) => t.refNo == 'ABC123'), isTrue);
  });
}
