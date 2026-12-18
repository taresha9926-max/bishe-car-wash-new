import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:bishe_car_wash/features/auth_roles/data/pending_write_queue.dart';
import 'package:bishe_car_wash/features/auth_roles/data/staff_session_store.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// Live test 18 Dec: phones only saw a change from another phone after a refresh. Each area
/// now has a change counter; a phone reloads the areas that moved, within one check.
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

  test('a desk card handed out on another phone shows on the next check; cars are not reloaded', () async {
    final seq = {'bookings': 0, 'closings': 0, 'desk_cards': 0, 'store': 0, 'money': 0, 'settings': 0, 'approvals': 0};
    final deskRows = <Map<String, dynamic>>[];
    var bookingReads = 0;
    final client = MockClient((r) async {
      final path = r.url.path;
      if (path.endsWith('/rest/v1/station_changes')) {
        return http.Response(jsonEncode([for (final e in seq.entries) {'area': e.key, 'seq': e.value}]), 200);
      }
      if (path.endsWith('/rest/v1/retail_desk_cards') && r.method == 'GET') {
        return http.Response(jsonEncode(deskRows), 200);
      }
      if (path.endsWith('/rest/v1/wash_bookings') && r.method == 'GET' && !r.url.query.contains('limit=1')) {
        bookingReads++;
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('cashier-token');
    final state = AppStateNotifier(repository: repo);
    await state.loadData();
    state.switchRole(UserRole.cashier);

    await state.syncStationState(); // first check: reads the counters (baseline) and everything once
    expect(state.retailDeskLines, isEmpty);
    final carsBefore = bookingReads;

    // The Storekeeper hands 3 perfumes to the Cashier on her phone: the desk_cards counter moves.
    deskRows.add({
      'id': 'RDC-1', 'desk': 'cashier', 'item_id': 'RTL-002', 'item_name': 'Car Perfume', 'unit': 'pcs',
      'qty_taken': 3, 'qty_sold': 0, 'qty_returned': 0, 'unit_cost': 600, 'status': 'issued',
      'issued_at': DateTime.now().toUtc().toIso8601String(), 'shortage': 0, 'return_applied': false,
    });
    seq['desk_cards'] = 1;
    await state.syncStationState();
    expect(state.retailDeskLines.map((l) => l.id), ['RDC-1']);
    expect(bookingReads, carsBefore); // only the area that moved was read

    // A car status changes on another phone: the cars area moves and the cars are read again.
    seq['bookings'] = 1;
    await state.syncStationState();
    expect(bookingReads, carsBefore + 1);

    // Nothing moved: nothing is reloaded.
    await state.syncStationState();
    expect(bookingReads, carsBefore + 1);
  });
}
