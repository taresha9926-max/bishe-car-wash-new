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
import '../widgets/bishe_ai_executive_sheet.dart';
import '../widgets/sentinel_cross_ref_card.dart';
import '../widgets/section_preview_tile.dart';
import '../widgets/loyalty_rules_card.dart';
import '../widgets/loyalty_report_card.dart';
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
import 'package:bishe_car_wash/features/inventory/domain/models/consumable_item.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/store_request.dart';
import '../widgets/car_refund_dialog.dart';
import 'credit_wash_accounts_screen.dart';

part 'admin_dashboard_sections.dart';
part 'admin_dashboard_tabs.dart';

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
  /// The tab open inside that section (null = its first tab).
  String? _openTab;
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
      st.ensureAdminNotedLoaded();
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





  // ===========================================================================
  // AT A GLANCE HOME — what happened + what needs the admin, on one screen.
  // The old tabs are now the "Open details" tiles (nothing removed).
  // ===========================================================================

  /// Opens a detail section (or the overview when [id] is null) from the top. The old
  /// section names open their tab inside the merged sections (e.g. 'payments' → Money).
  void _openSectionNamed(String? id, {String? tab}) {
    final (String? section, String? t) = switch (id) {
      'payments' => ('money', 'payments'),
      'petty' => ('money', 'petty'),
      'deleted' => ('money', 'deleted'),
      'payrollAll' => ('team', 'payroll'),
      'showerRetail' => ('history', 'shop'),
      'credit' => ('customers', 'credit'),
      _ => (id, tab),
    };
    setState(() {
      _openSection = section;
      _openTab = t;
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }



  // ===========================================================================
  // TAB 0: OVERVIEW & CASH (EXECUTIVE HOME)
  // ===========================================================================





  // ===========================================================================
  // TAB 1: PRICING & TEAM
  // ===========================================================================


  // ===========================================================================
  // TAB 2: CUSTOMERS & ADS
  // ===========================================================================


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



  // ===========================================================================
  // PENDING APPROVALS & WEEKLY REPORTS & ACTION CARDS
  // ===========================================================================





  // ===========================================================================
  // CUSTOMERS & ADS SECTION: DIGITAL RECEIPTS, HOTLINE/SMS & TIKTOK REELS
  // ===========================================================================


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
