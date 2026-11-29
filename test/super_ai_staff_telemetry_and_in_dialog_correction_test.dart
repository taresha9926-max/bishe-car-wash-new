import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

    test('Trilingual translations exist for all 11 Super AI Telemetry keys', () {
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

      final updatedItem = state.retailItems.firstWhere((i) => i.id == item.id);
      expect(updatedItem.currentStock, equals(initialStock - 1));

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
      expect(find.textContaining(state.tr('filterBookings')), findsOneWidget);
      expect(find.textContaining(state.tr('filterPayments')), findsOneWidget);
    });
  });
}
