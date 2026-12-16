import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:bishe_car_wash/features/auth_roles/data/pending_write_queue.dart';
import 'package:bishe_car_wash/features/auth_roles/data/staff_session_store.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/service_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_booking.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_package.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';

/// Hermetic tests for Prompt 2: Supabase Auth sign-in, offline unlock, offline save
/// queue, and the customer RPC path. No network: every call goes to a MockClient.
void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  const pkg = WashPackage(
    id: '11111111-1111-4111-8111-111111111111',
    name: 'Body Wash',
    description: 'Body',
    durationMinutes: 25,
    pricingByCarType: {CarType.automobile: 300, CarType.minibus: 450, CarType.truck: 600},
    features: [],
  );

  WashBooking booking({String id = 'BSH-101'}) => WashBooking(
        id: id,
        customerName: 'Lelise',
        customerPhone: '0912345678',
        serviceType: ServiceType.walkInStation,
        carType: CarType.automobile,
        licensePlate: 'AA12345',
        package: pkg,
        status: WashStatus.pending,
        payment: const PaymentInfo(isPaid: false, method: PaymentMethod.cash, amount: 300),
        createdAt: DateTime.now(),
      );

  late Map<String, String> storage;
  late Map<String, String> queueStorage;

  setUp(() {
    storage = {};
    queueStorage = {};
    StaffSessionStore.memoryStorageForTests = storage;
    PendingWriteQueue.memoryStorageForTests = queueStorage;
  });

  tearDown(() {
    StaffSessionStore.memoryStorageForTests = null;
    PendingWriteQueue.memoryStorageForTests = null;
  });

  http.Response authOk() => http.Response(
        jsonEncode({
          'access_token': 'access-1',
          'refresh_token': 'refresh-1',
          'expires_in': 3600,
          'user': {'id': 'aaaaaaaa-0000-4000-8000-000000000001'},
        }),
        200,
      );

  test('Online sign-in uses <role>@staff.bishe.app and the server profile role', () async {
    String? usedEmail;
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/auth/v1/token')) {
        usedEmail = (jsonDecode(r.body) as Map)['email']?.toString();
        return authOk();
      }
      if (r.url.path.endsWith('/rpc/my_staff_profile')) {
        expect(r.headers['Authorization'], 'Bearer access-1');
        return http.Response(
            jsonEncode({'id': 'x', 'username': 'admin', 'full_name': 'Owner', 'role': 'super_admin', 'is_active': true}),
            200);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);

    expect(await repo.verifyStaffPin(UserRole.admin, '482913'), isTrue);
    expect(usedEmail, 'admin@staff.bishe.app');
    expect(repo.currentStaffSession?.isSuperAdmin, isTrue);
    expect(repo.currentStaffSession?.fullName, 'Owner');
    // The PIN itself is never stored on the device.
    expect(storage.values.join(), isNot(contains('482913')));
  });

  test('Supervisor PIN check (Manager/Admin approval) keeps the desk signed in as itself', () async {
    final emails = <String>[];
    String? logoutUrl;
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/auth/v1/token')) {
        final email = (jsonDecode(r.body) as Map)['email']?.toString() ?? '';
        emails.add(email);
        if (email == 'cashier@staff.bishe.app') return authOk();
        if (email == 'admin@staff.bishe.app') {
          return http.Response(jsonEncode({'access_token': 'admin-temp', 'expires_in': 3600}), 200);
        }
        return http.Response('{"error":"invalid_grant"}', 400);
      }
      if (r.url.path.endsWith('/auth/v1/logout')) {
        logoutUrl = r.url.toString();
        expect(r.headers['Authorization'], 'Bearer admin-temp');
        return http.Response('', 204);
      }
      if (r.url.path.endsWith('/rpc/my_staff_profile')) {
        return http.Response(
            jsonEncode({'username': 'cashier', 'full_name': 'Station Cashier', 'role': 'cashier', 'is_active': true}), 200);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);

    expect(await repo.verifyStaffPin(UserRole.cashier, '482913'), isTrue);
    expect(repo.currentStaffSession?.role, 'cashier');

    // Wrong Manager PIN, then correct Admin PIN: the cashier's session is untouched.
    expect(await repo.checkStaffPin(UserRole.manager, '000000'), isFalse);
    expect(await repo.checkStaffPin(UserRole.admin, '915273'), isTrue);
    expect(repo.currentStaffSession?.role, 'cashier');
    expect(repo.currentStaffSession?.accessToken, 'access-1');
    // The temporary admin login is ended on this device only.
    expect(logoutUrl, contains('scope=local'));
    expect(emails, ['cashier@staff.bishe.app', 'manager@staff.bishe.app', 'admin@staff.bishe.app']);
  });

  test('Signed-out visitors send no requests for staff-only data (saves egress)', () async {
    final paths = <String>[];
    final client = MockClient((r) async {
      paths.add(r.url.path);
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);

    expect(await repo.getStaffMembers(), isEmpty);
    expect(await repo.getCommissionLogs(), isEmpty);
    expect(await repo.getBankIncomingTransactions(), isEmpty);
    expect(await repo.askAiServer({'contents': []}), isNull);
    expect(await repo.checkStationSyncTimestamps(), isEmpty);
    await repo.getDailyFinancialClosings();
    await repo.getSentinelConfig();
    expect(paths, isEmpty);
  });

  test('A staff booking the server refuses is reported, not kept only on this device', () async {
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/auth/v1/token')) return authOk();
      if (r.url.path.endsWith('/rpc/my_staff_profile')) {
        return http.Response(jsonEncode({'username': 'cashier', 'role': 'cashier', 'is_active': true}), 200);
      }
      if (r.method == 'POST' && r.url.path.endsWith('/wash_bookings')) {
        // e.g. foreign key or policy refusal: a real "no", not a network drop
        return http.Response(jsonEncode({'code': '23503', 'message': 'violates foreign key constraint'}), 409);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    expect(await repo.verifyStaffPin(UserRole.cashier, '482913'), isTrue);

    await expectLater(
      repo.createBooking(booking()),
      throwsA(isA<StateError>().having((e) => e.message, 'message', 'bookingNotSavedServer')),
    );
    expect(PendingWriteQueue.length, 0); // a refusal is not queued for retry either
  });

  test('A login linked to another role is refused (not_linked)', () async {
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/auth/v1/token')) return authOk();
      if (r.url.path.endsWith('/rpc/my_staff_profile')) {
        return http.Response(jsonEncode({'username': 'cashier', 'role': 'cashier', 'is_active': true}), 200);
      }
      return http.Response('{}', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    expect(await repo.verifyStaffPin(UserRole.manager, '482913'), isFalse);
    expect(repo.lastAuthFailure, 'not_linked');
    expect(repo.currentStaffSession, isNull);
  });

  test('Offline unlock: only after an online sign-in on this device, only with the same PIN', () async {
    var online = true;
    final client = MockClient((r) async {
      if (!online) throw http.ClientException('Failed host lookup');
      if (r.url.path.endsWith('/auth/v1/token')) return authOk();
      if (r.url.path.endsWith('/rpc/my_staff_profile')) {
        return http.Response(
            jsonEncode({'username': 'cashier', 'full_name': 'Abebe', 'role': 'cashier', 'is_active': true}), 200);
      }
      return http.Response('[]', 200);
    });

    // Never signed in here before + no internet = no access.
    online = false;
    final fresh = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    expect(await fresh.verifyStaffPin(UserRole.cashier, '482913'), isFalse);
    expect(fresh.lastAuthFailure, 'offline_no_record');

    // Online sign-in once.
    online = true;
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    expect(await repo.verifyStaffPin(UserRole.cashier, '482913'), isTrue);
    await repo.signOutStaff();

    // Internet drops: same PIN unlocks offline, a wrong PIN does not.
    online = false;
    expect(await repo.verifyStaffPin(UserRole.cashier, '000111'), isFalse);
    expect(repo.lastAuthFailure, 'wrong_pin');
    expect(await repo.verifyStaffPin(UserRole.cashier, '482913'), isTrue);
    expect(repo.currentStaffSession?.isOffline, isTrue);
    expect(repo.currentStaffSession?.fullName, 'Abebe');

    // Admin and accountant never get offline access.
    expect(await repo.verifyStaffPin(UserRole.admin, '482913'), isFalse);
  });

  test('Offline unlock locks after 5 wrong PINs', () {
    StaffSessionStore.rememberForOffline(
      appRole: 'manager',
      pin: '482913',
      session: const StaffSession(role: 'manager', username: 'manager', fullName: 'M'),
    );
    for (var i = 0; i < 4; i++) {
      expect(StaffSessionStore.unlockOffline(appRole: 'manager', pin: '111111').failure, 'wrong_pin');
    }
    expect(StaffSessionStore.unlockOffline(appRole: 'manager', pin: '111111').failure, 'locked');
    expect(StaffSessionStore.unlockOffline(appRole: 'manager', pin: '482913').session, isNull);
  });

  test('Staff save made without internet is queued and sent in order when back online', () async {
    var online = false;
    final sent = <String>[];
    final client = MockClient((r) async {
      if (!online) throw http.ClientException('Network is unreachable');
      sent.add('${r.method} ${r.url.path}?${r.url.query}');
      if (r.method == 'POST') return http.Response('[${r.body}]', 201);
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('staff-token');

    final created = await repo.createBooking(booking());
    // Same id locally and on the server, even though it was made offline.
    expect(RegExp(r'^[0-9a-f-]{36}$').hasMatch(created.id), isTrue);
    await repo.updateWashStatus(created.id, WashStatus.washing);
    expect(repo.pendingWriteCount, greaterThanOrEqualTo(2));

    online = true;
    final n = await repo.flushPendingWrites();
    expect(n, greaterThanOrEqualTo(2));
    expect(repo.pendingWriteCount, 0);
    expect(sent.first, startsWith('POST /rest/v1/wash_bookings'));
    expect(sent.first, contains('on_conflict=id'));
    expect(sent.any((s) => s.startsWith('PATCH /rest/v1/wash_bookings') && s.contains(created.id)), isTrue);
  });

  test('Customer booking goes through create_customer_booking with the anon key, never wash_bookings', () async {
    final paths = <String>[];
    final client = MockClient((r) async {
      paths.add('${r.method} ${r.url.path}');
      if (r.url.path.endsWith('/rpc/create_customer_booking')) {
        expect(r.headers['Authorization'], 'Bearer anon');
        final b = (jsonDecode(r.body) as Map)['p_booking'] as Map;
        expect(b.containsKey('is_paid'), isFalse);
        expect(b.containsKey('receipt_url'), isFalse);
        return http.Response(
            jsonEncode({'id': b['id'], 'status': 'pending', 'total_amount': 300, 'created_at': DateTime.now().toUtc().toIso8601String()}),
            200);
      }
      if (r.url.path.endsWith('/rpc/track_my_bookings')) {
        return http.Response('[]', 200);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);

    final saved = await repo.createBooking(booking());
    expect(saved.status, WashStatus.pending);
    expect(paths.where((p) => p.contains('/rest/v1/wash_bookings')), isEmpty);

    await repo.getBookings();
    await repo.getBays();
    expect(paths.where((p) => p.contains('/rest/v1/wash_bookings') || p.contains('/rest/v1/station_bays')), isEmpty);
  });

  test('Customer booking that cannot reach the server is reported, not silently kept on the phone', () async {
    final client = MockClient((r) async => throw http.ClientException('Failed host lookup'));
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    expect(() => repo.createBooking(booking()), throwsA(isA<StateError>()));
  });

  test('Old plain-text PIN cache is removed when the app starts', () {
    StaffSessionStore.memoryStorageForTests![StaffSessionStore.legacyPlainPinCacheKey] = '[{"pin":"2233"}]';
    SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: MockClient((r) async => http.Response('[]', 200)));
    expect(storage.containsKey(StaffSessionStore.legacyPlainPinCacheKey), isFalse);
  });

  test('Admin button: the PIN decides between the Super Admin and the Secondary Admin login', () async {
    final emails = <String>[];
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/auth/v1/token')) {
        final email = (jsonDecode(r.body) as Map)['email']?.toString() ?? '';
        emails.add(email);
        // 111222 is the Secondary Admin's PIN only.
        if (email == 'admin2@staff.bishe.app') return authOk();
        return http.Response('{"error":"invalid_grant"}', 400);
      }
      if (r.url.path.endsWith('/rpc/my_staff_profile')) {
        return http.Response(
            jsonEncode({'id': 'y', 'username': 'admin2', 'full_name': 'Second Admin', 'role': 'admin', 'is_active': true}),
            200);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);

    expect(await repo.verifyStaffPin(UserRole.admin, '111222'), isTrue);
    expect(emails, ['admin@staff.bishe.app', 'admin2@staff.bishe.app']);
    expect(repo.currentStaffSession?.isSuperAdmin, isFalse);
    expect(repo.currentStaffSession?.fullName, 'Second Admin');

    // Other roles still use only their own login.
    emails.clear();
    await repo.signOutStaff();
    expect(await repo.verifyStaffPin(UserRole.cashier, '111222'), isFalse);
    expect(emails, ['cashier@staff.bishe.app']);
  });
}
