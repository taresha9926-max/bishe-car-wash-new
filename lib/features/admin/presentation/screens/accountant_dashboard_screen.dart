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
import '../widgets/loyalty_report_card.dart';
import 'package:bishe_car_wash/features/inventory/presentation/widgets/supply_estimate_panels.dart';
import '../widgets/bishe_ai_executive_sheet.dart';
import '../../../booking_service/presentation/screens/vehicle_history_screen.dart';
import 'package:bishe_car_wash/features/admin/presentation/widgets/washer_shares_month_card.dart';
import 'package:bishe_car_wash/core/widgets/account_money_cards.dart';
import 'package:bishe_car_wash/core/widgets/monthly_expenses_card.dart';
import 'package:bishe_car_wash/core/widgets/app_date_picker.dart';
import 'package:bishe_car_wash/core/widgets/held_cash_card.dart';
import 'credit_wash_accounts_screen.dart';

part 'accountant_dashboard_sections.dart';
part 'accountant_dashboard_reports.dart';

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



  // ==========================================
  // TAB 1: CASHIER CLOSINGS & BANK AUDITS
  // ==========================================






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


  // ==========================================
  // TAB 3: SUPPLIES & OPEX
  // ==========================================


  // ==========================================
  // TAB 4: PROFIT & LOSS (P&L) STATEMENT
  // ==========================================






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
