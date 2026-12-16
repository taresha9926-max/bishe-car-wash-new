import 'dart:convert';

import 'package:flutter/material.dart';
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
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/bank_incoming_transaction.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/payguard_phone.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/sentinel_config.dart';
import 'package:bishe_car_wash/features/cashier/presentation/widgets/payguard_target_accounts.dart';

/// Hermetic tests for the multi-phone PayGuard. No network: every call goes to a MockClient.
void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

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

  final now = DateTime.now();

  List<Map<String, dynamic>> phoneRows() => [
        {
          'id': 'manager',
          'display_name': 'Manager',
          'telebirr_phone': '0962274450',
          'cbe_account': '1000542824388',
          'battery_level': 81,
          'last_heartbeat': now.subtract(const Duration(minutes: 3)).toUtc().toIso8601String(),
          'token_hint': 'x89a',
        },
        {
          'id': 'brighten',
          'display_name': 'Brighten',
          'telebirr_phone': '0913751239',
          'cbe_account': '1000137121976',
          'battery_level': null,
          'last_heartbeat': null,
          'token_hint': null,
        },
      ];

  group('PayGuardPhone status is honest', () {
    test('no heartbeat = never reported; recent = online; old = offline', () {
      final rows = phoneRows();
      final manager = PayGuardPhone.fromJson(rows[0]);
      final brighten = PayGuardPhone.fromJson(rows[1]);

      expect(manager.status, PayGuardPhoneStatus.online);
      expect(manager.batteryLevel, 81);
      expect(manager.hasToken, isTrue);
      expect(brighten.status, PayGuardPhoneStatus.neverReported);
      expect(brighten.batteryLevel, isNull);
      expect(brighten.hasToken, isFalse);

      final stale = PayGuardPhone.fromJson({
        'id': 'manager',
        'display_name': 'Manager',
        'last_heartbeat': now.subtract(const Duration(minutes: 40)).toUtc().toIso8601String(),
      });
      expect(stale.status, PayGuardPhoneStatus.offline);
    });

    test('SentinelConfig without a heartbeat is not online, and carries no built-in token', () {
      final cfg = SentinelConfig.fromJson({'sentinel_status': 'online', 'security_mode': 'flexible'});
      expect(cfg.lastHeartbeat, isNull);
      expect(cfg.isOnline, isFalse);
      expect(const SentinelConfig().secretToken, isEmpty);
    });

    test('Bank SMS keeps the phone that received it', () {
      final tx = BankIncomingTransaction.fromJson({
        'id': 't1',
        'provider': 'telebirr',
        'ref_no': 'DKK1',
        'amount': 50,
        'phone_id': 'brighten',
        'received_at': now.toIso8601String(),
      });
      expect(tx.phoneId, 'brighten');
      expect(BankIncomingTransaction.fromJson({'id': 't2', 'ref_no': 'X', 'amount': 1}).phoneId, isNull);
    });
  });

  test('Signed-out visitors never request PayGuard phones', () async {
    var requested = false;
    final client = MockClient((r) async {
      if (r.url.path.contains('payguard_phones')) requested = true;
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    expect(await repo.getPayGuardPhones(), isEmpty);
    expect(requested, isFalse);
  });

  test('Sign-in loads PayGuard phones and bank SMS straight away (no page reload needed)', () async {
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/auth/v1/token')) {
        return http.Response(
          jsonEncode({
            'access_token': 'access-1',
            'refresh_token': 'refresh-1',
            'expires_in': 3600,
            'user': {'id': 'aaaaaaaa-0000-4000-8000-000000000001'},
          }),
          200,
        );
      }
      if (r.url.path.endsWith('/rpc/my_staff_profile')) {
        return http.Response(
            jsonEncode({'username': 'admin', 'full_name': 'Owner', 'role': 'admin', 'is_active': true}), 200);
      }
      if (r.url.path.endsWith('/payguard_phones')) {
        expect(r.headers['Authorization'], 'Bearer access-1');
        return http.Response(jsonEncode(phoneRows()), 200);
      }
      if (r.url.path.endsWith('/bank_incoming_transactions')) {
        return http.Response(
          jsonEncode([
            {
              'id': 'sms-1',
              'provider': 'cbe',
              'ref_no': 'FT26340ABCDE',
              'amount': 400,
              'phone_id': 'manager',
              'received_at': now.toUtc().toIso8601String(),
            }
          ]),
          200,
        );
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    final state = AppStateNotifier(repository: repo);

    expect(state.payGuardPhones, isEmpty);
    expect(await state.authenticateRoleAsync(UserRole.admin, '482913'), isTrue);

    expect(state.payGuardPhones.map((p) => p.id), ['manager', 'brighten']);
    expect(state.payGuardOnlineCount, 1);
    expect(state.payGuardAllOnline, isFalse);
    expect(state.payGuardLowestBattery, 81);
    expect(state.bankIncomingTransactions.single.phoneId, 'manager');
    expect(state.payGuardPhoneById('manager')?.displayName, 'Manager');
  });

  test('Setting a token calls the admin RPC, is never queued offline, and maps errors', () async {
    final calls = <Map<String, dynamic>>[];
    var reply = jsonEncode({'success': true});
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/rpc/admin_set_payguard_token')) {
        calls.add(jsonDecode(r.body) as Map<String, dynamic>);
        return http.Response(reply, 200);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);

    expect(await repo.setPayGuardToken('brighten', '  abcdefghijkl1234  '), isNull);
    expect(calls.single, {'p_phone_id': 'brighten', 'p_token': 'abcdefghijkl1234'});

    reply = jsonEncode({'success': false, 'error': 'token_in_use'});
    expect(await repo.setPayGuardToken('brighten', 'abcdefghijkl1234'), 'token_in_use');

    final offline = SupabaseWashRepositoryImpl(
      supabaseUrl: 'https://t.local',
      anonKey: 'anon',
      httpClient: MockClient((r) async => throw Exception('offline')),
    );
    expect(await offline.setPayGuardToken('manager', 'abcdefghijkl1234'), 'network');
    expect(PendingWriteQueue.length, 0);
    expect(queueStorage.values.join(), isNot(contains('abcdefghijkl1234')));
  });

  test('Bank SMS are no longer hidden on the device: a refetch shows what the server has', () async {
    final repo = WashRepositoryImpl();
    final state = AppStateNotifier(repository: repo);
    await state.loadData();

    final res = await state.ingestBankSms(
      provider: 'telebirr',
      rawSms: 'you have received ETB 120.00 from Test Payer(2519****1239) on 06/12/2026. transaction number is DKKSHOW01.',
    );
    expect(res['success'], isTrue);
    await state.fetchBankIncomingTransactions();
    expect(state.bankIncomingTransactions.any((t) => t.refNo == 'DKKSHOW01'), isTrue);
  });

  group('Paid-to phone is saved with the payment', () {
    test('metadata round trip keeps paidToPhone and clean bookings stay clean', () {
      final tag = SupabaseWashRepositoryImpl.encodeDeliveryLocationWithMeta(
        baseText: null,
        isOnlineBooking: false,
        isPostponed: false,
        paidToPhone: 'brighten',
      );
      expect(tag, contains('paidToPhone'));
      expect(SupabaseWashRepositoryImpl.decodeBookingMeta(tag)['paidToPhone'], 'brighten');
      expect(
        SupabaseWashRepositoryImpl.encodeDeliveryLocationWithMeta(baseText: 'Gate', isOnlineBooking: false, isPostponed: false),
        'Gate',
      );
    });

    test('processPayment records the ticked phone; none ticked stays empty', () async {
      final repo = WashRepositoryImpl();
      final state = AppStateNotifier(repository: repo);
      await state.loadData();
      state.switchRole(UserRole.cashier);
      final ids = <String>[];
      for (final plate in ['AA-1', 'AA-2']) {
        final b = await state.registerWalkIn(
          customerName: 'Test $plate',
          customerPhone: '0911223344',
          carType: CarType.automobile,
          licensePlate: plate,
          package: state.packages.first,
          paymentMethod: PaymentMethod.cash,
          customTotalPrice: 100,
        );
        ids.add(b.id);
      }
      await state.processPayment(bookingId: ids[0], method: PaymentMethod.telebirr, amount: 100, paidToPhone: 'manager');
      await state.processPayment(bookingId: ids[1], method: PaymentMethod.cbeBirr, amount: 100);
      expect(state.bookings.firstWhere((b) => b.id == ids[0]).payment.paidToPhone, 'manager');
      expect(state.bookings.firstWhere((b) => b.id == ids[1]).payment.paidToPhone, isNull);
    });
  });

  group('Customer payment targets (Cashier + Manager payment screens)', () {
    PayGuardPhone phone(String id, String name, String? tele, String? cbe) =>
        PayGuardPhone(id: id, displayName: name, telebirrPhone: tele, cbeAccount: cbe);

    test("lists Manager and Brighten, skipping empty numbers; never the owner's personal account", () {
      final phones = [
        phone('manager', 'Manager', '0914791404', '1000553951384'),
        phone('brighten', 'Brighten', '0983948888', null),
        phone('owner', 'Owner', '0910046553', '1000373641457'),
      ];
      final tele = PayGuardPhone.customerTargets(phones, telebirr: true);
      expect(tele.map((t) => '${t.label}:${t.number}'),
          ['Manager:0914791404', 'Brighten:0983948888']);
      final cbe = PayGuardPhone.customerTargets(phones, telebirr: false);
      expect(cbe.map((t) => '${t.label}:${t.number}'), ['Manager:1000553951384']);
    });

    test('no phones loaded = no targets (no hardcoded fallback numbers)', () {
      expect(PayGuardPhone.customerTargets(const [], telebirr: true), isEmpty);
      expect(PayGuardPhone.customerTargets(const [], telebirr: false), isEmpty);
    });

    testWidgets("shared box shows the Manager's and Brighten's numbers with copy buttons, or the empty notice", (tester) async {
      final withPhones = _FakePayState([
        phone('manager', 'Manager', '0914791404', '1000553951384'),
        phone('brighten', 'Brighten', '0983948888', '1000809159179'),
        phone('owner', 'Owner', '0910046553', '1000373641457'),
      ]);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: PayGuardTargetAccounts(state: withPhones, isTelebirr: true)),
      ));
      expect(find.text('Manager: 0914791404'), findsOneWidget);
      expect(find.text('Brighten: 0983948888'), findsOneWidget);
      expect(find.text('Owner: 0910046553'), findsNothing);
      expect(find.byType(IconButton), findsNWidgets(2));
      // Read-only (no onSelected): no tick boxes.
      expect(find.byType(Checkbox), findsNothing);

      String? picked;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => PayGuardTargetAccounts(
              state: withPhones,
              isTelebirr: true,
              selectedId: picked,
              onSelected: (id) => setState(() => picked = id),
            ),
          ),
        ),
      ));
      expect(find.byType(Checkbox), findsNWidgets(2));
      await tester.tap(find.byType(Checkbox).first);
      await tester.pump();
      expect(picked, 'manager');
      expect(tester.widgetList<Checkbox>(find.byType(Checkbox)).map((c) => c.value), [true, false]);
      await tester.tap(find.byType(Checkbox).at(1));
      await tester.pump();
      expect(picked, 'brighten');
      await tester.tap(find.byType(Checkbox).last);
      await tester.pump();
      expect(picked, isNull);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: PayGuardTargetAccounts(state: _FakePayState(const []), isTelebirr: false)),
      ));
      expect(find.text('payGuardNoNumbers'), findsOneWidget);
      expect(find.byType(IconButton), findsNothing);
    });
  });
}

class _FakePayState {
  final List<PayGuardPhone> payGuardPhones;
  _FakePayState(this.payGuardPhones);
  String tr(String key) => key;
}
