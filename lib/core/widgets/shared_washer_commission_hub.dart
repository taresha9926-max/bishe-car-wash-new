import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../constants/app_colors.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_member.dart';
import 'package:bishe_car_wash/features/cashier/presentation/screens/weekly_commission_report_dialog.dart';

enum WasherHubRole { cashier, accountant, admin }

/// Unified Master Washer Team Roster, Attendance & Commission Hub
/// Shared across Cashier, Accountant, and Admin dashboards with mobile-first
/// expandable architecture and zero clutter.
class SharedWasherCommissionHub extends StatefulWidget {
  final dynamic state;
  final WasherHubRole role;
  final bool isMobile;
  final bool initiallyExpanded;
  final bool respectInitiallyExpanded;
  final bool showAssignedShareList;

  const SharedWasherCommissionHub({
    super.key,
    required this.state,
    required this.role,
    required this.isMobile,
    this.initiallyExpanded = true,
    this.respectInitiallyExpanded = false,
    this.showAssignedShareList = true,
  });

  @override
  State<SharedWasherCommissionHub> createState() => _SharedWasherCommissionHubState();
}

class _SharedWasherCommissionHubState extends State<SharedWasherCommissionHub>
    with SingleTickerProviderStateMixin {
  late bool _isExpanded;
  late AnimationController _animController;
  late Animation<double> _chevronTurns;
  int _selectedWeekOffset = 0;
  bool _adminShowLiveRoster = false;
  int _payoutRangeQuickChoice = 0; // 0 = This Month, 1 = Last Month, 2 = Custom Range
  DateTimeRange? _customPayoutRange;

  DateTimeRange get _resolvedPayoutRange {
    final now = DateTime.now();
    if (_payoutRangeQuickChoice == 0) {
      final start = DateTime(now.year, now.month, 1);
      final end = DateTime(now.year, now.month, now.day);
      return DateTimeRange(start: start, end: end);
    } else if (_payoutRangeQuickChoice == 1) {
      final lastMonthYear = now.month == 1 ? now.year - 1 : now.year;
      final lastMonth = now.month == 1 ? 12 : now.month - 1;
      final start = DateTime(lastMonthYear, lastMonth, 1);
      final lastDay = DateTime(lastMonthYear, lastMonth + 1, 0).day;
      final end = DateTime(lastMonthYear, lastMonth, lastDay);
      return DateTimeRange(start: start, end: end);
    } else {
      return _customPayoutRange ??
          DateTimeRange(
            start: DateTime(now.year, now.month, 1),
            end: DateTime(now.year, now.month, now.day),
          );
    }
  }

  @override
  void initState() {
    super.initState();
    _isExpanded = (widget.respectInitiallyExpanded || !widget.isMobile) ? widget.initiallyExpanded : false;
    _animController = AnimationController(
      duration: const Duration(milliseconds: 220),
      vsync: this,
    );
    _chevronTurns = Tween<double>(begin: 0.0, end: 0.5).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
    if (_isExpanded) {
      _animController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animController.forward();
      } else {
        _animController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final isMobile = widget.isMobile;
    final washers = (state.availableWashers as List).cast<StaffMember>();
    final isCashier = widget.role == WasherHubRole.cashier;
    // Station desks (Cashier / Operational Manager) see and pay commission on their own collections;
    // Accountant and Admin see the whole day.
    final pool = (isCashier ? state.shiftCommissionPoolTodayETB : state.teamCommissionPoolTodayETB) as double;
    final weeklyPool = state.weeklyTotalCommissionPool as double;
    final dividends = (isCashier ? state.washerDividendsThisShift : state.washerDividendsToday) as Map<String, dynamic>;

    final periodRange = _resolvedPayoutRange;
    final periodPool = !isCashier
        ? (state.getCommissionPoolForDateRange(periodRange.start, periodRange.end) as double)
        : pool;
    final isPeriodPaid = !isCashier
        ? (state.isPeriodCommissionPaid(periodRange.start, periodRange.end) as bool)
        : false;

    // Week calculation for Accountant / Admin matrix
    final now = DateTime.now().subtract(Duration(days: _selectedWeekOffset * 7));
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final weekDays = List.generate(7, (i) => monday.add(Duration(days: i)));
    final List<String> dayLabels = [
      state.tr('monShort') as String,
      state.tr('tueShort') as String,
      state.tr('wedShort') as String,
      state.tr('thuShort') as String,
      state.tr('friShort') as String,
      state.tr('satShort') as String,
      state.tr('sunShort') as String,
    ];

    final isWeeklyPaid = state.isWeeklyCommissionPaid(_selectedWeekOffset) as bool;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isExpanded
              ? AppColors.oromiaGold.withOpacity(0.55)
              : AppColors.oromiaGold.withOpacity(0.35),
          width: _isExpanded ? 1.4 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: AppColors.oromiaGold.withOpacity(_isExpanded ? 0.12 : 0.04),
            blurRadius: _isExpanded ? 14 : 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1. Unified Card Header (Clickable to Expand / Collapse)
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _toggleExpanded,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      // Gradient Trophy / Stars Badge
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.oromiaGold, AppColors.oromiaGold.withOpacity(0.8)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.oromiaGold.withOpacity(0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(PhosphorIconsRegular.starFour, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),

                      // Title & Subtitle
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isCashier
                                  ? state.tr('dailyWasherCommissionPool')
                                  : (widget.role == WasherHubRole.admin
                                      ? state.tr('adminWasherHubTitle')
                                      : state.tr('weeklyPayrollMatrix')),
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${state.presentWashersCount} of ${state.totalWashersCount} ${state.tr("onDutyWashers")} • 15% Pool',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Pool Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.oromiaGold.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.oromiaGold.withOpacity(0.3)),
                        ),
                        child: Text(
                          CurrencyFormatter.format(isCashier ? pool : periodPool),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                            color: AppColors.oromiaGold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Rotating Chevron
                      RotationTransition(
                        turns: _chevronTurns,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: _isExpanded
                                ? AppColors.primary.withOpacity(0.1)
                                : AppColors.surfaceVariant,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            PhosphorIconsRegular.caretDown,
                            size: 18,
                            color: _isExpanded ? AppColors.primary : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 2. Action Toolbar (Always accessible on collapsed/expanded or inside header)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (isCashier) ...[
                    // Button to disburse & report daily commission to accountant & admin
                    ElevatedButton.icon(
                      onPressed: (pool > 0 && !state.isDailyCommissionDisbursedToday)
                          ? () => _showDisburseDailyDialog(context, state, pool,
                              dividends.values.where((d) => ((d as dynamic).earnedETB as double) > 0).length)
                          : null,
                      icon: Icon(
                        state.isDailyCommissionDisbursedToday
                            ? PhosphorIconsFill.checkCircle
                            : PhosphorIconsRegular.paperPlaneTilt,
                        size: 14,
                      ),
                      label: Text(
                        state.isDailyCommissionDisbursedToday
                            ? state.tr('disbursedToday')
                            : state.tr('disburseAndReportDailyCommission'),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: state.isDailyCommissionDisbursedToday
                            ? Colors.grey.shade400
                            : AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        elevation: 0,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => WeeklyCommissionReportDialog.show(context),
                      icon: const Icon(PhosphorIconsRegular.clipboardText, size: 14),
                      label: Text(
                        state.tr('reportWeeklyCommission'),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.statusCompleted,
                        side: const BorderSide(color: AppColors.statusCompleted),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      icon: const Icon(PhosphorIconsRegular.checks, size: 14),
                      label: Text(state.tr('markAllPresent'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
                      onPressed: () {
                        state.markAllWashersPresent();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(state.tr('markAllPresent')),
                            backgroundColor: AppColors.statusCompleted,
                          ),
                        );
                      },
                    ),
                  ] else ...[
                    // Monthly Date-Range Commission Payout for Admin & Accountant
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ChoiceChip(
                          label: Text(state.tr('thisMonth'), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700)),
                          selected: _payoutRangeQuickChoice == 0,
                          selectedColor: AppColors.primary,
                          backgroundColor: const Color(0xFF1E293B),
                          showCheckmark: false,
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          onSelected: (val) {
                            if (val) setState(() => _payoutRangeQuickChoice = 0);
                          },
                        ),
                        ChoiceChip(
                          label: Text(state.tr('lastMonth'), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700)),
                          selected: _payoutRangeQuickChoice == 1,
                          selectedColor: AppColors.primary,
                          backgroundColor: const Color(0xFF1E293B),
                          showCheckmark: false,
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          onSelected: (val) {
                            if (val) setState(() => _payoutRangeQuickChoice = 1);
                          },
                        ),
                        ActionChip(
                          avatar: const Icon(PhosphorIconsRegular.calendar, size: 13, color: AppColors.primary),
                          label: Text(
                            _payoutRangeQuickChoice == 2
                                ? '${periodRange.start.day}/${periodRange.start.month} - ${periodRange.end.day}/${periodRange.end.month}'
                                : state.tr('filterCustomRange'),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: _payoutRangeQuickChoice == 2 ? Colors.white : AppColors.primary,
                            ),
                          ),
                          backgroundColor: _payoutRangeQuickChoice == 2 ? AppColors.primary : const Color(0xFF1E293B),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          onPressed: () async {
                            final picked = await showDateRangePicker(
                              context: context,
                              firstDate: DateTime(2024, 1),
                              lastDate: DateTime.now().add(const Duration(days: 30)),
                              initialDateRange: periodRange,
                            );
                            if (picked != null) {
                              setState(() {
                                _customPayoutRange = picked;
                                _payoutRangeQuickChoice = 2;
                              });
                            }
                          },
                        ),
                        const SizedBox(width: 4),
                        ElevatedButton.icon(
                          onPressed: (!isPeriodPaid && periodPool > 0)
                              ? () => _showDisburseMonthlyDialog(context, state, periodRange, periodPool, washers)
                              : (isPeriodPaid ? () => _showPayoutDetailsDialog(context, state, periodRange) : null),
                          icon: Icon(
                            isPeriodPaid ? PhosphorIconsRegular.sealCheck : PhosphorIconsRegular.money,
                            size: 15,
                            color: isPeriodPaid ? Colors.green.shade900 : Colors.white,
                          ),
                          label: Text(
                            isPeriodPaid
                                ? state.tr('monthlyCommissionAlreadyPaid')
                                : '${state.tr("disburseMonthlyCommission")} (${CurrencyFormatter.format(periodPool)})',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 11.5,
                              color: isPeriodPaid ? Colors.green.shade900 : Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isPeriodPaid ? Colors.green.shade100 : AppColors.statusCompleted,
                            disabledBackgroundColor: isPeriodPaid ? Colors.green.shade100 : Colors.grey.shade800,
                            foregroundColor: isPeriodPaid ? Colors.green.shade900 : Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            elevation: 0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // 3. Status Bar: Present / Absent / Total
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                      decoration: BoxDecoration(
                        color: AppColors.statusCompleted.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.statusCompleted.withOpacity(0.2)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(PhosphorIconsFill.checkCircle, color: AppColors.statusCompleted, size: 13),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${state.presentWashersCount} Present',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: AppColors.statusCompleted),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.withOpacity(0.2)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(PhosphorIconsRegular.xCircle, color: Colors.redAccent, size: 13),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${state.totalWashersCount - state.presentWashersCount} Absent',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: Colors.redAccent),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(PhosphorIconsRegular.usersThree, color: AppColors.textSecondary, size: 13),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${state.totalWashersCount} Total',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: AppColors.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // 4. Animated Expandable Content Body
            AnimatedCrossFade(
              firstChild: const SizedBox(width: double.infinity, height: 0),
              secondChild: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Divider(height: 1, color: AppColors.cardBorder),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: isCashier
                        ? _buildCashierExpandedContent(context, state, washers, dividends, pool)
                        : (widget.role == WasherHubRole.admin
                            ? _buildAdminExpandedContent(
                                context,
                                state,
                                washers,
                                dividends,
                                pool,
                                weeklyPool,
                                weekDays,
                                dayLabels,
                                isMobile,
                              )
                            : _buildAccountantExpandedContent(
                                context,
                                state,
                                washers,
                                weeklyPool,
                                weekDays,
                                dayLabels,
                                isMobile,
                              )),
                  ),
                ],
              ),
              crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 220),
            ),
          ],
        ),
      ),
    );
  }

  // --- CASHIER EXPANDED VIEW ---
  Widget _buildCashierExpandedContent(
    BuildContext context,
    dynamic state,
    List<StaffMember> washers,
    Map<String, dynamic> dividends,
    double pool,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Absent Washer Protection Notice
        Container(
          padding: const EdgeInsets.all(8),
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.06),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.withOpacity(0.15)),
          ),
          child: Row(
            children: [
              const Icon(PhosphorIconsRegular.shield, size: 14, color: Colors.blue),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  state.tr('absentWashersProtection'),
                  style: const TextStyle(fontSize: 10.5, color: Colors.blueGrey, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),

        // Dividends breakdown list (if any)
        if (widget.showAssignedShareList && dividends.isNotEmpty) ...[
          Text(
            state.tr('assignedCommissionShare'),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 2),
          Text(
            (state.tr('commissionPoolLabel') as String)
                .replaceAll('{rate}', ((state.teamCommissionRate as double) * 100).toStringAsFixed(0)),
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          if (widget.role != WasherHubRole.cashier && (state.onDutySharesNeedFix as bool)) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.redAccent),
              ),
              child: Text(
                (state.tr('commissionSharesWarning') as String)
                    .replaceAll('{total}', (state.onDutySharesTotalPercent as double).toStringAsFixed(0)),
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Colors.redAccent),
              ),
            ),
          ],
          const SizedBox(height: 6),
          ...dividends.values.map((div) {
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          div.isPresent ? PhosphorIconsFill.checkCircle : PhosphorIconsRegular.xCircle,
                          size: 13,
                          color: div.isPresent ? AppColors.statusCompleted : Colors.red,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            div.washerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: div.isPresent ? FontWeight.w700 : FontWeight.w500,
                              color: div.isPresent ? AppColors.textPrimary : AppColors.textMuted,
                            ),
                          ),
                        ),
                        if (div.customTierName != null && div.customTierName!.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Text(
                              div.customTierName!,
                              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    div.isPresent
                        ? '${div.percentageShare.toStringAsFixed(1)}% • ${CurrencyFormatter.format(div.earnedETB)}'
                        : 'Absent (0 ETB)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: div.isPresent ? AppColors.oromiaGold : Colors.red,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 10),
        ],

        // 8 Washers Attendance Toggle List
        Text(
          '${state.tr("attendanceDesk")} (${washers.length} Washers)',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        ...washers.map((w) {
          final isPresent = state.isWasherPresentToday(w.id);

          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isPresent ? AppColors.statusCompleted.withOpacity(0.35) : Colors.red.withOpacity(0.25),
                width: 1.1,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: isPresent ? AppColors.statusCompleted.withOpacity(0.12) : Colors.red.withOpacity(0.12),
                  child: Text(
                    w.name.isNotEmpty ? w.name[0] : 'W',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                      color: isPresent ? AppColors.statusCompleted : Colors.red,
                    ),
                  ),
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
                              w.name,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.textPrimary),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: isPresent ? AppColors.statusCompleted.withOpacity(0.12) : Colors.red.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              isPresent ? state.tr('onDutyBadge') : state.tr('absentBadge'),
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: isPresent ? AppColors.statusCompleted : Colors.red,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Builder(
                        builder: (context) {
                          final earnedVal = dividends[w.id]?.earnedETB ?? 0.0;
                          final directTip = state.getTodayDirectTipsForWasher(w.id) as double;
                          final displayEarned = isPresent || directTip > 0 ? CurrencyFormatter.format(earnedVal) : '0 ETB';
                          final tipTag = directTip > 0 ? ' (${state.tr("directAssignedTip")}: ${CurrencyFormatter.format(directTip)})' : '';
                          return Text(
                            'Base: ${(w.commissionRate * 100).toStringAsFixed(1)}% • Earned: $displayEarned$tipTag • ${w.phone}',
                            style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: isPresent,
                  activeColor: AppColors.statusCompleted,
                  onChanged: (val) {
                    state.setWasherAttendance(w.id, val);
                  },
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 14),
        _buildCarCrewLog(state),
      ],
    );
  }

  // --- ADMIN EXPANDED VIEW (TOGGLE BETWEEN 7-DAY MATRIX & LIVE SHIFT ROSTER) ---
  Widget _buildAdminExpandedContent(
    BuildContext context,
    dynamic state,
    List<StaffMember> washers,
    Map<String, dynamic> dividends,
    double pool,
    double weeklyPool,
    List<DateTime> weekDays,
    List<String> dayLabels,
    bool isMobile,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Center(
                    child: Text(
                      state.tr('sevenDayMatrix'),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: !_adminShowLiveRoster ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  selected: !_adminShowLiveRoster,
                  selectedColor: AppColors.primary,
                  backgroundColor: const Color(0xFF1E293B),
                  showCheckmark: false,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: !_adminShowLiveRoster ? AppColors.primary : AppColors.cardBorder),
                  ),
                  onSelected: (val) => setState(() => _adminShowLiveRoster = !val),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Center(
                    child: Text(
                      state.tr('liveRosterAndSwitches'),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _adminShowLiveRoster ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  selected: _adminShowLiveRoster,
                  selectedColor: AppColors.primary,
                  backgroundColor: const Color(0xFF1E293B),
                  showCheckmark: false,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: _adminShowLiveRoster ? AppColors.primary : AppColors.cardBorder),
                  ),
                  onSelected: (val) => setState(() => _adminShowLiveRoster = val),
                ),
              ),
            ],
          ),
        ),
        if (_adminShowLiveRoster)
          _buildCashierExpandedContent(context, state, washers, dividends, pool)
        else
          _buildAccountantExpandedContent(
            context,
            state,
            washers,
            weeklyPool,
            weekDays,
            dayLabels,
            isMobile,
          ),
      ],
    );
  }

  // --- ACCOUNTANT / ADMIN EXPANDED VIEW ---
  Widget _buildAccountantExpandedContent(
    BuildContext context,
    dynamic state,
    List<StaffMember> washers,
    double weeklyPool,
    List<DateTime> weekDays,
    List<String> dayLabels,
    bool isMobile,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Week Switcher Toolbar
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(PhosphorIconsRegular.calendar, size: 14, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    _selectedWeekOffset == 0 ? 'Current Week' : '$_selectedWeekOffset Week Ago',
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(PhosphorIconsRegular.caretLeft, size: 20),
                  onPressed: () => setState(() => _selectedWeekOffset++),
                  tooltip: 'Previous Week',
                ),
                IconButton(
                  icon: const Icon(PhosphorIconsRegular.caretRight, size: 20),
                  onPressed: _selectedWeekOffset > 0 ? () => setState(() => _selectedWeekOffset--) : null,
                  tooltip: 'Next Week',
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Always render 7-Day Matrix in Tabular Mon-Sun form (daily commission ETB or 'A' if absent)
        isMobile
            ? Column(
                children: washers.map((w) {
                  final dailyValues = List.generate(7, (dayIdx) {
                    final dayDate = weekDays[dayIdx];
                    final isPresent = state.isWasherPresentOnDate(w.id, dayDate) as bool;
                    final earned = isPresent ? (state.getWasherCommissionForDate(w.id, dayDate) as double) : 0.0;
                    return (isPresent: isPresent, earned: earned);
                  });
                  final computedWeekSum = dailyValues.fold<double>(0.0, (sum, d) => sum + d.earned);
                  final weeklyComm = (_selectedWeekOffset == 0 && computedWeekSum <= 0)
                      ? ((state.weeklyWasherCommissions as Map<String, double>)[w.name] ?? 0.0)
                      : computedWeekSum;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: AppColors.primary.withOpacity(0.1),
                              child: Text(w.name.isNotEmpty ? w.name[0] : 'W', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Row(
                                children: [
                                  Flexible(child: Text(w.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5), overflow: TextOverflow.ellipsis)),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                    decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(4)),
                                    child: Text('T${w.skillSeniorityLevel}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.blue.shade900)),
                                  ),
                                ],
                              ),
                            ),
                            Text(CurrencyFormatter.format(weeklyComm), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Colors.green)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(7, (i) {
                            final d = dailyValues[i];
                            return Expanded(
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                decoration: BoxDecoration(
                                  color: !d.isPresent ? Colors.red.shade50 : Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: !d.isPresent ? Colors.red.shade200 : Colors.green.shade200,
                                    width: 0.6,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      dayLabels[i],
                                      style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700, color: Colors.grey.shade700),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      !d.isPresent ? 'A' : CurrencyFormatter.formatShort(d.earned),
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w900,
                                        color: !d.isPresent ? Colors.red.shade800 : Colors.green.shade800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              )
            : Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(AppColors.surfaceVariant),
              columnSpacing: isMobile ? 10 : 14,
              horizontalMargin: 10,
              columns: [
                const DataColumn(label: Text('Washer', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5))),
                const DataColumn(label: Text('Tier', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5))),
                ...List.generate(
                  7,
                  (i) => DataColumn(
                    label: Text(
                      '${dayLabels[i]}\n${weekDays[i].day}/${weekDays[i].month}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 10.5),
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    state.tr('weeklyTotalLabel'),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5),
                  ),
                ),
              ],
              rows: washers.map((w) {
                final dailyValues = List.generate(7, (dayIdx) {
                  final dayDate = weekDays[dayIdx];
                  final isPresent = state.isWasherPresentOnDate(w.id, dayDate) as bool;
                  final earned = isPresent ? (state.getWasherCommissionForDate(w.id, dayDate) as double) : 0.0;
                  return (isPresent: isPresent, earned: earned);
                });
                final computedWeekSum = dailyValues.fold<double>(0.0, (sum, d) => sum + d.earned);
                final weeklyComm = (_selectedWeekOffset == 0 && computedWeekSum <= 0)
                    ? ((state.weeklyWasherCommissions as Map<String, double>)[w.name] ?? 0.0)
                    : computedWeekSum;

                return DataRow(
                  cells: [
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 11,
                            backgroundColor: AppColors.primary.withOpacity(0.1),
                            child: Text(w.name.isNotEmpty ? w.name[0] : 'W', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary)),
                          ),
                          const SizedBox(width: 6),
                          Text(w.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5)),
                        ],
                      ),
                    ),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(4)),
                        child: Text('T${w.skillSeniorityLevel}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.blue.shade900)),
                      ),
                    ),
                    // 7 Days (Mon-Sun): 'A' if absent, exact daily ETB commission if present
                    ...dailyValues.map((dayInfo) {
                      return DataCell(
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: !dayInfo.isPresent ? Colors.red.shade50 : Colors.green.shade50,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: !dayInfo.isPresent ? Colors.red.shade200 : Colors.green.shade200,
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              !dayInfo.isPresent ? 'A' : CurrencyFormatter.formatShort(dayInfo.earned),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: !dayInfo.isPresent ? Colors.red.shade800 : Colors.green.shade800,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    DataCell(Text(CurrencyFormatter.format(weeklyComm), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5, color: Colors.green))),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
        if (_selectedWeekOffset == 0) ...[
          const SizedBox(height: 14),
          _buildCarCrewLog(state),
        ],
      ],
    );
  }

  /// Today's cars and carpets: who shared each car's commission (washers on duty at its
  /// Start Wash) and who is assigned to it (tips, responsibility). Absent washers are
  /// simply not in a car's list.
  Widget _buildCarCrewLog(dynamic state) {
    final cars = (state.todayCrewLog as List).cast<dynamic>();
    TextStyle head() => const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textPrimary);
    const cell = TextStyle(fontSize: 11, color: AppColors.textSecondary);
    String two(int v) => v.toString().padLeft(2, '0');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(PhosphorIconsRegular.carProfile, size: 16, color: AppColors.liquidCyanNeon),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                state.tr('carCrewLogTitle'),
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (cars.isEmpty)
          Text(state.tr('carCrewLogEmpty'), style: cell)
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 36,
              dataRowMinHeight: 34,
              dataRowMaxHeight: 52,
              columnSpacing: 18,
              columns: [
                DataColumn(label: Text(state.tr('colStarted'), style: head())),
                DataColumn(label: Text(state.tr('colCar'), style: head())),
                DataColumn(label: Text(state.tr('colPrice'), style: head()), numeric: true),
                DataColumn(label: Text(state.tr('colCommission'), style: head()), numeric: true),
                DataColumn(label: Text(state.tr('colSharedBy'), style: head())),
                DataColumn(label: Text(state.tr('colAssigned'), style: head())),
              ],
              rows: cars.map((b) {
                final DateTime? started = b.washStartedAt as DateTime?;
                final bool paid = b.payment.isPaid as bool;
                final crew = state.washerNamesFor(state.washCrewOf(b) as List<String>) as String;
                final assigned = state.washerNamesFor(b.assignedWasherIdList as List<String>) as String;
                final double tip = (b.payment.tipAmount as num).toDouble();
                return DataRow(cells: [
                  DataCell(Text(started == null ? '—' : '${two(started.hour)}:${two(started.minute)}', style: cell)),
                  DataCell(Text('${b.licensePlate}${b.isCarpet == true ? ' (carpet)' : ''}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary))),
                  DataCell(Text(paid ? CurrencyFormatter.format((b.payment.amount as num).toDouble()) : state.tr('notPaidYet') as String, style: cell)),
                  DataCell(Text(paid ? CurrencyFormatter.format(state.bookingCommissionETB(b) as double) : '—',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.green))),
                  DataCell(ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: Text(crew.isEmpty ? '—' : crew, style: cell),
                  )),
                  DataCell(ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 200),
                    child: Text(
                      assigned.isEmpty ? '—' : (tip > 0 ? '$assigned · tip ${CurrencyFormatter.format(tip)}' : assigned),
                      style: cell,
                    ),
                  )),
                ]);
              }).toList(),
            ),
          ),
      ],
    );
  }

  void _showDisburseDailyDialog(BuildContext context, dynamic state, double pool, int washerCount) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(PhosphorIconsRegular.starFour, color: AppColors.oromiaGold, size: 24),
            const SizedBox(width: 8),
            const Text('Disburse & Report Commission', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          ],
        ),
        content: Text(
          'Confirm distribution of ${CurrencyFormatter.format(pool)} team commission dividends among the $washerCount washer(s) who shared these cars, and officially report it to the Accountant and Admin?',
          style: const TextStyle(fontSize: 12.5, height: 1.4),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await state.disburseAndReportDailyCommissionToAdmin(
                cashierName: state.activeStaffFullName ?? 'Cashier',
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.tr('dailyCommissionDisbursedReported')),
                  backgroundColor: AppColors.statusCompleted,
                ),
              );
            },
            child: const Text('Confirm & Report', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _showDisburseMonthlyDialog(
    BuildContext context,
    dynamic state,
    DateTimeRange periodRange,
    double pool,
    List<StaffMember> washers,
  ) {
    final washerPayouts = state.getWasherCommissionsForDateRange(periodRange.start, periodRange.end) as Map<String, double>;
    final periodLabel =
        '${periodRange.start.day}/${periodRange.start.month}/${periodRange.start.year} - ${periodRange.end.day}/${periodRange.end.month}/${periodRange.end.year}';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(PhosphorIconsRegular.money, color: AppColors.oromiaGold, size: 24),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                state.tr('confirmMonthlyCommissionDialog'),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.oromiaGold.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.oromiaGold.withOpacity(0.35)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.tr('payoutPeriodLabel'),
                            style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                          ),
                          Text(
                            periodLabel,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            state.tr('totalLabel'),
                            style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                          ),
                          Text(
                            CurrencyFormatter.format(pool),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.oromiaGold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${state.tr("attendanceDesk")} (${washers.length} Washers):',
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 6),
                ...washers.map((w) {
                  final earned = washerPayouts[w.name] ?? 0.0;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(w.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                        Text(
                          CurrencyFormatter.format(earned),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: earned > 0 ? AppColors.cashGreen : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(state.tr('cancel'), style: const TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusCompleted,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await state.disburseMonthlyCommission(
                startDate: periodRange.start,
                endDate: periodRange.end,
                periodLabel: periodLabel,
                adminName: state.activeStaffFullName ?? 'Admin',
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.tr('monthlyCommissionPaidSuccess')),
                  backgroundColor: AppColors.statusCompleted,
                ),
              );
            },
            child: Text(state.tr('confirm'), style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _showPayoutDetailsDialog(BuildContext context, dynamic state, DateTimeRange periodRange) {
    final payout = state.getPeriodCommissionPayout(periodRange.start, periodRange.end);
    if (payout == null) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(PhosphorIconsRegular.sealCheck, color: AppColors.statusCompleted, size: 24),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                state.tr('monthlyCommissionAlreadyPaid'),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Period: ${payout.periodLabel}', style: const TextStyle(fontSize: 12.5, color: Colors.white70)),
              const SizedBox(height: 4),
              Text('Disbursed By: ${payout.disbursedBy}', style: const TextStyle(fontSize: 12.5, color: Colors.white70)),
              const SizedBox(height: 4),
              Text(
                'Total Payout: ${CurrencyFormatter.format(payout.totalAmountETB)}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.oromiaGold),
              ),
              const Divider(color: AppColors.cardBorder, height: 16),
              ...payout.washerPayouts.entries.map((e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(e.key, style: const TextStyle(fontSize: 12, color: Colors.white)),
                        Text(
                          CurrencyFormatter.format(e.value),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.cashGreen),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(state.tr('close'), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showConfirmWeeklyPaidDialog(BuildContext context, dynamic state, double pool, int washerCount) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(PhosphorIconsRegular.sealCheck, color: AppColors.statusCompleted, size: 24),
            const SizedBox(width: 8),
            const Text('Confirm Weekly Payout', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          ],
        ),
        content: Text(
          'Confirm payout of ${CurrencyFormatter.format(pool)} in total weekly washer commissions across $washerCount washers? This will confirm and lock the weekly payout ledger.',
          style: const TextStyle(fontSize: 12.5, height: 1.4),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusCompleted,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await state.confirmWeeklyCommissionPaid(_selectedWeekOffset);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.tr('weeklyCommissionPaidSuccess')),
                  backgroundColor: AppColors.statusCompleted,
                ),
              );
            },
            child: const Text('Mark Paid & Confirmed', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}
