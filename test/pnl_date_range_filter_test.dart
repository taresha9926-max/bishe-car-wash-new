import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/core/constants/app_theme.dart';
import 'package:bishe_car_wash/core/widgets/financial_pnl_statement_card.dart';
import 'package:bishe_car_wash/features/admin/presentation/screens/accountant_dashboard_screen.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';

void main() {
  // These tests cover the pay rules used before 15 Dec 2026 (shared pool, VAT on
  // every car wash). The new rules are tested in pay_rules_v2_test.dart.
  setUp(() => FinancialTotalsService.payRulesV2From = DateTime(2100));
  tearDown(() => FinancialTotalsService.payRulesV2From = FinancialTotalsService.defaultPayRulesV2From);

  group('P&L Statement Date Range Filter Tests', () {
    late AppStateNotifier state;

    setUp(() async {
      state = AppStateNotifier(repository: WashRepositoryImpl());
      await state.loadData();
    });

    testWidgets('Accountant P&L tab renders Date Range filter toolbar and switches periods cleanly', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        AppStateProvider(
          notifier: state,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const AccountantDashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open "Financial statements" (was Tab 3: P&L Statement)
      final sectionTile = find.byKey(const ValueKey('acct_section_statements'));
      await tester.ensureVisible(sectionTile);
      await tester.pumpAndSettle();
      await tester.tap(sectionTile);
      await tester.pumpAndSettle();

      // Verify all 3 Date Range Filter chips are present: Today, All Time, Custom Range
      expect(find.text(state.tr('filterToday')), findsOneWidget);
      expect(find.text(state.tr('filterAllTime')), findsOneWidget);
      expect(find.text(state.tr('filterCustomRange')), findsOneWidget);

      // Default is Today (1-day daily accrual)
      expect(find.text('TODAY NET OPERATING PROFIT (EBITDA)'), findsOneWidget);
      expect(find.textContaining('DAILY ACCRUED OPERATING OVERHEADS'), findsOneWidget);

      // Tap 'All Time'
      await tester.tap(find.text(state.tr('filterAllTime')));
      await tester.pumpAndSettle();

      // Verify header switches to all-time benchmark
      expect(find.text('ALL TIME NET OPERATING PROFIT (EBITDA)'), findsOneWidget);
      expect(find.textContaining('FULL MONTHLY'), findsOneWidget);

      // Tap 'Today' back
      await tester.tap(find.text(state.tr('filterToday')));
      await tester.pumpAndSettle();

      expect(find.text('TODAY NET OPERATING PROFIT (EBITDA)'), findsOneWidget);
      expect(find.textContaining('DAILY ACCRUED OPERATING OVERHEADS'), findsOneWidget);
    });

    testWidgets('FinancialPnlStatementCard correctly prorates facility rent and salary reserve by rangeDays', (tester) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Render 1-day card
      await tester.pumpWidget(
        AppStateProvider(
          notifier: state,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: FinancialPnlStatementCard(
                state: state,
                isMobile: false,
                totalRevenue: 5000.0,
                vatDeducted: 750.0,
                commissionPool: 750.0,
                totalPettyCash: 200.0,
                totalSupplies: 150.0,
                rangeDays: 1,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1-day share of the monthly expenses
      expect(find.textContaining('• 1 ${state.tr('pnlDaysWord')}'), findsWidgets);

      // Render 30-day card
      await tester.pumpWidget(
        AppStateProvider(
          notifier: state,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: FinancialPnlStatementCard(
                state: state,
                isMobile: false,
                totalRevenue: 150000.0,
                vatDeducted: 22500.0,
                commissionPool: 22500.0,
                totalPettyCash: 6000.0,
                totalSupplies: 4500.0,
                rangeDays: 30,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('• 30 ${state.tr('pnlDaysWord')}'), findsOneWidget);
      expect(find.text(state.tr('salaryReserveRow')), findsOneWidget);
    });
  });
}
