import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:bishe_car_wash/features/auth_roles/data/pending_write_queue.dart';
import 'package:bishe_car_wash/features/auth_roles/data/staff_session_store.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// Sentinel check "Washer rates are set (new pay rules)": a cashier and a manager kept an
/// old pool rate (1% / 2%). The salary dialog hides the rate for non-washers but sent the
/// old rate back on every save, so it never went away. Only washers keep a rate now.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const cashierId = 'aaaaaaaa-0000-4000-8000-000000000001';
  const managerId = 'aaaaaaaa-0000-4000-8000-000000000002';
  const washerId = 'aaaaaaaa-0000-4000-8000-000000000003';

  setUp(() {
    StaffSessionStore.memoryStorageForTests = {};
    PendingWriteQueue.memoryStorageForTests = {};
  });
  tearDown(() {
    StaffSessionStore.memoryStorageForTests = null;
    PendingWriteQueue.memoryStorageForTests = null;
  });

  test('saving a non-washer salary clears an old rate; a washer keeps own rate', () async {
    final patches = <String, Map<String, dynamic>>{};
    final client = MockClient((r) async {
      if (r.method == 'GET' && r.url.path.endsWith('/rest/v1/staff_members')) {
        return http.Response(
            jsonEncode([
              {'id': cashierId, 'name': 'ELSHADY', 'role': 'cashier', 'base_salary': 6000, 'commission_rate': 0.01, 'is_active': true},
              {'id': managerId, 'name': 'ALEXANDER', 'role': 'operationalManager', 'base_salary': 8000, 'commission_rate': 0.02, 'is_active': true},
              {'id': washerId, 'name': 'ABREHAM', 'role': 'washer', 'base_salary': 4500, 'commission_rate': 0.25, 'is_active': true},
            ]),
            200);
      }
      if (r.method == 'PATCH' && r.url.path.endsWith('/rest/v1/staff_members')) {
        patches[r.url.queryParameters['id']!.replaceFirst('eq.', '')] = Map<String, dynamic>.from(jsonDecode(r.body) as Map);
        return http.Response('[]', 200);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('admin-token');
    final state = AppStateNotifier(repository: repo);
    await state.loadData();
    state.switchRole(UserRole.admin);
    state.setSuperAdminStatus(true);
    final cashier = state.staff.firstWhere((s) => s.id == cashierId);
    expect(cashier.commissionRate, 0.01); // the problem the Sentinel found

    // What the salary dialog sends for a cashier: the new salary and the (hidden) old rate.
    await state.updateStaffSalary(staffId: cashierId, baseSalary: 6500, commissionRate: cashier.commissionRate);
    await state.updateStaffSalary(staffId: managerId, baseSalary: 8000, commissionRate: 0.02);
    await state.updateStaffSalary(staffId: washerId, baseSalary: 4500, commissionRate: 0.25);

    expect(patches[cashierId]!['commission_rate'], 0.0);
    expect(patches[cashierId]!['base_salary'], 6500);
    expect(patches[managerId]!['commission_rate'], 0.0);
    expect(patches[washerId]!['commission_rate'], 0.25);
  });
}
