import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/widgets/shower_batch_widgets.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_batch.dart';

/// Shower tickets (red: Cashier, blue: Manager) and soaps (Storekeeper) in batches: each
/// shower person paid uses one ticket of that desk and one soap; a used-up batch is
/// reconciled once by its holder.
void main() {
  Future<AppStateNotifier> withBatches() async {
    final s = AppStateNotifier(repository: WashRepositoryImpl());
    await s.loadData();
    s.switchRole(UserRole.admin);
    await s.issueShowerBatch(holder: ShowerBatch.cashier, quantity: 500);
    await s.issueShowerBatch(holder: ShowerBatch.manager, quantity: 500);
    await s.issueShowerBatch(holder: ShowerBatch.storekeeper, quantity: 1000);
    return s;
  }

  test('6 people at the Cashier: 6 red tickets and 6 soaps; the blue batch is not touched', () async {
    final s = await withBatches();
    s.switchRole(UserRole.cashier);
    await s.recordShowerEntry(userCount: 6, paymentMethod: PaymentMethod.cash, cashierName: 'Cashier');
    expect(s.openShowerBatch(ShowerBatch.cashier)!.leftByApp, 494);
    expect(s.openShowerBatch(ShowerBatch.cashier)!.usedAmount, 6 * s.showerPricePerPerson);
    expect(s.openShowerBatch(ShowerBatch.storekeeper)!.leftByApp, 994);
    expect(s.openShowerBatch(ShowerBatch.manager)!.leftByApp, 500);

    s.switchRole(UserRole.manager);
    await s.recordShowerEntry(userCount: 2, paymentMethod: PaymentMethod.cash, cashierName: 'Manager');
    expect(s.openShowerBatch(ShowerBatch.manager)!.leftByApp, 498);
    expect(s.openShowerBatch(ShowerBatch.cashier)!.leftByApp, 494);
    expect(s.openShowerBatch(ShowerBatch.storekeeper)!.leftByApp, 992);
  });

  test('a holder gets a new batch only after reconciling the one in use; only the Admin gives', () async {
    final s = await withBatches();
    await expectLater(s.issueShowerBatch(holder: ShowerBatch.cashier, quantity: 500), throwsA(isA<StateError>()));
    s.switchRole(UserRole.cashier);
    await expectLater(s.issueShowerBatch(holder: ShowerBatch.manager, quantity: 500), throwsA(isA<StateError>()));
  });

  test('reconciling: a difference needs a reason and is kept for the Admin', () async {
    final s = await withBatches();
    s.switchRole(UserRole.cashier);
    await s.recordShowerEntry(userCount: 3, paymentMethod: PaymentMethod.cash, cashierName: 'Cashier');
    // 497 should be left; she counts 495: 2 tickets went without a shower recorded.
    await expectLater(s.closeShowerBatch(holder: ShowerBatch.cashier, countedLeft: 495), throwsA(isA<StateError>()));
    final closed = await s.closeShowerBatch(holder: ShowerBatch.cashier, countedLeft: 495, note: 'rush hour, not entered');
    expect(closed.missing, 2);
    expect(closed.usedPersons, 3);
    expect(s.openShowerBatch(ShowerBatch.cashier), isNull);
    expect(s.closedShowerBatches.single.note, 'rush hour, not entered');
    // The Cashier cannot reconcile the Manager's batch.
    await expectLater(s.closeShowerBatch(holder: ShowerBatch.manager, countedLeft: 500), throwsA(isA<StateError>()));
    // The Admin gives the next red batch.
    s.switchRole(UserRole.admin);
    await s.issueShowerBatch(holder: ShowerBatch.cashier, quantity: 500);
    expect(s.openShowerBatch(ShowerBatch.cashier)!.leftByApp, 500);
  });

  test('editing or deleting a shower moves the counters back', () async {
    final s = await withBatches();
    s.switchRole(UserRole.cashier);
    await s.recordShowerEntry(userCount: 4, paymentMethod: PaymentMethod.cash, cashierName: 'Cashier');
    final id = s.showerRecords.first.id;
    await s.updateShowerRecord(id: id, userCount: 1);
    expect(s.openShowerBatch(ShowerBatch.cashier)!.leftByApp, 499);
    await s.deleteShowerRecord(id);
    expect(s.openShowerBatch(ShowerBatch.cashier)!.leftByApp, 500);
    expect(s.openShowerBatch(ShowerBatch.storekeeper)!.leftByApp, 1000);
  });

  test('shower soaps are never in the chemicals expense (washers 25%)', () async {
    final s = await withBatches();
    final before = s.autoChemicalsExpense;
    s.switchRole(UserRole.cashier);
    await s.recordShowerEntry(userCount: 5, paymentMethod: PaymentMethod.cash, cashierName: 'Cashier');
    expect(s.autoChemicalsExpense, before);
  });

  testWidgets('the desk sees its tickets left, or that it has no batch', (tester) async {
    final s = await withBatches();
    s.switchRole(UserRole.cashier);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Column(children: [
          ShowerBatchBanner(state: s, holder: ShowerBatch.cashier),
        ]),
      ),
    ));
    expect(find.byKey(const ValueKey('shower_batch_left_cashier')), findsOneWidget);
    expect(find.textContaining('500 / 500'), findsOneWidget);

    final none = AppStateNotifier(repository: WashRepositoryImpl());
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ShowerBatchBanner(state: none, holder: ShowerBatch.manager)),
    ));
    expect(find.byKey(const ValueKey('shower_batch_none_manager')), findsOneWidget);
  });

  test('server: reconciling never overwrites the counts the server keeps', () async {
    Map<String, dynamic>? patched;
    String? patchQuery;
    final client = MockClient((r) async {
      if (r.url.path.endsWith('/rest/v1/shower_batches') && r.method == 'PATCH') {
        patched = jsonDecode(r.body) as Map<String, dynamic>;
        patchQuery = r.url.query;
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('cashier-token');
    final b = ShowerBatch(id: 'SHB-1', holder: ShowerBatch.cashier, quantity: 500, issuedAt: DateTime(2026, 12, 19), issuedBy: 'Admin')
        .copyWith(status: 'closed', closedAt: DateTime(2026, 12, 30), closedBy: 'Cashier', countedLeft: 0, usedPersons: 500);
    await repo.closeShowerBatch(b);
    expect(patchQuery, contains('id=eq.SHB-1'));
    expect(patched!['status'], 'closed');
    expect(patched!['counted_left'], 0);
    expect(patched!.containsKey('used_persons'), isFalse);
    expect(patched!.containsKey('used_amount'), isFalse);
  });
}
