import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:bishe_car_wash/features/auth_roles/data/pending_write_queue.dart';
import 'package:bishe_car_wash/features/auth_roles/data/staff_session_store.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_transaction.dart';

/// Review 19 Dec: store movements were one list of the newest 120 entries, saved whole by each
/// phone (shower soaps filled it in two days; phones could wipe each other's entries). They
/// now live in their own table, one row each; an undo is a row pointing at the movement.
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

  Map<String, dynamic> row(String id, String type, String created, {String? reverses}) => {
        'id': id,
        'moved_at': DateTime.now().toUtc().toIso8601String(),
        'item_id': 'CS-009',
        'item_name': 'Shampoo',
        'type': type,
        'quantity': 20,
        'unit': 'Liters',
        'unit_cost': 150,
        'total_cost': 3000,
        'supplier': 'Head washer',
        'recorded_by': 'Storekeeper',
        'notes': '',
        'reverses_id': reverses,
        'created_at': created,
      };

  test('movements are read from their table, undone ones left out, then only new rows', () async {
    final rows = <Map<String, dynamic>>[
      row('EX-1', 'emptyExchangeConsumption', '2026-12-19T10:00:00+00:00'),
      row('EX-2', 'emptyExchangeConsumption', '2026-12-19T10:01:00+00:00'),
      row('UNDO-1', 'undo', '2026-12-19T10:02:00+00:00', reverses: 'EX-2'),
    ];
    final queries = <String>[];
    final posts = <Map<String, dynamic>>[];
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/rest/v1/stock_movements')) {
        if (r.method == 'POST') {
          posts.add(jsonDecode(r.body) as Map<String, dynamic>);
          return http.Response('', 201);
        }
        final q = Uri.decodeComponent(r.url.query);
        queries.add(q);
        if (q.contains('created_at=gt.')) {
          final since = DateTime.parse(q.split('created_at=gt.')[1].split('&').first);
          return http.Response(
              jsonEncode(rows.where((x) => DateTime.parse(x['created_at'] as String).isAfter(since)).toList()), 200);
        }
        return http.Response(jsonEncode(rows), 200);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('storekeeper-token');

    final first = await repo.getStockTransactions();
    expect(first.map((t) => t.id), ['EX-1']);
    expect(queries.last, contains('type.eq.initialFloatIssue'));

    // A new exchange is saved as its own row (not the whole list).
    final tx = StockTransaction(
      id: 'EX-3', date: DateTime.now(), itemId: 'CS-009', itemName: 'Shampoo',
      type: 'emptyExchangeConsumption', quantity: 20, unit: 'Liters', unitCostEtb: 150, totalCostEtb: 3000,
    );
    await repo.recordStockTransaction(tx);
    expect(posts.single['id'], 'EX-3');
    expect(posts.single['type'], 'emptyExchangeConsumption');

    rows.add(row('EX-3', 'emptyExchangeConsumption', '2026-12-19T10:05:00+00:00'));
    final next = await repo.getStockTransactions();
    expect(queries.last, contains('created_at=gt.'));
    expect(next.map((t) => t.id).toSet(), {'EX-1', 'EX-3'});
  });

  test('before the SQL is run, the old list keeps working', () async {
    String? savedList;
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/rest/v1/stock_movements')) return http.Response('{"message":"not found"}', 404);
      if (r.url.path.endsWith('/rest/v1/staff_credentials')) {
        if (r.method == 'GET') return http.Response('[]', 200);
        savedList = r.body;
        return http.Response('[]', 201);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('storekeeper-token');
    await repo.getStockTransactions();
    await repo.recordStockTransaction(StockTransaction(
      id: 'EX-9', date: DateTime.now(), itemId: 'CS-009', itemName: 'Shampoo', type: 'emptyExchangeConsumption', quantity: 1,
    ));
    expect(savedList, contains('EX-9'));
  });

  test('an undone exchange stays undone after a reload', () async {
    final repo = WashRepositoryImpl();
    final s = AppStateNotifier(repository: repo);
    await s.loadData();
    s.switchRole(UserRole.storekeeper);
    final item = s.consumables.first;
    await s.exchangeConsumableEmptyForNew(itemId: item.id, quantity: 1, washerTeamLeaderName: 'Head washer');
    final ex = s.stockTransactions.firstWhere((t) => t.type == 'emptyExchangeConsumption');
    await s.undoExchangeConsumable(ex.id);
    final reloaded = await repo.getStockTransactions();
    expect(reloaded.any((t) => t.id == ex.id), isFalse);
    expect(reloaded.any((t) => t.type == 'undo'), isFalse);
  });
}
