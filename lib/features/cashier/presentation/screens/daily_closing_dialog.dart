import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/auto_care_assets.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/closing_sync_warning_banner.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../booking_service/domain/models/payment_info.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import '../../../admin/domain/models/daily_financial_closing.dart';
import '../../../auth_roles/domain/models/user_role.dart';

class DailyClosingDialog extends StatefulWidget {
  final bool isManagerClosing;
  const DailyClosingDialog({super.key, this.isManagerClosing = false});

  static Future<void> show(BuildContext context, {bool isManagerClosing = false}) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => DailyClosingDialog(isManagerClosing: isManagerClosing),
    );
  }

  @override
  State<DailyClosingDialog> createState() => _DailyClosingDialogState();
}

class _DailyClosingDialogState extends State<DailyClosingDialog> {
  final _cashierNameController = TextEditingController(text: 'Staff On Duty');
  final _notesController = TextEditingController();
  final _bankSlipController = TextEditingController();
  String _handoverMethod = 'manager_otp'; // 'manager_otp' or 'bank_deposit'
  String _selectedAccountKey = 'account_a';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final active = AppStateProvider.read(context).activeStaffFullName;
    if (active != null && active.isNotEmpty) {
      _cashierNameController.text = active;
    } else {
      _cashierNameController.text = widget.isManagerClosing ? 'Dawit Manager' : 'Cashier On Duty';
    }
  }

  @override
  void dispose() {
    _cashierNameController.dispose();
    _notesController.dispose();
    _bankSlipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final gross = widget.isManagerClosing ? state.managerTodayRevenueETB : state.cashierTodayRevenueETB;
    final cash = widget.isManagerClosing ? state.managerTodayCashETB : state.cashierTodayCashETB;
    final digital = widget.isManagerClosing ? state.managerTodayDigitalETB : state.cashierTodayDigitalETB;
    // Commission on this desk's own collections only (Cashier / Operational Manager).
    final commissionShift = widget.isManagerClosing ? 'manager' : 'cashier';
    final comm = state.shiftCommissionPoolETB(commissionShift);
    final net = gross - comm;
    // Same service as every screen; this shift's own cash only.
    final shift = widget.isManagerClosing ? state.managerTodayTotals : state.cashierTodayTotals;
    final deposited = shift.bankDeposits;
    final petty = shift.pettyCash;
    final remainingCash = widget.isManagerClosing ? state.managerCustodyCashETB : state.cashierDrawerBalanceETB;
    final dividends = state.washerDividendsForShift(commissionShift);
    final isAlreadyClosed = widget.isManagerClosing ? state.isTodayNightShiftClosed : state.isTodayDayShiftClosed;
    final needsCommissionDisbursement = !isAlreadyClosed && state.requiresDailyCommissionDisbursementBeforeClosing;
    final isMobile = MediaQuery.sizeOf(context).width < 600;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 14 : 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        AutoCareAssets.buildPhotoThumbnail(
                          imageUrl: widget.isManagerClosing ? AutoCareAssets.packageTireRimUrl : AutoCareAssets.welcomeHeroUrl,
                          width: 44,
                          height: 44,
                          borderRadius: 12,
                          fallbackIcon: PhosphorIconsRegular.listChecks,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.isManagerClosing ? state.tr('nightClosingTitle') : state.tr('dailyClosing'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                              ),
                              Text(
                                isAlreadyClosed
                                    ? 'Shift Already Closed & Confirmed'
                                    : (widget.isManagerClosing
                                        ? state.tr('nightClosingSubDesc')
                                        : state.tr('dayShiftClosingSubtitle')),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: isAlreadyClosed ? AppColors.statusCompleted : AppColors.textSecondary,
                                  fontWeight: isAlreadyClosed ? FontWeight.w700 : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(PhosphorIconsRegular.x, color: AppColors.textSecondary),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // KPI Summary Box
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  children: [
                    _buildClosingRow(
                      widget.isManagerClosing ? 'Night Shift Gross Revenue:' : 'Daily Gross Revenue:',
                      CurrencyFormatter.format(gross),
                      isBold: true,
                      valueColor: AppColors.primary,
                    ),
                    const Divider(height: 16),
                    _buildClosingRow('  • Vehicle Wash Revenue (15% Vatable):', '${CurrencyFormatter.format(state.todayVehicleRevenueETB)} (${state.totalCompletedCarsToday} cars)', valueColor: AppColors.primaryDark),
                    const SizedBox(height: 3),
                    _buildClosingRow('  • Carpet Cleaning Revenue (VAT Exempt):', '${CurrencyFormatter.format(state.todayCarpetRevenueETB)} (${state.todayCarpetCleanedCount} carpets)', valueColor: const Color(0xFF6366F1)),
                    const SizedBox(height: 3),
                    _buildClosingRow('  • Station Shower Revenue (VAT Exempt):', '${CurrencyFormatter.format(state.todayShowerRevenueETB)} (${state.todayShowerUserCount} users, 0% comm)', valueColor: const Color(0xFF0284C7)),
                    const SizedBox(height: 3),
                    _buildClosingRow('  • Retail Merchandise Sales (0% comm):', '${CurrencyFormatter.format(state.todayRetailRevenueETB)} (${state.todayRetailSalesCount} items)', valueColor: const Color(0xFFF59E0B)),
                    if ((state.vatDeductedTodayETB as double) > 0) ...[
                      const SizedBox(height: 3),
                      _buildClosingRow('  • Car Wash 15% VAT Output (Gov Liability):', '- ${CurrencyFormatter.format(state.vatDeductedTodayETB)}', valueColor: Colors.deepPurple),
                    ],
                    if (state.todayCustomerTipsETB > 0) ...[
                      const SizedBox(height: 3),
                      _buildClosingRow('  • Customer Tips to Washers:', '+ ${CurrencyFormatter.format(state.todayCustomerTipsETB)} (100% to assigned washer)', valueColor: Colors.amber.shade900),
                    ],
                    const Divider(height: 16),
                    _buildClosingRow('  • Cash Collected at Station:', CurrencyFormatter.format(cash), valueColor: AppColors.cashGreen),
                    const SizedBox(height: 4),
                    _buildClosingRow('  • Digital Channels Total (Telebirr/CBE):', CurrencyFormatter.format(digital), valueColor: AppColors.telebirrBlue),
                    const Divider(height: 16),
                    _buildClosingRow(
                      widget.isManagerClosing ? 'Night Washer Commission (15% Pool):' : 'Day Washer Commission (15% Pool):',
                      '- ${CurrencyFormatter.format(comm)}',
                      isBold: true,
                      valueColor: AppColors.oromiaGold,
                    ),
                    const SizedBox(height: 4),
                    _buildClosingRow('Remaining Station Net Profit (Pre-Rent):', CurrencyFormatter.format(net), isBold: true, valueColor: AppColors.statusCompleted),
                    const SizedBox(height: 3),
                    _buildClosingRow('  • Facility House Rent Daily Accrual:', '- ${CurrencyFormatter.format(state.dailyFacilityRentAccrualETB)} (${CurrencyFormatter.format(state.monthlyFacilityRentETB)}/mo ÷ 30)', valueColor: Colors.amber.shade900),
                    const Divider(height: 16),
                    // Cash drawer: cash collected − petty cash − bank deposits (− cash handed over).
                    if (widget.isManagerClosing) ...[
                      _buildClosingRow(state.tr('closingCarriedFromDay'), CurrencyFormatter.format(state.managerCarriedCashETB), isBold: true, valueColor: Colors.indigo),
                      const SizedBox(height: 4),
                      _buildClosingRow(state.tr('closingNightCashCollected'), '+ ${CurrencyFormatter.format(shift.cash)}', valueColor: AppColors.cashGreen),
                    ] else ...[
                      _buildClosingRow(state.tr('closingCashCollected'), CurrencyFormatter.format(shift.cash), valueColor: AppColors.cashGreen),
                    ],
                    if (shift.tips > 0) ...[
                      const SizedBox(height: 2),
                      _buildClosingRow('  ${state.tr('closingCashTipsIncluded')}', CurrencyFormatter.format(shift.tips), valueColor: AppColors.textSecondary),
                    ],
                    const SizedBox(height: 4),
                    _buildClosingRow(state.tr('closingLessPetty'), '- ${CurrencyFormatter.format(petty)}', valueColor: Colors.deepOrange),
                    const SizedBox(height: 4),
                    _buildClosingRow(state.tr('closingLessDeposits'), '- ${CurrencyFormatter.format(deposited)}', valueColor: Colors.deepOrange),
                    const Divider(height: 16),
                    _buildClosingRow(state.tr('remainingCashInDrawerLabel'), CurrencyFormatter.format(remainingCash), isBold: true, valueColor: remainingCash > 0 ? AppColors.primary : AppColors.textSecondary),
                    if (widget.isManagerClosing && (state.cashierTodayPettyCashETB as double) > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${state.tr('closingDayPettyNote')}: ${CurrencyFormatter.format(state.cashierTodayPettyCashETB as double)}',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Digital Channels Breakdown
              Text(
                state.tr('moneyReceivedBreakdown'),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              _buildDigitalChannelsGrid(state),
              const SizedBox(height: 16),

              // Washer Commission Distribution
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${state.tr('teamCommissionDistribution')}:',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${state.presentWashersCount} On Duty',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.oromiaGold),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.oromiaGold.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    const Icon(PhosphorIconsRegular.info, size: 13, color: AppColors.oromiaGold),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        state.tr('washerCommissionReportNote'),
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF92400E)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: dividends.isEmpty
                    ? const Center(
                        child: Text('No active washers on duty.', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                      )
                    : Column(
                        children: dividends.values.map((div) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Icon(
                                        div.isPresent ? PhosphorIconsFill.checkCircle : PhosphorIconsRegular.xCircle,
                                        size: 14,
                                        color: div.isPresent ? AppColors.statusCompleted : Colors.red,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          div.washerName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: div.isPresent ? FontWeight.w700 : FontWeight.w500,
                                            color: div.isPresent ? AppColors.textPrimary : AppColors.textMuted,
                                          ),
                                        ),
                                      ),
                                      if (div.customTierName != null && div.customTierName!.isNotEmpty) ...[
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                            decoration: BoxDecoration(
                                              color: AppColors.surfaceVariant,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              div.customTierName!,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                                            ),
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
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: div.isPresent ? AppColors.oromiaGold : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),
              const SizedBox(height: 16),

              // Physical Cash Destination Option (Cashier shift only)
              if (!widget.isManagerClosing) ...[
                Text(
                  state.tr('handoverMethod'),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => setState(() => _handoverMethod = 'manager_otp'),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: _handoverMethod == 'manager_otp' ? AppColors.primary.withValues(alpha: 0.18) : const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _handoverMethod == 'manager_otp' ? AppColors.primary : AppColors.cardBorder,
                        width: _handoverMethod == 'manager_otp' ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _handoverMethod == 'manager_otp' ? PhosphorIconsFill.radioButton : PhosphorIconsRegular.circle,
                          color: _handoverMethod == 'manager_otp' ? AppColors.primary : AppColors.textMuted,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                state.tr('handoverToManagerOption'),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: _handoverMethod == 'manager_otp' ? AppColors.primaryLight : Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                state.tr('sendManagerOtpSub'),
                                style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => setState(() => _handoverMethod = 'admin_otp'),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: _handoverMethod == 'admin_otp' ? AppColors.primary.withValues(alpha: 0.18) : const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _handoverMethod == 'admin_otp' ? AppColors.primary : AppColors.cardBorder,
                        width: _handoverMethod == 'admin_otp' ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _handoverMethod == 'admin_otp' ? PhosphorIconsFill.radioButton : PhosphorIconsRegular.circle,
                          color: _handoverMethod == 'admin_otp' ? AppColors.primary : AppColors.textMuted,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                state.tr('handoverToAdminOption'),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: _handoverMethod == 'admin_otp' ? AppColors.primaryLight : Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                state.tr('handoverToAdminSub'),
                                style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => setState(() => _handoverMethod = 'bank_deposit'),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: _handoverMethod == 'bank_deposit' ? AppColors.primary.withValues(alpha: 0.18) : const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _handoverMethod == 'bank_deposit' ? AppColors.primary : AppColors.cardBorder,
                        width: _handoverMethod == 'bank_deposit' ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _handoverMethod == 'bank_deposit' ? PhosphorIconsFill.radioButton : PhosphorIconsRegular.circle,
                          color: _handoverMethod == 'bank_deposit' ? AppColors.primary : AppColors.textMuted,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                state.tr('bankDepositOption'),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: _handoverMethod == 'bank_deposit' ? AppColors.primary : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                state.tr('bankDepositSub'),
                                style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_handoverMethod == 'bank_deposit') ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => setState(() => _selectedAccountKey = 'account_a'),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: _selectedAccountKey == 'account_a' ? AppColors.cbeBirrPurple.withValues(alpha: 0.25) : const Color(0xFF1E293B),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: _selectedAccountKey == 'account_a' ? AppColors.cbeBirrPurple : AppColors.cardBorder,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Text(
                                    'CBE (Account A)',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: _selectedAccountKey == 'account_a' ? const Color(0xFFC084FC) : Colors.white70,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: InkWell(
                                onTap: () => setState(() => _selectedAccountKey = 'account_b'),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: _selectedAccountKey == 'account_b' ? const Color(0xFFEA580C).withValues(alpha: 0.25) : const Color(0xFF1E293B),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: _selectedAccountKey == 'account_b' ? const Color(0xFFEA580C) : AppColors.cardBorder,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Text(
                                    'Awash (Account B)',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: _selectedAccountKey == 'account_b' ? const Color(0xFFFB923C) : Colors.white70,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        CustomTextField(
                          controller: _bankSlipController,
                          label: 'Deposit Slip Reference / Transaction #',
                          hint: 'e.g. CBE-TX-982187 or Awash-Slip-441',
                          prefixIcon: PhosphorIconsRegular.receipt,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
              ],

              // Staff Name & Notes
              CustomTextField(
                controller: _cashierNameController,
                label: widget.isManagerClosing ? 'Closing Manager Name' : 'Closing Cashier Name',
                hint: widget.isManagerClosing ? 'Manager confirming closing' : 'Cashier confirming closing',
                prefixIcon: PhosphorIconsRegular.identificationBadge,
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: _notesController,
                label: 'Daily Closing Remarks / Notes',
                hint: 'e.g. All vehicles washed and accounted for, cash counted.',
                prefixIcon: PhosphorIconsRegular.notePencil,
              ),
              const SizedBox(height: 14),

              // Open Vehicles Handover & Online No-Show Auto-Cleanup Summary
              Builder(
                builder: (context) {
                  final openVehicles = state.openArrivedQueueBookings;
                  final unarrivedOnline = state.unarrivedOnlineBookingsToday;
                  final willClearNoShows = widget.isManagerClosing || _handoverMethod != 'manager_otp';
                  if (openVehicles.isEmpty && (!willClearNoShows || unarrivedOnline.isEmpty)) {
                    return const SizedBox(height: 6);
                  }
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (openVehicles.isNotEmpty) ...[
                          Row(
                            children: [
                              const Icon(PhosphorIconsRegular.car, size: 17, color: Color(0xFF4338CA)),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${state.tr("openVehiclesHandoverTitle")} (${openVehicles.length})',
                                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${state.tr("openVehiclesHandoverDesc")} (${openVehicles.map((v) => "${v.licensePlate}${v.isPostponed ? " [POSTPONED]" : ""}${v.payment.isPaid ? " [PAID]" : ""}").take(5).join(", ")})',
                            style: const TextStyle(fontSize: 11.5, color: Color(0xFFC7D2FE), height: 1.3),
                          ),
                        ],
                        if (willClearNoShows && unarrivedOnline.isNotEmpty) ...[
                          if (openVehicles.isNotEmpty) const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(PhosphorIconsRegular.clockCountdown, size: 16, color: Color(0xFFB45309)),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${unarrivedOnline.length} ${state.tr("autoClearNoShowsNotice")}',
                                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF92400E)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),

              // Strict Prerequisite Gate: Daily Washer Commissions must be disbursed first
              if (needsCommissionDisbursement) ...[
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFD97706), width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(PhosphorIconsRegular.lockKey, color: Color(0xFFB45309), size: 22),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.tr('commissionDisburseRequiredTitle'),
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${state.tr("commissionDisburseRequiredDesc")} (${state.tr("remainingCommissionPool")}: ${CurrencyFormatter.format(state.undisbursedCommissionPoolTodayETB)})',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF78350F), height: 1.35),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _isSubmitting
                              ? null
                              : () async {
                                  final staffName = _cashierNameController.text.trim().isNotEmpty
                                      ? _cashierNameController.text.trim()
                                      : (widget.isManagerClosing ? 'Dawit Manager' : 'Cashier');
                                  await state.disburseAndReportDailyCommissionToAdmin(cashierName: staffName);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(state.tr('dailyCommissionDisbursedReported')),
                                        backgroundColor: AppColors.statusCompleted,
                                      ),
                                    );
                                  }
                                },
                          icon: const Icon(PhosphorIconsRegular.money, size: 17),
                          label: Text(
                            state.tr('disburseNowAndUnlockClosing'),
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD97706),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Action Buttons
              if (isAlreadyClosed) ...[
                CustomButton(
                  text: '${state.tr('dailyClosingConfirmed')} (${state.tr('shiftLocked')})',
                  icon: PhosphorIconsRegular.lock,
                  backgroundColor: Colors.grey.shade600,
                  isLoading: false,
                  onPressed: null,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _handleUnlockShift(context, state),
                    icon: const Icon(PhosphorIconsRegular.lockOpen, color: AppColors.primary, size: 18),
                    label: Text(
                      widget.isManagerClosing
                          ? state.tr('unlockAndResumeShift')
                          : ((state.pendingCashierHandover != null || state.pendingCashierAdminHandover != null)
                              ? state.tr('unlockAndResumeShift')
                              : state.tr('unlockWithManagerPin')),
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary, fontSize: 13),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ] else
                CustomButton(
                  text: needsCommissionDisbursement
                      ? state.tr('commissionDisburseRequiredTitle')
                      : state.tr('confirmDailyClosing'),
                  icon: needsCommissionDisbursement ? PhosphorIconsRegular.lock : PhosphorIconsRegular.checkCircle,
                  backgroundColor: needsCommissionDisbursement ? Colors.grey.shade500 : AppColors.cashGreen,
                  isLoading: _isSubmitting,
                  onPressed: (_isSubmitting || needsCommissionDisbursement) ? null : _handleClosingConfirm,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClosingRow(String label, String value, {bool isBold = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: isBold ? 13 : 12,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
              color: isBold ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: isBold ? 13.5 : 12,
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDigitalChannelsGrid(dynamic state) {
    // This shift's role, today only — same numbers as the closing totals.
    final shiftTotals = widget.isManagerClosing ? state.managerTodayTotals : state.cashierTodayTotals;
    final methodRevenue = shiftTotals.byMethod;
    final methodCounts = shiftTotals.countByMethod;

    final channels = [
      (label: PaymentMethod.telebirr.localizedName(state.currentLanguage), amt: methodRevenue[PaymentMethod.telebirr] ?? 0.0, cnt: methodCounts[PaymentMethod.telebirr] ?? 0, color: AppColors.telebirrBlue),
      (label: PaymentMethod.cbeBirr.localizedName(state.currentLanguage), amt: methodRevenue[PaymentMethod.cbeBirr] ?? 0.0, cnt: methodCounts[PaymentMethod.cbeBirr] ?? 0, color: AppColors.cbeBirrPurple),
      (label: PaymentMethod.bankOfAbyssinia.localizedName(state.currentLanguage), amt: methodRevenue[PaymentMethod.bankOfAbyssinia] ?? 0.0, cnt: methodCounts[PaymentMethod.bankOfAbyssinia] ?? 0, color: const Color(0xFFF59E0B)),
      (label: PaymentMethod.awashBank.localizedName(state.currentLanguage), amt: methodRevenue[PaymentMethod.awashBank] ?? 0.0, cnt: methodCounts[PaymentMethod.awashBank] ?? 0, color: const Color(0xFFEA580C)),
      (label: PaymentMethod.dashenBank.localizedName(state.currentLanguage), amt: methodRevenue[PaymentMethod.dashenBank] ?? 0.0, cnt: methodCounts[PaymentMethod.dashenBank] ?? 0, color: const Color(0xFF0284C7)),
      (label: PaymentMethod.otherBankTransfer.localizedName(state.currentLanguage), amt: methodRevenue[PaymentMethod.otherBankTransfer] ?? 0.0, cnt: methodCounts[PaymentMethod.otherBankTransfer] ?? 0, color: Colors.indigo),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: channels.map((c) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: c.amt > 0 ? c.color.withOpacity(0.08) : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: c.amt > 0 ? c.color.withOpacity(0.3) : AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                c.label,
                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: c.amt > 0 ? c.color : AppColors.textSecondary),
              ),
              const SizedBox(height: 2),
              Text(
                '${CurrencyFormatter.formatShort(c.amt)} (${c.cnt})',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: c.amt > 0 ? AppColors.textPrimary : AppColors.textMuted,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Future<void> _handleClosingConfirm() async {
    final state = AppStateProvider.read(context);
    if (state.requiresDailyCommissionDisbursementBeforeClosing) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.tr('commissionDisburseRequiredDesc')),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final staffName = _cashierNameController.text.trim().isNotEmpty
        ? _cashierNameController.text.trim()
        : (widget.isManagerClosing ? 'Dawit Manager' : 'Cashier On Duty');

    setState(() => _isSubmitting = true);

    try {
      String targetRecipient = 'Operational Manager';
      if (widget.isManagerClosing) {
        targetRecipient = 'Admin / Owner';
      } else if (_handoverMethod == 'admin_otp') {
        targetRecipient = 'Admin / Owner';
      } else if (_handoverMethod == 'bank_deposit') {
        targetRecipient = 'Bank Deposit';
      }

      final closing = await state.confirmDailyClosing(
        cashierName: staffName,
        notes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
        shiftType: widget.isManagerClosing ? 'night' : 'day',
        closedByRole: widget.isManagerClosing ? 'manager' : 'cashier',
        handoverTo: targetRecipient,
        handoverMethod: widget.isManagerClosing ? 'admin_otp' : _handoverMethod,
        bankAccountKey: _selectedAccountKey,
        bankReferenceSlip: _bankSlipController.text.trim().isNotEmpty ? _bankSlipController.text.trim() : null,
      );

      if (mounted) {
        final parentContext = Navigator.of(context).context;
        Navigator.pop(context);
        if (state.closingCloudSyncError != null && parentContext.mounted) {
          ScaffoldMessenger.of(parentContext).showSnackBar(
            SnackBar(
              content: Text(
                resolveClosingSyncWarningMessage(state, state.closingCloudSyncError!),
              ),
              backgroundColor: const Color(0xFFD97706),
              duration: const Duration(seconds: 7),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        if (closing.handoverOtp != null && closing.handoverOtp!.isNotEmpty && parentContext.mounted) {
          _showOtpReceiptDialog(parentContext, closing, state);
        } else if (state.closingCloudSyncError == null && parentContext.mounted) {
          ScaffoldMessenger.of(parentContext).showSnackBar(
            SnackBar(
              content: Text(state.tr('bankDepositRecorded')),
              backgroundColor: AppColors.statusReady,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error confirming closing: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Future<void> _handleUnlockShift(BuildContext context, dynamic state) async {
    final isPending = widget.isManagerClosing
        ? true
        : (state.pendingCashierHandover != null || state.pendingCashierAdminHandover != null);
    if (isPending) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(PhosphorIconsRegular.lockOpen, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  state.tr('confirmUnlockShiftTitle'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          content: Text(
            state.tr('confirmUnlockShiftDesc'),
            style: const TextStyle(fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(state.tr('cancel'), style: const TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(state.tr('confirmUnlockAction')),
            ),
          ],
        ),
      );

      if (confirm == true) {
        if (widget.isManagerClosing) {
          await state.unlockNightShiftClosing();
        } else {
          await state.unlockDayShiftClosing();
        }
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.tr('shiftUnlockedSuccess')),
              backgroundColor: AppColors.statusReady,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } else {
      final unlocked = await _showUnlockShiftPinDialog(context, state);
      if (unlocked == true && context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.tr('shiftUnlockedSuccess')),
            backgroundColor: AppColors.statusReady,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<bool> _showUnlockShiftPinDialog(BuildContext context, dynamic state) async {
    String? errorMessage;
    bool isVerifying = false;

    // The PIN box's controller lives in _PinControllerHost, which disposes it only
    // after the dialog is fully gone (disposing it here crashed during the close animation).
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => _PinControllerHost(builder: (pinController) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: [
                const Icon(PhosphorIconsRegular.shieldCheck, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    state.tr('enterManagerOrAdminPin'),
                    style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.tr('managerOrAdminPinRequired'),
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: pinController,
                  obscureText: true,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: InputDecoration(
                    labelText: 'PIN',
                    errorText: errorMessage,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    prefixIcon: const Icon(PhosphorIconsRegular.password),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(state.tr('cancel'), style: const TextStyle(color: AppColors.textSecondary)),
              ),
              ElevatedButton(
                onPressed: isVerifying
                    ? null
                    : () async {
                        final pin = pinController.text.trim();
                        if (pin.isEmpty) return;
                        setDialogState(() {
                          isVerifying = true;
                          errorMessage = null;
                        });

                        // Check the supervisor PIN without signing the desk out of its own session.
                        final isMgr = await state.verifyPinWithoutSignIn(UserRole.manager, pin);
                        final isAdmin = isMgr ? false : await state.verifyPinWithoutSignIn(UserRole.admin, pin);

                        if (isMgr || isAdmin) {
                          if (widget.isManagerClosing) {
                            await state.unlockNightShiftClosing();
                          } else {
                            await state.unlockDayShiftClosing();
                          }
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        } else {
                          setDialogState(() {
                            isVerifying = false;
                            errorMessage = state.tr('invalidManagerOrAdminPin');
                          });
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: isVerifying
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(state.tr('unlock')),
              ),
            ],
          );
        },
      )),
    );

    return result ?? false;
  }

  void _showOtpReceiptDialog(BuildContext context, DailyFinancialClosing closing, dynamic state) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width: 420,
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(PhosphorIconsRegular.password, color: AppColors.primary, size: 30),
              ),
              const SizedBox(height: 14),
              Text(
                state.tr('transferOtpCode'),
                style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                widget.isManagerClosing || _handoverMethod == 'admin_otp'
                    ? 'Give this 4-digit OTP code to Admin for closing verification (${CurrencyFormatter.format(closing.handoverCashAmount)}).'
                    : 'Give this 4-digit OTP code to Operational Manager for closing verification (${CurrencyFormatter.format(closing.handoverCashAmount)}).',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 1.5),
                ),
                child: Text(
                  closing.handoverOtp ?? '',
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 10,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Physical Handover Cash:', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                    Text(
                      CurrencyFormatter.format(closing.handoverCashAmount),
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: AppColors.cashGreen),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: 'Done',
                icon: PhosphorIconsFill.checkCircle,
                backgroundColor: AppColors.primary,
                isLoading: false,
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Owns a TextEditingController for a dialog and disposes it only when the dialog's
/// widget is removed for good (after the close animation), never while it still draws.
class _PinControllerHost extends StatefulWidget {
  final Widget Function(TextEditingController controller) builder;
  const _PinControllerHost({required this.builder});

  @override
  State<_PinControllerHost> createState() => _PinControllerHostState();
}

class _PinControllerHostState extends State<_PinControllerHost> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_controller);
}
