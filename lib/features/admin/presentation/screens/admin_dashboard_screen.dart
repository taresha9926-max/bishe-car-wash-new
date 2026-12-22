import 'package:bishe_car_wash/core/widgets/shower_batch_widgets.dart';
import 'dart:math' as math;
import 'package:bishe_car_wash/core/widgets/retail_stock_overview_card.dart';
import 'package:bishe_car_wash/core/widgets/stock_purchases_card.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/financial_totals_service.dart';
import '../../../../core/utils/auto_care_assets.dart';
import '../../../../core/utils/station_time.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/receipt_image_helper.dart';
import '../../../../core/utils/url_launcher_helper.dart';
import '../../../../core/widgets/app_role_header.dart';
import '../../../../core/widgets/closing_sync_warning_banner.dart';
import '../../../../core/widgets/financial_pnl_statement_card.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/shared_washer_commission_hub.dart';
import '../../../../core/widgets/staff_attendance_card.dart';
import '../../../booking_service/domain/models/wash_booking.dart';
import '../../../booking_service/domain/models/payment_info.dart';
import '../../../booking_service/domain/models/wash_status.dart';
import '../../../booking_service/presentation/screens/financial_reports_view.dart';
import '../../../booking_service/presentation/screens/vehicle_history_screen.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import '../../../welcome/domain/models/tiktok_ad_video.dart';
import '../widgets/admin_feedback_moderation_card.dart';
import '../widgets/admin_glance_widgets.dart';
import '../../../../core/widgets/petty_cash_list_card.dart';
import '../widgets/shower_retail_history_card.dart';
import '../widgets/staff_payroll_card.dart';
import '../../domain/models/pending_approval_request.dart';
import '../widgets/records_section_tiles.dart';
import '../widgets/bishe_ai_executive_sheet.dart';
import '../widgets/sentinel_cross_ref_card.dart';
import '../../../cashier/presentation/widgets/missed_car_widgets.dart';
import '../../../cashier/presentation/widgets/digital_payments_confirm_card.dart';
import 'accountant_dashboard_screen.dart';
import 'credentials_management_screen.dart';
import 'pricing_management_screen.dart';
import 'supply_recipes_screen.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/supply_recipe.dart';
import 'staff_management_screen.dart';
import 'package:bishe_car_wash/features/admin/presentation/widgets/washer_shares_month_card.dart';
import 'package:bishe_car_wash/core/widgets/account_money_cards.dart';
import 'package:bishe_car_wash/core/widgets/desk_float_card.dart';
import 'package:bishe_car_wash/core/widgets/monthly_expenses_card.dart';
import 'package:bishe_car_wash/core/widgets/app_date_picker.dart';
import 'package:bishe_car_wash/core/widgets/held_cash_card.dart';
import 'package:bishe_car_wash/features/inventory/presentation/widgets/item_balance_panel.dart';

enum AdminTimeFilter {
  today,
  all,
  customRange;

  String localizedLabel(dynamic state, [DateTimeRange? selectedRange]) {
    switch (this) {
      case AdminTimeFilter.today:
        return state.tr('filterToday');
      case AdminTimeFilter.all:
        return state.tr('filterAllTime');
      case AdminTimeFilter.customRange:
        if (selectedRange != null) {
          return DateFormatter.formatRange(selectedRange.start, selectedRange.end);
        }
        return state.tr('filterCustomRange');
    }
  }
}

class _AdminActionItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? imageUrl;
  final Color color;
  final String? badge;
  final VoidCallback onTap;

  const _AdminActionItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.imageUrl,
    required this.color,
    this.badge,
    required this.onTap,
  });
}

/// Streamlined 3-Tab Executive Admin Action Desk:
/// - Top Priority Alerts & Active OTP Verification Cards (only surfaced when action is needed)
/// - Tab 0: Overview & Cash (Time filter, Health gauges, KPIs, P&L, Shift custody, Reports/History)
/// - Tab 1: Pricing & Team (Pricing/Inventory, Staff, Security PINs, Clear All, Commission Hub, Weekly Reports)
/// - Tab 2: Customers & Ads (Feedback moderation, Digital Receipts audit, Hotline & SMS, TikTok Reels)
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  /// null = the "at a glance" home; otherwise the open detail section
  /// ('money', 'team', 'catalog', 'customers', 'history').
  String? _openSection;
  final ScrollController _scrollController = ScrollController();
  AdminTimeFilter _selectedFilter = AdminTimeFilter.today;
  DateTimeRange? _selectedCustomRange;
  late final TextEditingController _cashierPhoneController;
  late final TextEditingController _customerPhoneController;
  final _adminCashierOtpController = TextEditingController();
  final _adminNightOtpController = TextEditingController();
  bool _phoneControllerInitialized = false;

  // Collapsible Accordion State on Executive Home (Tab 0)
  bool _isPnlExpanded = false;
  bool _isSentinelExpanded = false;
  bool _isCommissionPoolExpanded = false;
  bool _isMissedCarsExpanded = false;
  bool _isFeedbackAndMediaExpanded = false;

  @override
  void initState() {
    super.initState();
    _cashierPhoneController = TextEditingController();
    _customerPhoneController = TextEditingController();
    // The month's expenses, VAT transfers and held cash for the P&L and cards.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final st = AppStateProvider.read(context);
      st.loadMonthMoney();
      st.loadHeldCash();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _cashierPhoneController.dispose();
    _customerPhoneController.dispose();
    _adminCashierOtpController.dispose();
    _adminNightOtpController.dispose();
    super.dispose();
  }

  /// Station days (Bishoftu, UTC+3) — the same "today" as every other screen.
  bool _matchesFilter(DateTime dt) {
    switch (_selectedFilter) {
      case AdminTimeFilter.today:
        return StationTime.isToday(dt);
      case AdminTimeFilter.all:
        return true;
      case AdminTimeFilter.customRange:
        final today = StationTime.now();
        final range = _selectedCustomRange ?? DateTimeRange(start: today, end: today);
        return StationTime.isWithinDays(dt, range.start, range.end);
    }
  }

  FinancialReportFilter get _mappedFinancialFilter {
    switch (_selectedFilter) {
      case AdminTimeFilter.today:
        return FinancialReportFilter.today;
      case AdminTimeFilter.all:
        return FinancialReportFilter.all;
      case AdminTimeFilter.customRange:
        return FinancialReportFilter.customRange;
    }
  }

  String _selectedRangeSubtitle(dynamic state) {
    final now = DateTime.now();
    switch (_selectedFilter) {
      case AdminTimeFilter.today:
        return '${state.tr("filterToday")} (${DateFormatter.formatDate(now)})';
      case AdminTimeFilter.all:
        return state.tr('filterAllTime');
      case AdminTimeFilter.customRange:
        final r = _selectedCustomRange;
        return r == null
            ? state.tr('filterToday')
            : DateFormatter.formatRange(r.start, r.end);
    }
  }

  int get _selectedRangeDays {
    switch (_selectedFilter) {
      case AdminTimeFilter.today:
        return 1;
      case AdminTimeFilter.all:
        return 30;
      case AdminTimeFilter.customRange:
        final r = _selectedCustomRange;
        if (r != null) {
          return math.max(1, r.end.difference(r.start).inDays + 1);
        }
        return 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isMobile = ResponsiveLayout.isMobile(context);

    if (!_phoneControllerInitialized) {
      _cashierPhoneController.text = state.cashierSmsPhone;
      _customerPhoneController.text = state.customerPhoneBookingNumber;
      _phoneControllerInitialized = true;
    }

    // Consistent period calculations across car washes, carpets, showers, tips & OpEx
    // Attributed by actual collection date (paidAt ?? createdAt) for postponed carry-overs.
    final allBookings = state.bookings;
    // One source of numbers: FinancialTotalsService (same as Cashier, Manager, Accountant).
    final FinancialTotals totals = state.totalsFor(inPeriod: _matchesFilter);
    final completedCars = allBookings
        .where((b) => !b.isCarpet && b.status == WashStatus.completed && _matchesFilter(FinancialTotalsService.revenueMoment(b)))
        .length;
    final carpetsWashedCount = allBookings
        .where((b) => b.isCarpet && b.status == WashStatus.completed && _matchesFilter(FinancialTotalsService.revenueMoment(b)))
        .length;

    final showerUserCount = totals.showerUsers;
    final showerRevenue = totals.showerRevenue;
    final retailItemsCount = totals.retailItems;
    final retailRevenue = totals.retailRevenue;
    final retailCogs = totals.retailCost;
    final serviceRevenue = totals.serviceRevenue;
    final tipsRevenue = totals.tips;
    // Sales only: tips belong to the washers (they are not station revenue).
    final totalRevenue = totals.grossRevenue - totals.tips;
    final totalCashRevenue = totals.cash;
    final totalDigitalRevenue = totals.digital;
    final totalPettyCash = totals.pettyCash;
    final totalSupplies = state.stockTransactions
        .where((t) =>
            _matchesFilter(t.date) &&
            // Used chemicals only (exchanges); a purchase is stock, not an expense.
            (t.type == 'emptyExchangeConsumption' || t.type == 'dailyConsumption'))
        .fold<double>(0.0, (sum, t) => sum + t.totalCostEtb) + retailCogs;
    final vehicleWashRev = totals.carWashRevenue;
    final carpetWashRev = totals.carpetRevenue;
    // VAT: 15% of the station money paid into Brighten's accounts (new rules).
    final vatDeducted = totals.vat;
    final netServiceRevenue = totals.netServiceRevenue;
    // Commission only: tips are not station revenue, so they are not subtracted either.
    final commissionPool = totals.commissionPool;

    final digitalBookings = allBookings.where((b) => b.payment.isPaid && b.payment.method.isDigital).toList();

    // Show Cashier Handover card ONLY when Cashier requested Admin verification (admin_otp)
    // and Manager Night Handover card ONLY when Manager submitted Night Closing OTP.
    final anyPendingDay = state.pendingCashierAdminHandover;
    final pendingNight = state.pendingAdminNightHandover;

    return PopScope(
      canPop: _openSection == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _openSection != null) {
          _openSectionNamed(null);
        }
      },
      child: Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppRoleHeader(
        title: state.tr('adminTitle'),
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(PhosphorIconsRegular.sparkle, color: AppColors.liquidCyanNeon),
            tooltip: state.tr('aiExecutiveTitle'),
            onPressed: () => BisheAiExecutiveSheet.show(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => state.loadData(),
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 28 : (isMobile ? 12 : 20),
            vertical: isMobile ? 10 : 16,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (state.hasNewCashierClosingAlert &&
                      state.latestClosingAlert != null &&
                      state.latestClosingAlert!.isHandoverAccepted)
                    _buildClosingAlertBanner(context, state),
                  // Cash kept by a desk after closing (red when overdue).
                  HeldCashCard(state: state),

                  SoftSwitcher(
                    childKey: _openSection ?? 'home',
                    child: SizedBox(
                      width: double.infinity,
                      child: _openSection == null
                          ? _buildGlanceHome(
                              context,
                              state,
                              isMobile,
                              anyPendingDay: anyPendingDay,
                              pendingNight: pendingNight,
                              completedCars: completedCars,
                              carpetsWashedCount: carpetsWashedCount,
                              showerUserCount: showerUserCount,
                              retailItemsCount: retailItemsCount,
                              totalRevenue: totalRevenue,
                              vehicleWashRev: vehicleWashRev,
                              carpetWashRev: carpetWashRev,
                              showerRevenue: showerRevenue,
                              retailRevenue: retailRevenue,
                              commissionPool: commissionPool,
                              totalPettyCash: totalPettyCash,
                              totalCashRevenue: totalCashRevenue,
                              totalDigitalRevenue: totalDigitalRevenue,
                              digitalBookings: digitalBookings,
                            )
                          : _buildOpenSection(
                              context,
                              state,
                              isMobile,
                              completedCars: completedCars,
                              carpetsWashedCount: carpetsWashedCount,
                              showerUserCount: showerUserCount,
                              retailItemsCount: retailItemsCount,
                              totalRevenue: totalRevenue,
                              vehicleWashRev: vehicleWashRev,
                              carpetWashRev: carpetWashRev,
                              showerRevenue: showerRevenue,
                              retailRevenue: retailRevenue,
                              commissionPool: commissionPool,
                              totalPettyCash: totalPettyCash,
                              totalSupplies: totalSupplies,
                              totalCashRevenue: totalCashRevenue,
                              totalDigitalRevenue: totalDigitalRevenue,
                              digitalBookings: digitalBookings,
                              vatDeducted: vatDeducted,
                            ),
                    ),
                  ),

                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
    );
  }

  // ===========================================================================
  // TOP ALERTS & 3-TAB NAVIGATION BAR
  // ===========================================================================

  /// A shift closed with digital payments not all confirmed: what was wrong and the reason given.
  Widget _buildClosingDigitalWarning(dynamic state, dynamic closing) {
    final isNight = closing.shiftType == 'night';
    // How it stands now (the note below is what it was at closing).
    final live = state.liveDigitalCheckFor(closing);
    final notReceived = (live.notReceivedCount as int) > 0;
    return Container(
      key: ValueKey('closing_digital_warning_${closing.id}'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: notReceived ? const Color(0xFF450A0A) : const Color(0xFF451A03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: notReceived ? Colors.redAccent : const Color(0xFFF59E0B)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(PhosphorIconsRegular.warning, color: Color(0xFFFCD34D), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${isNight ? state.tr('nightClosingTitle') : state.tr('dailyClosing')} • ${closing.cashierName} • '
                  '${DateFormatter.formatDateTime(closing.closedAt)}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5),
                ),
                const SizedBox(height: 4),
                Text(
                  '${state.tr('dcwAtClosing')}: ${closing.digitalCheckWarning ?? ''}',
                  style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 11.5, height: 1.35),
                ),
                if ((live.recordedDigital as double) > 0) ...[
                  const SizedBox(height: 3),
                  Text(
                    '${state.tr('dcwNow')}: ${live.describe()}',
                    key: ValueKey('closing_digital_now_${closing.id}'),
                    style: TextStyle(
                      color: notReceived ? Colors.redAccent : Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClosingAlertBanner(BuildContext context, dynamic state) {
    final alert = state.latestClosingAlert!;
    final isNight = alert.shiftType == 'night';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF0F766E), Color(0xFF115E59)]),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(PhosphorIconsRegular.sealCheck, color: Colors.greenAccent, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isNight ? state.tr('nightClosingConfirmed') : state.tr('dailyClosingConfirmed'),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                ),
                Text(
                  '${alert.cashierName} • ${CurrencyFormatter.format(alert.handoverCashAmount)} • ${CurrencyFormatter.format(alert.grossRevenue)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => state.dismissCashierClosingAlert(),
            icon: const Icon(PhosphorIconsRegular.x, color: Colors.white70, size: 18),
            tooltip: state.tr('close'),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveHandoverCards(
    BuildContext context,
    dynamic state,
    dynamic anyPendingDay,
    dynamic pendingNight,
  ) {
    final isDayPending = anyPendingDay != null && !anyPendingDay.isHandoverAccepted;
    final isNightPending = pendingNight != null && !pendingNight.isHandoverAccepted;

    return Column(
      children: [
        if (isDayPending)
          _buildSingleOtpVerificationCard(
            context: context,
            state: state,
            controller: _adminCashierOtpController,
            title: state.tr('cashierHandoverVerification'),
            badgeText: state.tr('pendingDayOtpBadge'),
            subtitle: [
              '${anyPendingDay.cashierName} • ${CurrencyFormatter.format(anyPendingDay.handoverCashAmount > 0 ? anyPendingDay.handoverCashAmount : anyPendingDay.cashRemaining)}',
              if (anyPendingDay.notes != null && anyPendingDay.notes.toString().trim().isNotEmpty)
                anyPendingDay.notes.toString().trim(),
            ].join('\n'),
            buttonLabel: state.tr('confirmCashierHandover'),
            accentColor: const Color(0xFFD97706),
            icon: PhosphorIconsRegular.sun,
            onVerify: () => _handleInlineAdminVerifyCashier(context, state),
          ),
        if (isDayPending && isNightPending) const SizedBox(height: 10),
        if (isNightPending)
          _buildSingleOtpVerificationCard(
            context: context,
            state: state,
            controller: _adminNightOtpController,
            title: state.tr('managerHandoverVerification'),
            badgeText: state.tr('pendingVaultSealBadge'),
            subtitle: [
              '${pendingNight.cashierName} • ${CurrencyFormatter.format(pendingNight.handoverCashAmount)}',
              if (pendingNight.notes != null && pendingNight.notes.toString().trim().isNotEmpty)
                pendingNight.notes.toString().trim(),
            ].join('\n'),
            buttonLabel: state.tr('confirmManagerNightCash'),
            accentColor: const Color(0xFF4338CA),
            icon: PhosphorIconsRegular.shield,
            onVerify: () => _handleInlineAdminVerifyNight(context, state),
          ),
      ],
    );
  }

  Widget _buildSingleOtpVerificationCard({
    required BuildContext context,
    required dynamic state,
    required TextEditingController controller,
    required String title,
    required String badgeText,
    required String subtitle,
    required String buttonLabel,
    required Color accentColor,
    required IconData icon,
    required VoidCallback onVerify,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: accentColor),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: accentColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              SizedBox(
                width: 122,
                height: 40,
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: 4, color: Colors.white),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: state.tr('enterOtp'),
                    filled: true,
                    fillColor: const Color(0xFF1E293B),
                    contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: accentColor, width: 2),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onVerify,
                  icon: const Icon(PhosphorIconsRegular.lockKey, size: 16),
                  label: Text(
                    buttonLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // AT A GLANCE HOME — what happened + what needs the admin, on one screen.
  // The old tabs are now the "Open details" tiles (nothing removed).
  // ===========================================================================

  /// Opens a detail section (or the overview when [id] is null) from the top.
  void _openSectionNamed(String? id) {
    setState(() => _openSection = id);
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  Widget _buildGlanceHome(
    BuildContext context,
    dynamic state,
    bool isMobile, {
    required dynamic anyPendingDay,
    required dynamic pendingNight,
    required int completedCars,
    required int carpetsWashedCount,
    required int showerUserCount,
    required int retailItemsCount,
    required double totalRevenue,
    required double vehicleWashRev,
    required double carpetWashRev,
    required double showerRevenue,
    required double retailRevenue,
    required double commissionPool,
    required double totalPettyCash,
    required double totalCashRevenue,
    required double totalDigitalRevenue,
    required List<WashBooking> digitalBookings,
  }) {
    final missedPending = (state.pendingMissedCars as List).length;
    final reviewsPending = (state.pendingCustomerFeedback as List).length;
    final approvalsPending = (state.pendingApprovals as List).length;
    final hasOtp = anyPendingDay != null || pendingNight != null;
    // Manual digital-payment checks (PayGuard on hold).
    final paymentsToConfirm = state.adminPaymentsToConfirmCount;
    final notReceivedCount = state.notReceivedDigitalPayments.length;
    final closingWarnings = state.closingsWithDigitalWarnings.length;
    // Store items at or below their minimum (shown on their own; the Storekeeper can also ask).
    final lowStockCount = (state.lowStoreItems as List).length;
    final storeRequestsOpen = (state.openStoreRequests as List).length;
    // The Manager's transfers to the owner / Brighten waiting for confirmation.
    final transfersToConfirm = (state.transfersToConfirm as List).length;
    final actionCount = (lowStockCount > 0 || storeRequestsOpen > 0 ? 1 : 0) +
        (transfersToConfirm > 0 ? 1 : 0) +
        (paymentsToConfirm > 0 ? 1 : 0) +
        (notReceivedCount > 0 ? 1 : 0) +
        (closingWarnings > 0 ? 1 : 0) +
        (anyPendingDay != null ? 1 : 0) +
        (pendingNight != null ? 1 : 0) +
        approvalsPending +
        (missedPending > 0 ? 1 : 0) +
        (reviewsPending > 0 ? 1 : 0);

    // PayGuard: judged per phone, from what the phones really reported.
    final isSentinelOnline = state.payGuardAllOnline == true;
    final int? sentinelBattery = state.payGuardLowestBattery;
    final payGuardSummary =
        '${state.payGuardOnlineCount}/${(state.payGuardPhones as List).length} ${state.tr('payGuardOnlineSuffix')}';
    final payGuardBatteryText = sentinelBattery != null
        ? '${state.tr('batteryLevel')} $sentinelBattery%'
        : state.tr('payGuardNeverReported');

    // Live queue (same stages as the desks' queue board).
    final active = (state.bookings as List<WashBooking>).where((b) => b.status != WashStatus.cancelled);
    final waiting = active
        .where((b) => b.status == WashStatus.pending || b.status == WashStatus.confirmed || b.status == WashStatus.assignedToBay)
        .length;
    final washing = active.where((b) => b.status == WashStatus.washing || b.status == WashStatus.drying).length;
    final readyToPay = active
        .where((b) => (b.status == WashStatus.completed || b.status == WashStatus.readyForPickup) && !b.payment.isPaid)
        .length;

    final bookingsInPeriod = (state.bookings as List<WashBooking>)
        .where((b) => _matchesFilter(FinancialTotalsService.revenueMoment(b)))
        .length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final wide = w >= 900;
        final medium = w >= 600;

        final revenueCard = GlanceRevenueCard(
          title: '${state.tr('kpiTotalRevenue')} · ${_selectedFilter.localizedLabel(state, _selectedCustomRange)}',
          total: totalRevenue,
          isMobile: isMobile,
          parts: [
            GlanceSplitPart(state.tr('glanceCarWash'), vehicleWashRev, AppColors.liquidCyanNeon),
            GlanceSplitPart(state.tr('glanceCarpet'), carpetWashRev, const Color(0xFF38BDF8)),
            GlanceSplitPart(state.tr('glanceShower'), showerRevenue, const Color(0xFF34D399)),
            GlanceSplitPart(state.tr('glanceShop'), retailRevenue, const Color(0xFFFCD34D)),
          ],
          boxes: [
            (state.tr('glanceCash') as String, totalCashRevenue, Colors.white),
            (state.tr('glanceDigital') as String, totalDigitalRevenue, Colors.white),
            (state.tr('kpiWasherCommission') as String, commissionPool, const Color(0xFFFCD34D)),
          ],
        );

        final tiles = <Widget>[
          GlanceStatTile(
            icon: PhosphorIconsRegular.car,
            color: AppColors.liquidCyanNeon,
            label: state.tr('kpiCarsWashed'),
            value: completedCars.toDouble(),
          ),
          GlanceStatTile(
            icon: PhosphorIconsRegular.stack,
            color: const Color(0xFF38BDF8),
            label: state.tr('kpiCarpetsWashed'),
            value: carpetsWashedCount.toDouble(),
          ),
          GlanceStatTile(
            icon: PhosphorIconsRegular.shower,
            color: const Color(0xFF34D399),
            label: state.tr('kpiShowersTaken'),
            value: showerUserCount.toDouble(),
          ),
          GlanceStatTile(
            icon: PhosphorIconsRegular.shoppingBag,
            color: const Color(0xFFFCD34D),
            label: state.tr('kpiRetailSold'),
            value: retailItemsCount.toDouble(),
          ),
          GlanceStatTile(
            icon: PhosphorIconsRegular.receipt,
            color: const Color(0xFFF87171),
            label: state.tr('glancePettyCash'),
            value: totalPettyCash,
            format: CurrencyFormatter.format,
          ),
          GlanceStatTile(
            icon: PhosphorIconsRegular.shieldCheck,
            color: isSentinelOnline ? const Color(0xFF34D399) : const Color(0xFFEF4444),
            label: state.tr('kpiStationHealth'),
            textValue: payGuardSummary,
            sub: payGuardBatteryText,
          ),
        ];

        final stationNow = GlanceStationNow(
          title: state.tr('glanceStationNow'),
          queue: [
            (state.tr('cashierFilterWaiting') as String, waiting, const Color(0xFFF59E0B)),
            (state.tr('cashierFilterInProgress') as String, washing, const Color(0xFF06B6D4)),
            (state.tr('cashierFilterPayReady') as String, readyToPay, AppColors.cashGreen),
          ],
          desks: [
            (state.tr('glanceCashierDrawer') as String, (state.cashierDrawerBalanceETB as num).toDouble()),
            (state.tr('glanceManagerCash') as String, (state.managerCustodyCashETB as num).toDouble()),
          ],
        );

        final sections = <Widget>[
          GlanceSectionTile(
            key: const ValueKey('admin_section_payments'),
            icon: PhosphorIconsRegular.sealCheck,
            color: AppColors.accent,
            label: state.tr('sectionDigitalPayments'),
            fact1: '${state.tr('dpWaiting')}: $paymentsToConfirm',
            fact2: '${state.tr('dpStatusNotReceived')}: $notReceivedCount',
            onTap: () => _openSectionNamed('payments'),
          ),
          GlanceSectionTile(
            key: const ValueKey('admin_section_money'),
            icon: PhosphorIconsDuotone.wallet,
            color: AppColors.liquidCyanNeon,
            label: state.tr('sectionMoneyReports'),
            fact1: '${state.tr('glanceClosings')}: ${(state.dailyFinancialClosings as List).length}',
            fact2: '${state.tr('glanceDigitalPayments')}: ${digitalBookings.length}',
            onTap: () => _openSectionNamed('money'),
          ),
          GlanceSectionTile(
            key: const ValueKey('admin_section_team'),
            icon: PhosphorIconsDuotone.usersThree,
            color: const Color(0xFFFCD34D),
            label: state.tr('sectionTeamPayroll'),
            fact1: '${state.tr('glanceStaff')}: ${(state.staff as List).length}',
            fact2: '${state.tr('kpiWasherCommission')}: ${CurrencyFormatter.format(commissionPool)}',
            onTap: () => _openSectionNamed('team'),
          ),
          GlanceSectionTile(
            key: const ValueKey('admin_section_catalog'),
            icon: PhosphorIconsDuotone.shoppingBag,
            color: const Color(0xFFD8B4FE),
            label: state.tr('sectionPricesStock'),
            fact1: '${state.tr('glancePrices')}: ${(state.serviceItems as List).length}',
            fact2: '${state.tr('glanceShopItems')}: ${(state.allRetailItems as List).length}',
            onTap: () => _openSectionNamed('catalog'),
          ),
          GlanceSectionTile(
            key: const ValueKey('admin_section_customers'),
            icon: PhosphorIconsRegular.megaphone,
            color: const Color(0xFF6EE7B7),
            label: state.tr('sectionCustomersMedia'),
            fact1: '${state.tr('glanceReviewsWaiting')}: $reviewsPending',
            fact2: '${state.tr('glanceDigitalPayments')}: ${digitalBookings.length}',
            onTap: () => _openSectionNamed('customers'),
          ),
          GlanceSectionTile(
            key: const ValueKey('admin_section_history'),
            icon: PhosphorIconsDuotone.clockCounterClockwise,
            color: const Color(0xFF94A3B8),
            label: state.tr('cashierTabHistory'),
            fact1: '${state.tr('glanceBookings')}: $bookingsInPeriod',
            fact2: state.tr('glanceSearchHint'),
            onTap: () => _openSectionNamed('history'),
          ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeSlideIn(index: 0, child: _buildExecutiveBanner(state, isMobile)),
            const SizedBox(height: 16),

            // 1. Needs your action
            GlanceHeading(
              title: state.tr('needsYourAction'),
              count: actionCount,
              countColor: actionCount > 0 ? const Color(0xFFFCD34D) : const Color(0xFF34D399),
            ),
            if (hasOtp) ...[
              _buildActiveHandoverCards(context, state, anyPendingDay, pendingNight),
              const SizedBox(height: 4),
            ],
            _buildPendingApprovalsBanner(context, state),
            if (notReceivedCount > 0)
              FadeSlideIn(
                index: 1,
                child: GlanceActionRow(
                  icon: PhosphorIconsRegular.warningCircle,
                  color: Colors.redAccent,
                  title: '${state.tr('dpAdminNotReceived')} ($notReceivedCount)',
                  buttonLabel: state.tr('glanceOpen'),
                  buttonKey: const ValueKey('admin_action_not_received'),
                  onTap: () => _openSectionNamed('payments'),
                ),
              ),
            if (closingWarnings > 0)
              FadeSlideIn(
                index: 1,
                child: GlanceActionRow(
                  icon: PhosphorIconsRegular.warning,
                  color: const Color(0xFFF59E0B),
                  title: '${state.tr('dpAdminClosingWarnings')} ($closingWarnings)',
                  buttonLabel: state.tr('glanceOpen'),
                  buttonKey: const ValueKey('admin_action_closing_warnings'),
                  onTap: () => _openSectionNamed('payments'),
                ),
              ),
            if (paymentsToConfirm > 0)
              FadeSlideIn(
                index: 1,
                child: GlanceActionRow(
                  icon: PhosphorIconsRegular.sealCheck,
                  color: AppColors.accent,
                  title: '${state.tr('dpAdminToConfirm')} ($paymentsToConfirm)',
                  buttonLabel: state.tr('glanceOpen'),
                  buttonKey: const ValueKey('admin_action_payments_to_confirm'),
                  onTap: () => _openSectionNamed('payments'),
                ),
              ),
            if (missedPending > 0)
              FadeSlideIn(
                index: 1,
                child: GlanceActionRow(
                  icon: PhosphorIconsRegular.carProfile,
                  color: AppColors.oromiaGold,
                  title: '${state.tr('glanceMissedPending')} ($missedPending)',
                  buttonLabel: state.tr('glanceOpen'),
                  buttonKey: const ValueKey('admin_action_missed'),
                  onTap: () {
                    _isMissedCarsExpanded = true;
                    _openSectionNamed('money');
                  },
                ),
              ),
            if (reviewsPending > 0)
              FadeSlideIn(
                index: 2,
                child: GlanceActionRow(
                  icon: PhosphorIconsFill.star,
                  color: const Color(0xFF6EE7B7),
                  title: '${state.tr('glanceReviewsWaiting')} ($reviewsPending)',
                  buttonLabel: state.tr('glanceOpen'),
                  buttonKey: const ValueKey('admin_action_reviews'),
                  onTap: () => _openSectionNamed('customers'),
                ),
              ),
            if (transfersToConfirm > 0)
              FadeSlideIn(
                index: 1,
                child: GlanceActionRow(
                  icon: PhosphorIconsRegular.paperPlaneTilt,
                  color: AppColors.oromiaGold,
                  title: '${state.tr('trfToConfirmTitle')} ($transfersToConfirm)',
                  buttonLabel: state.tr('glanceOpen'),
                  buttonKey: const ValueKey('admin_action_transfers'),
                  onTap: () => showTransfersToConfirmSheet(context, state),
                ),
              ),
            if (lowStockCount > 0 || storeRequestsOpen > 0)
              FadeSlideIn(
                index: 6,
                child: GlanceActionRow(
                  icon: PhosphorIconsRegular.bellRinging,
                  color: const Color(0xFFF59E0B),
                  title: '${state.tr('storeLowStock')} ($lowStockCount)'
                      '${storeRequestsOpen > 0 ? ' • ${state.tr('lsRequestsFromStore')}: $storeRequestsOpen' : ''}',
                  buttonLabel: state.tr('glanceOpen'),
                  buttonKey: const ValueKey('admin_action_low_stock'),
                  onTap: () => showLowStockSheet(context, state),
                ),
              ),
            if (actionCount == 0) GlanceAllClear(label: state.tr('allClearNothingWaiting')),
            const SizedBox(height: 18),

            // 2. Period + key numbers
            _buildTimeFilterBar(state),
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

            // 2b. Who collected the money (Cashier / Manager) and the station total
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
                      final FinancialTotals t = state.totalsFor(inPeriod: _matchesFilter, scope: scope) as FinancialTotals;
                      return GlanceDeskRow(
                        label: label,
                        revenue: t.grossRevenue - t.tips, // sales, as the headline (tips are the washers')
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
            // 2c. Lists & records as tiles (like Open details): payroll of all staff, petty cash,
            // shower & retail entries (Super Admin can delete a mistake) and deletion notes.
            GlanceHeading(title: state.tr('glanceRecordsHeading')),
            GlanceGrid(
              columns: wide ? 4 : 2,
              children: recordsSectionTiles(
                state: state,
                inPeriod: _matchesFilter,
                onOpen: _openSectionNamed,
                keyPrefix: 'admin',
              ),
            ),
            const SizedBox(height: 12),

            // 3. Station right now
            FadeSlideIn(index: 3, child: stationNow),
            const SizedBox(height: 20),

            // 4. Details (the old tabs)
            GlanceHeading(title: state.tr('glanceOpenDetails')),
            GlanceGrid(columns: wide ? 5 : (medium ? 3 : 2), children: sections),
            const SizedBox(height: 12),
            const ClosingSyncWarningBanner(),
          ],
        );
      },
    );
  }

  Widget _buildOpenSection(
    BuildContext context,
    dynamic state,
    bool isMobile, {
    required int completedCars,
    required int carpetsWashedCount,
    required int showerUserCount,
    required int retailItemsCount,
    required double totalRevenue,
    required double vehicleWashRev,
    required double carpetWashRev,
    required double showerRevenue,
    required double retailRevenue,
    required double commissionPool,
    required double totalPettyCash,
    required double totalSupplies,
    required double totalCashRevenue,
    required double totalDigitalRevenue,
    required List<WashBooking> digitalBookings,
    required double vatDeducted,
  }) {
    final id = _openSection!;
    final (String title, IconData icon, Color color) = switch (id) {
      'money' => (state.tr('sectionMoneyReports') as String, PhosphorIconsDuotone.wallet, AppColors.liquidCyanNeon),
      'team' => (state.tr('sectionTeamPayroll') as String, PhosphorIconsDuotone.usersThree, const Color(0xFFFCD34D)),
      'catalog' => (state.tr('sectionPricesStock') as String, PhosphorIconsDuotone.shoppingBag, const Color(0xFFD8B4FE)),
      'customers' => (state.tr('sectionCustomersMedia') as String, PhosphorIconsRegular.megaphone, const Color(0xFF6EE7B7)),
      'payments' => (state.tr('sectionDigitalPayments') as String, PhosphorIconsRegular.sealCheck, AppColors.accent),
      'payrollAll' => (state.tr('payrollAllStaffTitle') as String, PhosphorIconsRegular.wallet, const Color(0xFFFCD34D)),
      'petty' => (state.tr('pettyListTitle') as String, PhosphorIconsRegular.receipt, const Color(0xFFF87171)),
      'showerRetail' => (state.tr('showerRetailHistoryTitle') as String, PhosphorIconsDuotone.shoppingBag, const Color(0xFF34D399)),
      'deleted' => (state.tr('deletedRecordsTitle') as String, PhosphorIconsRegular.trashSimple, const Color(0xFF94A3B8)),
      _ => (state.tr('cashierTabHistory') as String, PhosphorIconsDuotone.clockCounterClockwise, const Color(0xFF94A3B8)),
    };

    Widget content;
    switch (id) {
      case 'money':
        content = _buildOverviewAndCashTab(
          context,
          state,
          isMobile,
          completedCars: completedCars,
          carpetsWashedCount: carpetsWashedCount,
          showerUserCount: showerUserCount,
          retailItemsCount: retailItemsCount,
          totalRevenue: totalRevenue,
          vehicleWashRev: vehicleWashRev,
          carpetWashRev: carpetWashRev,
          showerRevenue: showerRevenue,
          retailRevenue: retailRevenue,
          commissionPool: commissionPool,
          totalPettyCash: totalPettyCash,
          totalSupplies: totalSupplies,
          totalCashRevenue: totalCashRevenue,
          totalDigitalRevenue: totalDigitalRevenue,
          digitalBookings: digitalBookings,
          vatDeducted: vatDeducted,
          sectionMode: true,
        );
        break;
      case 'team':
        content = _buildPricingAndTeamTab(context, state, isMobile, group: 'team');
        break;
      case 'catalog':
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Purchases the Storekeeper signs for, and her write-off requests (Super Admin decides).
            StockPurchasesCard(state: state),
            StockWriteOffsCard(state: state),
            StorekeeperClosingsCard(state: state),
            _buildPricingAndTeamTab(context, state, isMobile, group: 'catalog'),
          ],
        );
        break;
      case 'customers':
        content = _buildCustomersAndAdsTab(context, state, isMobile, digitalBookings);
        break;
      case 'payrollAll':
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The month's expenses (washers carry 25%), then the washers' shares and payroll.
            MonthlyExpensesCard(state: state),
            const SizedBox(height: 14),
            // New pay rules: washer shares of the month, same range as payroll.
            WasherSharesMonthCard(state: state, initiallyExpanded: true),
            const SizedBox(height: 14),
            StaffPayrollCard(state: state),
          ],
        );
        break;
      case 'petty':
        content = PettyCashListCard(inPeriod: _matchesFilter, initiallyExpanded: true);
        break;
      case 'showerRetail':
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShowerBatchesAdminCard(state: state),
            RetailStockOverviewCard(state: state, initiallyExpanded: true),
            ShowerRetailHistoryCard(inPeriod: _matchesFilter, initiallyExpanded: true),
          ],
        );
        break;
      case 'deleted':
        content = DeletedRecordsCard(inPeriod: _matchesFilter, initiallyExpanded: true);
        break;
      case 'payments':
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final c in state.closingsWithDigitalWarnings) _buildClosingDigitalWarning(state, c),
            // The desks' floats (emergency cash): what each has now and what is missing.
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: DeskFloatCard(state: state, desk: 'cashier', compact: true)),
                  const SizedBox(width: 8),
                  Expanded(child: DeskFloatCard(state: state, desk: 'manager', compact: true)),
                ],
              ),
            ),
            // Money in Brighten's and the Manager's accounts, and the month's VAT.
            AccountsVatCard(state: state),
            const SizedBox(height: 14),
            DigitalPaymentsConfirmCard(forAdmin: true, isMobile: isMobile),
          ],
        );
        break;
      default:
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (state.isSuperAdmin)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _buildResponsiveActionGrid([
                  _AdminActionItem(
                    title: state.tr('clearAllBookings'),
                    subtitle: state.tr('clearAllBookingsSubtitle'),
                    icon: PhosphorIconsRegular.broom,
                    imageUrl: AutoCareAssets.packageSteamEngineUrl,
                    color: Colors.red.shade700,
                    badge: '${state.bookings.length}',
                    onTap: () => _confirmClearAllBookings(context, state),
                  ),
                ], isMobile),
              ),
            const VehicleHistoryScreen(
              isEmbedded: true,
              allowClearAll: false,
            ),
          ],
        );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            PressScale(
              child: OutlinedButton.icon(
                key: const ValueKey('admin_back_to_overview'),
                onPressed: () => _openSectionNamed(null),
                icon: const Icon(PhosphorIconsRegular.arrowLeft, size: 18),
                label: Text(state.tr('backToOverview'), style: const TextStyle(fontWeight: FontWeight.w700)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.cardBorder),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(14)),
              child: PhosphorIcon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(fontSize: isMobile ? 20 : 22, fontWeight: FontWeight.w800, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        content,
      ],
    );
  }

  // ===========================================================================
  // TAB 0: OVERVIEW & CASH (EXECUTIVE HOME)
  // ===========================================================================

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isMobile,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: EdgeInsets.all(isMobile ? 10 : 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.35), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 16),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiGrid({
    required BuildContext context,
    required dynamic state,
    required bool isMobile,
    required double totalRevenue,
    required double vehicleWashRev,
    required double carpetWashRev,
    required double showerRevenue,
    required double retailRevenue,
    required double commissionPool,
    required int completedCars,
    required int carpetsWashedCount,
    required int showerUserCount,
    required int retailItemsCount,
    required double totalCashRevenue,
    required double totalDigitalRevenue,
  }) {
    // PayGuard: judged per phone, from what the phones really reported.
    final isSentinelOnline = state.payGuardAllOnline == true;
    final int? sentinelBattery = state.payGuardLowestBattery;
    final payGuardSummary =
        '${state.payGuardOnlineCount}/${(state.payGuardPhones as List).length} ${state.tr('payGuardOnlineSuffix')}';
    final payGuardBatteryText = sentinelBattery != null
        ? '${state.tr('batteryLevel')} $sentinelBattery%'
        : state.tr('payGuardNeverReported');

    final cards = [
      _buildKpiCard(
        title: state.tr('kpiTotalRevenue'),
        value: CurrencyFormatter.format(totalRevenue),
        subtitle: '${state.tr('glanceCarWash')}: ${CurrencyFormatter.format(vehicleWashRev)} • ${state.tr('glanceCarpet')}: ${CurrencyFormatter.format(carpetWashRev)} • ${state.tr('glanceShop')}: ${CurrencyFormatter.format(retailRevenue)}',
        icon: PhosphorIconsRegular.wallet,
        color: const Color(0xFFF59E0B),
        isMobile: isMobile,
      ),
      _buildKpiCard(
        title: state.tr('kpiWasherCommission'),
        value: CurrencyFormatter.format(commissionPool),
        subtitle: state.tr('kpiWashersSub'),
        icon: PhosphorIconsRegular.usersThree,
        color: const Color(0xFF10B981),
        isMobile: isMobile,
      ),
      _buildKpiCard(
        title: state.tr('kpiCarsWashed'),
        value: '$completedCars',
        subtitle: state.tr('kpiCarsSub'),
        icon: PhosphorIconsRegular.car,
        color: const Color(0xFF06B6D4),
        isMobile: isMobile,
      ),
      _buildKpiCard(
        title: state.tr('kpiCarpetsWashed'),
        value: '$carpetsWashedCount',
        subtitle: state.tr('kpiCarpetsSub'),
        icon: PhosphorIconsRegular.stack,
        color: const Color(0xFF8B5CF6),
        isMobile: isMobile,
      ),
      _buildKpiCard(
        title: state.tr('kpiShowersTaken'),
        value: '$showerUserCount',
        subtitle: state.tr('kpiShowersSub'),
        icon: PhosphorIconsRegular.shower,
        color: const Color(0xFF38BDF8),
        isMobile: isMobile,
      ),
      _buildKpiCard(
        title: state.tr('kpiRetailSold'),
        value: '$retailItemsCount',
        subtitle: state.tr('kpiShopSub'),
        icon: PhosphorIconsRegular.shoppingBag,
        color: const Color(0xFFF97316),
        isMobile: isMobile,
      ),
      _buildKpiCard(
        title: state.tr('kpiLiquidity'),
        value: CurrencyFormatter.format(totalCashRevenue + totalDigitalRevenue),
        subtitle: 'Drawer: ${CurrencyFormatter.format(state.cashierDrawerBalanceETB)} • Bank: ${CurrencyFormatter.format(totalDigitalRevenue)}',
        icon: PhosphorIconsRegular.coins,
        color: const Color(0xFF22C55E),
        isMobile: isMobile,
      ),
      _buildKpiCard(
        title: state.tr('kpiStationHealth'),
        value: payGuardSummary,
        subtitle: payGuardBatteryText,
        icon: PhosphorIconsRegular.shieldCheck,
        color: isSentinelOnline ? const Color(0xFF34D399) : const Color(0xFFEF4444),
        isMobile: isMobile,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth < 600 ? 2 : (constraints.maxWidth < 1000 ? 3 : 4);
        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: isMobile ? 1.45 : 1.7,
          children: cards,
        );
      },
    );
  }

  Widget _buildExpandableAccordionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String badgeText,
    required bool isExpanded,
    required VoidCallback onToggle,
    required Widget child,
    required bool isMobile,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isExpanded ? color.withValues(alpha: 0.6) : AppColors.cardBorder,
          width: isExpanded ? 1.4 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: isMobile ? 13 : 14.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: color.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      badgeText,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isExpanded ? PhosphorIconsRegular.caretUp : PhosphorIconsRegular.caretDown,
                    color: Colors.white70,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1, color: Color(0xFF334155)),
            Padding(
              padding: EdgeInsets.all(isMobile ? 10 : 16),
              child: child,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOverviewAndCashTab(
    BuildContext context,
    dynamic state,
    bool isMobile, {
    required int completedCars,
    required int carpetsWashedCount,
    required int showerUserCount,
    required int retailItemsCount,
    required double totalRevenue,
    required double vehicleWashRev,
    required double carpetWashRev,
    required double showerRevenue,
    required double retailRevenue,
    required double commissionPool,
    required double totalPettyCash,
    required double totalSupplies,
    required double totalCashRevenue,
    required double totalDigitalRevenue,
    List<WashBooking> digitalBookings = const [],
    double vatDeducted = 0.0,
    bool sectionMode = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!sectionMode) ...[
        _buildExecutiveBanner(state, isMobile),
        const SizedBox(height: 12),
        ],

        _buildTimeFilterBar(state),
        const SizedBox(height: 12),

        // 8-Card Executive KPI Glance Grid (the glance home shows these numbers)
        if (!sectionMode) _buildKpiGrid(
          context: context,
          state: state,
          isMobile: isMobile,
          totalRevenue: totalRevenue,
          vehicleWashRev: vehicleWashRev,
          carpetWashRev: carpetWashRev,
          showerRevenue: showerRevenue,
          retailRevenue: retailRevenue,
          commissionPool: commissionPool,
          completedCars: completedCars,
          carpetsWashedCount: carpetsWashedCount,
          showerUserCount: showerUserCount,
          retailItemsCount: retailItemsCount,
          totalCashRevenue: totalCashRevenue,
          totalDigitalRevenue: totalDigitalRevenue,
        ),
        if (!sectionMode) const SizedBox(height: 14),

        // Action Toolbar: Financial Reports & Accountant Audit Hub
        _buildActionPairRow(
          isMobile: isMobile,
          items: [
            _AdminActionItem(
              title: state.tr('closingAndFinancialReports'),
              subtitle: state.tr('financialReportsAuditDesc'),
              icon: PhosphorIconsRegular.listChecks,
              imageUrl: AutoCareAssets.packageTireRimUrl,
              color: AppColors.cashGreen,
              badge: '${state.dailyFinancialClosings.length}',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FinancialReportsView(
                    initialFilter: _mappedFinancialFilter,
                    initialCustomRange: _selectedCustomRange,
                  ),
                ),
              ),
            ),
            _AdminActionItem(
              title: state.tr('openAccountantHub'),
              subtitle: state.tr('accountantHubSub'),
              icon: PhosphorIconsRegular.bank,
              imageUrl: AutoCareAssets.cbeLogoUrl,
              color: AppColors.primary,
              badge: 'Audit Hub',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AccountantDashboardScreen(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Collapsible Accordion 1: Profit & Loss Statement & VAT Breakdown
        _buildExpandableAccordionCard(
          title: state.tr('pnlStatementTitle'),
          subtitle: '${_selectedRangeSubtitle(state)} • ${state.tr('vatDeduction15Label')}',
          icon: PhosphorIconsRegular.chartBar,
          color: AppColors.primary,
          badgeText: _isPnlExpanded ? state.tr('collapseSection') : state.tr('expandSection'),
          isExpanded: _isPnlExpanded,
          onToggle: () => setState(() => _isPnlExpanded = !_isPnlExpanded),
          isMobile: isMobile,
          child: FinancialPnlStatementCard(
            state: state,
            isMobile: isMobile,
            periodSubtitle: _selectedRangeSubtitle(state),
            totalRevenue: totalRevenue,
            vatDeducted: vatDeducted,
            commissionPool: commissionPool,
            totalPettyCash: totalPettyCash,
            totalSupplies: totalSupplies,
            rangeDays: _selectedRangeDays,
          ),
        ),

        // Collapsible Accordion 2: Live Sentinel Bank SMS & Receipts Reconciler
        _buildExpandableAccordionCard(
          title: state.tr('sentinelCardTitle'),
          subtitle: state.tr('sentinelCardSub'),
          icon: PhosphorIconsRegular.deviceMobileSpeaker,
          color: AppColors.liquidCyanNeon,
          badgeText: '${digitalBookings.length} Digital Txns',
          isExpanded: _isSentinelExpanded,
          onToggle: () => setState(() => _isSentinelExpanded = !_isSentinelExpanded),
          isMobile: isMobile,
          child: SentinelCrossRefCard(digitalBookings: digitalBookings, isMobile: isMobile),
        ),

        // Collapsible Accordion 3: Daily Washer Commission Pool & Attendance
        // (in section mode it lives in "Team & payroll")
        if (!sectionMode) _buildExpandableAccordionCard(
          title: state.tr('teamCommissionDistribution'),
          subtitle: state.tr('washerTeamCardSub'),
          icon: PhosphorIconsRegular.usersThree,
          color: AppColors.oromiaGold,
          badgeText: CurrencyFormatter.format(commissionPool),
          isExpanded: _isCommissionPoolExpanded,
          onToggle: () => setState(() => _isCommissionPoolExpanded = !_isCommissionPoolExpanded),
          isMobile: isMobile,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SharedWasherCommissionHub(
                state: state,
                role: WasherHubRole.admin,
                isMobile: isMobile,
                initiallyExpanded: true,
                respectInitiallyExpanded: true,
              ),
              StaffAttendanceCard(state: state),
            ],
          ),
        ),

        // Missed cars: washed and paid but never registered — Admin approves / records
        _buildExpandableAccordionCard(
          title: state.tr('missedCarTitle'),
          subtitle: state.tr('missedCarDesc'),
          icon: PhosphorIconsRegular.carProfile,
          color: AppColors.oromiaGold,
          badgeText: '${(state.pendingMissedCars as List).length} ${state.tr('missedCarPending')}',
          isExpanded: _isMissedCarsExpanded,
          onToggle: () => setState(() => _isMissedCarsExpanded = !_isMissedCarsExpanded),
          isMobile: isMobile,
          child: const MissedCarsAdminPanel(),
        ),

        // Collapsible Accordion 4: Customer Feedback Moderation & TikTok Commercials
        // (in section mode it lives in "Customers & media")
        if (!sectionMode) _buildExpandableAccordionCard(
          title: state.tr('adminTabCustomersAds'),
          subtitle: state.tr('customersAdsCardSub'),
          icon: PhosphorIconsRegular.megaphone,
          color: AppColors.secondary,
          badgeText: '${(state.pendingCustomerFeedback as List).length} Reviews',
          isExpanded: _isFeedbackAndMediaExpanded,
          onToggle: () => setState(() => _isFeedbackAndMediaExpanded = !_isFeedbackAndMediaExpanded),
          isMobile: isMobile,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AdminFeedbackModerationCard(),
              const SizedBox(height: 14),
              _buildCashierSmsConfigCard(context, state, isMobile),
              const SizedBox(height: 14),
              _buildTikTokCommercialReelsManagerCard(context, state, isMobile),
            ],
          ),
        ),

        const ClosingSyncWarningBanner(),
      ],
    );
  }

  // ===========================================================================
  // TAB 1: PRICING & TEAM
  // ===========================================================================

  /// [group]: 'all' (old tab), 'catalog' (prices & stock) or 'team' (team & payroll).
  Widget _buildPricingAndTeamTab(BuildContext context, dynamic state, bool isMobile, {String group = 'all'}) {
    final showCatalog = group == 'all' || group == 'catalog';
    final showTeam = group == 'all' || group == 'team';
    final coreActions = [
      if (showCatalog)
      _AdminActionItem(
        title: state.tr('masterPricingAndInventory'),
        subtitle: state.tr('editTariffsInventorySub'),
        icon: PhosphorIconsRegular.slidersHorizontal,
        imageUrl: AutoCareAssets.carSedanUrl,
        color: AppColors.primary,
        badge: '${state.serviceItems.length + state.consumables.length + state.fixedAssets.length}',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PricingManagementScreen())),
      ),
      if (showCatalog)
      _AdminActionItem(
        title: state.tr('manageRetailItemsCard'),
        subtitle: state.tr('manageRetailItemsSub'),
        icon: PhosphorIconsRegular.shoppingBag,
        imageUrl: AutoCareAssets.carCockpitUrl,
        color: const Color(0xFFD97706),
        badge: '${state.allRetailItems.length}',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PricingManagementScreen(initialTabIndex: 5))),
      ),
      if (showCatalog)
      _AdminActionItem(
        title: state.tr('supTitleRecipes'),
        subtitle: state.tr('supAdminCardSub'),
        icon: PhosphorIconsRegular.flask,
        imageUrl: AutoCareAssets.assetShampooUrl,
        color: const Color(0xFF14B8A6),
        badge: '${SupplyRecipeBook.defaultServices.length + 1}',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SupplyRecipesScreen())),
      ),
      if (showTeam)
      _AdminActionItem(
        title: state.tr('staffPayroll'),
        subtitle: state.tr('staffPayrollSub'),
        icon: PhosphorIconsRegular.identificationBadge,
        imageUrl: AutoCareAssets.mobileVanUrl,
        color: AppColors.secondary,
        badge: '${state.staff.length}',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StaffManagementScreen())),
      ),
      if (showTeam)
      _AdminActionItem(
        title: state.tr('staffPins'),
        subtitle: state.tr('staffPinsSub'),
        icon: PhosphorIconsRegular.password,
        imageUrl: AutoCareAssets.carCockpitUrl,
        color: AppColors.accent,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CredentialsManagementScreen())),
      ),
      if (group == 'all' && state.isSuperAdmin)
        _AdminActionItem(
          title: state.tr('clearAllBookings'),
          subtitle: state.tr('clearAllBookingsSubtitle'),
          icon: PhosphorIconsRegular.broom,
          imageUrl: AutoCareAssets.packageSteamEngineUrl,
          color: Colors.red.shade700,
          badge: '${state.bookings.length}',
          onTap: () => _confirmClearAllBookings(context, state),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildResponsiveActionGrid(coreActions, isMobile),
        if (showTeam) ...[
        const SizedBox(height: 14),
        SharedWasherCommissionHub(
          state: state,
          role: WasherHubRole.admin,
          isMobile: isMobile,
          initiallyExpanded: true,
          respectInitiallyExpanded: true,
        ),
        const SizedBox(height: 14),
        // Daily attendance of the other staff (the Admin keeps it; washers are paid by car shares).
        StaffAttendanceCard(state: state),
        ],
      ],
    );
  }

  // ===========================================================================
  // TAB 2: CUSTOMERS & ADS
  // ===========================================================================

  Widget _buildCustomersAndAdsTab(
    BuildContext context,
    dynamic state,
    bool isMobile,
    List<WashBooking> digitalBookings,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AdminFeedbackModerationCard(),
        const SizedBox(height: 14),
        SentinelCrossRefCard(digitalBookings: digitalBookings, isMobile: isMobile),
        const SizedBox(height: 14),
        _buildCashierSmsConfigCard(context, state, isMobile),
        const SizedBox(height: 14),
        _buildTikTokCommercialReelsManagerCard(context, state, isMobile),
      ],
    );
  }

  Future<void> _handleInlineAdminVerifyCashier(BuildContext context, dynamic state) async {
    final entered = _adminCashierOtpController.text.trim();
    if (entered.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.tr('enterFourDigitOtpError')), backgroundColor: Colors.redAccent),
      );
      return;
    }

    final anyPending = state.pendingCashierAdminHandover;
    if (anyPending == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            state.latestDayClosing?.isHandoverAccepted == true
                ? state.tr('alreadyVerifiedClosing')
                : state.tr('noPendingClosingToVerify'),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if ((anyPending.handoverOtp ?? '').trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.tr('otpMissingOrCorruptError')), backgroundColor: Colors.redAccent),
      );
      return;
    }

    final success = await state.acceptAdminHandover(
      adminName: state.activeStaffFullName ?? 'Admin Owner',
      enteredOtp: entered,
      shiftType: 'day',
    );

    if (!context.mounted) return;
    if (success) {
      _adminCashierOtpController.clear();
      _showClosingSyncToast(context, state);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.tr('invalidOtpCode')), backgroundColor: Colors.redAccent),
      );
    }
  }

  Future<void> _handleInlineAdminVerifyNight(BuildContext context, dynamic state) async {
    final entered = _adminNightOtpController.text.trim();
    if (entered.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.tr('enterFourDigitManagerOtpError')), backgroundColor: Colors.redAccent),
      );
      return;
    }

    final pending = state.pendingAdminNightHandover;
    if (pending == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            state.latestNightClosing?.isHandoverAccepted == true
                ? state.tr('alreadyVerifiedClosing')
                : state.tr('noPendingClosingToVerify'),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if ((pending.handoverOtp ?? '').trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.tr('otpMissingOrCorruptError')), backgroundColor: Colors.redAccent),
      );
      return;
    }

    final success = await state.acceptAdminHandover(
      adminName: state.activeStaffFullName ?? 'Admin Owner',
      enteredOtp: entered,
      shiftType: 'night',
    );

    if (!context.mounted) return;
    if (success) {
      _adminNightOtpController.clear();
      _showClosingSyncToast(context, state);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.tr('invalidOtpCode')), backgroundColor: Colors.redAccent),
      );
    }
  }

  void _showClosingSyncToast(BuildContext context, dynamic state) {
    showClosingSyncResultSnackBar(
      context,
      state,
      successMessage: state.tr('handoverSuccess'),
    );
  }

  // ===========================================================================
  // EXECUTIVE BANNER, FILTERS, KPIS & P&L
  // ===========================================================================

  Widget _buildExecutiveBanner(dynamic state, bool isMobile) {
    final isSuper = state.isSuperAdmin as bool;
    final isOnline = state.payGuardAllOnline == true;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.amber.shade300, width: 2),
            ),
            child: CircleAvatar(
              radius: isMobile ? 18 : 21,
              backgroundColor: AppColors.primary,
              backgroundImage: const AssetImage('assets/images/admin_profile.jpg'),
            ),
          ),
          SizedBox(width: isMobile ? 10 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        state.activeStaffFullName != null && (state.activeStaffFullName as String).isNotEmpty
                            ? state.activeStaffFullName
                            : state.tr('adminTitle'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: isMobile ? 14 : 15, fontWeight: FontWeight.w900, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: (isSuper ? Colors.green : Colors.amber).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: (isSuper ? Colors.green : Colors.amber).withValues(alpha: 0.45)),
                      ),
                      child: Text(
                        isSuper ? state.tr('superAdminRoleBadge') : state.tr('secondaryAdminRoleBadge'),
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w900,
                          color: isSuper ? Colors.lightGreenAccent : Colors.amberAccent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  state.tr('bishoftu'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: isMobile ? 10.5 : 11.5, color: Colors.white70),
                ),
              ],
            ),
          ),
          if (!isMobile) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: (isOnline ? const Color(0xFF064E3B) : const Color(0xFF450A0A)).withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: (isOnline ? Colors.greenAccent : Colors.redAccent).withValues(alpha: 0.5),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    PhosphorIconsRegular.deviceMobile,
                    size: 14,
                    color: isOnline ? Colors.greenAccent : Colors.redAccent,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'PayGuard ${state.payGuardOnlineCount}/${(state.payGuardPhones as List).length}',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: isOnline ? Colors.greenAccent : Colors.redAccent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeFilterBar(dynamic state) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: AdminTimeFilter.values.map((filter) {
        final isSelected = filter == _selectedFilter;
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () async {
              if (filter == AdminTimeFilter.customRange) {
                final now = DateTime.now();
                final picked = await AppDatePicker.pickDateRange(
                  context,
                  firstDate: DateTime(2022),
                  lastDate: now.add(const Duration(days: 365)),
                  initialDateRange: _selectedCustomRange ??
                      DateTimeRange(
                        start: now.subtract(const Duration(days: 7)),
                        end: now,
                      ),
                );
                if (picked != null && mounted) {
                  setState(() {
                    _selectedCustomRange = picked;
                    _selectedFilter = AdminTimeFilter.customRange;
                  });
                  final start = DateTime(picked.start.year, picked.start.month, picked.start.day);
                  final end = DateTime(picked.end.year, picked.end.month, picked.end.day, 23, 59, 59);
                  state.fetchBookingsForDateRange(start, end);
                }
              } else {
                setState(() => _selectedFilter = filter);
                final now = DateTime.now();
                if (filter == AdminTimeFilter.all) {
                  state.fetchBookingsForDateRange(DateTime(2022), now.add(const Duration(days: 1)));
                } else {
                  final start = DateTime(now.year, now.month, now.day);
                  final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
                  state.fetchBookingsForDateRange(start, end);
                }
              }
            },
            borderRadius: BorderRadius.circular(10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.cardBorder,
                  width: isSelected ? 1.4 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (filter == AdminTimeFilter.customRange) ...[
                    Icon(
                      PhosphorIconsRegular.calendar,
                      size: 15,
                      color: isSelected ? Colors.white : AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    filter.localizedLabel(state, _selectedCustomRange),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ===========================================================================
  // PENDING APPROVALS & WEEKLY REPORTS & ACTION CARDS
  // ===========================================================================

  Widget _buildPendingApprovalsBanner(BuildContext context, dynamic state) {
    if (state.pendingApprovals.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.shade400, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(PhosphorIconsRegular.clipboardText, color: Colors.orange, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  state.isSuperAdmin
                      ? '${state.pendingApprovals.length} ${state.tr("secondaryApprovalsAwaiting")}'
                      : '${state.pendingApprovals.length} ${state.tr("submittedForSuperApproval")}',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: Colors.brown),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...state.pendingApprovals.map((req) {
            final details = (state.approvalDetails(req) as List).cast<ApprovalDetailLine>();
            final isSuper = state.isSuperAdmin == true;
            return Container(
              key: ValueKey('approval_${req.id}'),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber.shade400.withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(req.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Colors.white)),
                  const SizedBox(height: 3),
                  Text(
                    '${state.tr('apprRequestedBy')}: ${req.requestedBy} • ${DateFormatter.formatDateTime(req.requestedAt)}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  if (req.description.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(req.description, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                  if (details.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final d in details)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 150,
                                    child: Text(d.label,
                                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                                  ),
                                  Expanded(
                                    child: Text.rich(
                                      TextSpan(children: [
                                        if (d.before != null)
                                          TextSpan(
                                            text: d.before,
                                            style: TextStyle(
                                              color: d.after == null || d.isChange ? Colors.redAccent : Colors.white,
                                              decoration: d.after == null || d.isChange ? TextDecoration.lineThrough : null,
                                            ),
                                          ),
                                        if (d.before != null && d.after != null && d.isChange)
                                          const TextSpan(text: '  →  ', style: TextStyle(color: AppColors.textMuted)),
                                        if (d.after != null && (d.before == null || d.isChange))
                                          TextSpan(
                                            text: d.after,
                                            style: TextStyle(
                                              color: d.before == null ? Colors.white : const Color(0xFF34D399),
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                      ]),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (isSuper) ...[
                        TextButton(
                          key: ValueKey('approval_reject_${req.id}'),
                          onPressed: () async {
                            await state.rejectRequest(req.id);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('${state.tr("rejectAction")}: ${req.title}'), backgroundColor: Colors.redAccent),
                              );
                            }
                          },
                          child: Text(state.tr('rejectAction'), style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                        const SizedBox(width: 4),
                        ElevatedButton(
                          key: ValueKey('approval_approve_${req.id}'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.statusCompleted,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () async {
                            await state.approveRequest(req.id);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('${state.tr("approveAction")}: ${req.title}'), backgroundColor: AppColors.statusCompleted),
                              );
                            }
                          },
                          child: Text(state.tr('approveAction'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ] else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(6)),
                          child: Text(state.tr('pendingReviewBadge'), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.brown)),
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildResponsiveActionGrid(List<_AdminActionItem> items, bool isMobile) {
    final rows = <Widget>[];
    for (int i = 0; i < items.length; i += 2) {
      final first = items[i];
      final second = (i + 1 < items.length) ? items[i + 1] : null;
      rows.add(
        Row(
          children: [
            Expanded(child: _buildActionCard(first, isMobile)),
            const SizedBox(width: 10),
            if (second != null)
              Expanded(child: _buildActionCard(second, isMobile))
            else
              const Expanded(child: SizedBox.shrink()),
          ],
        ),
      );
      if (i + 2 < items.length) rows.add(const SizedBox(height: 10));
    }
    return Column(children: rows);
  }

  Widget _buildActionPairRow({required bool isMobile, required List<_AdminActionItem> items}) {
    return Row(
      children: [
        Expanded(child: _buildActionCard(items[0], isMobile)),
        const SizedBox(width: 10),
        Expanded(child: _buildActionCard(items[1], isMobile)),
      ],
    );
  }

  Widget _buildActionCard(_AdminActionItem op, bool isMobile) {
    return Material(
      color: const Color(0xFF111827),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: op.onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(isMobile ? 12 : 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: op.color.withValues(alpha: 0.35), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  op.imageUrl != null
                      ? AutoCareAssets.buildPhotoThumbnail(
                          imageUrl: op.imageUrl!,
                          width: isMobile ? 36 : 42,
                          height: isMobile ? 36 : 42,
                          borderRadius: 10,
                          fallbackIcon: op.icon,
                          fallbackColor: op.color,
                        )
                      : Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: op.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                          child: Icon(op.icon, color: op.color, size: 20),
                        ),
                  if (op.badge != null) ...[
                    const SizedBox(width: 4),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: op.color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                        child: Text(
                          op.badge!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: op.color),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Text(
                op.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: isMobile ? 13 : 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                op.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: isMobile ? 10.5 : 11, color: AppColors.textSecondary, height: 1.3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // CUSTOMERS & ADS SECTION: DIGITAL RECEIPTS, HOTLINE/SMS & TIKTOK REELS
  // ===========================================================================

  Widget _buildDigitalReceiptsSection(
    BuildContext context,
    dynamic state,
    List<WashBooking> bookings,
    bool isMobile,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.all(isMobile ? 14 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.telebirrBlue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(PhosphorIconsRegular.receipt, color: AppColors.telebirrBlue, size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  state.tr('digitalReceiptsTitle'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Text(
                  '${bookings.length} ${state.tr("digitalPay")}',
                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (bookings.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              alignment: Alignment.center,
              child: Text(state.tr('noDigitalReceipts'), style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: bookings.take(10).length,
              separatorBuilder: (_, __) => const Divider(height: 14, color: AppColors.cardBorder),
              itemBuilder: (context, index) {
                final b = bookings[index];
                final hasScreenshot = b.payment.receiptScreenshot != null && b.payment.receiptScreenshot!.trim().isNotEmpty;
                return Row(
                  children: [
                    GestureDetector(
                      onTap: hasScreenshot ? () => _showScreenshotDialog(context, state, b) : null,
                      child: Container(
                        width: 42,
                        height: 42,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: b.payment.method.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: hasScreenshot ? Border.all(color: AppColors.telebirrBlue.withValues(alpha: 0.45)) : null,
                        ),
                        child: hasScreenshot
                            ? ReceiptImageHelper.buildImage(
                                b.payment.receiptScreenshot,
                                width: 42,
                                height: 42,
                                fit: BoxFit.cover,
                                bookingContext: b,
                                fallback: Icon(b.payment.method.icon, color: b.payment.method.color, size: 19),
                              )
                            : Icon(b.payment.method.icon, color: b.payment.method.color, size: 19),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${b.licensePlate} • ${b.payment.method.localizedName(state.currentLang)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Ref: ${b.payment.transactionRef ?? 'N/A'} • ${CurrencyFormatter.format(b.payment.amount)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (hasScreenshot)
                      ElevatedButton.icon(
                        onPressed: () => _showScreenshotDialog(context, state, b),
                        icon: const Icon(PhosphorIconsRegular.image, size: 13),
                        label: Text(state.tr('viewReceipt'), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.telebirrBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
                        decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(6)),
                        child: Text(state.tr('noReceipt'), style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  void _showScreenshotDialog(BuildContext context, dynamic state, WashBooking booking) {
    final screenshot = booking.payment.receiptScreenshot;
    final imageWidget = ReceiptImageHelper.buildImage(
      screenshot,
      fit: BoxFit.contain,
      bookingContext: booking,
      fallback: Center(child: Text(state.tr('noReceiptImageAvailable'), style: const TextStyle(color: AppColors.textMuted))),
    );

    final isMobile = MediaQuery.sizeOf(context).width < 600;
    if (isMobile) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: const Color(0xFF111827),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (ctx) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.85),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Icon(booking.payment.method.icon, color: AppColors.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${booking.licensePlate} • ${CurrencyFormatter.format(booking.payment.amount)}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(PhosphorIconsRegular.x, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.04),
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    child: InteractiveViewer(maxScale: 3.0, child: imageWidget),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 620),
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
                    Icon(booking.payment.method.icon, color: Colors.white, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${booking.licensePlate} • ${CurrencyFormatter.format(booking.payment.amount)}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(PhosphorIconsRegular.x, color: Colors.white, size: 20),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.04),
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  child: InteractiveViewer(maxScale: 3.0, child: imageWidget),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('close'))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCashierSmsConfigCard(BuildContext context, dynamic state, bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 14 : 16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                child: const Icon(PhosphorIconsRegular.phoneOutgoing, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  state.tr('smsAndHotlineTitle'),
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _customerPhoneController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(PhosphorIconsRegular.phone, size: 18, color: AppColors.primary),
                    labelText: state.tr('hotlineBookingLabel'),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () async {
                  final newPhone = _customerPhoneController.text.trim();
                  if (newPhone.isNotEmpty) {
                    await state.setCustomerPhoneBookingNumber(newPhone);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${state.tr("save")}: $newPhone'), backgroundColor: AppColors.statusReady),
                      );
                    }
                  }
                },
                child: Text(state.tr('save'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _cashierPhoneController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(PhosphorIconsRegular.deviceMobile, size: 18, color: AppColors.cashGreen),
                    labelText: state.tr('cashierSmsPhoneLabel'),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.cashGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  final newPhone = _cashierPhoneController.text.trim();
                  if (newPhone.isNotEmpty) {
                    state.setCashierSmsPhone(newPhone);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${state.tr("updateAction")}: $newPhone'), backgroundColor: AppColors.statusReady),
                    );
                  }
                },
                child: Text(state.tr('updateAction'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTikTokCommercialReelsManagerCard(BuildContext context, dynamic state, bool isMobile) {
    final reels = state.tiktokReels as List<TikTokAdVideo>;
    final isSuper = state.isSuperAdmin as bool;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 14 : 16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFE2C55).withValues(alpha: 0.45), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: const Color(0xFFFE2C55).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: const Icon(PhosphorIconsRegular.filmStrip, color: Color(0xFFFE2C55), size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            state.tr('tiktokReelsCardTitle'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: isMobile ? 13.5 : 14.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(color: const Color(0xFF00F2FE).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                          child: Text(
                            isSuper ? state.tr('superAdminRoleBadge') : state.tr('secondaryAdminRoleBadge'),
                            style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: Color(0xFF0284C7)),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${reels.length} ${state.tr("reelsActiveSuffix")}',
                      style: TextStyle(fontSize: isMobile ? 11 : 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              if (!isMobile) ...[
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFE2C55),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                  icon: const Icon(PhosphorIconsRegular.slidersHorizontal, size: 15),
                  label: Text(state.tr('manageReelsBtn'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5)),
                  onPressed: () => _showSuperAdminReelsDialog(context, state),
                ),
              ],
            ],
          ),
          if (isMobile) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFE2C55),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                icon: const Icon(PhosphorIconsRegular.slidersHorizontal, size: 15),
                label: Text(state.tr('manageReelsBtn'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                onPressed: () => _showSuperAdminReelsDialog(context, state),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: reels.map((reel) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFE2C55).withValues(alpha: 0.35)),
                ),
                child: Text(
                  reel.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _confirmClearAllBookings(BuildContext context, dynamic state) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(PhosphorIconsRegular.warning, color: Colors.red.shade700, size: 24),
            const SizedBox(width: 8),
            Expanded(child: Text(state.tr('clearAllBookingsConfirm'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
          ],
        ),
        content: Text(state.tr('clearAllBookingsDesc'), style: const TextStyle(fontSize: 13, height: 1.4)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('cancel'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(ctx);
              await state.clearAllBookings();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.tr('clearAllBookingsSuccess')), backgroundColor: Colors.green.shade700),
                );
              }
            },
            child: Text(state.tr('clearAllBookings')),
          ),
        ],
      ),
    );
  }

  void _showSuperAdminReelsDialog(BuildContext context, dynamic state) {
    final reels = List<TikTokAdVideo>.from(state.tiktokReels as List<TikTokAdVideo>);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: const Color(0xFF111827),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: Color(0x3300E5FF), width: 1.2),
            ),
            title: Row(
              children: [
                const Icon(PhosphorIconsRegular.filmStrip, color: Color(0xFFFE2C55), size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    state.tr('tiktokReelsCardTitle'),
                    style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ],
            ),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580, maxHeight: 460),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Official Account: @bishecarwash',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ),
                      InkWell(
                        onTap: () => UrlLauncherHelper.openUrl('https://www.tiktok.com/@bishecarwash'),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFE2C55).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFFE2C55).withValues(alpha: 0.3)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(PhosphorIconsRegular.arrowSquareOut, size: 12, color: Color(0xFFFE2C55)),
                              SizedBox(width: 4),
                              Text('@bishecarwash', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFFE2C55))),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: reels.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final reel = reels[index];
                        return Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF334155)),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  color: const Color(0xFF0F172A),
                                  child: reel.thumbnailUrl.isNotEmpty
                                      ? (reel.thumbnailUrl.startsWith('assets/')
                                          ? Image.asset(reel.thumbnailUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(PhosphorIconsRegular.musicNote, color: Colors.grey))
                                          : Image.network(reel.thumbnailUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(PhosphorIconsRegular.musicNote, color: Colors.grey)))
                                      : const Icon(PhosphorIconsRegular.musicNote, color: Colors.grey),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${index + 1}. ${reel.title}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      reel.tiktokUrl,
                                      style: const TextStyle(fontSize: 11, color: Color(0xFFFE2C55)),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(PhosphorIconsRegular.pencilSimple, size: 18, color: AppColors.liquidCyanNeon),
                                onPressed: () => _editReelPopup(context, reel, (updated) => setDialogState(() => reels[index] = updated)),
                              ),
                              if (reels.length > 1)
                                IconButton(
                                  icon: const Icon(PhosphorIconsRegular.trash, size: 18, color: Colors.redAccent),
                                  onPressed: () => setDialogState(() => reels.removeAt(index)),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFE2C55), foregroundColor: Colors.white),
                        icon: const Icon(PhosphorIconsRegular.arrowsClockwise, size: 16),
                        label: const Text('Sync @bishecarwash', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        onPressed: () async {
                          final synced = <TikTokAdVideo>[];
                          final count = AutoCareAssets.officialTikTokVideos.length;
                          for (int i = 0; i < count; i++) {
                            final poolItem = AutoCareAssets.curatedReelsPool[i % AutoCareAssets.curatedReelsPool.length];
                            synced.add(TikTokAdVideo(
                              id: 'reel-${i + 1}',
                              title: poolItem['title']!,
                              subtitle: poolItem['subtitle']!,
                              tiktokUrl: AutoCareAssets.officialTikTokVideos[i],
                              thumbnailUrl: poolItem['url']!,
                            ));
                          }
                          setDialogState(() {
                            reels.clear();
                            reels.addAll(synced);
                          });
                          await state.setTikTokReels(reels);
                        },
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFF334155)),
                        ),
                        onPressed: () => _showBatchImportDialog(context, reels, setDialogState, state),
                        icon: const Icon(PhosphorIconsRegular.listPlus, size: 16),
                        label: const Text('Batch Paste', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFF334155)),
                        ),
                        onPressed: () {
                          final nextIndex = reels.length;
                          final poolItem = AutoCareAssets.curatedReelsPool[nextIndex % AutoCareAssets.curatedReelsPool.length];
                          final newReel = TikTokAdVideo(
                            id: 'reel-${nextIndex + 1}',
                            title: poolItem['title']!,
                            subtitle: poolItem['subtitle']!,
                            tiktokUrl: 'https://www.tiktok.com/@bishecarwash',
                            thumbnailUrl: poolItem['url']!,
                          );
                          _editReelPopup(context, newReel, (created) => setDialogState(() => reels.add(created)));
                        },
                        icon: const Icon(PhosphorIconsRegular.plus, size: 16),
                        label: const Text('Add Reel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(state.tr('cancel'), style: const TextStyle(color: AppColors.textSecondary)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFE2C55), foregroundColor: Colors.white),
                onPressed: () async {
                  await state.setTikTokReels(reels);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(state.tr('save')),
              ),
            ],
          );
        },
      ),
    );
  }

  void _editReelPopup(BuildContext context, TikTokAdVideo reel, void Function(TikTokAdVideo) onSaved) {
    final state = AppStateProvider.read(context);
    final titleCtrl = TextEditingController(text: reel.title);
    final subCtrl = TextEditingController(text: reel.subtitle);
    final linkCtrl = TextEditingController(text: reel.tiktokUrl);
    final thumbCtrl = TextEditingController(text: reel.thumbnailUrl);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          Widget buildPoolChip(Map<String, String> p) {
            final isSel = thumbCtrl.text == p['url'];
            return InkWell(
              onTap: () {
                setDialogState(() {
                  thumbCtrl.text = p['url']!;
                  if (titleCtrl.text.isEmpty || titleCtrl.text.startsWith('New Detailing')) {
                    titleCtrl.text = p['title']!;
                    subCtrl.text = p['subtitle']!;
                  }
                });
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isSel ? const Color(0xFFFE2C55).withValues(alpha: 0.18) : const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: isSel ? const Color(0xFFFE2C55) : const Color(0xFF334155), width: isSel ? 1.5 : 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: p['url']!.startsWith('assets/')
                          ? Image.asset(p['url']!, width: 24, height: 24, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(PhosphorIconsRegular.image, size: 14))
                          : Image.network(p['url']!, width: 24, height: 24, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(PhosphorIconsRegular.image, size: 14)),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      p['label']!,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: isSel ? FontWeight.bold : FontWeight.w600,
                        color: isSel ? const Color(0xFFFE2C55) : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return AlertDialog(
            backgroundColor: const Color(0xFF111827),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Color(0x3300E5FF), width: 1.2),
            ),
            title: Text(state.tr('manageReelsBtn'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: titleCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: subCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Subtitle', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: linkCtrl,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(labelText: 'TikTok URL', border: OutlineInputBorder()),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          icon: const Icon(PhosphorIconsRegular.arrowSquareOut, size: 20),
                          onPressed: () {
                            final testUrl = UrlLauncherHelper.cleanUrl(linkCtrl.text);
                            if (testUrl.isNotEmpty) UrlLauncherHelper.openUrl(testUrl);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: thumbCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Thumbnail', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    Text(state.tr('curatedReelsPoolTitle'), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                    const SizedBox(height: 6),
                    Wrap(spacing: 6, runSpacing: 6, children: AutoCareAssets.curatedReelsPool.map(buildPoolChip).toList()),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(state.tr('cancel'), style: const TextStyle(color: AppColors.textSecondary)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFE2C55), foregroundColor: Colors.white),
                onPressed: () {
                  final cleaned = UrlLauncherHelper.sanitizeTikTokUrl(linkCtrl.text);
                  if (cleaned.isNotEmpty) {
                    onSaved(reel.copyWith(
                      title: titleCtrl.text.trim().isNotEmpty ? titleCtrl.text.trim() : reel.title,
                      subtitle: subCtrl.text.trim().isNotEmpty ? subCtrl.text.trim() : reel.subtitle,
                      tiktokUrl: cleaned,
                      thumbnailUrl: thumbCtrl.text.trim().isNotEmpty ? thumbCtrl.text.trim() : reel.thumbnailUrl,
                    ));
                    Navigator.pop(ctx);
                  }
                },
                child: Text(state.tr('save')),
              ),
            ],
          );
        },
      ),
    ).then((_) {
      titleCtrl.dispose();
      subCtrl.dispose();
      linkCtrl.dispose();
      thumbCtrl.dispose();
    });
  }

  void _showBatchImportDialog(BuildContext context, List<TikTokAdVideo> reels, StateSetter setDialogState, dynamic state) {
    final batchCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (batchCtx) => AlertDialog(
        backgroundColor: const Color(0xFF111827),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0x3300E5FF), width: 1.2),
        ),
        title: const Text('Batch Paste TikTok Links', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: TextField(
            controller: batchCtrl,
            minLines: 5,
            maxLines: 8,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'https://www.tiktok.com/@bishecarwash/video/...',
              hintStyle: const TextStyle(color: AppColors.textMuted),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(batchCtx),
            child: Text(state.tr('cancel'), style: const TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFE2C55), foregroundColor: Colors.white),
            onPressed: () async {
              final urls = UrlLauncherHelper.extractUrls(batchCtrl.text);
              if (urls.isEmpty) return;
              final pool = AutoCareAssets.curatedReelsPool;
              final imported = <TikTokAdVideo>[];
              for (int i = 0; i < urls.length; i++) {
                final poolItem = pool[i % pool.length];
                if (i < reels.length) {
                  imported.add(reels[i].copyWith(tiktokUrl: urls[i]));
                } else {
                  imported.add(TikTokAdVideo(
                    id: 'reel-${i + 1}',
                    title: poolItem['title']!,
                    subtitle: poolItem['subtitle']!,
                    tiktokUrl: urls[i],
                    thumbnailUrl: poolItem['url']!,
                  ));
                }
              }
              if (reels.length > urls.length) {
                imported.addAll(reels.skip(urls.length));
              }
              setDialogState(() {
                reels.clear();
                reels.addAll(imported);
              });
              await state.setTikTokReels(reels);
              if (batchCtx.mounted) Navigator.pop(batchCtx);
            },
            child: Text(state.tr('confirm')),
          ),
        ],
      ),
    ).then((_) => batchCtrl.dispose());
  }
}
