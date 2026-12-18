import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:bishe_car_wash/features/auth_roles/data/pending_write_queue.dart';
import 'package:bishe_car_wash/features/auth_roles/data/staff_session_store.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/repositories/i_wash_repository.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// Review 18 Dec: only the newest 60 cars were loaded (a busy day lost its morning cars),
/// every change reloaded them all on every phone, and two phones could take one car's money.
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

  const idA = '0f893b61-c039-4a96-877e-b8ebd7ea7401';
  const idB = '0f893b61-c039-4a96-877e-b8ebd7ea7402';
  Map<String, dynamic> row(String id, String plate, String updatedAt, {bool paid = false, String status = 'washing'}) => {
        'id': id,
        'license_plate': plate,
        'owner_name': 'Customer',
        'customer_phone': '0911000000',
        'car_type': 'automobile',
        'status': status,
        'total_amount': 500.0,
        'is_paid': paid,
        'payment_method': 'cash',
        'created_at': DateTime.now().toUtc().toIso8601String(),
        'updated_at': updatedAt,
      };

  test('cars are read by working window, then only the changed ones (deleted ones dropped)', () async {
    final rows = <Map<String, dynamic>>[
      row(idA, 'AA-1', '2026-12-18T08:00:00+00:00'),
      row(idB, 'AA-2', '2026-12-18T08:05:00+00:00'),
    ];
    final queries = <String>[];
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/rest/v1/wash_bookings') && r.method == 'GET') {
        final q = Uri.decodeComponent(r.url.query);
        queries.add(q);
        if (q.contains('updated_at=gt.')) {
          final since = DateTime.parse(q.split('updated_at=gt.')[1].split('&').first);
          return http.Response(
              jsonEncode(rows.where((x) => DateTime.parse(x['updated_at'] as String).isAfter(since)).toList()), 200);
        }
        if (q.startsWith('select=id&')) {
          return http.Response(jsonEncode([for (final x in rows) {'id': x['id']}]), 200);
        }
        return http.Response(jsonEncode(rows), 200);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('cashier-token');

    final all = await repo.getBookings();
    expect(all.length, 2);
    final full = queries.last;
    expect(full, contains('is_paid.not.is.true'));
    expect(full, contains('created_at.gte.'));
    expect(full, isNot(contains('limit=60')));

    // Car A moves on another phone; car B is deleted.
    rows[0] = row(idA, 'AA-1', '2026-12-18T09:00:00+00:00', status: 'drying');
    rows.removeAt(1);
    final delta = await repo.getBookingChanges();
    expect(delta, isNotNull);
    expect(delta!.changed.map((b) => b.licensePlate), ['AA-1']);
    expect(delta.windowIds, {idA});

    // Nothing new: an empty change list (no full read).
    final again = await repo.getBookingChanges();
    expect(again!.changed, isEmpty);
  });

  test('without the updated_at column the app reads all cars as before', () async {
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/rest/v1/wash_bookings') && r.method == 'GET') {
        final x = row(idA, 'AA-1', '')..remove('updated_at');
        return http.Response(jsonEncode([x]), 200);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('cashier-token');
    await repo.getBookings();
    expect(await repo.getBookingChanges(), isNull);
  });

  test('a car already paid on another phone is not paid again', () async {
    final server = row(idA, 'PAY-1', '2026-12-18T08:00:00+00:00', status: 'completed');
    var patches = 0;
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/rest/v1/wash_bookings')) {
        if (r.method == 'PATCH') {
          patches++;
          return http.Response('[]', 200);
        }
        return http.Response(jsonEncode([server]), 200);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('cashier-token');
    final state = AppStateNotifier(repository: repo);
    await state.loadData();
    state.switchRole(UserRole.cashier);
    expect(state.bookings.any((b) => b.id == idA), isTrue);

    // The Manager's phone takes the money first.
    server['is_paid'] = true;
    await expectLater(
      state.processPayment(bookingId: idA, method: PaymentMethod.cash, amount: 500, collectedByRole: 'cashier'),
      throwsA(isA<StateError>()),
    );
    expect(patches, 0);
    expect(state.bookings.firstWhere((b) => b.id == idA).payment.isPaid, isTrue);
  });

  test('the payment is saved only while the car is unpaid on the server', () async {
    final server = row(idB, 'PAY-2', '2026-12-18T08:00:00+00:00', status: 'completed');
    final patchQueries = <String>[];
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/rest/v1/wash_bookings')) {
        if (r.method == 'PATCH') {
          patchQueries.add(Uri.decodeComponent(r.url.query));
          server['is_paid'] = true;
          return http.Response(jsonEncode([server]), 200);
        }
        return http.Response(jsonEncode([server]), 200);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('cashier-token');
    await repo.processPayment(bookingId: idB, method: PaymentMethod.cash, amount: 500, collectedByRole: 'cashier');
    expect(patchQueries.first, contains('is_paid=not.is.true'));
  });

  test('BookingChanges carries rows and window ids', () {
    const c = BookingChanges([], {'x'});
    expect(c.windowIds, {'x'});
  });
}
