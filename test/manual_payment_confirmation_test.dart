import 'package:flutter/material.dart';
import 'helpers/retail_desk_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/core/constants/app_theme.dart';
import 'package:bishe_car_wash/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:bishe_car_wash/features/admin/domain/models/daily_financial_closing.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/digital_payment_entry.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/retail_sale_record.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/sentinel_config.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_record.dart';
import 'package:bishe_car_wash/features/cashier/presentation/widgets/digital_payments_confirm_card.dart';

/// Hermetic tests for manual confirmation of digital payments (PayGuard on hold).
void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  final originalStart = AppStateNotifier.manualConfirmationStart;

  setUp(() {
    // Leave out every seeded payment with no account ticked, so the counts below are exact.
    AppStateNotifier.manualConfirmationStart = DateTime(2100);
  });

  tearDown(() {
    AppStateNotifier.manualConfirmationStart = originalStart;
  });

  Future<AppStateNotifier> newState() async {
    final state = AppStateNotifier(repository: WashRepositoryImpl());
    await state.loadData();
    state.switchRole(UserRole.cashier);
    return state;
  }

  Future<String> paidCar(
    AppStateNotifier state,
    String plate, {
    required PaymentMethod method,
    String? paidTo,
    String role = 'cashier',
    double amount = 300,
  }) async {
    final b = await state.registerWalkIn(
      customerName: 'Customer $plate',
      customerPhone: '0911223344',
      carType: CarType.automobile,
      licensePlate: plate,
      package: state.packages.first,
      paymentMethod: PaymentMethod.cash,
      customTotalPrice: amount,
    );
    await state.processPayment(
      bookingId: b.id,
      method: method,
      amount: amount,
      paidToPhone: paidTo,
      collectedByRole: role,
      collectedByName: role == 'cashier' ? 'Chaltu' : 'Dawit',
    );
    return b.id;
  }

  group('Who checks which payment', () {
    DigitalPaymentEntry entry(String paidTo, String role) => DigitalPaymentEntry(
          kind: DigitalPaymentKind.car,
          id: 'x',
          title: 'AA-1',
          amount: 100,
          method: PaymentMethod.telebirr,
          paidToPhone: paidTo,
          collectedByRole: role,
          collectedByName: 'n',
          at: DateTime.now(),
        );

    test('Manager checks his own account; the Owner checks Brighten, Owner and unticked', () {
      expect(entry('manager', 'cashier').canBeConfirmedBy('manager'), isTrue);
      expect(entry('manager', 'cashier').canBeConfirmedBy('admin'), isFalse);
      for (final acc in ['brighten', 'owner', DigitalPaymentEntry.noAccount]) {
        expect(entry(acc, 'cashier').canBeConfirmedBy('admin'), isTrue);
        expect(entry(acc, 'operationalManager').canBeConfirmedBy('manager'), isFalse);
      }
    });

    test('Manager sees his account and his own collections, not cashier money sent to Brighten', () {
      expect(entry('manager', 'cashier').visibleToManager, isTrue);
      expect(entry('brighten', 'operationalManager').visibleToManager, isTrue);
      expect(entry('owner', 'operationalManager').visibleToManager, isTrue);
      expect(entry('brighten', 'cashier').visibleToManager, isFalse);
      expect(entry('owner', 'cashier').visibleToManager, isFalse);
    });
  });

  group('Closing check summary', () {
    DigitalPaymentEntry e(String acc, PaymentConfirmStatus st, double amt) => DigitalPaymentEntry(
          kind: DigitalPaymentKind.car,
          id: '$acc$amt',
          title: 'T',
          amount: amt,
          method: PaymentMethod.cbeBirr,
          paidToPhone: acc,
          collectedByRole: 'cashier',
          collectedByName: 'n',
          at: DateTime.now(),
          status: st,
        );

    test('balanced only when every digital payment is confirmed', () {
      final ok = DigitalCheckSummary.from(
        [e('manager', PaymentConfirmStatus.confirmed, 300), e('owner', PaymentConfirmStatus.confirmed, 200)],
        recordedDigital: 500,
      );
      expect(ok.hasMismatch, isFalse);
      expect(ok.amountByAccount['manager'], 300);
      expect(ok.amountByAccount['owner'], 200);

      final waiting = DigitalCheckSummary.from(
        [e('manager', PaymentConfirmStatus.confirmed, 300), e('brighten', PaymentConfirmStatus.pending, 200)],
        recordedDigital: 500,
      );
      expect(waiting.hasMismatch, isTrue);
      expect(waiting.pendingAmount, 200);
      expect(waiting.describe(), contains('not yet confirmed 200 ETB (1)'));

      final missing = DigitalCheckSummary.from(
        [e('manager', PaymentConfirmStatus.notReceived, 300)],
        recordedDigital: 450,
      );
      expect(missing.hasMismatch, isTrue);
      expect(missing.withoutAccountAmount, 150);
      expect(missing.describe(), contains('marked NOT received 300 ETB (1)'));
      expect(missing.describe(), contains('no account ticked 150 ETB'));
    });
  });

  group('Saved with the records (no database change)', () {
    test('booking metadata keeps the account, split channel and the check', () {
      final at = DateTime(2026, 12, 9, 14, 30);
      final tag = SupabaseWashRepositoryImpl.encodeDeliveryLocationWithMeta(
        baseText: 'Gate',
        isOnlineBooking: false,
        isPostponed: false,
        paidToPhone: 'owner',
        splitDigitalMethod: 'cbeBirr',
        confirmStatus: 'confirmed',
        confirmedBy: 'Owner',
        confirmedAt: at,
      );
      final meta = SupabaseWashRepositoryImpl.decodeBookingMeta(tag);
      expect(meta['paidToPhone'], 'owner');
      expect(meta['splitMethod'], 'cbeBirr');
      expect(meta['confStatus'], 'confirmed');
      expect(meta['confBy'], 'Owner');
      expect(DateTime.parse(meta['confAt'] as String), at);
    });

    test('retail and shower records keep the account and the check', () {
      final at = DateTime(2026, 12, 9, 10);
      final sale = RetailSaleRecord(
        id: 'RET-1',
        itemId: 'i',
        itemName: 'Air freshener',
        quantity: 1,
        unitPrice: 100,
        totalAmount: 100,
        paymentMethod: PaymentMethod.telebirr,
        recordedAt: at,
        recordedBy: 'Chaltu',
        paidToPhone: 'brighten',
        confirmStatus: 'notReceived',
        confirmedBy: 'Owner',
        confirmedAt: at,
      );
      final back = RetailSaleRecord.fromJson(sale.toJson());
      expect(back.paidToPhone, 'brighten');
      expect(back.confirmStatus, 'notReceived');
      expect(back.confirmedBy, 'Owner');
      expect(back.confirmedAt, at);

      final shower = ShowerRecord(
        id: 'SHW-1',
        userCount: 2,
        unitPrice: 50,
        totalAmount: 100,
        paymentMethod: PaymentMethod.cbeBirr,
        recordedAt: at,
        recordedBy: 'Dawit',
        paidToPhone: 'manager',
        confirmStatus: 'confirmed',
      );
      final s2 = ShowerRecord.fromJson(shower.toJson());
      expect(s2.paidToPhone, 'manager');
      expect(s2.confirmStatus, 'confirmed');

      // Older records without these fields still load.
      final old = RetailSaleRecord.fromJson({'id': 'RET-0', 'itemName': 'x', 'paymentMethod': 'cash'});
      expect(old.paidToPhone, isNull);
      expect(PaymentConfirmStatus.parse(old.confirmStatus), PaymentConfirmStatus.pending);
    });

    test('closing keeps its digital warning through the notes metadata', () {
      final closing = DailyFinancialClosing(
        id: 'closing-2026-12-09-day',
        closingDate: DateTime(2026, 12, 9),
        closedAt: DateTime(2026, 12, 9, 18),
        cashierName: 'Chaltu',
        grossRevenue: 1000,
        cashRevenue: 500,
        digitalRevenue: 500,
        providerBreakdown: const {},
        carsWashedCount: 3,
        commissionPool: 0,
        netStationProfit: 0,
        cashDeposited: 0,
        cashRemaining: 500,
        washerDividends: const {},
        digitalCheckWarning: 'not yet confirmed 200 ETB (1) • Reason: test',
      );
      final notes = SupabaseWashRepositoryImpl.encodeClosingNotesWithMeta(closing);
      final back = SupabaseWashRepositoryImpl.applyHandoverMetaToClosing(closing.copyWith(), notes);
      expect(back.digitalCheckWarning, contains('Reason: test'));
      expect(DailyFinancialClosing.fromMap(closing.toMap()).digitalCheckWarning, closing.digitalCheckWarning);
    });
  });

  test('PayGuard is on hold: strict mode never blocks a payment', () {
    expect(SentinelConfig.payGuardOnHold, isTrue);
    expect(const SentinelConfig(securityMode: 'strict').enforceStrict, isFalse);
  });

  group('Manager and Owner lists, confirming, and the closing warning', () {
    test('each payment goes to the right list and only its account owner can check it', () async {
      final state = await newState();

      final a = await paidCar(state, 'AA-MGR', method: PaymentMethod.telebirr, paidTo: 'manager');
      final b = await paidCar(state, 'AA-BRT', method: PaymentMethod.cbeBirr, paidTo: 'brighten');
      final c = await paidCar(state, 'AA-OWN', method: PaymentMethod.telebirr, paidTo: 'owner', role: 'operationalManager');
      await stockDesk(state, state.retailItems.first.id, 1);
      final sale = await state.recordRetailSale(
        item: state.retailItems.first,
        quantity: 1,
        paymentMethod: PaymentMethod.telebirr,
        cashierName: 'Chaltu',
        role: 'cashier',
        paidToPhone: 'brighten',
      );
      await state.recordShowerEntry(
        userCount: 1,
        paymentMethod: PaymentMethod.cbeBirr,
        cashierName: 'Chaltu',
        role: 'cashier',
        paidToPhone: 'manager',
      );
      final showerId = state.showerRecords.first.id;

      // Owner sees everything.
      final adminIds = state.adminDigitalPayments.map((e) => e.id).toSet();
      expect(adminIds, containsAll([a, b, c, sale.id, showerId]));

      // Manager: his account (car A, shower) + what he collected (car C). Not cashier → Brighten.
      final mgrIds = state.managerDigitalPayments.map((e) => e.id).toSet();
      expect(mgrIds, containsAll([a, c, showerId]));
      expect(mgrIds.contains(b), isFalse);
      expect(mgrIds.contains(sale.id), isFalse);

      expect(state.managerPaymentsToConfirmCount, 2); // car A + shower
      expect(state.adminPaymentsToConfirmCount, 3); // car B, car C, retail

      // The method and account show the right way round.
      final entryB = state.adminDigitalPayments.firstWhere((e) => e.id == b);
      expect(entryB.method, PaymentMethod.cbeBirr);
      expect(entryB.paidToPhone, 'brighten');
      expect(entryB.collectedByName, 'Chaltu');

      // Manager cannot check money sent to Brighten.
      state.switchRole(UserRole.manager);
      expect(await state.setDigitalPaymentStatus(entryB, PaymentConfirmStatus.confirmed), isFalse);

      // Manager confirms car A and marks the shower as not received.
      final entryA = state.managerDigitalPayments.firstWhere((e) => e.id == a);
      expect(await state.setDigitalPaymentStatus(entryA, PaymentConfirmStatus.confirmed), isTrue);
      final shower = state.managerDigitalPayments.firstWhere((e) => e.id == showerId);
      expect(await state.setDigitalPaymentStatus(shower, PaymentConfirmStatus.notReceived), isTrue);

      expect(state.bookings.firstWhere((x) => x.id == a).payment.confirmStatus, 'confirmed');
      expect(state.bookings.firstWhere((x) => x.id == a).payment.confirmedBy, isNotNull);
      expect(state.notReceivedDigitalPayments.map((e) => e.id), [showerId]);
      expect(state.recentStaffActions.first.isPotentialMistake, isTrue);
      expect(state.managerPaymentsToConfirmCount, 0);

      // The Owner confirms Brighten and Owner payments (cars and retail).
      state.switchRole(UserRole.admin);
      for (final id in [b, c, sale.id]) {
        final e = state.adminDigitalPayments.firstWhere((x) => x.id == id);
        expect(await state.setDigitalPaymentStatus(e, PaymentConfirmStatus.confirmed), isTrue);
      }
      expect(state.adminPaymentsToConfirmCount, 0);
      expect(state.retailSales.firstWhere((r) => r.id == sale.id).confirmStatus, 'confirmed');

      // Undo puts it back to waiting.
      final e2 = state.adminDigitalPayments.firstWhere((x) => x.id == b);
      await state.setDigitalPaymentStatus(e2, PaymentConfirmStatus.pending);
      expect(state.adminPaymentsToConfirmCount, 1);
    });

    test('closing with a payment not received is allowed, keeps the reason and alerts the Owner', () async {
      final state = await newState();
      await paidCar(state, 'AA-1', method: PaymentMethod.telebirr, paidTo: 'manager');
      state.switchRole(UserRole.manager);
      final entry = state.managerDigitalPayments.first;
      await state.setDigitalPaymentStatus(entry, PaymentConfirmStatus.notReceived);
      state.switchRole(UserRole.cashier);

      final check = state.digitalCheckForDesk(manager: false);
      expect(check.notReceivedCount, 1);
      expect(check.hasMismatch, isTrue);

      final closing = await state.confirmDailyClosing(
        cashierName: 'Chaltu',
        shiftType: 'day',
        closedByRole: 'cashier',
        digitalCheckReason: 'customer will show the SMS tomorrow',
      );
      expect(closing.digitalCheckWarning, contains('marked NOT received'));
      expect(closing.digitalCheckWarning, contains('Reason: customer will show the SMS tomorrow'));
      expect(state.closingsWithDigitalWarnings.map((c) => c.id), contains(closing.id));
      expect(state.recentStaffActions.first.isPotentialMistake, isTrue);
    });

    test('the closing note clears once the Owner confirms the payments, and turns red if not received', () async {
      final state = await newState();
      final a = await paidCar(state, 'AA-CLR1', method: PaymentMethod.telebirr, paidTo: 'brighten');
      final b = await paidCar(state, 'AA-CLR2', method: PaymentMethod.cbeBirr, paidTo: 'owner');
      final closing = await state.confirmDailyClosing(cashierName: 'Chaltu', shiftType: 'day', closedByRole: 'cashier');
      expect(closing.digitalCheckWarning, contains('not yet confirmed'));
      expect(state.closingsWithDigitalWarnings.map((c) => c.id), contains(closing.id));

      state.switchRole(UserRole.admin);
      final ea = state.adminDigitalPayments.firstWhere((x) => x.id == a);
      expect(await state.setDigitalPaymentStatus(ea, PaymentConfirmStatus.confirmed), isTrue);
      // One still waits: the note stays.
      expect(state.closingsWithDigitalWarnings.map((c) => c.id), contains(closing.id));

      // The other is marked not received: the note stays (shown red).
      final eb = state.adminDigitalPayments.firstWhere((x) => x.id == b);
      await state.setDigitalPaymentStatus(eb, PaymentConfirmStatus.notReceived);
      final kept = state.closingsWithDigitalWarnings.firstWhere((c) => c.id == closing.id);
      expect(state.liveDigitalCheckFor(kept).notReceivedCount, 1);

      // Received after all: everything confirmed, the note disappears.
      final eb2 = state.adminDigitalPayments.firstWhere((x) => x.id == b);
      await state.setDigitalPaymentStatus(eb2, PaymentConfirmStatus.confirmed);
      expect(state.closingsWithDigitalWarnings.map((c) => c.id), isNot(contains(closing.id)));
      expect(closing.digitalCheckWarning, isNotNull); // the saved note itself is kept
    });

    test('a digital payment with no account ticked is listed for the Owner once checks started', () async {
      AppStateNotifier.manualConfirmationStart = DateTime(2000);
      final state = await newState();
      final id = await paidCar(state, 'AA-NONE', method: PaymentMethod.telebirr);
      final e = state.adminDigitalPayments.firstWhere((x) => x.id == id);
      expect(e.paidToPhone, DigitalPaymentEntry.noAccount);
      expect(e.canBeConfirmedBy('admin'), isTrue);
      expect(state.managerDigitalPayments.any((x) => x.id == id), isFalse);
    });
  });

  testWidgets('Manager confirms a payment from his desk list', (tester) async {
    final state = await newState();
    final id = await paidCar(state, 'AA-TAP', method: PaymentMethod.telebirr, paidTo: 'manager');
    state.switchRole(UserRole.manager);

    await tester.pumpWidget(
      AppStateProvider(
        notifier: state,
        child: const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: DigitalPaymentsConfirmCard(forAdmin: false))),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(ValueKey('dp_row_$id')), findsOneWidget);
    expect(find.textContaining('AA-TAP'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('dp_confirm_$id')));
    await tester.pumpAndSettle();
    expect(state.bookings.firstWhere((b) => b.id == id).payment.confirmStatus, 'confirmed');
  });

  testWidgets('Admin opens Digital payments from the overview and sees the alert rows', (tester) async {
    final state = await newState();
    final id = await paidCar(state, 'AA-ADM', method: PaymentMethod.cbeBirr, paidTo: 'brighten');
    state.switchRole(UserRole.admin);

    await tester.pumpWidget(
      AppStateProvider(
        notifier: state,
        child: MaterialApp(theme: AppTheme.lightTheme, home: const AdminDashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // "Needs your action" lists the payment waiting for the Owner.
    expect(find.byKey(const ValueKey('admin_action_payments_to_confirm')), findsOneWidget);

    // Digital payments is a tab inside Money.
    final tile = find.byKey(const ValueKey('admin_section_money'));
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
    // First tap shows what is inside the tile; the second tap opens it.
    await tester.tap(tile);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('admin_tab_money_payments')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('admin_digital_payments_card')), findsOneWidget);
    expect(find.byKey(ValueKey('dp_row_$id')), findsOneWidget);

    await tester.ensureVisible(find.byKey(ValueKey('dp_confirm_$id')));
    await tester.tap(find.byKey(ValueKey('dp_confirm_$id')));
    await tester.pumpAndSettle();
    expect(state.bookings.firstWhere((b) => b.id == id).payment.confirmStatus, 'confirmed');
  });
}
