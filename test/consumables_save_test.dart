import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:bishe_car_wash/features/auth_roles/data/pending_write_queue.dart';
import 'package:bishe_car_wash/features/auth_roles/data/staff_session_store.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';

/// Live trial 19 Dec: 15 L of shampoo given as a float came back to 30 L in the store. Each
/// phone wrote the whole store list from its own old copy (a desk recording a shower soap
/// put every other item back). Now only the changed item is written into the server's list.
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

  Map<String, dynamic> item(String id, String name, double stock) => {
        'id': id, 'name': name, 'nameAmharic': '', 'category': 'Chemicals', 'unit': 'Liters',
        'currentStock': stock, 'minThreshold': 1, 'unitCostEtb': 100,
        'isDailyHandoverItem': false, 'isDecommissioned': false,
      };

  test('a shower soap on a desk does not put the shampoo float back', () async {
    // On the server: the Storekeeper already gave 15 L of the 30 L shampoo.
    var serverList = [item('CS-009', 'Car Shampoo', 15), item('CS-018', 'Soap for Shower', 100)];
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/rest/v1/staff_credentials')) {
        if (r.method == 'GET') {
          return http.Response(jsonEncode([{'id': 'x', 'username': 'app_config_consumables', 'full_name': jsonEncode(serverList)}]), 200);
        }
        if (r.method == 'PATCH') {
          final body = jsonDecode(r.body) as Map<String, dynamic>;
          serverList = (jsonDecode(body['full_name'] as String) as List).cast<Map<String, dynamic>>();
          return http.Response('[]', 200);
        }
      }
      return http.Response('[]', 200);
    });
    // The desk phone never read the store list (its own copy is the built-in one).
    final desk = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    desk.setAuthToken('cashier-token');
    final soap = (await desk.getConsumables()).firstWhere((c) => c.id == 'CS-018');
    await desk.saveConsumable(soap.copyWith(currentStock: 99));

    final shampoo = serverList.firstWhere((c) => c['id'] == 'CS-009');
    final soapNow = serverList.firstWhere((c) => c['id'] == 'CS-018');
    expect(shampoo['currentStock'], 15);
    expect(soapNow['currentStock'], 99);
  });

  test('a phone that never read the list still writes only its item into the server list', () async {
    var serverList = [item('CS-009', 'Car Shampoo', 15)];
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/rest/v1/staff_credentials')) {
        if (r.method == 'GET') {
          return http.Response(jsonEncode([{'id': 'x', 'username': 'app_config_consumables', 'full_name': jsonEncode(serverList)}]), 200);
        }
        final body = jsonDecode(r.body) as Map<String, dynamic>;
        serverList = (jsonDecode(body['full_name'] as String) as List).cast<Map<String, dynamic>>();
        return http.Response('[]', 200);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('storekeeper-token');
    final shampoo = (await repo.getConsumables()).first.copyWith(currentStock: 3);
    await repo.saveConsumable(shampoo);
    expect(serverList.length, 1);
    expect(serverList.single['currentStock'], 3);
  });
}
