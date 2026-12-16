import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/core/localization/app_strings.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_member.dart';
import 'package:bishe_car_wash/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:bishe_car_wash/features/admin/presentation/screens/accountant_dashboard_screen.dart';
import 'package:bishe_car_wash/features/admin/presentation/screens/pricing_management_screen.dart';
import 'package:bishe_car_wash/features/admin/presentation/screens/staff_management_screen.dart';
import 'package:bishe_car_wash/features/admin/presentation/screens/credentials_management_screen.dart';
import 'package:bishe_car_wash/features/admin/presentation/screens/commission_logs_screen.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/screens/financial_reports_view.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/screens/vehicle_history_screen.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_item.dart';

void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  TestWidgetsFlutterBinding.ensureInitialized();

  group('Admin Back Button & Monthly Washer Commission Payout Tests', () {
    late AppStateNotifier state;
    late WashRepositoryImpl repository;

    setUp(() async {
      repository = WashRepositoryImpl();
      state = AppStateNotifier(repository: repository);
      state.setSuperAdminStatus(true);
      await state.loadData();
    });

    Widget wrap(Widget screen) {
      return MaterialApp(
        home: AppStateProvider(
          notifier: state,
          child: screen,
        ),
      );
    }

    testWidgets('AdminDashboardScreen renders a back button in AppRoleHeader', (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(wrap(const AdminDashboardScreen()));
      await tester.pumpAndSettle();

      expect(find.byIcon(PhosphorIconsRegular.arrowLeft), findsWidgets);
    });

    testWidgets('AccountantDashboardScreen renders a back button in AppRoleHeader', (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(wrap(const AccountantDashboardScreen()));
      await tester.pumpAndSettle();

      expect(find.byIcon(PhosphorIconsRegular.arrowLeft), findsWidgets);
    });

    testWidgets('PricingManagementScreen renders back button with pop fallback', (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(wrap(const PricingManagementScreen()));
      await tester.pumpAndSettle();

      expect(find.byIcon(PhosphorIconsRegular.arrowLeft), findsOneWidget);
    });

    testWidgets('StaffManagementScreen renders back button with pop fallback', (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(wrap(const StaffManagementScreen()));
      await tester.pumpAndSettle();

      expect(find.byIcon(PhosphorIconsRegular.arrowLeft), findsOneWidget);
    });

    testWidgets('CredentialsManagementScreen renders back button with pop fallback', (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(wrap(const CredentialsManagementScreen()));
      await tester.pumpAndSettle();

      expect(find.byIcon(PhosphorIconsRegular.arrowLeft), findsOneWidget);
    });

    testWidgets('CommissionLogsScreen renders back button with pop fallback', (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(wrap(const CommissionLogsScreen()));
      await tester.pumpAndSettle();

      expect(find.byIcon(PhosphorIconsRegular.arrowLeft), findsOneWidget);
    });

    testWidgets('FinancialReportsView renders back button when not embedded', (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(wrap(const FinancialReportsView(isEmbedded: false)));
      await tester.pumpAndSettle();

      expect(find.byIcon(PhosphorIconsRegular.arrowLeft), findsOneWidget);
    });

    testWidgets('VehicleHistoryScreen renders back button', (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(wrap(const VehicleHistoryScreen()));
      await tester.pumpAndSettle();

      expect(find.byIcon(PhosphorIconsRegular.arrowLeft), findsOneWidget);
    });

    test('Monthly Commission Payout: calculations, date-range filtering, and disbursement', () async {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month, now.day);

      // Register and complete a walk-in car wash
      final booking = await state.registerWalkIn(
        customerName: 'Monthly Washer Test',
        licensePlate: 'MTH-9988',
        customerPhone: '0911002233',
        carType: CarType.automobile,
        package: state.packages.first,
        paymentMethod: PaymentMethod.cash,
        customTotalPrice: 1000.0,
      );
      await state.updateWashStatus(booking.id, WashStatus.completed);
      await state.processPayment(bookingId: booking.id, method: PaymentMethod.cash, amount: 1000.0);

      // Check pool calculation for the month:
      // Option A VAT on 1000 ETB car wash: Net = 850 ETB. Team Commission at 15%: 850 * 0.15 = 127.50 ETB
      final pool = state.getCommissionPoolForDateRange(startOfMonth, endOfMonth);
      expect(pool, closeTo(127.50, 0.01));

      // Check per-washer breakdown
      final washerShares = state.getWasherCommissionsForDateRange(startOfMonth, endOfMonth);
      expect(washerShares.isNotEmpty, isTrue);

      // Verify period payout is initially not paid
      expect(state.isPeriodCommissionPaid(startOfMonth, endOfMonth), isFalse);

      // Disburse monthly commission
      final payout = await state.disburseMonthlyCommission(
        startDate: startOfMonth,
        endDate: endOfMonth,
        periodLabel: 'November 2026',
        adminName: 'Super Admin',
        notes: 'Monthly payout for Bishoftu team',
      );

      expect(payout.totalAmountETB, closeTo(127.50, 0.01));
      expect(state.monthlyCommissionPayouts.length, equals(1));
      expect(state.isPeriodCommissionPaid(startOfMonth, endOfMonth), isTrue);

      final fetchedPayout = state.getPeriodCommissionPayout(startOfMonth, endOfMonth);
      expect(fetchedPayout, isNotNull);
      expect(fetchedPayout!.disbursedBy, equals('Super Admin'));
    });

    test('Retail item RTL-003 has exact Amharic name የአረፋ ጎማ ማድመቂያ from uploaded price list', () {
      final defaultItems = RetailItem.getDefaultOfficialItems();
      final item = defaultItems.firstWhere((i) => i.id == 'RTL-003');
      expect(item.name, equals('Foaming Tire Cleaner Darkener spray'));
      expect(item.nameAmharic, equals('የአረፋ ጎማ ማድመቂያ'));
      expect(item.sellingPriceEtb, equals(1200.0));
    });

    test('All new monthly commission localization keys have EN, OM, AM translations', () {
      final keys = [
        'monthlyCommissionPayout',
        'thisMonth',
        'lastMonth',
        'disburseMonthlyCommission',
        'monthlyCommissionPaidSuccess',
        'monthlyCommissionAlreadyPaid',
        'confirmMonthlyCommissionDialog',
        'payoutPeriodLabel',
      ];

      for (final key in keys) {
        state.setLanguage('EN');
        final en = state.tr(key);
        expect(en.isNotEmpty, isTrue, reason: 'EN empty for $key');

        state.setLanguage('OM');
        final om = state.tr(key);
        expect(om.isNotEmpty, isTrue, reason: 'OM empty for $key');

        state.setLanguage('AM');
        final am = state.tr(key);
        expect(am.isNotEmpty, isTrue, reason: 'AM empty for $key');
      }
    });
  });
}
