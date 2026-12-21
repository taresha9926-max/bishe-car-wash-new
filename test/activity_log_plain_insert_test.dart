import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_action_event.dart';
import 'package:bishe_car_wash/features/auth_roles/data/pending_write_queue.dart';
import 'package:bishe_car_wash/features/auth_roles/data/staff_session_store.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';

/// Live 21 Dec: the Storekeeper's activity-log lines were refused (row-level security).
/// "Skip if it exists" (on_conflict) makes the server check the sender may read the log,
/// and only the Admin and the Accountant may. Lines are now a plain insert; a line the
/// server already has (409) counts as saved.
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

  StaffActionEvent ev(String id) => StaffActionEvent(
        id: id, timestamp: DateTime.now(), staffName: 'Storekeeper', role: UserRole.storekeeper,
        category: StaffActionCategory.inventoryAction, title: 'Low stock request', stepTrail: const [],
      );

  test('log lines go as a plain insert; a duplicate is not shown as refused', () async {
    final urls = <String>[];
    final prefers = <String?>[];
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/rest/v1/staff_actions') && r.method == 'POST') {
        urls.add(r.url.toString());
        prefers.add(r.headers['Prefer'] ?? r.headers['prefer']);
        final id = (jsonDecode(r.body) as Map)['id'];
        return id == 'DUP'
            ? http.Response('{"code":"23505","message":"duplicate key value"}', 409)
            : http.Response('', 201);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('storekeeper-token');
    await repo.getStaffActions(); // finds the table
    await repo.saveStaffActions([ev('DUP'), ev('A1')]);
    expect(urls, hasLength(2));
    expect(urls.every((u) => !u.contains('on_conflict')), isTrue);
    expect(prefers.every((p) => p == null || !p.contains('ignore-duplicates')), isTrue);
    expect(repo.refusedSaves, isEmpty);
  });

  test('an old refused log line is sent again as a plain insert', () async {
    final urls = <String>[];
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/rest/v1/staff_actions') && r.method == 'POST') {
        urls.add(r.url.toString());
        return r.url.query.contains('on_conflict')
            ? http.Response('{"code":"42501","message":"new row violates row-level security policy"}', 403)
            : http.Response('', 201);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('storekeeper-token');
    PendingWriteQueue.moveToFailed(
      PendingWrite(
        method: 'POST',
        endpoint: 'staff_actions?on_conflict=id',
        body: const {'id': 'OLD-1', 'title': 'Low stock request'},
        prefer: 'resolution=ignore-duplicates,return=minimal',
        queuedAt: DateTime.now(),
      ),
      '403: new row violates row-level security policy',
    );
    expect(repo.refusedSaves, hasLength(1));
    expect(await repo.retryRefusedSave(0), isTrue);
    expect(repo.refusedSaves, isEmpty);
    expect(urls.single.contains('on_conflict'), isFalse);
  });
}
