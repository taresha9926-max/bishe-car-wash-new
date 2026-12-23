import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/core/constants/app_theme.dart';
import 'package:bishe_car_wash/core/localization/app_strings.dart';
import 'package:bishe_car_wash/features/admin/domain/models/daily_financial_closing.dart';
import 'package:bishe_car_wash/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/cashier/presentation/screens/cashier_dashboard_screen.dart';
import 'package:bishe_car_wash/features/cashier/presentation/screens/daily_closing_dialog.dart';
import 'package:bishe_car_wash/features/manager/presentation/screens/operational_manager_dashboard_screen.dart';

class _MissingOtpClosingRepository extends WashRepositoryImpl {
  @override
  Future<List<DailyFinancialClosing>> getDailyFinancialClosings() async {
    final now = DateTime.now();
    return [
      DailyFinancialClosing(
        id: 'closing-${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}-night',
        closingDate: now,
        closedAt: now,
        cashierName: 'Dawit Manager',
        grossRevenue: 1000,
        cashRevenue: 1000,
        digitalRevenue: 0,
        providerBreakdown: const {'Cash': 1000},
        carsWashedCount: 2,
        commissionPool: 150,
        netStationProfit: 850,
        cashDeposited: 0,
        pettyCashExpenses: 0,
        cashRemaining: 1000,
        washerDividends: const {'Abebe': 150},
        shiftType: 'night',
        closedByRole: 'manager',
        handoverTo: 'Admin / Owner',
        handoverCashAmount: 1000,
        isHandoverAccepted: false,
        handoverMethod: 'admin_otp',
        handoverOtp: null, // Simulates missing/empty OTP from stale DB row
      ),
    ];
  }
}

void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  group('Requirement 1: Commission recorded automatically at each payment (no disburse step)', () {
    late AppStateNotifier state;
    setUp(() async {
      state = AppStateNotifier(repository: WashRepositoryImpl());
      await state.loadData();
    });

    Future<void> washAndPay(String plate, double price) async {
      final b = await state.registerWalkIn(
        customerName: 'Driver $plate',
        licensePlate: plate,
        customerPhone: '0911000000',
        carType: CarType.automobile,
        package: state.packages.first,
        paymentMethod: PaymentMethod.cash,
        customTotalPrice: price,
      );
      await state.updateWashStatus(b.id, WashStatus.completed);
      await state.processPayment(bookingId: b.id, method: PaymentMethod.cash, amount: price);
    }

    test('Paid records the commission right away, car after car, and resets cleanly', () async {
      state.switchRole(UserRole.cashier);
      await washAndPay('OR-10101', 1000);

      // Post-15%-VAT commission: 1000 * 0.85 * 0.15 = 127.5, recorded at Paid
      expect(state.teamCommissionPoolTodayETB, 127.5);
      expect(state.isDailyCommissionDisbursedToday, isTrue);
      expect(state.undisbursedCommissionPoolTodayETB, 0.0);
      expect(state.requiresDailyCommissionDisbursementBeforeClosing, isFalse);

      // A second car is recorded too: 1500 * 0.85 * 0.15 = 191.25
      await washAndPay('OR-20202', 500);
      expect(state.teamCommissionPoolTodayETB, 191.25);
      expect(state.undisbursedCommissionPoolTodayETB, 0.0);
      expect(state.isDailyCommissionDisbursedToday, isTrue);

      await state.clearAllBookings();
      expect(state.isDailyCommissionDisbursedToday, isFalse);
      expect(state.requiresDailyCommissionDisbursementBeforeClosing, isFalse);
    });

    test('Each desk records only its own collections: Cashier day, Manager night', () async {
      state.switchRole(UserRole.cashier);
      await washAndPay('OR-30303', 1000);
      expect(state.shiftCommissionPoolTodayETB, 127.5);
      final washer = state.availableWashers.first;
      final afterCashier = state.getWasherAttendanceForDate(washer.id, DateTime.now())!.commissionEarnedETB;
      expect(afterCashier, greaterThan(0));
      await state.confirmDailyClosing(cashierName: 'Cashier', shiftType: 'day', closedByRole: 'cashier');

      // Manager: the Cashier's collections are not his.
      state.switchRole(UserRole.manager);
      expect(state.shiftCommissionPoolTodayETB, 0.0);

      // He washes and collects one car (500): only that car's commission is his, recorded at Paid.
      await washAndPay('OR-40404', 500);
      expect(state.shiftCommissionPoolTodayETB, 63.75);
      expect(state.undisbursedCommissionPoolTodayETB, 0.0);
      final managerShare = state.washerDividendsThisShift[washer.id]!.earnedETB;

      // Washer total = Cashier's share + Manager's share (nothing recorded twice).
      final total = state.getWasherAttendanceForDate(washer.id, DateTime.now())!.commissionEarnedETB;
      expect(total, closeTo(afterCashier + managerShare, 0.01));
      expect(state.teamCommissionPoolTodayETB, 191.25);
    });

    test('Rush day: both desks collect in the day shift, each records only its own', () async {
      state.switchRole(UserRole.cashier);
      await washAndPay('OR-50505', 1000);
      state.switchRole(UserRole.manager);
      await washAndPay('OR-60606', 500);

      state.switchRole(UserRole.cashier);
      expect(state.shiftCommissionPoolTodayETB, 127.5);
      expect(state.isDailyCommissionDisbursedToday, isTrue);
      state.switchRole(UserRole.manager);
      expect(state.shiftCommissionPoolTodayETB, 63.75);
      expect(state.isDailyCommissionDisbursedToday, isTrue);
      expect(state.teamCommissionPoolTodayETB, 191.25);
    });

    test('A recorded payout survives a reload of the desk', () async {
      final repo = WashRepositoryImpl();
      final desk1 = AppStateNotifier(repository: repo);
      await desk1.loadData();
      desk1.switchRole(UserRole.cashier);
      final b = await desk1.registerWalkIn(
        customerName: 'Reload Driver',
        licensePlate: 'OR-70707',
        customerPhone: '0911000001',
        carType: CarType.automobile,
        package: desk1.packages.first,
        paymentMethod: PaymentMethod.cash,
        customTotalPrice: 1000,
      );
      await desk1.updateWashStatus(b.id, WashStatus.completed);
      await desk1.processPayment(bookingId: b.id, method: PaymentMethod.cash, amount: 1000);
      await Future<void>.delayed(Duration.zero);

      final desk2 = AppStateNotifier(repository: repo);
      await desk2.loadData();
      desk2.switchRole(UserRole.cashier);
      expect(desk2.isDailyCommissionDisbursedToday, isTrue);
      expect(desk2.requiresDailyCommissionDisbursementBeforeClosing, isFalse);
    });

    testWidgets('Cashier closing opens straight away (no disburse prompt)', (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      state.switchRole(UserRole.cashier);
      await washAndPay('AA-77889', 400);

      await tester.pumpWidget(
        AppStateProvider(
          notifier: state,
          child: MaterialApp(theme: AppTheme.lightTheme, home: const CashierDashboardScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('station_bottom_tab_1')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text(state.tr('confirmDailyClosing')));
      await tester.tap(find.text(state.tr('confirmDailyClosing')));
      await tester.pumpAndSettle();

      expect(find.text(state.tr('commissionDisburseRequiredDesc')), findsNothing);
      expect(find.byType(DailyClosingDialog), findsOneWidget);
      expect(state.isDailyCommissionDisbursedToday, isTrue);
    });

    testWidgets('Night Shift DailyClosingDialog is never locked by commission', (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      state.switchRole(UserRole.manager);
      final car = await state.registerWalkIn(
        customerName: 'Evening SUV',
        licensePlate: 'AA-55667',
        customerPhone: '0911223344',
        carType: CarType.minibus,
        package: state.packages.first,
        paymentMethod: PaymentMethod.cash,
        customTotalPrice: 600,
      );
      await state.updateWashStatus(car.id, WashStatus.completed);
      await state.processPayment(bookingId: car.id, method: PaymentMethod.cash, amount: 600);

      await tester.pumpWidget(
        AppStateProvider(
          notifier: state,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: DailyClosingDialog(isManagerClosing: true)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(state.tr('commissionDisburseRequiredTitle')), findsNothing);
      expect(state.isDailyCommissionDisbursedToday, isTrue);
      await tester.ensureVisible(find.text(state.tr('confirmDailyClosing')));
      expect(find.text(state.tr('confirmDailyClosing')), findsOneWidget);
    });
  });

  group('Requirement 2: Strict Fail-Closed OTP Verification & Cloud Meta Persistence', () {
    test('Hides pending OTP prompt and rejects any OTP when stored handoverOtp is null/empty (no auto-approval)', () async {
      final state = AppStateNotifier(repository: _MissingOtpClosingRepository());
      await state.loadData();

      // Without a non-empty OTP, Admin dashboard must NOT show a pending handover banner
      expect(state.pendingAdminNightHandover, isNull);
      expect(state.latestNightClosing, isNotNull);
      expect(state.latestNightClosing!.handoverOtp, isNull);
      expect(state.latestNightClosing!.isHandoverAccepted, isFalse);

      final wrongAttempt = await state.acceptAdminHandover(
        adminName: 'Admin Owner',
        enteredOtp: '0000',
        shiftType: 'night',
      );
      expect(wrongAttempt, isFalse);
      expect(state.latestNightClosing!.isHandoverAccepted, isFalse);

      final blankAttempt = await state.acceptAdminHandover(
        adminName: 'Admin Owner',
        enteredOtp: '',
        shiftType: 'night',
      );
      expect(blankAttempt, isFalse);
      expect(state.latestNightClosing!.isHandoverAccepted, isFalse);
    });

    test('Supabase closing [HANDOVER_META] notes encoding preserves OTP & custody metadata round-trip', () {
      final now = DateTime.now();
      final original = DailyFinancialClosing(
        id: 'closing-2026-11-10-night',
        closingDate: now,
        closedAt: now,
        cashierName: 'Dawit Manager',
        grossRevenue: 1500,
        cashRevenue: 900,
        digitalRevenue: 600,
        providerBreakdown: const {'Cash': 900, 'Telebirr': 600},
        carsWashedCount: 3,
        carpetsCleanedCount: 1,
        carpetRevenue: 400,
        showerUsersCount: 2,
        showerRevenue: 200,
        totalTipsAmount: 50,
        commissionPool: 225,
        netStationProfit: 1275,
        cashDeposited: 100,
        pettyCashExpenses: 50,
        cashRemaining: 750,
        washerDividends: const {'Abebe': 225},
        notes: 'Shift balanced cleanly',
        shiftType: 'night',
        closedByRole: 'manager',
        handoverTo: 'Admin / Owner',
        handoverCashAmount: 750,
        carriedCashAmount: 300,
        isHandoverAccepted: false,
        handoverMethod: 'admin_otp',
        handoverOtp: '7492',
      );

      final encoded = SupabaseWashRepositoryImpl.encodeClosingNotesWithMeta(original);
      expect(SupabaseWashRepositoryImpl.extractCleanNotes(encoded), 'Shift balanced cleanly');

      final baseFromDbRow = DailyFinancialClosing(
        id: original.id,
        closingDate: now,
        closedAt: now,
        cashierName: original.cashierName,
        grossRevenue: original.grossRevenue,
        cashRevenue: original.cashRevenue,
        digitalRevenue: original.digitalRevenue,
        providerBreakdown: original.providerBreakdown,
        carsWashedCount: original.carsWashedCount,
        commissionPool: original.commissionPool,
        netStationProfit: original.netStationProfit,
        cashDeposited: original.cashDeposited,
        pettyCashExpenses: original.pettyCashExpenses,
        cashRemaining: original.cashRemaining,
        washerDividends: original.washerDividends,
        notes: SupabaseWashRepositoryImpl.extractCleanNotes(encoded),
        shiftType: 'night',
      );

      final hydrated = SupabaseWashRepositoryImpl.applyHandoverMetaToClosing(baseFromDbRow, encoded);
      expect(hydrated.handoverOtp, '7492');
      expect(hydrated.handoverCashAmount, 750);
      expect(hydrated.carriedCashAmount, 300);
      expect(hydrated.handoverMethod, 'admin_otp');
      expect(hydrated.isHandoverAccepted, isFalse);
      expect(hydrated.notes, 'Shift balanced cleanly');
      expect(hydrated.carpetRevenue, 400);
      expect(hydrated.showerRevenue, 200);
    });

    testWidgets('Admin UI rejects wrong Night OTP and accepts only exact 4-digit OTP', (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final state = AppStateNotifier(repository: WashRepositoryImpl());
      await state.loadData();
      state.switchRole(UserRole.admin);

      final closing = await state.confirmDailyClosing(
        cashierName: 'Dawit Manager',
        shiftType: 'night',
        closedByRole: 'manager',
        handoverTo: 'Admin / Owner',
      );
      expect(closing.handoverOtp, isNotNull);
      // The night closing closes the day: only the Super Admin accepts it.
      state.setSuperAdminStatus(true);

      await tester.pumpWidget(
        AppStateProvider(
          notifier: state,
          child: MaterialApp(theme: AppTheme.lightTheme, home: const AdminDashboardScreen()),
        ),
      );
      await tester.pumpAndSettle();

      // Wrong OTP '0000' -> strictly rejected
      final otpField = find.byType(TextField).first;
      await tester.enterText(otpField, '0000');
      await tester.tap(find.text(state.tr('confirmManagerNightCash')));
      await tester.pumpAndSettle();

      expect(state.pendingAdminNightHandover, isNotNull);
      expect(find.text(state.tr('invalidOtpCode')), findsOneWidget);

      // Exact OTP -> accepted!
      await tester.enterText(otpField, closing.handoverOtp!);
      await tester.tap(find.text(state.tr('confirmManagerNightCash')));
      await tester.pumpAndSettle();

      expect(state.pendingAdminNightHandover, isNull);
      expect(state.latestNightClosing?.isHandoverAccepted, isTrue);
    });
  });

  group('Requirement 3 & 4: Operational Manager Mirror & Streamlined Admin 3-Tab Desk', () {
    testWidgets('Operational Manager mirrors Cashier Money Tab and includes Station Shower in Team Tab', (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final state = AppStateNotifier(repository: WashRepositoryImpl());
      await state.loadData();
      state.switchRole(UserRole.manager);

      await tester.pumpWidget(
        AppStateProvider(
          notifier: state,
          child: MaterialApp(theme: AppTheme.lightTheme, home: const OperationalManagerDashboardScreen()),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Tab 1 (Money & Handover)
      await tester.tap(find.byKey(const ValueKey('station_bottom_tab_1')));
      await tester.pumpAndSettle();

      expect(find.text(state.tr('physicalCashInDrawer')), findsOneWidget);
      expect(find.text(state.tr('depositCashToBank')), findsOneWidget);
      expect(find.text(state.tr('logPettyCash')), findsOneWidget);
      // His own digital tile + the day cashier's collections card (kept apart).
      expect(find.text(state.tr('digitalMoneyTransfer')), findsNWidgets(2));
      expect(find.byKey(const Key('manager_cashier_collections')), findsOneWidget);
      expect(find.text(state.tr('dailyFinancialReportsTab')), findsOneWidget);
      // Handover custody card stays hidden until Cashier actually hands over cash
      expect(find.text(state.tr('dayShiftHandoverCashLabel')), findsNothing);
      // Bottom tab 3 is Wash History (4 tabs total; Shower lives in top 4-card bar)
      expect(find.byKey(const ValueKey('station_bottom_tab_4')), findsNothing);

      // Switch to Tab 2 (Daily Washer Pool) -> Washer hub visible
      await tester.tap(find.byKey(const ValueKey('station_bottom_tab_2')));
      await tester.pumpAndSettle();
      expect(find.text(state.tr('commissionAutoRecorded')), findsOneWidget);
      expect(find.text(state.tr('assignedCommissionShare')), findsNothing);

      // Tap Top Shower Card -> Station Shower card expanded alone
      await tester.tap(find.byKey(const ValueKey('desk_service_card_shower')));
      await tester.pumpAndSettle();
      expect(find.text(state.tr('stationShowerService')), findsAtLeastNWidgets(2));
      expect(find.textContaining(state.tr('recordShowerEntry')), findsAtLeastNWidgets(1));
    });

    testWidgets('Streamlined 3-Tab Admin renders cleanly on mobile without Secondary Admin badge leaks', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final state = AppStateNotifier(repository: WashRepositoryImpl());
      await state.loadData();
      state.switchRole(UserRole.admin); // Non-Super Admin

      await tester.pumpWidget(
        AppStateProvider(
          notifier: state,
          child: MaterialApp(theme: AppTheme.lightTheme, home: const AdminDashboardScreen()),
        ),
      );
      await tester.pumpAndSettle();

      // "At a glance" home: no tab bar; 5 detail tiles replace the old tabs
      expect(find.byType(Tab), findsNothing);
      for (final id in ['money', 'team', 'catalog', 'customers', 'history']) {
        expect(find.byKey(ValueKey('admin_section_$id')), findsOneWidget);
      }
      expect(find.text(state.tr('needsYourAction')), findsOneWidget);
      expect(find.text(state.tr('secondaryAdminRoleBadge')), findsOneWidget);
      expect(find.text(state.tr('superAdminRoleBadge')), findsNothing);
      expect(find.text(state.tr('executiveMetricsTitle')), findsNothing);
      expect(find.text(state.tr('digitalVsCashLabel')), findsNothing);
      expect(find.text(state.tr('washerCrewAttendanceLabel')), findsNothing);
      expect(find.text(state.tr('cashVsDigital')), findsNothing);

      Future<void> openSection(String id) async {
        final tile = find.byKey(ValueKey('admin_section_$id'));
        await tester.ensureVisible(tile);
        await tester.pumpAndSettle();
        await tester.tap(tile);
        await tester.pumpAndSettle();
        // First tap shows what is inside the tile; the second tap opens it.
        await tester.tap(tile);
        await tester.pumpAndSettle();
      }

      Future<void> backToOverview() async {
        await tester.ensureVisible(find.byKey(const ValueKey('admin_back_to_overview')));
        await tester.tap(find.byKey(const ValueKey('admin_back_to_overview')));
        await tester.pumpAndSettle();
      }

      // Money & reports: P&L lives here
      await openSection('money');
      expect(find.text(state.tr('pnlStatementTitle')), findsOneWidget);
      await backToOverview();

      // Prices & stock
      await openSection('catalog');
      expect(find.text(state.tr('masterPricingAndInventory')), findsOneWidget);
      await backToOverview();

      // Team & payroll
      await openSection('team');
      expect(find.text(state.tr('clearAllBookings')), findsNothing); // Hidden for Secondary Admin
      // Redundant Weekly Washer Commission Report card below matrix is intentionally removed
      expect(find.text(state.tr('weeklyCommissionReport')), findsNothing);
      expect(find.text(state.tr('adminWasherHubTitle')), findsOneWidget);
      await backToOverview();

      // History: Clear All stays hidden for a Secondary Admin
      await openSection('history');
      expect(find.text(state.tr('clearAllBookings')), findsNothing);
      await backToOverview();

      Future<void> openTab(String section, String tab) async {
        final t = find.byKey(ValueKey('admin_tab_${section}_$tab'));
        await tester.ensureVisible(t);
        await tester.pumpAndSettle();
        await tester.tap(t);
        await tester.pumpAndSettle();
      }

      // Customers & credit: credit accounts first, then hotline & SMS and TikTok reels tabs
      await openSection('customers');
      expect(find.byKey(const ValueKey('admin_credit_summary')), findsOneWidget);
      await openTab('customers', 'hotline');
      expect(find.text(state.tr('smsAndHotlineTitle')), findsOneWidget);
      await openTab('customers', 'reels');
      expect(find.text(state.tr('tiktokReelsCardTitle')), findsOneWidget);
      await backToOverview();

      // Money → Digital payments holds the bank SMS & receipts check
      await openSection('money');
      await openTab('money', 'payments');
      expect(find.text(state.tr('digitalReceiptsTitle')), findsOneWidget);
    });

    test('All new trilingual localization keys exist and are distinct in EN, OM, AM', () {
      const newKeys = [
        'commissionDisburseRequiredTitle',
        'commissionDisburseRequiredDesc',
        'goToTeamAndDisburse',
        'disburseNowAndUnlockClosing',
        'remainingCommissionPool',
        'enterFourDigitManagerOtpError',
        'otpMissingOrCorruptError',
        'adminTabOverviewCash',
        'adminTabPricingTeam',
        'adminTabCustomersAds',
        'superAdminRoleBadge',
        'secondaryAdminRoleBadge',
        'filterByDate',
        'executiveMetricsTitle',
        'netMarginLabel',
        'digitalVsCashLabel',
        'washerCrewAttendanceLabel',
        'onDutyCountLabel',
        'totalWashersLabel',
        'teamPoolLabel',
        'pnlStatementTitle',
        'pnlStatementSub',
        'profitableBadge',
        'deficitBadge',
        'grossRevenueRow',
        'cogsRow',
        'washerCommissionSub',
        'consumablesSub',
        'grossOperatingProfitRow',
        'opexRow',
        'pettyCashOpexSub',
        'netOperatingProfitRow',
        'salaryReserveRow',
        'netRetainedProfitRow',
        'washHistoryAuditDesc',
        'financialReportsAuditDesc',
        'editTariffsInventorySub',
        'dailyTodayFilter',
        'weeklyReportFilter',
        'periodReportFilter',
        'pendingDayOtpBadge',
        'reconciledBadge',
        'dayShiftActiveBadge',
        'pendingVaultSealBadge',
        'sealedInVaultBadge',
        'nightShiftActiveBadge',
        'secondaryApprovalsAwaiting',
        'submittedForSuperApproval',
        'approveAction',
        'rejectAction',
        'pendingReviewBadge',
        'smsAndHotlineTitle',
        'hotlineBookingLabel',
        'cashierSmsPhoneLabel',
        'updateAction',
        'tiktokReelsCardTitle',
        'manageReelsBtn',
        'reelsActiveSuffix',
      ];

      for (final key in newKeys) {
        final en = AppStrings.get(key, AppLanguage.en);
        final om = AppStrings.get(key, AppLanguage.om);
        final am = AppStrings.get(key, AppLanguage.am);
        expect(en, isNot(equals(key)), reason: 'Missing EN for $key');
        expect(om, isNot(equals(key)), reason: 'Missing OM for $key');
        expect(om, isNot(equals(en)), reason: 'Untranslated OM for $key');
        expect(am, isNot(equals(key)), reason: 'Missing AM for $key');
        expect(am, isNot(equals(en)), reason: 'Untranslated AM for $key');
      }
    });
  });
}
