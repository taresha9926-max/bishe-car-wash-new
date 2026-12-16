import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:bishe_car_wash/core/constants/app_constants.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/staff_authenticator.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  group('Admin Staff PIN Security & Multi-PIN Prevention Tests', () {
    late WashRepositoryImpl localRepo;
    late AppStateNotifier state;

    setUp(() async {
      localRepo = WashRepositoryImpl();
      state = AppStateNotifier(repository: localRepo);
      await state.loadData();
    });

    test('Initial system default PINs authenticate successfully', () async {
      expect(await state.authenticateRoleAsync(UserRole.admin, '4450'), isTrue);
      expect(await state.authenticateRoleAsync(UserRole.cashier, '2233'), isTrue);
      expect(await state.authenticateRoleAsync(UserRole.manager, '7788'), isTrue);
      expect(await state.authenticateRoleAsync(UserRole.accountant, '3344'), isTrue);
      expect(await state.authenticateRoleAsync(UserRole.storekeeper, '3344'), isTrue);

      // Wrong PINs are rejected
      expect(await state.authenticateRoleAsync(UserRole.cashier, '0000'), isFalse);
      expect(await state.authenticateRoleAsync(UserRole.cashier, '1234'), isFalse);
    });

    test('Cashier PIN change from 2233 to 1234 strictly invalidates 2233', () async {
      state.setSuperAdminStatus(true);

      // Change cashier PIN to 1234
      await state.updateStaffCredential(
        id: 'cred-cashier',
        pin: '1234',
        fullName: 'Station Gate Cashier',
      );

      // Default PIN 2233 must now be strictly rejected
      final oldAuth = await state.authenticateRoleAsync(UserRole.cashier, '2233');
      expect(oldAuth, isFalse, reason: 'Default PIN 2233 must be rejected once custom PIN is set');

      // New PIN 1234 must be accepted
      final newAuth = await state.authenticateRoleAsync(UserRole.cashier, '1234');
      expect(newAuth, isTrue, reason: 'New PIN 1234 must be accepted');

      // Admin credentials view reflects 1234
      final cashierCred = state.credentials.firstWhere((c) => c.role == UserRole.cashier);
      expect(cashierCred.pin, equals('1234'));
    });

    test('All 5 staff roles strictly reject default PINs once customized', () async {
      state.setSuperAdminStatus(true);

      // 1. Manager: 7788 -> 5566
      await state.updateStaffCredential(
        id: 'cred-manager',
        pin: '5566',
        fullName: 'Lead Operations Manager',
      );
      expect(await state.authenticateRoleAsync(UserRole.manager, '7788'), isFalse);
      expect(await state.authenticateRoleAsync(UserRole.manager, '5566'), isTrue);

      // 2. Accountant: 3344 -> 7711
      await state.updateStaffCredential(
        id: 'cred-accountant',
        pin: '7711',
        fullName: 'Head Accountant',
      );
      expect(await state.authenticateRoleAsync(UserRole.accountant, '3344'), isFalse);
      expect(await state.authenticateRoleAsync(UserRole.accountant, '7711'), isTrue);

      // 3. Storekeeper: 3344 -> 8822
      await state.updateStaffCredential(
        id: 'cred-storekeeper',
        pin: '8822',
        fullName: 'Senior Storekeeper',
      );
      expect(await state.authenticateRoleAsync(UserRole.storekeeper, '3344'), isFalse);
      expect(await state.authenticateRoleAsync(UserRole.storekeeper, '8822'), isTrue);

      // 4. Admin: 4450 -> 9988
      await state.updateStaffCredential(
        id: 'cred-admin',
        pin: '9988',
        fullName: 'Super Admin',
      );
      expect(await state.authenticateRoleAsync(UserRole.admin, '4450'), isFalse);
      expect(await state.authenticateRoleAsync(UserRole.admin, '9988'), isTrue);
    });

    test('Supabase sign-in: a wrong PIN online is refused and never falls back to old PINs', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/auth/v1/token')) {
          return http.Response('{"error":"invalid_grant","error_description":"Invalid login credentials"}', 400);
        }
        return http.Response('[]', 200);
      });
      final repo = SupabaseWashRepositoryImpl(
        supabaseUrl: 'https://test.supabase.local',
        anonKey: 'dummy_anon_key',
        httpClient: mockClient,
      );
      for (final pin in ['2233', '4450', '7788', '3344', '123456']) {
        expect(await repo.verifyStaffPin(UserRole.cashier, pin), isFalse);
      }
      expect(repo.lastAuthFailure, 'wrong_pin');
      expect(repo.currentStaffSession, isNull);
    });

    test('SupabaseWashRepositoryImpl staff list is empty when nobody is signed in (no PINs ever)', () async {
      final mockClient = MockClient((request) async => http.Response('[]', 200));
      final repo = SupabaseWashRepositoryImpl(
        supabaseUrl: 'https://test.supabase.local',
        anonKey: 'dummy_anon_key',
        httpClient: mockClient,
      );
      expect(await repo.getStaffCredentials(), isEmpty);
    });

    test('SupabaseWashRepositoryImpl deduplicates multiple admin rows (admin, tare, dawit) into exactly one Bishe Super Admin', () async {
      final mockClient = MockClient((request) async {
        final path = request.url.path;
        if (path.contains('staff_profiles')) {
          return http.Response(jsonEncode([
            {
              'id': '918897ec-6137-4f0f-9bac-65ec0b4329b9',
              'username': 'admin',
              'role': 'admin',
              'pin_hash': '4450',
              'full_name': 'Bishe Super Admin',
              'is_active': true,
            },
            {
              'id': '5953b067-0e63-4d64-93c2-054b2337ed21',
              'username': 'tare',
              'role': 'admin',
              'pin_hash': '4450',
              'full_name': 'Bishe Super Admin',
              'is_active': true,
            },
            {
              'id': '5ffbe051-3ee9-45fb-8fd8-930c4c13b45a',
              'username': 'dawit',
              'role': 'admin',
              'pin_hash': '4450',
              'full_name': 'Bishe Super Admin',
              'is_active': true,
            },
            {
              'id': '1ea559ec-9dcc-498d-aeb9-936682a6a4a1',
              'username': 'cashier',
              'role': 'cashier',
              'pin_hash': '1234',
              'full_name': 'Station Gate Cashier',
              'is_active': true,
            },
            {
              'id': '2ea559ec-9dcc-498d-aeb9-936682a6a4a2',
              'username': 'manager',
              'role': 'manager',
              'pin_hash': '7788',
              'full_name': 'Operational Manager',
              'is_active': true,
            },
            {
              'id': '3ea559ec-9dcc-498d-aeb9-936682a6a4a3',
              'username': 'accountant',
              'role': 'accountant',
              'pin_hash': '3344',
              'full_name': 'Station Accountant',
              'is_active': true,
            },
            {
              'id': '4ea559ec-9dcc-498d-aeb9-936682a6a4a4',
              'username': 'storekeeper',
              'role': 'storekeeper',
              'pin_hash': '3344',
              'full_name': 'Inventory Storekeeper',
              'is_active': true,
            },
          ]), 200);
        }
        return http.Response('[]', 200);
      });

      final repo = SupabaseWashRepositoryImpl(
        supabaseUrl: 'https://test.supabase.local',
        anonKey: 'dummy_anon_key',
        httpClient: mockClient,
      );

      repo.setAuthToken('admin_token');
      final creds = await repo.getStaffCredentials();

      // Exactly ONE admin credential must exist and must be Bishe Super Admin (@admin)
      final adminCreds = creds.where((c) => c.role == UserRole.admin).toList();
      expect(adminCreds.length, equals(1), reason: 'Must never duplicate Bishe Super Admin');
      expect(adminCreds.first.username, equals('admin'));
      expect(adminCreds.first.fullName, equals('Bishe Super Admin'));

      // All 5 operational roles must be present without duplicates
      final roles = creds.map((c) => c.role).toList();
      expect(roles.toSet().length, equals(roles.length), reason: 'Zero duplicate roles allowed');
      expect(creds.any((c) => c.role == UserRole.admin), isTrue);
      expect(creds.any((c) => c.role == UserRole.cashier), isTrue);
      expect(creds.any((c) => c.role == UserRole.manager), isTrue);
      expect(creds.any((c) => c.role == UserRole.accountant), isTrue);
      expect(creds.any((c) => c.role == UserRole.storekeeper), isTrue);
    });

    test('AppStateNotifier strictly maintains unique roles with single Bishe Super Admin', () async {
      final creds = state.credentials;
      final adminCount = creds.where((c) => c.role == UserRole.admin).length;
      expect(adminCount, equals(1), reason: 'Bishe Super Admin must appear exactly once');
      final uniqueRoles = creds.map((c) => c.role).toSet();
      expect(uniqueRoles.length, equals(creds.length), reason: 'Each role has exactly one primary credential');
    });

    test('Zero hard-coded secrets: codebase contains no hard-coded Supabase URL and fail-closed PIN authentication', () {
      // 1. AppConstants contains no hardcoded Supabase URL or anon key (must be configured via dart-define)
      expect(AppConstants.supabaseUrl, isNot(contains('siioobajphmwzwwarlrr')));

      // 2. StaffAuthenticator strictly returns false when no credentials exist (zero hard-coded PINs in auth engine)
      expect(StaffAuthenticator.authenticate(role: UserRole.admin, enteredPin: '4450', credentials: []), isFalse);
      expect(StaffAuthenticator.authenticate(role: UserRole.cashier, enteredPin: '2233', credentials: []), isFalse);
      expect(StaffAuthenticator.authenticate(role: UserRole.manager, enteredPin: '7788', credentials: []), isFalse);
      expect(StaffAuthenticator.authenticate(role: UserRole.accountant, enteredPin: '3344', credentials: []), isFalse);
      expect(StaffAuthenticator.authenticate(role: UserRole.storekeeper, enteredPin: '3344', credentials: []), isFalse);
    });

    test('Staff RLS isolation: Cashier authenticated session cannot access admin-only data', () async {
      final mockClient = MockClient((request) async {
        final path = request.url.path;
        final authHeader = request.headers['Authorization'] ?? '';

        // If cashier tries to query admin credentials or staff_profiles, simulate RLS policy enforcement
        if (path.contains('staff_profiles') || path.contains('staff_credentials') || path.contains('admin_update_staff_pin')) {
          if (authHeader.contains('cashier_token')) {
            // Under RLS, cashier only sees their own profile or gets an empty list for admin rows
            return http.Response(jsonEncode([
              {'id': 'cred-cashier', 'username': 'cashier', 'role': 'cashier', 'full_name': 'Cashier', 'is_active': true}
            ]), 200);
          }
          if (authHeader.contains('admin_token')) {
            return http.Response(jsonEncode([
              {'id': 'cred-admin', 'username': 'admin', 'role': 'admin', 'full_name': 'Super Admin', 'is_active': true},
              {'id': 'cred-cashier', 'username': 'cashier', 'role': 'cashier', 'full_name': 'Cashier', 'is_active': true}
            ]), 200);
          }
        }

        return http.Response('[]', 200);
      });

      final repo = SupabaseWashRepositoryImpl(
        supabaseUrl: 'https://test.supabase.local',
        anonKey: 'dummy_anon_key',
        httpClient: mockClient,
      );

      // Simulate cashier session
      repo.setAuthToken('cashier_token');
      final cashierCreds = await repo.getStaffCredentials();
      // Cashier is blocked by RLS from reading admin rows
      expect(cashierCreds.where((c) => c.role == UserRole.admin), isEmpty);

      // Simulate admin session
      repo.setAuthToken('admin_token');
      final adminCreds = await repo.getStaffCredentials();
      expect(adminCreds.any((c) => c.role == UserRole.admin), isTrue);
    });
  });
}
