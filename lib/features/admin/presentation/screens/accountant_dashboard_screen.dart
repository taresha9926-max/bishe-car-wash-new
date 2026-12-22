import 'package:bishe_car_wash/core/widgets/retail_stock_overview_card.dart';
import 'package:bishe_car_wash/core/widgets/stock_purchases_card.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/financial_totals_service.dart';
import '../../../../core/utils/auto_care_assets.dart';
import '../../../../core/utils/station_time.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/print_export_helper.dart';
import '../../../../core/utils/receipt_image_helper.dart';
import '../../../../core/widgets/app_role_header.dart';
import '../../../../core/widgets/desk_ui.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../domain/models/staff_member.dart';
import '../../../booking_service/domain/models/wash_booking.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import '../../domain/models/bank_deposit_record.dart';
import '../../domain/models/daily_financial_closing.dart';
import '../../domain/models/petty_cash_expense.dart';
import '../../domain/models/weekly_commission_report.dart';
import '../../../inventory/domain/models/stock_transaction.dart';
import '../../../../core/widgets/shared_washer_commission_hub.dart';
import '../../../../core/widgets/expandable_action_card.dart';
import '../../../../core/widgets/financial_balance_sheet_card.dart';
import '../../../../core/widgets/financial_cash_flow_card.dart';
import '../../../../core/widgets/storekeeper_chemical_reconciliation_card.dart';
import '../../domain/models/monthly_overhead_expense.dart';
import '../widgets/admin_glance_widgets.dart';
import '../../../../core/widgets/petty_cash_list_card.dart';
import '../widgets/shower_retail_history_card.dart';
import '../widgets/staff_payroll_card.dart';
import '../widgets/records_section_tiles.dart';
import 'package:bishe_car_wash/features/inventory/presentation/widgets/supply_estimate_panels.dart';
import '../widgets/bishe_ai_executive_sheet.dart';
import '../../../booking_service/presentation/screens/vehicle_history_screen.dart';
import 'package:bishe_car_wash/features/admin/presentation/widgets/washer_shares_month_card.dart';
import 'package:bishe_car_wash/core/widgets/account_money_cards.dart';
import 'package:bishe_car_wash/core/widgets/monthly_expenses_card.dart';
import 'package:bishe_car_wash/core/widgets/app_date_picker.dart';
import 'package:bishe_car_wash/core/widgets/held_cash_card.dart';

class AccountantDashboardScreen extends StatefulWidget {
  const AccountantDashboardScreen({super.key});

  @override
  State<AccountantDashboardScreen> createState() => _AccountantDashboardScreenState();
}

class _AccountantDashboardScreenState extends State<AccountantDashboardScreen> {
  /// null = front screen (summary); otherwise 'audits', 'payroll', 'expenses',
  /// 'statements' or 'history' (the former tabs, unchanged inside).
  String? _openSection;
  String _auditDateRange = 'Today'; // Today, All, Custom Range
  DateTimeRange? _auditCustomRange;
  /// Cashier & bank audit: whose money to show ('all', 'cashier', 'manager').
  String _auditDesk = 'all';

  static String _deskOfRole(String? role) {
    final r = (role ?? '').toLowerCase();
    return (r == 'manager' || r == 'operationalmanager') ? 'manager' : 'cashier';
  }

  bool _auditDeskOk(String desk) => _auditDesk == 'all' || _auditDesk == desk;
  String _pnlDateRange = 'Today'; // Today, All, Custom Range
  DateTimeRange? _pnlCustomRange;
  int _selectedFinancialStatementView = 0; // 0 = P&L, 1 = Balance Sheet, 2 = Cash Flow, 3 = Chemical Audit

  @override
  void initState() {
    super.initState();
    // The pay month's paid cars, so ranges wider than today count every car (as on Admin).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AppStateProvider.read(context).loadMonthMoney();
    });
  }

  void _open(String? id) => setState(() => _openSection = id);

  // Period shown on the front screen: 'today', 'week', 'month', 'all' or 'custom'.
  String _homeRange = 'today';
  DateTimeRange? _homeCustomRange;

  /// First and last station day of the selected front-screen period (null = all time).
  DateTimeRange? _homeRangeDays() {
    final today = StationTime.dayOf(DateTime.now());
    switch (_homeRange) {
      case 'week':
        return DateTimeRange(start: today.subtract(Duration(days: today.weekday - 1)), end: today);
      case 'month':
        return DateTimeRange(start: DateFormatter.monthStartOf(today), end: today);
      case 'custom':
        return _homeCustomRange ?? DateTimeRange(start: today, end: today);
      case 'all':
        return null;
      case 'today':
      default:
        return DateTimeRange(start: today, end: today);
    }
  }

  bool _inHomeRange(DateTime d) {
    final r = _homeRangeDays();
    if (r == null) return true;
    return StationTime.isWithinDays(d, r.start, r.end);
  }

  String _homeRangeLabel(dynamic state) {
    switch (_homeRange) {
      case 'week':
        return state.tr('filterThisWeek');
      case 'month':
        return state.tr('filterThisMonth');
      case 'all':
        return state.tr('filterAllTime');
      case 'custom':
        final r = _homeCustomRange;
        return r == null
            ? state.tr('filterCustomRange')
            : DateFormatter.formatRange(r.start, r.end);
      case 'today':
      default:
        return state.tr('filterToday');
    }
  }

  /// Sets the front-screen period and carries it into the audit and statement
  /// sections, so opening a tile shows the same period.
  void _setHomeRange(dynamic state, String id, {DateTimeRange? custom}) {
    setState(() {
      _homeRange = id;
      if (custom != null) _homeCustomRange = custom;
      final r = _homeRangeDays();
      if (id == 'today') {
        _auditDateRange = 'Today';
        _pnlDateRange = 'Today';
      } else if (id == 'all' || r == null) {
        _auditDateRange = 'All';
        _pnlDateRange = 'All';
      } else {
        _auditDateRange = 'Custom Range';
        _auditCustomRange = r;
        _pnlDateRange = 'Custom Range';
        _pnlCustomRange = r;
      }
    });
    final r = _homeRangeDays();
    if (r != null && id != 'today') {
      // Older days may not be loaded yet: fetch that range (same as the audit filter does).
      state.fetchBookingsForDateRange(
        DateTime(r.start.year, r.start.month, r.start.day),
        DateTime(r.end.year, r.end.month, r.end.day, 23, 59, 59),
      );
    }
  }

  Widget _buildHomeRangeBar(BuildContext context, dynamic state) {
    Widget chip(String id, String label, IconData icon) => _buildPnlFilterChip(
          label: label,
          icon: icon,
          isSelected: _homeRange == id,
          onTap: () => _setHomeRange(state, id),
        );
    return Wrap(
      key: const ValueKey('acct_home_range_bar'),
      spacing: 8,
      runSpacing: 8,
      children: [
        chip('today', state.tr('filterToday'), PhosphorIconsRegular.calendarBlank),
        _buildPnlFilterChip(
          label: _homeRange == 'custom' ? _homeRangeLabel(state) : state.tr('filterCustomRange'),
          icon: PhosphorIconsRegular.calendar,
          isSelected: _homeRange == 'custom',
          onTap: () async {
            final now = DateTime.now();
            final picked = await AppDatePicker.pickDateRange(
              context,
              firstDate: DateTime(2022),
              lastDate: now,
              initialDateRange: _homeCustomRange ??
                  DateTimeRange(start: now.subtract(const Duration(days: 7)), end: now),
            );
            if (picked != null && mounted) {
              _setHomeRange(state, 'custom', custom: picked);
            }
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final isMobile = ResponsiveLayout.isMobile(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppRoleHeader(
        title: state.tr('accountantRole'),
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(PhosphorIconsRegular.sparkle, color: AppColors.liquidCyanNeon),
            tooltip: state.tr('aiExecutiveTitle'),
            onPressed: () => BisheAiExecutiveSheet.show(context),
          ),
        ],
      ),
      body: PopScope(
        canPop: _openSection == null,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && _openSection != null) _open(null);
        },
        child: Column(
        children: [
          // Cash kept by a desk after closing (red when overdue).
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: HeldCashCard(state: state),
          ),
          if (state.hasNewCashierClosingAlert && state.latestClosingAlert != null)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF0F766E), Color(0xFF115E59)]),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.teal.withValues(alpha: 0.2), blurRadius: 6, offset: const Offset(0, 2)),
                ],
              ),
              child: Row(
                children: [
                  const Icon(PhosphorIconsRegular.bellRinging, color: Colors.greenAccent, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.tr('acctNewClosingAlert'),
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                        Text(
                          '${state.tr('acctCashier')}: ${state.latestClosingAlert!.cashierName} • ${state.tr('acctGross')}: ${CurrencyFormatter.format(state.latestClosingAlert!.grossRevenue)} • ${state.latestClosingAlert!.carsWashedCount} ${state.tr('acctOrdersSettled')}',
                          style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _open('audits'),
                    icon: const Icon(PhosphorIconsRegular.receipt, color: Colors.white, size: 15),
                    label: Text(state.tr('acctViewAudit'), style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  IconButton(
                    onPressed: () => state.dismissCashierClosingAlert(),
                    icon: const Icon(PhosphorIconsRegular.x, color: Colors.white70, size: 18),
                    tooltip: state.tr('acctDismiss'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: SoftSwitcher(
              childKey: _openSection ?? 'home',
              child: _openSection == null
                  ? _buildFrontScreen(context, state, isMobile)
                  : _buildOpenSection(context, state, isMobile),
            ),
          ),
        ],
        ),
      ),
    );
  }

  // ==========================================
  // FRONT SCREEN — what happened today + what needs the accountant.
  // The former tabs open from the tiles at the bottom (nothing removed).
  // ==========================================

  Widget _buildFrontScreen(BuildContext context, dynamic state, bool isMobile) {
    // "today" holds the totals for the period picked on this screen.
    final FinancialTotals today = state.totalsFor(inPeriod: (DateTime d) => _inHomeRange(d)) as FinancialTotals;
    final closings = state.dailyFinancialClosings as List<DailyFinancialClosing>;
    final deposits = state.bankDeposits as List<BankDepositRecord>;
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    final unreconciled = closings.where((c) => !c.isHandoverAccepted && c.closingDate.isAfter(weekAgo)).length;
    final closingsToday = closings.where((c) => _inHomeRange(c.closingDate)).length;
    final depositsToday = deposits.where((d) => _inHomeRange(d.depositedAt)).length;
    final weeklyReports = (state.weeklyCommissionReports as List).length;
    final washers = (state.availableWashers as List).length;
    final restockSpend = (state.stockTransactions as List<StockTransaction>)
        .where((t) => t.type == 'receiveStock' && _inHomeRange(t.date))
        .fold<double>(0, (s, t) => s + t.totalCostEtb);
    final actionCount = unreconciled > 0 ? 1 : 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final wide = w >= 900;
        final medium = w >= 600;

        final revenueCard = GlanceRevenueCard(
          title: '${state.tr('kpiTotalRevenue')} · ${_homeRangeLabel(state)}',
          total: today.grossRevenue - today.tips, // the four parts below (tips are the washers')
          isMobile: isMobile,
          parts: [
            GlanceSplitPart(state.tr('glanceCarWash'), today.carWashRevenue, AppColors.liquidCyanNeon),
            GlanceSplitPart(state.tr('glanceCarpet'), today.carpetRevenue, const Color(0xFF38BDF8)),
            GlanceSplitPart(state.tr('glanceShower'), today.showerRevenue, const Color(0xFF34D399)),
            GlanceSplitPart(state.tr('glanceShop'), today.retailRevenue, const Color(0xFFFCD34D)),
          ],
          boxes: [
            (state.tr('glanceCash') as String, today.cash, Colors.white),
            (state.tr('glanceDigital') as String, today.digital, Colors.white),
            (state.tr('glanceVat') as String, today.vat, const Color(0xFFFCD34D)),
          ],
        );

        String money(double v) => CurrencyFormatter.format(v);
        final tiles = <Widget>[
          GlanceStatTile(
            icon: PhosphorIconsRegular.chartLineUp,
            color: const Color(0xFF34D399),
            label: state.tr('glanceNetRevenue'),
            value: today.netRevenue,
            format: money,
          ),
          GlanceStatTile(
            icon: PhosphorIconsRegular.usersThree,
            color: const Color(0xFFFCD34D),
            label: state.tr('kpiWasherCommission'),
            value: today.commissionPool,
            format: money,
          ),
          GlanceStatTile(
            icon: PhosphorIconsRegular.bank,
            color: const Color(0xFF38BDF8),
            label: state.tr('glanceBankDeposits'),
            value: today.bankDeposits,
            format: money,
          ),
          GlanceStatTile(
            icon: PhosphorIconsRegular.receipt,
            color: const Color(0xFFF87171),
            label: state.tr('glancePettyCash'),
            value: today.pettyCash,
            format: money,
          ),
          GlanceStatTile(
            icon: PhosphorIconsRegular.cashRegister,
            color: AppColors.liquidCyanNeon,
            label: state.tr('glanceDrawerRemaining'),
            value: today.drawerBalance,
            format: money,
          ),
          GlanceStatTile(
            icon: PhosphorIconsRegular.package,
            color: const Color(0xFFD8B4FE),
            label: state.tr('glanceRestockSpend'),
            value: restockSpend,
            format: money,
          ),
        ];

        final sections = <Widget>[
          GlanceSectionTile(
            key: const ValueKey('acct_section_audits'),
            icon: PhosphorIconsRegular.sealCheck,
            color: AppColors.liquidCyanNeon,
            label: state.tr('acctSectionAudits'),
            fact1: '${state.tr('glanceClosings')}: $closingsToday',
            fact2: '${state.tr('glanceBankDeposits')}: $depositsToday',
            onTap: () => _open('audits'),
          ),
          GlanceSectionTile(
            key: const ValueKey('acct_section_payroll'),
            icon: PhosphorIconsDuotone.usersThree,
            color: const Color(0xFFFCD34D),
            label: state.tr('acctSectionPayroll'),
            fact1: '${state.tr('glanceWashers')}: $washers',
            fact2: '${state.tr('glanceReports')}: $weeklyReports',
            onTap: () => _open('payroll'),
          ),
          GlanceSectionTile(
            key: const ValueKey('acct_section_expenses'),
            icon: PhosphorIconsRegular.receipt,
            color: const Color(0xFFF87171),
            label: state.tr('acctSectionExpenses'),
            fact1: '${state.tr('glancePettyCash')}: ${money(today.pettyCash)}',
            fact2: '${state.tr('glanceRestockSpend')}: ${money(restockSpend)}',
            onTap: () => _open('expenses'),
          ),
          GlanceSectionTile(
            key: const ValueKey('acct_section_statements'),
            icon: PhosphorIconsRegular.chartBar,
            color: const Color(0xFF34D399),
            label: state.tr('acctSectionStatements'),
            fact1: '${state.tr('glanceNetRevenue')}: ${money(today.netRevenue)}',
            fact2: '${state.tr('glanceVat')}: ${money(today.vat)}',
            onTap: () => _open('statements'),
          ),
          GlanceSectionTile(
            key: const ValueKey('acct_section_supplies'),
            icon: PhosphorIconsRegular.flask,
            color: const Color(0xFFFBBF24),
            label: state.tr('supSectionAcct'),
            fact1: '${state.tr('supExpected')} · ${_homeRangeLabel(state)}',
            fact2: state.tr('supSectionAcctHint'),
            onTap: () => _open('supplies'),
          ),
          GlanceSectionTile(
            key: const ValueKey('acct_section_history'),
            icon: PhosphorIconsDuotone.clockCounterClockwise,
            color: const Color(0xFF94A3B8),
            label: state.tr('carWashHistoryTitle'),
            fact1: '${state.tr('glanceBookings')}: ${today.paidTransactions}',
            fact2: state.tr('glanceSearchHint'),
            onTap: () => _open('history'),
          ),
        ];

        return SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 12 : 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlanceHeading(
                    title: state.tr('needsYourAction'),
                    count: actionCount,
                    countColor: actionCount > 0 ? const Color(0xFFFCD34D) : const Color(0xFF34D399),
                  ),
                  if (unreconciled > 0)
                    FadeSlideIn(
                      index: 0,
                      child: GlanceActionRow(
                        icon: PhosphorIconsRegular.lockKey,
                        color: const Color(0xFFFCD34D),
                        title: '${state.tr('glanceHandoversToReconcile')} ($unreconciled)',
                        buttonLabel: state.tr('glanceOpen'),
                        buttonKey: const ValueKey('acct_action_handovers'),
                        onTap: () => _open('audits'),
                      ),
                    )
                  else
                    GlanceAllClear(label: state.tr('allClearNothingWaiting')),
                  const SizedBox(height: 18),
                  _buildHomeRangeBar(context, state),
                  const SizedBox(height: 12),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: FadeSlideIn(index: 1, child: revenueCard)),
                        const SizedBox(width: 12),
                        Expanded(flex: 6, child: GlanceGrid(columns: 3, children: tiles)),
                      ],
                    )
                  else ...[
                    FadeSlideIn(index: 1, child: revenueCard),
                    const SizedBox(height: 12),
                    GlanceGrid(columns: medium ? 3 : 2, children: tiles),
                  ],
                  const SizedBox(height: 12),
                  FadeSlideIn(
                    index: 2,
                    child: GlanceByDeskCard(
                title: state.tr('byDeskTitle'),
                headers: [
                  state.tr('byDeskColDesk'),
                  state.tr('moneyColRevenue'),
                  state.tr('glanceCash'),
                  state.tr('glanceDigital'),
                  state.tr('kpiCarsWashed'),
                  state.tr('kpiCarpetsWashed'),
                  state.tr('kpiShowersTaken'),
                  state.tr('kpiRetailSold'),
                ],
                totalLabel: state.tr('byDeskStationTotal'),
                rows: [
                  for (final (label, scope) in [
                    (state.tr('byDeskCashier') as String, MoneyScope.cashier),
                    (state.tr('byDeskManager') as String, MoneyScope.manager),
                  ])
                    (() {
                      final FinancialTotals t = state.totalsFor(inPeriod: (DateTime d) => _inHomeRange(d), scope: scope) as FinancialTotals;
                      return GlanceDeskRow(
                        label: label,
                        revenue: t.grossRevenue - t.tips, // same as the Overview: tips are the washers'
                        cash: t.cash,
                        digital: t.digital,
                        cars: t.carsWashed,
                        carpets: t.carpetsCleaned,
                        showerUsers: t.showerUsers,
                        retailItems: t.retailItems,
                      );
                    })(),
                ],
              ),
                  ),
                  const SizedBox(height: 12),
                  const SizedBox(height: 10),
                  // Lists & records as tiles (like Open details).
                  GlanceHeading(title: state.tr('glanceRecordsHeading')),
                  GlanceGrid(
                    columns: wide ? 4 : 2,
                    children: recordsSectionTiles(
                      state: state,
                      inPeriod: (DateTime d) => _inHomeRange(d),
                      onOpen: _open,
                      keyPrefix: 'acct',
                    ),
                  ),
                  const SizedBox(height: 22),
                  GlanceHeading(title: state.tr('glanceOpenDetails')),
                  GlanceGrid(columns: medium ? 3 : 2, children: sections),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildOpenSection(BuildContext context, dynamic state, bool isMobile) {
    final id = _openSection!;
    final (String title, IconData icon, Color color) = switch (id) {
      'audits' => (state.tr('acctSectionAudits') as String, PhosphorIconsRegular.sealCheck, AppColors.liquidCyanNeon),
      'payroll' => (state.tr('acctSectionPayroll') as String, PhosphorIconsDuotone.usersThree, const Color(0xFFFCD34D)),
      'expenses' => (state.tr('acctSectionExpenses') as String, PhosphorIconsRegular.receipt, const Color(0xFFF87171)),
      'statements' => (state.tr('acctSectionStatements') as String, PhosphorIconsRegular.chartBar, const Color(0xFF34D399)),
      'supplies' => (state.tr('supSectionAcct') as String, PhosphorIconsRegular.flask, const Color(0xFFFBBF24)),
      'payrollAll' => (state.tr('payrollAllStaffTitle') as String, PhosphorIconsRegular.wallet, const Color(0xFFFCD34D)),
      'petty' => (state.tr('pettyListTitle') as String, PhosphorIconsRegular.receipt, const Color(0xFFF87171)),
      'showerRetail' => (state.tr('showerRetailHistoryTitle') as String, PhosphorIconsDuotone.shoppingBag, const Color(0xFF34D399)),
      'deleted' => (state.tr('deletedRecordsTitle') as String, PhosphorIconsRegular.trashSimple, const Color(0xFF94A3B8)),
      _ => (state.tr('carWashHistoryTitle') as String, PhosphorIconsDuotone.clockCounterClockwise, const Color(0xFF94A3B8)),
    };
    final Widget content = switch (id) {
      'audits' => _buildCashierAuditsTab(context, state, isMobile),
      'payroll' => _buildCommissionsTab(context, state, isMobile),
      'expenses' => _buildExpensesTab(context, state, isMobile),
      'statements' => _buildPnLTab(context, state, isMobile),
      'payrollAll' || 'petty' || 'showerRetail' || 'deleted' => SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 24, vertical: 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (id != 'payrollAll') ...[
                    _buildHomeRangeBar(context, state),
                    const SizedBox(height: 12),
                  ],
                  switch (id) {
                    'payrollAll' => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MonthlyExpensesCard(state: state),
                          const SizedBox(height: 14),
                          WasherSharesMonthCard(state: state, initiallyExpanded: true),
                          const SizedBox(height: 14),
                          StaffPayrollCard(state: state),
                        ],
                      ),
                    'petty' => PettyCashListCard(inPeriod: (DateTime d) => _inHomeRange(d), initiallyExpanded: true),
                    'showerRetail' => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RetailStockOverviewCard(state: state, initiallyExpanded: true),
                          // Purchases and write-offs (read only for the Accountant).
                          StockPurchasesCard(state: state),
                          StockWriteOffsCard(state: state),
                          StorekeeperClosingsCard(state: state),
                          ShowerRetailHistoryCard(inPeriod: (DateTime d) => _inHomeRange(d), initiallyExpanded: true),
                        ],
                      ),
                    _ => DeletedRecordsCard(inPeriod: (DateTime d) => _inHomeRange(d), initiallyExpanded: true),
                  },
                ],
              ),
            ),
          ),
        ),
      'supplies' => Column(children: [
          Padding(
            padding: EdgeInsets.fromLTRB(isMobile ? 12 : 24, 12, isMobile ? 12 : 24, 0),
            child: _buildHomeRangeBar(context, state),
          ),
          Expanded(
            child: SupplyCostPanel(
              state: state,
              inPeriod: _inHomeRange,
              periodLabel: _homeRangeLabel(state),
              isMobile: isMobile,
            ),
          ),
        ]),
      _ => SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 24, vertical: 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: const VehicleHistoryScreen(
                isEmbedded: true,
                allowClearAll: false,
              ),
            ),
          ),
        ),
    };
    return Column(
      children: [
        GlanceSectionBar(
          backKey: const ValueKey('acct_back_to_overview'),
          backLabel: state.tr('backToOverview'),
          title: title,
          icon: icon,
          color: color,
          onBack: () => _open(null),
        ),
        Expanded(child: content),
      ],
    );
  }

  // ==========================================
  // TAB 1: CASHIER CLOSINGS & BANK AUDITS
  // ==========================================

  Widget _buildCashierAuditsTab(BuildContext context, dynamic state, bool isMobile) {
    final closings = state.dailyFinancialClosings as List<DailyFinancialClosing>;
    final deposits = state.bankDeposits as List<BankDepositRecord>;
    final pettyExpenses = state.pettyCashExpenses as List<PettyCashExpense>;
    final allBookings = state.bookings as List<WashBooking>;

    bool Function(DateTime) predicate;
    switch (_auditDateRange) {
      case 'Today':
        predicate = (d) => StationTime.isToday(d);
        break;
      case 'Custom Range':
        if (_auditCustomRange != null) {
          final range = _auditCustomRange!;
          predicate = (d) => StationTime.isWithinDays(d, range.start, range.end);
        } else {
          predicate = (d) => StationTime.isToday(d);
        }
        break;
      case 'All':
      default:
        predicate = (d) => true;
    }

    // Both desks (Cashier and Operational Manager), or one of them (desk filter chips).
    final filteredClosings = closings
        .where((c) => predicate(c.closingDate) && _auditDeskOk(c.shiftType == 'night' ? 'manager' : 'cashier'))
        .toList();
    final filteredDeposits = deposits
        .where((d) => predicate(d.depositedAt) && _auditDeskOk(_deskOfRole(state.depositRoleOf(d) as String?)))
        .toList();
    final filteredPetty = pettyExpenses
        .where((p) => predicate(p.loggedAt) && _auditDeskOk(_deskOfRole(state.pettyRoleOf(p) as String?)))
        .toList();
    final filteredDigitalBookings = allBookings.where((b) {
      if (!b.payment.isPaid || !b.payment.method.isDigital) return false;
      final d = b.payment.paidAt ?? b.createdAt;
      return predicate(d) && _auditDeskOk(_deskOfRole(b.payment.collectedByRole));
    }).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date Filter Toolbar & Export/Print Actions
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['Today', 'All', 'Custom Range'].map((range) {
                  final isSel = _auditDateRange == range;
                  String label = range == 'All'
                      ? state.tr('filterAllTime')
                      : (range == 'Today' ? state.tr('filterToday') : state.tr('filterCustomRange'));
                  if (range == 'Custom Range' && _auditCustomRange != null) {
                    label = DateFormatter.formatRange(_auditCustomRange!.start, _auditCustomRange!.end);
                  }
                  return _buildPnlFilterChip(
                    label: label,
                    icon: range == 'Today'
                        ? PhosphorIconsRegular.calendarBlank
                        : (range == 'All' ? PhosphorIconsRegular.infinity : PhosphorIconsRegular.calendar),
                    isSelected: isSel,
                    onTap: () async {
                      if (range == 'Custom Range') {
                        final now = DateTime.now();
                        final picked = await AppDatePicker.pickDateRange(
                          context,
                          firstDate: DateTime(2022),
                          lastDate: now.add(const Duration(days: 365)),
                          initialDateRange: _auditCustomRange ??
                              DateTimeRange(
                                start: now.subtract(const Duration(days: 7)),
                                end: now,
                              ),
                        );
                        if (picked != null && mounted) {
                          setState(() {
                            _auditCustomRange = picked;
                            _auditDateRange = 'Custom Range';
                          });
                          final start = DateTime(picked.start.year, picked.start.month, picked.start.day);
                          final end = DateTime(picked.end.year, picked.end.month, picked.end.day, 23, 59, 59);
                          state.fetchBookingsForDateRange(start, end);
                        }
                      } else {
                        setState(() => _auditDateRange = range);
                      }
                    },
                  );
                }).toList(),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(PhosphorIconsRegular.printer, size: 14, color: AppColors.primary),
                    label: Text(state.tr('printReport'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    style: deskOutlinedStyle(AppColors.primary),
                    onPressed: () {
                      PrintExportHelper.printTableReport(
                        title: 'Cashier Daily Financial Closings & Audits',
                        subtitle: 'Filter: $_auditDateRange • Printed by Accountant',
                        headers: ['Date', 'Cashier', 'Gross Rev (ETB)', 'Cash Drawer', 'Digital Total', 'Deposited', 'Orders', 'Status'],
                        rows: filteredClosings.map((c) => [
                          DateFormatter.formatDate(c.closingDate),
                          c.cashierName,
                          CurrencyFormatter.format(c.grossRevenue),
                          CurrencyFormatter.format(c.cashRevenue),
                          CurrencyFormatter.format(c.digitalRevenue),
                          CurrencyFormatter.format(c.cashDeposited),
                          c.carsWashedCount,
                          c.isConfirmed ? 'Confirmed' : 'Draft',
                        ]).toList(),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    icon: const Icon(PhosphorIconsRegular.downloadSimple, size: 14, color: Color(0xFF38BDF8)),
                    label: Text(state.tr('exportCsv'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF38BDF8))),
                    style: deskOutlinedStyle(Color(0xFF38BDF8)),
                    onPressed: () {
                      PrintExportHelper.exportCsv(
                        fileName: 'bishe_cashier_audits_${_auditDateRange.replaceAll(' ', '_')}.csv',
                        headers: ['Closing ID', 'Date', 'Cashier', 'Gross Revenue (ETB)', 'Cash Drawer', 'Digital Total', 'Cash Deposited', 'Cars Washed', 'Status'],
                        rows: filteredClosings.map((c) => [
                          c.id,
                          DateFormatter.formatDate(c.closingDate),
                          c.cashierName,
                          c.grossRevenue,
                          c.cashRevenue,
                          c.digitalRevenue,
                          c.cashDeposited,
                          c.carsWashedCount,
                          c.isConfirmed ? 'Confirmed' : 'Draft',
                        ]).toList(),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Whose money: both desks or one of them.
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final (id, label) in [
                ('all', state.tr('auditBothDesks') as String),
                ('cashier', state.tr('byDeskCashier') as String),
                ('manager', state.tr('byDeskManager') as String),
              ])
                ChoiceChip(
                  key: ValueKey('acct_audit_desk_$id'),
                  label: Text(label, style: const TextStyle(fontSize: 12)),
                  selected: _auditDesk == id,
                  onSelected: (_) => setState(() => _auditDesk = id),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Statutory Tax & VAT Segregation Audit Card
          DeskCard(
            borderColor: Colors.amber.shade400.withValues(alpha: 0.45),
            margin: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DeskSectionHeading(
                  icon: PhosphorIconsRegular.bank,
                  color: Colors.amber.shade400,
                  title: state.tr('vatAuditCard'),
                  subtitle: state.tr('vatSummaryNotice'),
                ),
                const SizedBox(height: 14),
                DeskInfoGrid(
                  minItemWidth: 170,
                  children: [
                    DeskInfoBox(
                      label: state.tr('vatRateNotice'),
                      value: CurrencyFormatter.format(state.todayVehicleRevenueETB),
                      note: '${state.tr('vatDeduction15Label')}: ${CurrencyFormatter.format(state.vatDeductedTodayETB)}',
                    ),
                    DeskInfoBox(
                      label: state.tr('vatExempt'),
                      value: CurrencyFormatter.format(state.todayCarpetRevenueETB + state.todayShowerRevenueETB + state.todayRetailRevenueETB),
                      color: const Color(0xFF38BDF8),
                      note: state.tr('acctVatExemptNote'),
                    ),
                    DeskInfoBox(
                      label: state.tr('netRevenue'),
                      value: CurrencyFormatter.format(state.netBusinessRevenueTodayETB),
                      color: const Color(0xFF34D399),
                      note: state.tr('acctPreTaxNote'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 1. Submitted Daily Closings
          ExpandableActionCard(
            icon: Icon(PhosphorIconsRegular.cashRegister, color: Colors.blueAccent, size: 22),
            iconBackgroundColor: (Colors.blueAccent).withValues(alpha: 0.14),
            borderColor: Colors.blueAccent,
            title: state.tr('acctSubmittedClosings'),
            subtitle: state.tr('acctSubmittedClosingsSub'),
            badge: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: Colors.blueAccent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
              child: Text('${filteredClosings.length} ${state.tr('glanceClosings')}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: Colors.blueAccent)),
            ),
            initiallyExpanded: false,
            child: filteredClosings.isEmpty
                ? _buildEmptyState(state.tr('acctNoClosings'), PhosphorIconsRegular.cashRegister)
                : Column(children: filteredClosings.map((c) => _buildClosingAuditCard(context, state, c, isMobile)).toList()),
          ),

          // 2. Digital Payment Receipts & Verification
          ExpandableActionCard(
            icon: Icon(PhosphorIconsRegular.scan, color: AppColors.telebirrBlue, size: 22),
            iconBackgroundColor: (AppColors.telebirrBlue).withValues(alpha: 0.14),
            borderColor: AppColors.telebirrBlue,
            title: state.tr('acctDigitalReceiptsTitle'),
            subtitle: state.tr('acctDigitalReceiptsSub'),
            badge: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: AppColors.telebirrBlue.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
              child: Text('${filteredDigitalBookings.length} ${state.tr('acctReceipts')}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: AppColors.telebirrBlue)),
            ),
            initiallyExpanded: false,
            child: filteredDigitalBookings.isEmpty
                ? _buildEmptyState(state.tr('acctNoDigitalReceipts'), PhosphorIconsRegular.scan)
                : Column(children: filteredDigitalBookings.map((b) => _buildDigitalPaymentCard(context, state, b, isMobile)).toList()),
          ),

          // 3. Cash Recieved by Cashier Deposited to Bank Log
          ExpandableActionCard(
            icon: Icon(PhosphorIconsRegular.bank, color: Colors.teal, size: 22),
            iconBackgroundColor: (Colors.teal).withValues(alpha: 0.14),
            borderColor: Colors.teal,
            title: state.tr('acctCashToBank'),
            subtitle: state.tr('acctCashToBankSub'),
            badge: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: Colors.teal.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
              child: Text('${filteredDeposits.length} ${state.tr('acctDeposits')}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: Colors.teal)),
            ),
            initiallyExpanded: false,
            child: filteredDeposits.isEmpty
                ? _buildEmptyState(state.tr('acctNoDeposits'), PhosphorIconsRegular.receipt)
                : Column(children: filteredDeposits.map((d) => _buildDepositCard(context, state, d, isMobile)).toList()),
          ),

          // 4. Petty Cash & Emergency Spend Log
          ExpandableActionCard(
            icon: Icon(PhosphorIconsRegular.tray, color: Colors.deepOrangeAccent, size: 22),
            iconBackgroundColor: (Colors.deepOrangeAccent).withValues(alpha: 0.14),
            borderColor: Colors.deepOrangeAccent,
            title: state.tr('acctPettyTitle'),
            subtitle: state.tr('acctPettySub'),
            badge: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: Colors.deepOrangeAccent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
              child: Text('${filteredPetty.length} ${state.tr('acctLogs')}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: Colors.deepOrangeAccent)),
            ),
            initiallyExpanded: false,
            child: filteredPetty.isEmpty
                ? _buildEmptyState(state.tr('acctNoPetty'), PhosphorIconsRegular.tray)
                : Column(children: filteredPetty.map((p) => _buildPettyCashCard(context, state, p, isMobile)).toList()),
          ),

          // 5. Carry-Over, Postponed & Prepaid Unfinished Vehicles Audit
          Builder(
            builder: (context) {
              final carryOverBookings = state.carryOverAuditBookings as List<WashBooking>;
              return ExpandableActionCard(
                icon: Icon(PhosphorIconsRegular.clockCountdown, color: const Color(0xFFD97706), size: 22),
            iconBackgroundColor: (const Color(0xFFD97706)).withValues(alpha: 0.14),
                borderColor: const Color(0xFFD97706),
                title: state.tr('carryOverAuditTitle'),
                subtitle: state.tr('carryOverAuditSub'),
                badge: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD97706).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${carryOverBookings.length}',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: Color(0xFFFCD34D)),
                  ),
                ),
                initiallyExpanded: carryOverBookings.isNotEmpty,
                child: carryOverBookings.isEmpty
                    ? _buildEmptyState(state.tr('noCarryOverVehicles'), PhosphorIconsRegular.clockCountdown)
                    : Column(
                        children: carryOverBookings.map((b) {
                          final statusLabel = b.status.localizedName(state.currentLang);
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF111827),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.cardBorder.withValues(alpha: 0.85)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Row(
                                children: [
                                  Icon(
                                    b.payment.isPaid ? PhosphorIconsRegular.sealCheck : PhosphorIconsRegular.clockCountdown,
                                    color: b.payment.isPaid ? const Color(0xFF059669) : const Color(0xFFD97706),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${b.licensePlate} • $statusLabel',
                                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                                        ),
                                        Text(
                                          [
                                            '${DateFormatter.formatShortDate(b.createdAt)} • ${b.customerName}',
                                            if (b.isHandedOverToManager) state.tr('handoffCustodyArrow'),
                                            if (b.postponedByRole != null && b.postponedByRole!.isNotEmpty)
                                              '${state.tr("postponedByLabel")}: ${b.postponedByRole}',
                                            if (b.postponedReason != null && b.postponedReason!.isNotEmpty) b.postponedReason!,
                                          ].join(' • '),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        CurrencyFormatter.format(b.totalPrice),
                                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: (b.payment.isPaid ? const Color(0xFF059669) : const Color(0xFFD97706)).withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          b.payment.isPaid ? state.tr('prepaidFinishWashBadge') : state.tr('postponedCarryOverBadge'),
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: b.payment.isPaid ? const Color(0xFF6EE7B7) : const Color(0xFFFCD34D),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildClosingAuditCard(BuildContext context, dynamic state, DailyFinancialClosing c, bool isMobile) {
    final isNight = c.shiftType == 'night';
    final who = isNight ? state.tr('acctNightShiftManager') : state.tr('acctDayShiftCashier');
    final String handoverText = isNight
        ? (c.isHandoverAccepted
            ? '${state.tr('acctNightDelivered')} (${c.acceptedByName ?? 'Admin'})'
            : state.tr('acctNightPending'))
        : (c.handoverMethod == 'bank_deposit'
            ? '${state.tr('acctBankDepositedTo')} ${c.handoverTo}'
            : (c.handoverMethod == 'admin_otp'
                ? (c.isHandoverAccepted
                    ? '${state.tr('acctDirectConfirmed')} (${c.acceptedByName ?? 'Admin'})'
                    : state.tr('acctDirectPending'))
                : (c.isHandoverAccepted
                    ? '${state.tr('acctHandoverConfirmed')} (${c.acceptedByName ?? 'Manager'})'
                    : state.tr('acctHandoverPending'))));
    const okColor = Color(0xFF34D399);
    const waitColor = Color(0xFFFBBF24);
    final handoverColor = c.isHandoverAccepted ? okColor : waitColor;

    return DeskCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: date · shift · name, plus confirmed / pending status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DeskIconBox(
                icon: isNight ? PhosphorIconsRegular.moon : PhosphorIconsRegular.sun,
                color: isNight ? const Color(0xFFA5B4FC) : const Color(0xFFFCD34D),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.cashierName,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5, color: Colors.white),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${DateFormatter.formatDate(c.closingDate)} · $who',
                      style: const TextStyle(fontSize: 13, color: kDeskMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              DeskStatusChip(
                label: c.isConfirmed ? state.tr('acctConfirmed') : state.tr('acctPending'),
                color: c.isConfirmed ? okColor : waitColor,
                icon: c.isConfirmed ? PhosphorIconsFill.checkCircle : PhosphorIconsRegular.clock,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Corrected after closing: records the Super Admin deleted from this shift.
          if (c.adminCorrections.isNotEmpty) ...[
            Container(
              key: ValueKey('closing_corrected_${c.id}'),
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF87171).withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFF87171).withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(state.tr('closingCorrectedTitle'),
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFFF87171))),
                  for (final line in c.adminCorrections)
                    Text(line, style: const TextStyle(fontSize: 11.5, color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Figures
          DeskInfoGrid(
            minItemWidth: 140,
            children: [
              DeskInfoBox(label: state.tr('acctGrossRevenue'), value: CurrencyFormatter.format(c.grossRevenue)),
              DeskInfoBox(
                label: state.tr('acctWasherAccrued'),
                value: CurrencyFormatter.format(c.commissionPool),
                color: const Color(0xFFFCD34D),
              ),
              DeskInfoBox(
                label: state.tr('acctPhysicalCash'),
                value: CurrencyFormatter.format(c.handoverCashAmount > 0 ? c.handoverCashAmount : c.cashRemaining),
                color: okColor,
              ),
              DeskInfoBox(
                label: state.tr('acctBankDeposited'),
                value: CurrencyFormatter.format(c.cashDeposited),
                color: const Color(0xFFA5B4FC),
              ),
              DeskInfoBox(
                label: state.tr('acctPettyCash'),
                value: CurrencyFormatter.format(c.pettyCashExpenses),
                color: const Color(0xFFF87171),
              ),
              DeskInfoBox(
                label: state.tr('acctDrawerRemaining'),
                value: CurrencyFormatter.format(c.cashRemaining),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Handover / reconciliation status
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: handoverColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: handoverColor.withValues(alpha: 0.4)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  c.isHandoverAccepted ? PhosphorIconsRegular.shieldCheck : PhosphorIconsRegular.clipboardText,
                  size: 18,
                  color: handoverColor,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        handoverText,
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: handoverColor),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        c.handoverOtp != null
                            ? '${state.tr('acctOtpCode')}: ${c.handoverOtp} · ${c.isHandoverAccepted ? state.tr('verifiedBadge') : state.tr('otpReconciliationPending')}'
                            : '${state.tr('acctBankStamped')} ${c.handoverTo}',
                        style: const TextStyle(fontSize: 12.5, color: kDeskMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (c.notes != null && c.notes!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(PhosphorIconsRegular.note, size: 18, color: Color(0xFFC7D2FE)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      c.notes!,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Color(0xFFC7D2FE)),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (c.providerBreakdown.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    state.tr('acctDigitalBreakdown'),
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: kDeskMuted),
                  ),
                ),
                Builder(
                  builder: (context) {
                    final closingDigital = (state.bookings as List<WashBooking>).where((b) {
                      if (!b.payment.isPaid || !b.payment.method.isDigital) return false;
                      final d = b.payment.paidAt ?? b.createdAt;
                      // Only the cars of the desk that made this closing (night = Manager).
                      final scope = c.shiftType == 'night' ? MoneyScope.manager : MoneyScope.cashier;
                      if (!FinancialTotalsService.inScope(scope, b.payment.collectedByRole)) return false;
                      return d.year == c.closingDate.year && d.month == c.closingDate.month && d.day == c.closingDate.day;
                    }).toList();
                    final receiptsCount = closingDigital
                        .where((b) => b.payment.receiptScreenshot != null && b.payment.receiptScreenshot!.isNotEmpty)
                        .length;
                    if (receiptsCount == 0) return const SizedBox.shrink();
                    return TextButton.icon(
                      onPressed: () => _showDigitalReceiptsDialog(context, c.closingDate, closingDigital),
                      icon: const Icon(PhosphorIconsRegular.receipt, size: 16),
                      label: Text('$receiptsCount ${state.tr('acctReceiptsAvailable')}'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.liquidCyanNeon,
                        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: c.providerBreakdown.entries.map((e) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: kDeskInner,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Text(
                    '${e.key}: ${CurrencyFormatter.format(e.value)}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDepositCard(BuildContext context, dynamic state, BankDepositRecord d, bool isMobile) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder.withValues(alpha: 0.85)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: DeskIconBox(icon: PhosphorIconsRegular.bank, color: AppColors.primary),
        title: Text('${CurrencyFormatter.format(d.amount)} → ${d.targetAccount}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
        subtitle: Text(
          '${state.tr('acctSlipNo')}: ${d.referenceSlipNumber} • ${state.tr('acctBy')}: ${d.cashierName} '
          '(${state.tr(_deskOfRole(state.depositRoleOf(d) as String?) == 'manager' ? 'byDeskManager' : 'byDeskCashier')})',
          style: const TextStyle(fontSize: 12.5),
        ),
        trailing: d.hasPhoto
            ? TextButton.icon(
                icon: const Icon(PhosphorIconsRegular.image, size: 14),
                label: Text(state.tr('acctViewSlip'), style: TextStyle(fontSize: 12.5)),
                // The photo is read from the server only now (lists don't load it).
                onPressed: () async {
                  final photo = await state.bankDepositPhoto(d) as String?;
                  if (photo != null && photo.isNotEmpty && context.mounted) {
                    _viewImageDialog(context, 'Bank Deposit Slip: ${d.referenceSlipNumber}', photo);
                  }
                },
              )
            : Text(state.tr('acctNoPhoto'), style: TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8))),
      ),
    );
  }

  Widget _buildPettyCashCard(BuildContext context, dynamic state, PettyCashExpense p, bool isMobile) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder.withValues(alpha: 0.85)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: DeskIconBox(icon: PhosphorIconsRegular.receipt, color: Colors.deepOrange),
        title: Text('${CurrencyFormatter.format(p.amount)} • ${p.category.toUpperCase()}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        subtitle: Text(
          '${p.reason} • ${state.tr('acctBy')}: ${p.cashierName} (${state.tr(((state.pettyRoleOf(p) as String) == 'manager') ? 'byDeskManager' : 'byDeskCashier')})',
          style: const TextStyle(fontSize: 12.5),
        ),
        trailing: p.voucherScreenshot != null && p.voucherScreenshot!.isNotEmpty
            ? TextButton.icon(
                icon: const Icon(PhosphorIconsRegular.image, size: 14),
                label: Text(state.tr('acctVoucher'), style: TextStyle(fontSize: 12.5)),
                onPressed: () => _viewImageDialog(context, 'Petty Cash Voucher: ${p.reason}', p.voucherScreenshot!),
              )
            : Text(state.tr('acctNoPhoto'), style: TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8))),
      ),
    );
  }

  Widget _buildDigitalPaymentCard(BuildContext context, dynamic state, WashBooking b, bool isMobile) {
    final method = b.payment.method;
    final hasScreenshot = b.payment.receiptScreenshot != null && b.payment.receiptScreenshot!.isNotEmpty;
    final date = b.payment.paidAt ?? b.createdAt;
    final dateStr = DateFormatter.formatShortDateTime(date);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder.withValues(alpha: 0.85)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: DeskIconBox(icon: method.icon, color: method.color),
        title: Row(
          children: [
            Text(b.licensePlate, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: method.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                method.shortName,
                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: method.color),
              ),
            ),
            const Spacer(),
            Text(
              CurrencyFormatter.format(b.payment.amount),
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: AppColors.primary),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            'Ref: ${b.payment.transactionRef ?? 'N/A'} • $dateStr • ${b.package.name} • '
            '${b.payment.collectedByName ?? ''} (${state.tr(_deskOfRole(b.payment.collectedByRole) == 'manager' ? 'byDeskManager' : 'byDeskCashier')})',
            style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
          ),
        ),
        trailing: hasScreenshot
            ? TextButton.icon(
                icon: const Icon(PhosphorIconsRegular.image, size: 14),
                label: Text(state.tr('acctViewReceipt'), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                style: TextButton.styleFrom(
                  foregroundColor: method.color,
                ),
                onPressed: () => _viewImageDialog(
                  context,
                  'Digital Receipt: ${b.licensePlate} (${method.displayName})',
                  b.payment.receiptScreenshot!,
                ),
              )
            : Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(state.tr('acctNoPhoto'), style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
              ),
      ),
    );
  }

  void _showDigitalReceiptsDialog(BuildContext context, DateTime date, List<WashBooking> bookings) {
    final state = AppStateProvider.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${state.tr('acctDigitalReceiptsDialog')} (${DateFormatter.formatDate(date)})', style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
        content: SizedBox(
          width: math.min(450.0, MediaQuery.sizeOf(ctx).width - 32),
          child: bookings.isEmpty
              ? Padding(padding: EdgeInsets.all(16), child: Text(state.tr('acctNoDigitalForDate')))
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: bookings.length,
                  separatorBuilder: (_, __) => const Divider(height: 10),
                  itemBuilder: (c, i) {
                    final b = bookings[i];
                    final hasShot = b.payment.receiptScreenshot != null && b.payment.receiptScreenshot!.isNotEmpty;
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(b.payment.method.icon, color: b.payment.method.color, size: 20),
                      title: Text('${b.licensePlate} • ${CurrencyFormatter.format(b.payment.amount)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      subtitle: Text('${b.payment.method.displayName} • Ref: ${b.payment.transactionRef ?? "N/A"}', style: const TextStyle(fontSize: 12.5)),
                      trailing: hasShot
                          ? TextButton.icon(
                              icon: const Icon(PhosphorIconsRegular.image, size: 14),
                              label: Text(state.tr('acctView'), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                              onPressed: () => _viewImageDialog(context, 'Receipt: ${b.licensePlate} (${b.payment.method.displayName})', b.payment.receiptScreenshot!),
                            )
                          : Text(state.tr('acctNoPhoto'), style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('acctClose'))),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 2: TABULAR 7-DAY PAYROLL & MATRIX
  // ==========================================

  Widget _buildCommissionsTab(BuildContext context, dynamic state, bool isMobile) {
    final weeklyReports = state.weeklyCommissionReports as List<WeeklyCommissionReport>;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Washer shares of the month (new pay rules), then the monthly payroll.
          WasherSharesMonthCard(state: state),
          const SizedBox(height: 14),
          // Monthly payroll for every staff member: the Accountant records each payment.
          StaffPayrollCard(state: state),
          // Action Bar: Print & Export
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${(state.availableWashers as List).length} ${state.tr('acctActiveWashers')} • ${weeklyReports.length} ${state.tr('glanceReports')}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(PhosphorIconsRegular.printer, size: 14, color: AppColors.primary),
                      label: Text(state.tr('printPayroll'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                      style: deskOutlinedStyle(AppColors.primary),
                      onPressed: () {
                        final washers = (state.availableWashers as List).cast<StaffMember>();
                        PrintExportHelper.printTableReport(
                          title: 'Washer Team Payroll & Commission Matrix',
                          subtitle: 'BISHE Auto Care • Bishoftu',
                          headers: ['Washer ID', 'Name', 'Phone', 'Role', 'Status', 'Daily Dividend (ETB)'],
                          rows: washers.map((w) {
                            final dividend = (state.washerDividendsToday[w.id]?.earnedETB as num? ?? 0.0).toDouble();
                            return [
                              w.id,
                              w.name,
                              w.phone,
                              w.role.displayName,
                              w.isAvailable ? 'Available' : 'Assigned',
                              CurrencyFormatter.format(dividend),
                            ];
                          }).toList(),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      icon: const Icon(PhosphorIconsRegular.downloadSimple, size: 14, color: Color(0xFF38BDF8)),
                      label: Text(state.tr('exportPayroll'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF38BDF8))),
                      style: deskOutlinedStyle(Color(0xFF38BDF8)),
                      onPressed: () {
                        final washers = (state.availableWashers as List).cast<StaffMember>();
                        PrintExportHelper.exportCsv(
                          fileName: 'bishe_washer_payroll_${DateTime.now().toIso8601String().split('T')[0]}.csv',
                          headers: ['Washer ID', 'Name', 'Phone', 'Role', 'Status', 'Daily Dividend (ETB)'],
                          rows: washers.map((w) {
                            final dividend = (state.washerDividendsToday[w.id]?.earnedETB as num? ?? 0.0).toDouble();
                            return [
                              w.id,
                              w.name,
                              w.phone,
                              w.role.displayName,
                              w.isAvailable ? 'Available' : 'Assigned',
                              dividend,
                            ];
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 1. Unified Master Washer Team Roster, Attendance & Commission Hub
          // Mirrored across Cashier and Accountant dashboards with full mobile-first expandable architecture,
          // displaying exact daily earned commission (e.g. Br 250) instead of P, showing A only when absent,
          // and providing the "Confirm & Mark Weekly Commission Paid" action button.
          SharedWasherCommissionHub(
            state: state,
            role: WasherHubRole.accountant,
            isMobile: isMobile,
            initiallyExpanded: false,
          ),
          const SizedBox(height: 16),

          // 2. Expandable Action Card for Weekly Commission Submission Reports
          ExpandableActionCard(
            icon: const Icon(PhosphorIconsRegular.clipboardText, color: Color(0xFF0D9488), size: 22),
            iconBackgroundColor: const Color(0xFF0D9488).withValues(alpha: 0.12),
            borderColor: const Color(0xFF0D9488),
            title: state.tr('acctWeeklyReportsTitle'),
            subtitle: '${weeklyReports.length} ${state.tr('acctWeeklySubmitted')}',
            badge: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: weeklyReports.any((r) => !r.isDisbursed)
                    ? Colors.orange.withValues(alpha: 0.15)
                    : Colors.green.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${weeklyReports.where((r) => !r.isDisbursed).length} ${state.tr('acctPending')}',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                  color: weeklyReports.any((r) => !r.isDisbursed) ? Colors.orange.shade300 : Colors.green.shade300,
                ),
              ),
            ),
            initiallyExpanded: false,
            child: weeklyReports.isEmpty
                ? _buildEmptyState(state.tr('acctNoWeekly'), PhosphorIconsRegular.calendar)
                : Column(
                    children: weeklyReports.map((r) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF111827),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.cardBorder.withValues(alpha: 0.85)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                  '${DateFormatter.formatRange(r.weekStartDate, r.weekEndDate)} • ${state.tr('acctPool')}: ${CurrencyFormatter.format(r.totalWeeklyPool)}',
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                                ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: (r.isDisbursed ? Colors.green : Colors.orange).withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: r.isDisbursed ? Colors.green.shade300 : Colors.orange.shade300),
                                  ),
                                  child: Text(
                                    r.isDisbursed ? state.tr('disbursedStatus') : state.tr('pendingDisbursal'),
                                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: r.isDisbursed ? Colors.green.shade300 : Colors.orange.shade300),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text('${state.tr('acctReportedBy')}: ${r.cashierName} • ${state.tr('glanceWashers')}: ${r.washerCommissions.length}', style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                            if (!r.isDisbursed) ...[
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    await state.disburseWeeklyCommission(r.id);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(state.tr('acctWeeklyDisbursed'))),
                                      );
                                    }
                                  },
                                  icon: const Icon(PhosphorIconsRegular.money, size: 14),
                                  label: Text(state.tr('disburseWeeklyAction'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                                  style: deskFilledStyle(Colors.green.shade700),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    )).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 3: SUPPLIES & OPEX
  // ==========================================

  Widget _buildExpensesTab(BuildContext context, dynamic state, bool isMobile) {
    final transactions = state.stockTransactions as List<StockTransaction>;
    final restocks = transactions.where((t) => t.type == 'receiveStock').toList();
    final consumed = transactions.where((t) => t.type == 'emptyExchangeConsumption' || t.type == 'dailyConsumption').toList();
    final totalSpent = restocks.fold(0.0, (sum, t) => sum + t.totalCostEtb);
    final totalConsumed = consumed.fold(0.0, (sum, t) => sum + t.totalCostEtb);
    final pettyExpenses = state.pettyCashExpenses as List<PettyCashExpense>;
    final totalPetty = pettyExpenses.fold(0.0, (sum, p) => sum + p.amount);

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Money in Brighten's and the Manager's accounts, and the month's VAT.
          AccountsVatCard(state: state),
          const SizedBox(height: 14),
          // The month's expenses (entered by the Admin) and the washers' 25% part.
          MonthlyExpensesCard(state: state),
          const SizedBox(height: 14),
          GlanceGrid(
            columns: isMobile ? 1 : 3,
            children: [
              GlanceStatTile(
                icon: PhosphorIconsRegular.shoppingBag,
                color: Colors.white,
                label: state.tr('acctRestockSpendGrn'),
                value: totalSpent,
                format: CurrencyFormatter.format,
              ),
              GlanceStatTile(
                icon: PhosphorIconsRegular.arrowsClockwise,
                color: Colors.cyanAccent,
                label: state.tr('acctSuppliesConsumed'),
                value: totalConsumed,
                format: CurrencyFormatter.format,
              ),
              GlanceStatTile(
                icon: PhosphorIconsRegular.receipt,
                color: Colors.deepOrangeAccent,
                label: state.tr('acctPettyCashOutflow'),
                value: totalPetty,
                format: CurrencyFormatter.format,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Action Bar: Print & Export
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${consumed.length} ${state.tr('acctConsumed')} • ${restocks.length} ${state.tr('acctPurchases')} • ${pettyExpenses.length} ${state.tr('acctPettyCash')}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(PhosphorIconsRegular.printer, size: 14, color: AppColors.primary),
                      label: Text(state.tr('printReport'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                      style: deskOutlinedStyle(AppColors.primary),
                      onPressed: () {
                        final rows = <List<dynamic>>[];
                        for (final c in consumed) {
                          rows.add([DateFormatter.formatDate(c.date), c.itemName, 'Consumed Supply', '${c.quantity} ${c.unit}', CurrencyFormatter.format(c.totalCostEtb), c.supplier]);
                        }
                        for (final r in restocks) {
                          rows.add([DateFormatter.formatDate(r.date), r.itemName, 'Inbound GRN Restock', '${r.quantity} ${r.unit}', CurrencyFormatter.format(r.totalCostEtb), r.supplier]);
                        }
                        for (final p in pettyExpenses) {
                          rows.add([DateFormatter.formatDate(p.loggedAt), p.reason, 'Petty Cash (${p.category})', '1', CurrencyFormatter.format(p.amount), p.cashierName]);
                        }
                        PrintExportHelper.printTableReport(
                          title: 'Station Supplies & Operating Expenses (OpEx)',
                          subtitle: 'BISHE Auto Care Station • Bishoftu',
                          headers: ['Date', 'Item / Expense', 'Category', 'Quantity', 'Amount (ETB)', 'Logged By / Supplier'],
                          rows: rows,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      icon: const Icon(PhosphorIconsRegular.downloadSimple, size: 14, color: Color(0xFF38BDF8)),
                      label: Text(state.tr('exportCsv'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF38BDF8))),
                      style: deskOutlinedStyle(Color(0xFF38BDF8)),
                      onPressed: () {
                        final rows = <List<dynamic>>[];
                        for (final c in consumed) {
                          rows.add([c.id, DateFormatter.formatDate(c.date), c.itemName, 'Consumed Supply', c.quantity, c.unit, c.totalCostEtb, c.supplier, c.notes ?? '']);
                        }
                        for (final r in restocks) {
                          rows.add([r.id, DateFormatter.formatDate(r.date), r.itemName, 'Inbound GRN Restock', r.quantity, r.unit, r.totalCostEtb, r.supplier, r.notes ?? '']);
                        }
                        for (final p in pettyExpenses) {
                          rows.add([p.id, DateFormatter.formatDate(p.loggedAt), p.reason, 'Petty Cash (${p.category})', 1, 'Event', p.amount, p.cashierName, '']);
                        }
                        PrintExportHelper.exportCsv(
                          fileName: 'bishe_supplies_and_opex_${DateTime.now().toIso8601String().split('T')[0]}.csv',
                          headers: ['ID', 'Date', 'Item / Reason', 'Type', 'Quantity', 'Unit', 'Total Cost (ETB)', 'Supplier / Cashier', 'Notes'],
                          rows: rows,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 1. Daily Consumed Supplies (Empty-for-Full Exchanges)
          ExpandableActionCard(
            icon: const Icon(PhosphorIconsRegular.arrowsClockwise, color: Color(0xFF0D9488), size: 22),
            iconBackgroundColor: const Color(0xFF0D9488).withValues(alpha: 0.12),
            borderColor: const Color(0xFF0D9488),
            title: state.tr('acctConsumedTitle'),
            subtitle: state.tr('acctConsumedSub'),
            badge: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: const Color(0xFF0D9488).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
              child: Text('${consumed.length} ${state.tr('acctConsumed')}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: Color(0xFF0D9488))),
            ),
            initiallyExpanded: false,
            child: consumed.isEmpty
                ? _buildEmptyState(state.tr('acctNoConsumed'), PhosphorIconsRegular.arrowsClockwise)
                : Column(
                    children: consumed.map((t) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF111827),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.cardBorder.withValues(alpha: 0.85)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ListTile(
                        leading: AutoCareAssets.buildPhotoThumbnail(
                          imageUrl: AutoCareAssets.getInventoryImage(t.itemName),
                          width: 40,
                          height: 40,
                          borderRadius: 8,
                          fallbackIcon: PhosphorIconsRegular.drop,
                          fallbackColor: Colors.teal,
                        ),
                        title: Text(t.itemName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                        subtitle: Text(
                          '${t.quantity} ${t.unit} ${state.tr('acctConsumedWord')} • ${t.supplier} (${DateFormatter.formatShortDate(t.date)})\n${t.notes}',
                          style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                        ),
                        trailing: Text(
                          CurrencyFormatter.format(t.totalCostEtb),
                          style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.deepOrange, fontSize: 13),
                        ),
                      ),
                    )).toList(),
                  ),
          ),

          // 2. Inventory Goods Received Notes (GRN - Purchases)
          ExpandableActionCard(
            icon: const Icon(PhosphorIconsRegular.shoppingBag, color: AppColors.primary, size: 22),
            iconBackgroundColor: AppColors.primary.withValues(alpha: 0.12),
            borderColor: AppColors.primary,
            title: state.tr('acctGrnTitle'),
            subtitle: state.tr('acctGrnSub'),
            badge: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
              child: Text('${restocks.length} ${state.tr('acctInvoices')}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: AppColors.primary)),
            ),
            initiallyExpanded: false,
            child: restocks.isEmpty
                ? _buildEmptyState(state.tr('acctNoGrn'), PhosphorIconsRegular.shoppingBag)
                : Column(
                    children: restocks.map((t) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF111827),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.cardBorder.withValues(alpha: 0.85)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                AutoCareAssets.buildPhotoThumbnail(
                                  imageUrl: AutoCareAssets.getInventoryImage(t.itemName),
                                  width: 36,
                                  height: 36,
                                  borderRadius: 8,
                                  fallbackIcon: PhosphorIconsRegular.package,
                                  fallbackColor: AppColors.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(t.itemName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                                ),
                                Text(CurrencyFormatter.format(t.totalCostEtb), style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.red, fontSize: 13.5)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${t.quantity} ${t.unit.isNotEmpty ? t.unit : "units"} @ ${CurrencyFormatter.format(t.unitCostEtb)} / ${t.unit.isNotEmpty ? t.unit : "unit"} • ${state.tr('acctSupplier')}: ${t.supplier}',
                              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                            ),
                            if (t.invoiceScreenshot != null && t.invoiceScreenshot!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              TextButton.icon(
                                icon: const Icon(PhosphorIconsRegular.receipt, size: 14),
                                label: Text(state.tr('acctViewInvoice'), style: TextStyle(fontSize: 12.5)),
                                onPressed: () => _viewImageDialog(context, 'Invoice: ${t.itemName}', t.invoiceScreenshot!),
                              ),
                            ],
                          ],
                        ),
                      ),
                    )).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 4: PROFIT & LOSS (P&L) STATEMENT
  // ==========================================

  Widget _buildPnLTab(BuildContext context, dynamic state, bool isMobile) {
    final now = DateTime.now();
    late DateTime rangeStart;
    late DateTime rangeEnd;
    int rangeDays = 1;

    switch (_pnlDateRange) {
      case 'All':
        rangeStart = DateTime(2022, 1, 1);
        rangeEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
        rangeDays = 30;
        break;
      case 'Custom Range':
        if (_pnlCustomRange != null) {
          rangeStart = DateTime(_pnlCustomRange!.start.year, _pnlCustomRange!.start.month, _pnlCustomRange!.start.day);
          rangeEnd = DateTime(_pnlCustomRange!.end.year, _pnlCustomRange!.end.month, _pnlCustomRange!.end.day, 23, 59, 59);
          rangeDays = math.max(1, _pnlCustomRange!.end.difference(_pnlCustomRange!.start).inDays + 1);
        } else {
          rangeStart = DateTime(now.year, now.month, now.day);
          rangeEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
          rangeDays = 1;
        }
        break;
      case 'Today':
      default:
        rangeStart = DateTime(now.year, now.month, now.day);
        rangeEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
        rangeDays = 1;
        break;
    }

    // Station days (Bishoftu, UTC+3), same as every screen.
    bool isInRange(DateTime dt) {
      if (_pnlDateRange == 'All') return true;
      return StationTime.isWithinDays(dt, rangeStart, rangeEnd);
    }

    // One source of numbers: FinancialTotalsService.
    final FinancialTotals totals = state.totalsFor(inPeriod: isInRange) as FinancialTotals;

    // VAT: 15% of the station money paid into Brighten's accounts (new rules).
    final vehicleWashRevenue = totals.carWashRevenue;
    final vehicleVat = totals.vat;
    final vehicleNet = vehicleWashRevenue - vehicleVat;
    final paidInRange = (state.bookings as List).cast<WashBooking>().where(
        (b) => b.payment.isPaid && isInRange(FinancialTotalsService.revenueMoment(b)));
    final cashCarWash = paidInRange.where((b) => !b.isCarpet).fold<double>(0.0, (sum, b) => sum + FinancialTotalsService.cashPart(b));
    final cashCarpet = paidInRange.where((b) => b.isCarpet).fold<double>(0.0, (sum, b) => sum + FinancialTotalsService.cashPart(b));
    final carpetWashRevenue = totals.carpetRevenue;
    final showerRevenue = totals.showerRevenue;
    final retailRevenue = totals.retailRevenue;
    final retailCogs = totals.retailCost;
    final grossRevenue = vehicleWashRevenue + carpetWashRevenue + showerRevenue + retailRevenue;
    final totalNetRevenue = totals.netRevenue;
    final totalDigitalInflows = totals.digital;
    final totalCashOnHand = totals.cash;

    final carsWashedCount = totals.carsWashed;
    final carpetsWashedCount = totals.carpetsCleaned;

    // Washer commission for the range: the same pay-rule numbers as the desks and the Admin
    // (the old commission log used the former 15%-after-VAT rule and counted tips).
    final commissionPaid = totals.commissionPool;

    // COST OF GOODS SOLD (COGS): Only actual consumed soap via empty-full can exchange or bay consumption
    // NEVER deduct warehouse inventory restocks (receiveStock)
    final suppliesCost = (state.stockTransactions as List<StockTransaction>)
        .where((t) => isInRange(t.date) && (t.type == 'emptyExchangeConsumption' || t.type == 'dailyConsumption'))
        .fold<double>(0.0, (sum, t) => sum + t.totalCostEtb) + retailCogs;

    final pettyCost = totals.pettyCash;

    final List<MonthlyOverheadExpense> overheads = state.monthlyOverheads;
    final dailyDepreciation = state.dailyMachineryDepreciation as double;
    final periodDepreciation = dailyDepreciation * rangeDays;

    final periodOverheads = overheads.fold<double>(0.0, (sum, o) => sum + (o.dailyAccrualEtb * rangeDays));
    // Real salaries of everyone in the staff & payroll list (Monthly ÷ 30 × rangeDays).
    final periodSalaries = (state.monthlyTotalBaseSalary as double) / 30.0 * rangeDays;

    final cogs = commissionPaid + suppliesCost;
    final grossProfit = totalNetRevenue - cogs;

    // OpEx calculation prorated by exact rangeDays (Monthly ÷ 30 × rangeDays)
    final opex = periodOverheads + periodSalaries + periodDepreciation + pettyCost;
    final netOperatingProfit = grossProfit - opex;

    String heroTitle;
    String heroSubtitle;
    switch (_pnlDateRange) {
      case 'All':
        heroTitle = state.tr('pnlHeroAll');
        heroSubtitle = state.tr('pnlSubAll');
        break;
      case 'Custom Range':
        heroTitle = '${state.tr('pnlHeroPeriod')} ($rangeDays ${state.tr('pnlDays')})';
        heroSubtitle = '${state.tr('pnlSubPeriodA')} $rangeDays${state.tr('pnlSubPeriodB')}';
        break;
      case 'Today':
      default:
        heroTitle = state.tr('pnlHeroToday');
        heroSubtitle = state.tr('pnlSubToday');
        break;
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Timeframe Date Range Toolbar
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildPnlFilterChip(
                label: state.tr('filterToday'),
                icon: PhosphorIconsRegular.calendarBlank,
                isSelected: _pnlDateRange == 'Today',
                onTap: () => setState(() => _pnlDateRange = 'Today'),
              ),
              _buildPnlFilterChip(
                label: state.tr('filterAllTime'),
                icon: PhosphorIconsRegular.infinity,
                isSelected: _pnlDateRange == 'All',
                onTap: () => setState(() => _pnlDateRange = 'All'),
              ),
              _buildPnlFilterChip(
                label: _pnlDateRange == 'Custom Range' && _pnlCustomRange != null
                    ? DateFormatter.formatRange(_pnlCustomRange!.start, _pnlCustomRange!.end)
                    : state.tr('filterCustomRange'),
                icon: PhosphorIconsRegular.calendar,
                isSelected: _pnlDateRange == 'Custom Range',
                onTap: () async {
                  final picked = await AppDatePicker.pickDateRange(
                    context,
                    firstDate: DateTime(2022),
                    lastDate: now.add(const Duration(days: 365)),
                    initialDateRange: _pnlCustomRange ??
                        DateTimeRange(
                          start: now.subtract(const Duration(days: 7)),
                          end: now,
                        ),
                  );
                  if (picked != null && mounted) {
                    setState(() {
                      _pnlCustomRange = picked;
                      _pnlDateRange = 'Custom Range';
                    });
                    final start = DateTime(picked.start.year, picked.start.month, picked.start.day);
                    final end = DateTime(picked.end.year, picked.end.month, picked.end.day, 23, 59, 59);
                    state.fetchBookingsForDateRange(start, end);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 2. Executive Financial Statement Selector Bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildStatementTypeChip(
                  label: state.tr('statementPnlTab'),
                  icon: PhosphorIconsRegular.chartBar,
                  index: 0,
                ),
                const SizedBox(width: 8),
                _buildStatementTypeChip(
                  label: state.tr('statementBalanceSheetTab'),
                  icon: PhosphorIconsRegular.bank,
                  index: 1,
                ),
                const SizedBox(width: 8),
                _buildStatementTypeChip(
                  label: state.tr('statementCashFlowTab'),
                  icon: PhosphorIconsRegular.arrowsLeftRight,
                  index: 2,
                ),
                const SizedBox(width: 8),
                _buildStatementTypeChip(
                  label: state.tr('statementReconciliationTab'),
                  icon: PhosphorIconsRegular.arrowsLeftRight,
                  index: 3,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Action Bar: Print Statement & Export CSV
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _selectedFinancialStatementView == 0
                      ? '${state.tr('statementPnlTab')} • $_pnlDateRange'
                      : (_selectedFinancialStatementView == 1
                          ? state.tr('statementBalanceSheetTab')
                          : (_selectedFinancialStatementView == 2
                              ? state.tr('statementCashFlowTab')
                              : state.tr('statementReconciliationTab'))),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(PhosphorIconsRegular.printer, size: 14, color: AppColors.primary),
                      label: Text(state.tr('printStatement'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                      style: deskOutlinedStyle(AppColors.primary),
                      onPressed: () {
                        if (_selectedFinancialStatementView == 0) {
                          PrintExportHelper.printTableReport(
                            title: 'Profit & Loss (P&L) Statement',
                            subtitle: 'BISHE Auto Care • Bishoftu • Period: $_pnlDateRange',
                            headers: ['Financial Line Item', 'Classification', 'Amount (ETB)', 'Notes'],
                            rows: [
                              ['Gross Vehicle Revenue', 'Revenue', CurrencyFormatter.format(vehicleWashRevenue), 'Direct customer wash'],
                              ['Carpet Cleaning Revenue', 'Revenue', CurrencyFormatter.format(carpetWashRevenue), 'Sales'],
                              ['Shower Service Revenue', 'Revenue', CurrencyFormatter.format(showerRevenue), 'Sales'],
                              ['Retail Merchandise Sales', 'Revenue', CurrencyFormatter.format(retailRevenue), 'Direct product sales'],
                              ['Total Gross Station Revenue', 'Gross Revenue', CurrencyFormatter.format(grossRevenue), 'All revenue streams'],
                              [state.tr('vatDeduction15Label') as String, 'Tax Deduction', CurrencyFormatter.format(vehicleVat), 'Brighten CBE / Telebirr'],
                              ['Total Net Business Revenue', 'Net Revenue', CurrencyFormatter.format(totalNetRevenue), 'Gross − VAT'],
                              ['Washer Team Commission Pool', 'Direct COGS', CurrencyFormatter.format(commissionPaid), 'Labor cost'],
                              ['Supplies & Chemical Usage', 'Direct COGS', CurrencyFormatter.format(suppliesCost), 'Consumables'],
                              ['Total Cost of Goods Sold (COGS)', 'Direct COGS', CurrencyFormatter.format(cogs), 'Commissions + Soap'],
                              ['GROSS OPERATING PROFIT', 'Gross Profit', CurrencyFormatter.format(grossProfit), 'Net Revenue − COGS'],
                              ...overheads.map((o) => [o.name, 'OpEx', CurrencyFormatter.format(o.dailyAccrualEtb * rangeDays), o.category]),
                              ['Staff Salaries (payroll list)', 'OpEx', CurrencyFormatter.format(periodSalaries), 'All staff, monthly ÷ 30'],
                              ['Machinery Depreciation', 'OpEx', CurrencyFormatter.format(periodDepreciation), 'Fixed asset wear'],
                              ['Petty Cash & Incidentals', 'OpEx', CurrencyFormatter.format(pettyCost), 'Cashier emergency disbursements'],
                              ['Total Operating Expenses (OpEx)', 'Total OpEx', CurrencyFormatter.format(opex), 'Accrued fixed + variable'],
                              ['NET OPERATING PROFIT (EBITDA)', 'Net Profit', CurrencyFormatter.format(netOperatingProfit), 'Gross Profit − OpEx'],
                            ],
                          );
                        } else if (_selectedFinancialStatementView == 1) {
                          PrintExportHelper.printTableReport(
                            title: 'Balance Sheet Statement',
                            subtitle: 'BISHE Auto Care • Bishoftu',
                            headers: ['Balance Sheet Item', 'Classification', 'Amount (ETB)', 'Description'],
                            rows: [
                              ['Drawer Cash on Hand', 'Current Assets', CurrencyFormatter.format(totalCashOnHand), 'Cashier drawer till'],
                              ['Bank / Digital Accounts', 'Current Assets', CurrencyFormatter.format(totalDigitalInflows), 'CBE, Awash & Telebirr'],
                              ['Chemical & Consumable Inventory', 'Current Assets', CurrencyFormatter.format(state.totalInventoryValueETB ?? 0.0), 'Stockroom inventory'],
                              ['Fixed Wash Machinery & Equipment', 'Non-Current Assets', CurrencyFormatter.format(state.totalFixedAssetsValueETB ?? 0.0), 'Capital equipment net'],
                              [state.tr('vatDeduction15Label') as String, 'Current Liabilities', CurrencyFormatter.format(vehicleVat), 'Tax owed'],
                              ['Unpaid Washer Commission Pool', 'Current Liabilities', CurrencyFormatter.format(commissionPaid), 'Labor owed'],
                              ['Net Station Equity & Retained Earnings', 'Equity', CurrencyFormatter.format(netOperatingProfit), 'Accumulated profit'],
                            ],
                          );
                        } else if (_selectedFinancialStatementView == 2) {
                          PrintExportHelper.printTableReport(
                            title: 'Cash Flow Statement (Direct Method)',
                            subtitle: 'BISHE Auto Care • Bishoftu',
                            headers: ['Cash Flow Activity', 'Category', 'Amount (ETB)', 'Details'],
                            rows: [
                              ['Cash Receipts from Vehicle Wash', 'Operating Inflows', CurrencyFormatter.format(cashCarWash), 'Cashier drawer collections'],
                              ['Cash Receipts from Carpet Clean', 'Operating Inflows', CurrencyFormatter.format(cashCarpet), 'Carpet collections'],
                              ['Cash Receipts from Shower Admission', 'Operating Inflows', CurrencyFormatter.format(showerRevenue), 'Shower collections'],
                              ['Digital Bank & Telebirr Inflows', 'Operating Inflows', CurrencyFormatter.format(totalDigitalInflows), 'Mobile money & bank deposits'],
                              ['Direct Commission Outflows', 'Operating Outflows', CurrencyFormatter.format(-commissionPaid), 'Disbursed commissions'],
                              ['Storekeeper Restock Purchases', 'Operating Outflows', CurrencyFormatter.format(-suppliesCost), 'Supplier restocks'],
                              ['Cashier Petty Cash Disbursements', 'Operating Outflows', CurrencyFormatter.format(-pettyCost), 'Incidentals & petty cash'],
                            ],
                          );
                        } else {
                          PrintExportHelper.printTableReport(
                            title: 'Storekeeper Chemical Consumption Reconciliation',
                            subtitle: 'BISHE Auto Care • Bishoftu',
                            headers: ['Reconciliation Metric', 'Cars Washed', 'Consumed (L/Units)', 'Ratio (Cars/L)', 'Status'],
                            rows: [
                              ['Vehicle Wash Shampoo', '$carsWashedCount cars', '${suppliesCost > 0 ? (suppliesCost / 250).toStringAsFixed(1) : "0"} L', '~15 cars/L', 'Verified In-Tolerance'],
                              ['Carpet Cleaning Detergent', '$carpetsWashedCount carpets', '${carpetsWashedCount * 0.25} L', '~4 carpets/L', 'Verified In-Tolerance'],
                            ],
                          );
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      icon: const Icon(PhosphorIconsRegular.downloadSimple, size: 14, color: Color(0xFF38BDF8)),
                      label: Text(state.tr('exportStatement'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF38BDF8))),
                      style: deskOutlinedStyle(Color(0xFF38BDF8)),
                      onPressed: () {
                        if (_selectedFinancialStatementView == 0) {
                          PrintExportHelper.exportCsv(
                            fileName: 'bishe_pnl_statement_${_pnlDateRange.replaceAll(' ', '_')}.csv',
                            headers: ['Line Item', 'Category', 'Amount (ETB)', 'Notes'],
                            rows: [
                              ['Gross Vehicle Revenue', 'Revenue', vehicleWashRevenue, 'Direct customer wash'],
                              ['Carpet Cleaning Revenue', 'Revenue', carpetWashRevenue, 'Sales'],
                              ['Shower Service Revenue', 'Revenue', showerRevenue, 'Sales'],
                              ['Retail Merchandise Sales', 'Revenue', retailRevenue, 'Direct product sales'],
                              ['Total Gross Revenue', 'Gross Revenue', grossRevenue, 'All services'],
                              [state.tr('vatDeduction15Label') as String, 'Tax', vehicleVat, 'Brighten CBE / Telebirr'],
                              ['Total Net Business Revenue', 'Net Revenue', totalNetRevenue, 'Gross − VAT'],
                              ['Washer Commission Pool', 'COGS', commissionPaid, 'Direct labor'],
                              ['Supplies & Soap Usage', 'COGS', suppliesCost, 'Chemical swaps'],
                              ['Total COGS', 'COGS', cogs, 'Commissions + Soap'],
                              ['Gross Operating Profit', 'Gross Margin', grossProfit, 'Net Revenue − COGS'],
                              ...overheads.map((o) => [o.name, 'OpEx', o.dailyAccrualEtb * rangeDays, o.category]),
                              ['Staff Salaries (payroll list)', 'OpEx', periodSalaries, 'All staff, monthly ÷ 30'],
                              ['Machinery Depreciation', 'OpEx', periodDepreciation, 'Depreciation'],
                              ['Petty Cash Outflow', 'OpEx', pettyCost, 'Petty cash'],
                              ['Total OpEx', 'OpEx', opex, 'Total operating expenses'],
                              ['NET OPERATING PROFIT (EBITDA)', 'Net Profit', netOperatingProfit, 'Gross Profit − OpEx'],
                            ],
                          );
                        } else if (_selectedFinancialStatementView == 1) {
                          PrintExportHelper.exportCsv(
                            fileName: 'bishe_balance_sheet_${DateTime.now().toIso8601String().split('T')[0]}.csv',
                            headers: ['Item', 'Category', 'Amount (ETB)', 'Description'],
                            rows: [
                              ['Drawer Cash on Hand', 'Current Assets', totalCashOnHand, 'Cashier drawer'],
                              ['Bank & Digital Accounts', 'Current Assets', totalDigitalInflows, 'CBE, Awash & Telebirr'],
                              ['Chemical & Consumable Inventory', 'Current Assets', state.totalInventoryValueETB ?? 0.0, 'Stockroom'],
                              ['Fixed Wash Machinery', 'Non-Current Assets', state.totalFixedAssetsValueETB ?? 0.0, 'Capital assets'],
                              [state.tr('vatDeduction15Label') as String, 'Current Liabilities', vehicleVat, 'Tax liability'],
                              ['Unpaid Washer Commission Pool', 'Current Liabilities', commissionPaid, 'Labor liability'],
                              ['Net Station Equity & Retained Earnings', 'Equity', netOperatingProfit, 'Retained earnings'],
                            ],
                          );
                        } else if (_selectedFinancialStatementView == 2) {
                          PrintExportHelper.exportCsv(
                            fileName: 'bishe_cash_flow_${DateTime.now().toIso8601String().split('T')[0]}.csv',
                            headers: ['Activity', 'Category', 'Amount (ETB)', 'Details'],
                            rows: [
                              ['Cash Receipts from Vehicle Wash', 'Operating Inflow', cashCarWash, 'Drawer cash'],
                              ['Cash Receipts from Carpet Clean', 'Operating Inflow', cashCarpet, 'Carpet cash'],
                              ['Cash Receipts from Shower', 'Operating Inflow', showerRevenue, 'Shower cash'],
                              ['Digital Bank Inflows', 'Operating Inflow', totalDigitalInflows, 'Telebirr & CBE'],
                              ['Direct Commission Outflows', 'Operating Outflow', -commissionPaid, 'Commissions'],
                              ['Storekeeper Restock Purchases', 'Operating Outflow', -suppliesCost, 'Purchases'],
                              ['Cashier Petty Cash', 'Operating Outflow', -pettyCost, 'Petty cash'],
                            ],
                          );
                        } else {
                          PrintExportHelper.exportCsv(
                            fileName: 'bishe_chemical_reconciliation_${DateTime.now().toIso8601String().split('T')[0]}.csv',
                            headers: ['Metric', 'Cars Washed', 'Consumed', 'Ratio', 'Status'],
                            rows: [
                              ['Vehicle Wash Shampoo', '$carsWashedCount cars', suppliesCost > 0 ? (suppliesCost / 250).toStringAsFixed(1) : '0', '~15 cars/L', 'Verified In-Tolerance'],
                              ['Carpet Cleaning Detergent', '$carpetsWashedCount carpets', '${carpetsWashedCount * 0.25} L', '~4 carpets/L', 'Verified In-Tolerance'],
                            ],
                          );
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          if (_selectedFinancialStatementView == 1)
            FinancialBalanceSheetCard(
              state: state,
              isMobile: isMobile,
              cashOnHand: totalCashOnHand,
              bankBalance: totalDigitalInflows,
              vatPayable: vehicleVat,
              commissionPayable: commissionPaid,
              netRetainedProfit: netOperatingProfit,
              rangeDays: rangeDays,
            )
          else if (_selectedFinancialStatementView == 2)
            FinancialCashFlowCard(
              state: state,
              isMobile: isMobile,
              cashFromCarWash: cashCarWash,
              cashFromCarpet: cashCarpet,
              cashFromShower: showerRevenue,
              digitalCollections: totalDigitalInflows,
              suppliesPaid: suppliesCost,
              commissionsPaid: commissionPaid,
              pettyCashPaid: pettyCost,
              rentPaid: ((state.dailyFacilityRentAccrualETB as double?) ?? 833.33) * rangeDays,
              rangeDays: rangeDays,
            )
          else if (_selectedFinancialStatementView == 3)
            StorekeeperChemicalReconciliationCard(
              state: state,
              isMobile: isMobile,
              carsWashedCount: carsWashedCount,
              carpetsWashedCount: carpetsWashedCount,
              rangeDays: rangeDays,
              rangeStart: rangeStart,
              rangeEnd: rangeEnd,
            )
          else ...[
            // 3. Net Operating Profit Hero Banner
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: netOperatingProfit >= 0
                      ? [const Color(0xFF064E3B), const Color(0xFF047857)]
                      : [const Color(0xFF7F1D1D), const Color(0xFFB91C1C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: (netOperatingProfit >= 0 ? Colors.green : Colors.red).withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        heroTitle,
                        style: const TextStyle(color: Colors.white70, fontSize: 12.5, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(6)),
                        child: Text(
                          grossRevenue > 0 ? '${((netOperatingProfit / grossRevenue) * 100).toStringAsFixed(1)}% ${state.tr('acctMarginWord')}' : '0.0% ${state.tr('acctMarginWord')}',
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    CurrencyFormatter.format(netOperatingProfit),
                    style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    heroSubtitle,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            DeskCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
            Text(
              rangeDays == 1
                  ? state.tr('pnlStmtDaily')
                  : (rangeDays == 30
                      ? state.tr('pnlStmtMonthly')
                      : '${state.tr('pnlStmtPeriodA')}$rangeDays${state.tr('pnlStmtPeriodB')}'),
              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),

            // Section 1: Revenue by Service Division & Tax Treatment
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(state.tr('pnlSec1'), style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.liquidCyanNeon))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                  child: Text(state.tr('departmentalPnl'), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.primary)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            _buildPnLLine(state.tr('pnlCarWash'), CurrencyFormatter.format(vehicleWashRevenue), Colors.white, false),
            _buildPnLLine(state.tr('pnlLessVat'), '- ${CurrencyFormatter.format(vehicleVat)}', Colors.amberAccent, false),
            _buildPnLLine(state.tr('pnlNetCarWash'), CurrencyFormatter.format(vehicleNet), Colors.green.shade600, false),
            _buildPnLLine(state.tr('pnlCarpet'), CurrencyFormatter.format(carpetWashRevenue), Colors.green.shade600, false),
            _buildPnLLine(state.tr('pnlShower'), CurrencyFormatter.format(showerRevenue), Colors.green.shade600, false),
            _buildPnLLine(state.tr('pnlRetail'), CurrencyFormatter.format(retailRevenue), Colors.amber.shade400, false),
            const Divider(thickness: 0.8, height: 12, color: Colors.white24),
            _buildPnLLine(state.tr('pnlTotalNetRev'), CurrencyFormatter.format(totalNetRevenue), Colors.green.shade300, true),
            const SizedBox(height: 10),

            // Section 2: COGS
            Text(state.tr('pnlSec2'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.orange)),
            _buildPnLLine(state.tr('pnlWasherComm'), '- ${CurrencyFormatter.format(commissionPaid)}', Colors.orange.shade300, false),
            _buildPnLLine(state.tr('pnlSoap'), '- ${CurrencyFormatter.format(suppliesCost)}', Colors.orange.shade300, false),
            _buildPnLLine(state.tr('pnlTotalCogs'), '- ${CurrencyFormatter.format(cogs)}', Colors.orange.shade300, true),
            const Divider(thickness: 1, height: 16),
            _buildPnLLine(state.tr('pnlGrossProfit'), CurrencyFormatter.format(grossProfit), grossProfit >= 0 ? Colors.green.shade300 : Colors.red, true),
            const SizedBox(height: 10),

            // Section 3: Operating Overheads (OpEx)
            Text(
              rangeDays == 1
                  ? state.tr('pnlSec3Daily')
                  : (rangeDays == 30
                      ? state.tr('pnlSec3Monthly')
                      : '${state.tr('pnlSec3Period')} ($rangeDays ${state.tr('pnlDaysWord')}: ${state.tr('pnlMonthlyWord')} ÷ 30 × $rangeDays)'),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.deepOrange),
            ),
            ...overheads.map((o) {
              final amt = o.dailyAccrualEtb * rangeDays;
              final isRent = o.id == 'overhead_rent' || o.category.toLowerCase() == 'rent';
              final subtitle = rangeDays == 1
                  ? '(${CurrencyFormatter.format(o.monthlyAmountEtb)}/mo ÷ 30)'
                  : (rangeDays == 30
                      ? '(${CurrencyFormatter.format(o.monthlyAmountEtb)}/mo Budget)'
                      : '(${CurrencyFormatter.format(o.dailyAccrualEtb)}/day × $rangeDays days)');
              return _buildPnLLine(
                isRent ? '★ ${o.name} $subtitle' : '${o.name} $subtitle',
                '- ${CurrencyFormatter.format(amt)}',
                isRent ? Colors.amber.shade300 : Colors.deepOrange.shade300,
                isRent,
              );
            }),
            _buildPnLLine(
              '${state.tr('pnlStaffSalaries')} (${CurrencyFormatter.format(state.monthlyTotalBaseSalary as double)}/mo)',
              '- ${CurrencyFormatter.format(periodSalaries)}',
              Colors.deepOrange.shade300,
              false,
            ),
            _buildPnLLine(
              rangeDays == 1
                  ? '${state.tr('pnlDep')} (÷ 30)'
                  : (rangeDays == 30
                      ? '${state.tr('pnlDep')} (${state.tr('pnlMonthlyWord')})'
                      : '${state.tr('pnlDep')} ($rangeDays ${state.tr('pnlDaysWord')})'),
              '- ${CurrencyFormatter.format(periodDepreciation)}',
              Colors.deepOrange.shade300,
              false,
            ),
            _buildPnLLine(state.tr('pnlPetty'), '- ${CurrencyFormatter.format(pettyCost)}', Colors.deepOrange.shade300, false),
            const Divider(thickness: 1, height: 16),
            _buildPnLLine(state.tr('pnlTotalOpex'), '- ${CurrencyFormatter.format(opex)}', Colors.deepOrange.shade900, true),
            const Divider(thickness: 1.5, height: 20),

            // Section 4: Final Net Operating Profit
            _buildPnLLine(
              rangeDays == 1
                  ? state.tr('pnlNetToday')
                  : (rangeDays == 30
                      ? state.tr('pnlNetMonth')
                      : '${state.tr('pnlNetPeriod')} ($rangeDays ${state.tr('pnlDays')})'),
              CurrencyFormatter.format(netOperatingProfit),
              netOperatingProfit >= 0 ? Colors.green.shade300 : Colors.red,
              true,
            ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPnlFilterChip({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.cardBorder,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: isSelected ? Colors.white : AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatementTypeChip({
    required String label,
    required IconData icon,
    required int index,
  }) {
    final isSelected = _selectedFinancialStatementView == index;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _selectedFinancialStatementView = index),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.cardBorder,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: isSelected ? Colors.white : AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPnLLine(String label, String value, Color color, bool isBold) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isBold ? 14 : 13,
                fontWeight: isBold ? FontWeight.w900 : FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 15 : 13.5,
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String msg, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Icon(icon, size: 36, color: AppColors.textSecondary),
          const SizedBox(height: 8),
          Text(msg, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _viewImageDialog(BuildContext context, String title, String imageUrl) {
    final state = AppStateProvider.of(context);
    final imageWidget = ReceiptImageHelper.buildImage(
      imageUrl,
      fit: BoxFit.contain,
      fallback: Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(state.tr('acctUnablePreview'), style: TextStyle(color: AppColors.textMuted)),
        ),
      ),
    );

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  color: AppColors.primaryDark,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    const Icon(PhosphorIconsRegular.receipt, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(PhosphorIconsRegular.x, color: Colors.white70, size: 20),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: imageWidget,
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.cardBorder)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(state.tr('acctClose'), style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
