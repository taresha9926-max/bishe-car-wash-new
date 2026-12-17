import 'package:flutter/material.dart';
import 'helpers/retail_desk_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/core/localization/app_strings.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_action_event.dart';
import 'package:bishe_car_wash/features/admin/presentation/widgets/bishe_ai_executive_sheet.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';

void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  TestWidgetsFlutterBinding.ensureInitialized();

  group('Super AI Live Staff Telemetry & In-Dialog Correction Tests', () {
    late AppStateNotifier state;
    late WashRepositoryImpl repository;

    setUp(() async {
      repository = WashRepositoryImpl();
      state = AppStateNotifier(repository: repository);
      state.setSuperAdminStatus(true);
      state.switchRole(UserRole.cashier);
      await state.loadData();
    });

    Widget wrap(Widget child) {
      return MaterialApp(
        home: Scaffold(
          body: AppStateProvider(
            notifier: state,
            child: child,
          ),
        ),
      );
    }

    test('Trilingual translations exist for all Super AI Telemetry & Central Controller keys', () {
      final keys = [
        'liveStaffTelemetry',
        'aiExecutiveChat',
        'fixStaffError',
        'staffActionStreamActive',
        'auditStaffOperations',
        'noStaffActionsRecorded',
        'filterAllEvents',
        'filterBookings',
        'filterPayments',
        'filterRetailAndShowers',
        'filterMistakesOnly',
        'stationVitalsRevenue',
        'stationVitalsTurnaround',
        'stationVitalsCompliance',
        'stationVitalsActiveBays',
        'aiMentorTitle',
        'copyCoachingScript',
        'coachingScriptCopied',
        'deepAuditInspector',
        'auditOverviewTab',
        'aiMentorTab',
        'devStateDiffTab',
        'catalogStandardPrice',
        'actualCollectedPrice',
        'discountVariance',
        'askAiAuditAction',
        'tapToInspectAudit',
        'filterCarWash',
        'filterCarpet',
        'filterRetail',
        'filterShower',
        'filterAdminGov',
      ];

      for (final key in keys) {
        state.setLanguage('EN');
        expect(state.tr(key), isNotEmpty, reason: 'Key $key missing in EN');
        state.setLanguage('OM');
        expect(state.tr(key), isNotEmpty, reason: 'Key $key missing in OM');
        state.setLanguage('AM');
        expect(state.tr(key), isNotEmpty, reason: 'Key $key missing in AM');
      }
    });

    test('registerWalkInGate logs telemetry event with complete step trail', () async {
      final initialCount = state.recentStaffActions.length;
      final pkg = state.packages.first;

      final booking = await state.registerWalkInGate(
        licensePlate: '3-A12345',
        customerPhone: '0911223344',
        customerName: 'Abebe Bikila',
        carType: CarType.automobile,
        package: pkg,
        paymentMethod: PaymentMethod.telebirr,
        transactionRef: 'TX-998877',
        customTotalPrice: 500,
      );

      expect(state.recentStaffActions.length, equals(initialCount + 1));
      final event = state.recentStaffActions.first;
      expect(event.category, equals(StaffActionCategory.vehicleBooking));
      expect(event.title, contains('3-A12345'));
      expect(event.stepTrail, contains('Plate: 3-A12345'));
      expect(event.stepTrail, contains('Price: 500 ETB'));
      expect(event.stepTrail, contains('Payment: TELEBIRR (Unpaid)'));
      expect(event.isPotentialMistake, isFalse);
      expect(event.relatedEntityId, equals(booking.id));
    });

    test('registerWalkInGate flags digital payment without ref or proof as mistake', () async {
      final pkg = state.packages.first;

      await state.registerWalkInGate(
        licensePlate: '2-B99999',
        customerPhone: '0912345678',
        customerName: 'Almaz',
        carType: CarType.minibus,
        package: pkg,
        paymentMethod: PaymentMethod.telebirr,
        transactionRef: '', // Missing ref!
        receiptScreenshot: null, // Missing proof!
        customTotalPrice: 600,
      );

      final event = state.recentStaffActions.first;
      expect(event.isPotentialMistake, isTrue);
      expect(event.anomalyWarning, contains('without transaction reference or proof'));
    });

    test('processPayment logs paymentProcessing telemetry event', () async {
      final pkg = state.packages.first;

      final booking = await state.registerWalkInGate(
        licensePlate: '4-C11111',
        customerPhone: '0988776655',
        carType: CarType.automobile,
        package: pkg,
        paymentMethod: PaymentMethod.cash,
        customTotalPrice: 500,
      );

      final beforeCount = state.recentStaffActions.length;
      await state.processPayment(
        bookingId: booking.id,
        method: PaymentMethod.cash,
        amount: 500,
        tipAmount: 50,
      );

      expect(state.recentStaffActions.length, equals(beforeCount + 1));
      final event = state.recentStaffActions.first;
      expect(event.category, equals(StaffActionCategory.paymentProcessing));
      expect(event.title, contains('CASH (500 ETB)'));
      expect(event.stepTrail, contains('Amount Collected: 500 ETB'));
      expect(event.stepTrail, contains('Tip: 50 ETB'));
    });

    test('recordRetailSale and recordShowerEntry log telemetry events with anomaly checks', () async {
      final item = state.retailItems.first;
      await stockDesk(state, item.id, 2);
      await state.recordRetailSale(
        item: item,
        quantity: 2,
        paymentMethod: PaymentMethod.telebirr,
        transactionRef: 'RTL-TX-123',
        customerName: 'Chala',
        customerPhone: '0922334455',
        cashierName: 'Cashier Martha',
      );

      final retailEvent = state.recentStaffActions.first;
      expect(retailEvent.category, equals(StaffActionCategory.retailSale));
      expect(retailEvent.title, contains(item.name));
      expect(retailEvent.stepTrail, contains('Quantity: 2'));
      expect(retailEvent.isPotentialMistake, isFalse);

      await state.recordShowerEntry(
        userCount: 3,
        paymentMethod: PaymentMethod.cash,
        cashierName: 'Cashier Martha',
      );

      final showerEvent = state.recentStaffActions.first;
      expect(showerEvent.category, equals(StaffActionCategory.showerService));
      expect(showerEvent.title, contains('3 Persons'));
      expect(showerEvent.stepTrail, contains('Users Count: 3 persons'));
    });

    test('correctBookingRecord modifies booking, adjusts state, and logs adminCorrection', () async {
      final pkg = state.packages.first;

      final booking = await state.registerWalkInGate(
        licensePlate: '3-A88888',
        customerPhone: '0911000000',
        carType: CarType.automobile,
        package: pkg,
        paymentMethod: PaymentMethod.cash,
        customTotalPrice: 400,
      );

      final beforeCount = state.recentStaffActions.length;

      await state.correctBookingRecord(
        bookingId: booking.id,
        newPlate: '3-A99999',
        newPrice: 450,
        newPaymentMethod: PaymentMethod.telebirr,
        adminName: 'Super Admin',
        reason: 'Typo by cashier during shift rush',
      );

      final updated = state.bookings.firstWhere((b) => b.id == booking.id);
      expect(updated.licensePlate, equals('3-A99999'));
      expect(updated.totalPrice, equals(450));
      expect(updated.payment.method, equals(PaymentMethod.telebirr));

      expect(state.recentStaffActions.length, equals(beforeCount + 1));
      final corrEvent = state.recentStaffActions.first;
      expect(corrEvent.category, equals(StaffActionCategory.adminCorrection));
      expect(corrEvent.title, contains('Admin Corrected Booking'));
      expect(corrEvent.stepTrail.any((s) => s.contains('3-A99999')), isTrue);
    });

    test('correctRetailSaleRecord updates sale, adjusts inventory, and logs correction', () async {
      final baseItem = state.retailItems.first;
      await state.addOrUpdateRetailItem(baseItem.copyWith(currentStock: 10));
      final initialStock = 10;

      final item = state.retailItems.firstWhere((i) => i.id == baseItem.id);
      await stockDesk(state, item.id, 2, restock: false);
      await state.recordRetailSale(
        item: item,
        quantity: 2,
        paymentMethod: PaymentMethod.cash,
        cashierName: 'Desk Cashier',
      );

      final sale = state.retailSales.first;
      await state.correctRetailSaleRecord(
        saleId: sale.id,
        newQuantity: 1, // Reduced by 1 -> should restore 1 item to stock
        newPaymentMethod: PaymentMethod.cbeBirr,
        adminName: 'Admin',
      );

      final updatedSale = state.retailSales.firstWhere((s) => s.id == sale.id);
      expect(updatedSale.quantity, equals(1));
      expect(updatedSale.paymentMethod, equals(PaymentMethod.cbeBirr));

      // The returned item is back on the desk card (the store handed out 2 earlier).
      expect(state.retailOnDesk('cashier', item.id), equals(1));
      final updatedItem = state.retailItems.firstWhere((i) => i.id == item.id);
      expect(updatedItem.currentStock, equals(initialStock - 2));

      final corrEvent = state.recentStaffActions.first;
      expect(corrEvent.category, equals(StaffActionCategory.adminCorrection));
      expect(corrEvent.title, contains('Admin Corrected Retail Sale'));
    });

    test('correctShowerRecord updates user count and amount', () async {
      await state.recordShowerEntry(
        userCount: 2,
        paymentMethod: PaymentMethod.cash,
        cashierName: 'Desk Cashier',
      );

      final record = state.showerRecords.first;
      await state.correctShowerRecord(
        recordId: record.id,
        newUserCount: 4,
        newTotalAmount: 200,
        newPaymentMethod: PaymentMethod.telebirr,
        adminName: 'Admin',
      );

      final updated = state.showerRecords.firstWhere((s) => s.id == record.id);
      expect(updated.userCount, equals(4));
      expect(updated.totalAmount, equals(200));
      expect(updated.paymentMethod, equals(PaymentMethod.telebirr));
    });

    testWidgets('BisheAiExecutiveSheet renders segmented 2-tab switch and event stream', (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final pkg = state.packages.first;
      // Create a couple of telemetry events
      await state.registerWalkInGate(
        licensePlate: '1-T77777',
        customerPhone: '0977889900',
        carType: CarType.automobile,
        package: pkg,
        paymentMethod: PaymentMethod.cash,
        customTotalPrice: 500,
      );

      await tester.pumpWidget(wrap(const BisheAiExecutiveSheet()));
      await tester.pumpAndSettle();

      // Check segmented tabs
      expect(find.text(state.tr('liveStaffTelemetry')), findsOneWidget);
      expect(find.text(state.tr('aiExecutiveChat')), findsOneWidget);

      // Tap on Live Staff Telemetry tab to view the live event stream
      await tester.tap(find.text(state.tr('liveStaffTelemetry')));
      await tester.pumpAndSettle();

      // In Tab 1 (Telemetry), event for 1-T77777 is visible
      expect(find.textContaining('1-T77777'), findsWidgets);
      expect(find.text(state.tr('fixStaffError')), findsOneWidget);

      // Filter chips should be present
      expect(find.textContaining(state.tr('filterAllEvents')), findsOneWidget);
      expect(find.textContaining('${state.tr('filterCarWash')} ('), findsOneWidget);
      expect(find.textContaining('${state.tr('filterCarpet')} ('), findsOneWidget);
    });

    test('registerWalkInGate detects negotiated price, computes discount, and logs mentor insight', () async {
      final pkg = state.packages.first;
      final catalogPrice = pkg.getPriceFor(CarType.automobile);
      final negotiatedPrice = catalogPrice - 80;

      await state.registerWalkInGate(
        licensePlate: '3-A44444',
        customerPhone: '0933333333',
        customerName: 'Dawit',
        carType: CarType.automobile,
        package: pkg,
        paymentMethod: PaymentMethod.cash,
        customTotalPrice: negotiatedPrice,
      );

      final event = state.recentStaffActions.first;
      expect(event.isNegotiatedPrice, isTrue);
      expect(event.catalogStandardPrice, equals(catalogPrice));
      expect(event.actualCollectedPrice, equals(negotiatedPrice));
      expect(event.effectiveDiscount, equals(80));
      expect(event.mentorInsight, contains('-80 ETB discount'));
      expect(event.coachingScript, contains('80 ETB discount'));
    });

    test('Admin governance actions log telemetry events across pricing, credentials, and commissions', () async {
      state.switchRole(UserRole.admin);

      // 1. Master Tariff Price Update
      final pkg = state.packages.first;
      await state.updateServicePrice(
        packageId: pkg.id,
        carType: CarType.automobile,
        newPrice: 750,
      );
      final priceEvent = state.recentStaffActions.first;
      expect(priceEvent.category, equals(StaffActionCategory.adminGovernance));
      expect(priceEvent.title, contains('Master Tariff Updated'));
      expect(priceEvent.catalogStandardPrice, equals(750));

      // 2. Staff Credential PIN Change
      await state.updateStaffCredential(
        id: 'STF-001',
        pin: '9988',
        fullName: 'Admin Sisay',
      );
      final pinEvent = state.recentStaffActions.first;
      expect(pinEvent.category, equals(StaffActionCategory.adminGovernance));
      expect(pinEvent.title, contains('Staff Security PIN Updated'));

      // 3. Monthly Commission Disbursement
      await state.disburseMonthlyCommission(
        startDate: DateTime.now().subtract(const Duration(days: 30)),
        endDate: DateTime.now(),
        periodLabel: 'November 2026',
        adminName: 'Super Admin',
        notes: 'Monthly commission payout',
      );
      final commEvent = state.recentStaffActions.first;
      expect(commEvent.category, equals(StaffActionCategory.adminGovernance));
      expect(commEvent.title, contains('Commission Disbursed'));
    });

    test('Station vitals pulse getters return computed metrics', () {
      expect(state.todayGrossRevenue, isA<double>());
      expect(state.averageTurnaroundMinutes, isA<double>());
      expect(state.todayComplianceScore, greaterThanOrEqualTo(0));
      expect(state.todayComplianceScore, lessThanOrEqualTo(100));
      expect(state.activeBaysSummary, isNotEmpty);
      expect(state.autonomousOperationalInsight, isNotEmpty);
    });

    testWidgets('BisheAiExecutiveSheet renders vitals pulse bar, mentor banner, negotiated chip, and opens Deep Audit Inspector', (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final pkg = state.packages.first;
      final catalogPrice = pkg.getPriceFor(CarType.automobile);
      final negotiatedPrice = catalogPrice - 100;

      // Register negotiated booking
      await state.registerWalkInGate(
        licensePlate: '3-B55555',
        customerPhone: '0955555555',
        customerName: 'Sara',
        carType: CarType.automobile,
        package: pkg,
        paymentMethod: PaymentMethod.cash,
        customTotalPrice: negotiatedPrice,
      );

      await tester.pumpWidget(wrap(const BisheAiExecutiveSheet()));
      await tester.pumpAndSettle();

      // Switch to Tab 1 (Live Staff Telemetry)
      await tester.tap(find.text(state.tr('liveStaffTelemetry')));
      await tester.pumpAndSettle();

      // Check Vitals Pulse Bar is visible
      expect(find.text(state.tr('stationVitalsRevenue')), findsOneWidget);
      expect(find.text(state.tr('stationVitalsTurnaround')), findsOneWidget);
      expect(find.text(state.tr('stationVitalsCompliance')), findsOneWidget);
      expect(find.text(state.tr('stationVitalsActiveBays')), findsOneWidget);

      // Check AI Mentor Banner is visible
      expect(find.text(state.tr('aiMentorTitle')), findsWidgets);

      // Check Negotiated Tag is visible on the card
      expect(find.textContaining('Negotiated:'), findsOneWidget);

      // Tap on the card to open Deep Event Audit Inspector Modal
      await tester.tap(find.textContaining('3-B55555').first);
      await tester.pumpAndSettle();

      // Deep Audit Inspector Sheet is displayed
      expect(find.text(state.tr('deepAuditInspector')), findsOneWidget);
      expect(find.textContaining(state.tr('auditOverviewTab')), findsOneWidget);
      expect(find.textContaining(state.tr('aiMentorTab')), findsOneWidget);
      expect(find.textContaining(state.tr('devStateDiffTab')), findsOneWidget);

      // Check Price Intelligence comparison metrics
      expect(find.text(state.tr('catalogStandardPrice')), findsOneWidget);
      expect(find.text(state.tr('actualCollectedPrice')), findsOneWidget);
      expect(find.text(state.tr('discountVariance')), findsOneWidget);

      // Switch to Tab 1: AI Mentor & Coaching
      await tester.tap(find.textContaining(state.tr('aiMentorTab')));
      await tester.pumpAndSettle();
      expect(find.text(state.tr('copyCoachingScript')), findsOneWidget);

      // Switch to Tab 2: Dev State Diff
      await tester.tap(find.textContaining(state.tr('devStateDiffTab')));
      await tester.pumpAndSettle();
      expect(find.text('Copy JSON'), findsOneWidget);
    });
  });
}
