import 'package:flutter/material.dart';
import 'package:bishe_car_wash/features/cashier/presentation/widgets/retail_desk_card_widgets.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/auto_care_assets.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/closing_sync_warning_banner.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import '../../../admin/domain/models/daily_financial_closing.dart';
import '../../../auth_roles/domain/models/user_role.dart';
import '../../domain/models/digital_payment_entry.dart';
import 'package:bishe_car_wash/core/widgets/tip_sheet_helpers.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import '../../../../core/utils/date_formatter.dart';
import 'package:bishe_car_wash/features/admin/domain/models/account_transfer.dart';
import 'package:bishe_car_wash/features/admin/domain/models/held_cash.dart';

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
  /// Why digital payments are not all confirmed (optional; kept on the closing for the Admin).
  final _digitalReasonController = TextEditingController();
  /// Cash counted in the drawer at closing, and why it differs from the expected cash.
  final _countedController = TextEditingController();
  final _varianceReasonController = TextEditingController();
  /// Bring the cash kept after an earlier closing back into this closing.
  bool _includeHeld = false;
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
    // Read the day's cars and money again from the server before anything is counted.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppStateProvider.read(context).refreshBeforeClosing();
    });
    // Manager: his account money of the month (for "not yet sent").
    if (widget.isManagerClosing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) AppStateProvider.read(context).loadMonthMoney();
      });
    }
  }

  @override
  void dispose() {
    _cashierNameController.dispose();
    _notesController.dispose();
    _bankSlipController.dispose();
    _digitalReasonController.dispose();
    _countedController.dispose();
    _varianceReasonController.dispose();
    super.dispose();
  }

  /// One titled block of the closing.
  Widget _section(String title, IconData icon, List<Widget> children, {Key? key}) {
    return Container(
      key: key,
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(title,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final c in children)
            Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: c),
        ],
      ),
    );
  }

  /// "Cars   12   •   6,000 ETB".
  Widget _salesRow(String label, int count, double amount) =>
      _buildClosingRow('$label ($count)', CurrencyFormatter.format(amount));

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final gross = widget.isManagerClosing ? state.managerTodayRevenueETB : state.cashierTodayRevenueETB;
    final cash = widget.isManagerClosing ? state.managerTodayCashETB : state.cashierTodayCashETB;
    final digital = widget.isManagerClosing ? state.managerTodayDigitalETB : state.cashierTodayDigitalETB;
    // Same service as every screen; this shift's own cash only.
    final shift = widget.isManagerClosing ? state.managerTodayTotals : state.cashierTodayTotals;
    // Washers' commission without tips (tips have their own lines), as the saved closing.
    final comm = shift.commissionPool;
    final deposited = shift.bankDeposits;
    final petty = shift.pettyCash;
    final remainingCash = widget.isManagerClosing ? state.managerCustodyCashETB : state.cashierDrawerBalanceETB;
    final isAlreadyClosed = widget.isManagerClosing ? state.isTodayNightShiftClosed : state.isTodayDayShiftClosed;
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

              // Date of the shift (Ethiopian / Gregorian, as chosen in the app).
              Text(
                '${DateFormatter.formatDate(DateTime.now())} • ${_cashierNameController.text}',
                key: const ValueKey('closing_date_line'),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),

              // 1. Sales of this shift (this desk's own collections).
              _section(
                state.tr('closingSalesTitle'),
                PhosphorIconsRegular.receipt,
                [
                  _salesRow(state.tr('closingSalesCars'), shift.carsWashed, shift.carWashRevenue),
                  _salesRow(state.tr('closingSalesCarpets'), shift.carpetsCleaned, shift.carpetRevenue),
                  _salesRow(state.tr('closingSalesShowers'), shift.showerUsers, shift.showerRevenue),
                  _salesRow(state.tr('closingSalesShop'), shift.retailItems, shift.retailRevenue),
                  const Divider(height: 14, color: AppColors.cardBorder),
                  // Sales only: the washers' tips are shown on their own line below.
                  _buildClosingRow(state.tr('closingSalesTotal'), CurrencyFormatter.format(gross - (shift.tips)),
                      isBold: true, valueColor: AppColors.primary),
                  if ((shift.tips) > 0)
                    _buildClosingRow(state.tr('closingTipsReceived'), CurrencyFormatter.format(shift.tips),
                        valueColor: const Color(0xFFFCD34D)),
                ],
                key: const ValueKey('closing_sales'),
              ),
              const SizedBox(height: 12),

              // 2. Where the money went: cash, Manager's account, Brighten's account.
              Builder(builder: (_) {
                final check = state.digitalCheckForDesk(manager: widget.isManagerClosing);
                final byAccount = check.amountByAccount;
                final toManager = byAccount['manager'] ?? 0.0;
                final toBrighten = byAccount['brighten'] ?? 0.0;
                final other = byAccount.entries
                    .where((e) => e.key != 'manager' && e.key != 'brighten')
                    .fold<double>(0, (s, e) => s + e.value);
                return _section(
                  state.tr('closingMoneyWhereTitle'),
                  PhosphorIconsRegular.wallet,
                  [
                    _buildClosingRow(state.tr('closingMoneyCash'), CurrencyFormatter.format(cash), valueColor: AppColors.cashGreen),
                    _buildClosingRow(state.tr('tipFromManagerAccount'), CurrencyFormatter.format(toManager), valueColor: AppColors.telebirrBlue),
                    _buildClosingRow(state.tr('tipFromBrightenAccount'), CurrencyFormatter.format(toBrighten), valueColor: AppColors.telebirrBlue),
                    if (other > 0)
                      _buildClosingRow(state.tr('closingMoneyNoAccount'), CurrencyFormatter.format(other), valueColor: Colors.orangeAccent),
                    // Credit cars settled on account: sales, but no money yet (institutions pay later).
                    if (shift.creditCars > 0)
                      _buildClosingRow('${state.tr('closingCreditOnAccount')} (${shift.creditCars})',
                          CurrencyFormatter.format(shift.creditSales),
                          valueColor: const Color(0xFF5EEAD4)),
                    const Divider(height: 14, color: AppColors.cardBorder),
                    _buildClosingRow(state.tr('closingMoneyTotal'), CurrencyFormatter.format(cash + digital + shift.creditSales),
                        isBold: true, valueColor: AppColors.primary),
                  ],
                  key: const ValueKey('closing_money_where'),
                );
              }),
              const SizedBox(height: 12),

              // 3. Digital payments check (every digital payment confirmed by the account owner).
              _buildDigitalCheck(state, state.digitalCheckForDesk(manager: widget.isManagerClosing), isAlreadyClosed),
              const SizedBox(height: 12),

              // 4. Cash drawer check: expected vs counted, over/short with a reason.
              Builder(builder: (_) {
                // The float this desk started with (kept at its last closing) and the full float.
                final floatAmount = (state.floatStartFor(widget.isManagerClosing ? 'manager' : 'cashier'));
                const floatTarget = AppStateNotifier.floatTargetETB;
                final heldOpen = (state.openHeldCashFor(widget.isManagerClosing ? 'manager' : 'cashier') as List).cast<HeldCash>();
                final heldTotal = heldOpen.fold<double>(0, (a, h) => a + h.amount);
                final expected = remainingCash + floatAmount + (_includeHeld ? heldTotal : 0.0);
                final counted = double.tryParse(_countedController.text.trim());
                final diff = counted == null ? null : counted - expected;
                final handover = counted == null ? null : (counted - (counted < floatTarget ? counted : floatTarget));
                final diffColor = diff == null || diff.abs() < 0.5
                    ? AppColors.statusCompleted
                    : (diff > 0 ? Colors.orangeAccent : Colors.redAccent);
                return _section(
                  state.tr('closingCashCheckTitle'),
                  PhosphorIconsRegular.money,
                  [
                    _buildClosingRow(state.tr('closingOpeningFloat'), CurrencyFormatter.format(floatAmount),
                        valueColor: floatAmount < floatTarget - 0.5 ? Colors.orangeAccent : null),
                    if (widget.isManagerClosing)
                      _buildClosingRow(state.tr('closingCarriedFromDay'), '+ ${CurrencyFormatter.format(state.managerCarriedCashETB)}',
                          valueColor: Colors.indigoAccent),
                    _buildClosingRow(state.tr('closingCashCollected'), '+ ${CurrencyFormatter.format(shift.cash)}',
                        valueColor: AppColors.cashGreen),
                    _buildClosingRow(state.tr('closingLessPetty'), '- ${CurrencyFormatter.format(petty)}', valueColor: Colors.deepOrange),
                    if ((shift.tipsPaidOut) > 0)
                      _buildClosingRow(state.tr('closingLessTipsPaid'), '- ${CurrencyFormatter.format(shift.tipsPaidOut)}',
                          valueColor: Colors.deepOrange),
                    _buildClosingRow(state.tr('closingLessDeposits'), '- ${CurrencyFormatter.format(deposited)}', valueColor: Colors.deepOrange),
                    if (heldTotal > 0 && !isAlreadyClosed)
                      CheckboxListTile(
                        key: const ValueKey('closing_include_held'),
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: Colors.orangeAccent,
                        value: _includeHeld,
                        onChanged: (v) => setState(() => _includeHeld = v ?? false),
                        title: Text('${state.tr('closingIncludeHeld')}: + ${CurrencyFormatter.format(heldTotal)}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.orangeAccent)),
                      ),
                    const Divider(height: 14, color: AppColors.cardBorder),
                    _buildClosingRow(state.tr('closingExpectedCash'), CurrencyFormatter.format(expected),
                        isBold: true, valueColor: AppColors.primary),
                    const SizedBox(height: 8),
                    if (!isAlreadyClosed) ...[
                      TextField(
                        key: const ValueKey('closing_counted_cash'),
                        controller: _countedController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                        decoration: InputDecoration(
                          labelText: state.tr('closingCountedCash'),
                          labelStyle: const TextStyle(color: Colors.white70, fontSize: 12),
                          prefixText: 'ETB  ',
                          prefixStyle: const TextStyle(color: Colors.white70),
                          isDense: true,
                          filled: true,
                          fillColor: const Color(0xFF0F172A),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: AppColors.cardBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: AppColors.primary),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (diff != null) ...[
                        _buildClosingRow(
                          diff.abs() < 0.5
                              ? state.tr('closingCashMatches')
                              : (diff > 0 ? state.tr('closingCashOver') : state.tr('closingCashShort')),
                          diff.abs() < 0.5 ? '✓' : '${diff > 0 ? '+' : '-'} ${CurrencyFormatter.format(diff.abs())}',
                          isBold: true,
                          valueColor: diffColor,
                        ),
                        if (diff.abs() >= 0.5) ...[
                          const SizedBox(height: 6),
                          TextField(
                            key: const ValueKey('closing_variance_reason'),
                            controller: _varianceReasonController,
                            style: const TextStyle(color: Colors.white, fontSize: 12.5),
                            decoration: InputDecoration(
                              labelText: state.tr('closingVarianceReason'),
                              labelStyle: const TextStyle(color: Colors.white70, fontSize: 12),
                              isDense: true,
                              filled: true,
                              fillColor: const Color(0xFF0F172A),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: diffColor),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                        _buildClosingRow(state.tr('closingFloatKept'),
                            CurrencyFormatter.format(counted! < floatTarget ? counted : floatTarget)),
                        if (counted! < floatTarget - 0.5)
                          Text(state.tr('floatShortTomorrow').replaceAll('{amount}', CurrencyFormatter.format(counted!)),
                              key: const ValueKey('closing_float_short'),
                              style: const TextStyle(fontSize: 10.5, color: Colors.orangeAccent)),
                        _buildClosingRow(state.tr('closingToHandOver'), CurrencyFormatter.format(handover ?? 0),
                            isBold: true, valueColor: AppColors.cashGreen),
                      ],
                    ],
                  ],
                  key: const ValueKey('closing_cash_check'),
                );
              }),
              const SizedBox(height: 12),

              // 5. Tips and washers: one line each (details are in Petty cash and the washer pool).
              Builder(builder: (_) {
                final desk = widget.isManagerClosing ? 'manager' : 'cashier';
                final unpaid = (state.unpaidTipsByWasher(desk) as Map).cast<String, double>();
                final unpaidTotal = unpaid.values.fold<double>(0, (a, b) => a + b);
                // This shift's tips vs older tips still without a signed sheet.
                final todayUnpaid = (state.unpaidTipsByWasher(desk, onlyToday: true) as Map)
                    .cast<String, double>()
                    .values
                    .fold<double>(0, (a, b) => a + b);
                final olderUnpaid = unpaidTotal - todayUnpaid;
                return _section(
                  state.tr('closingWashersTitle'),
                  PhosphorIconsRegular.usersThree,
                  [
                    _buildClosingRow(
                      widget.isManagerClosing ? state.tr('closingNightWasherPay') : state.tr('closingDayWasherPay'),
                      CurrencyFormatter.format(comm),
                      valueColor: AppColors.oromiaGold,
                    ),
                    if (unpaid.isNotEmpty) ...[
                      _buildClosingRow(state.tr('closingTipsThisShift'), CurrencyFormatter.format(todayUnpaid),
                          valueColor: const Color(0xFFFCD34D)),
                      if (olderUnpaid > 0.5)
                        _buildClosingRow(state.tr('closingTipsEarlierUnpaid'), CurrencyFormatter.format(olderUnpaid),
                            valueColor: Colors.orangeAccent),
                      _buildClosingRow(
                        '${state.tr('closingTipsToPayTitle')} (${unpaid.length})',
                        CurrencyFormatter.format(unpaidTotal),
                        isBold: true,
                        valueColor: const Color(0xFFFCD34D),
                      ),
                      Text(state.tr('closingTipsSheetSub'), style: const TextStyle(fontSize: 10.5, color: Colors.white70)),
                      const SizedBox(height: 6),
                      // Print the sheet, then upload the signed photo and pay (same as the Money tab).
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          OutlinedButton.icon(
                            key: const ValueKey('closing_tips_print'),
                            onPressed: () => TipSheetHelpers.printTipsPayroll(state, desk),
                            icon: const Icon(PhosphorIconsRegular.printer, size: 15, color: Colors.white),
                            label: Text(state.tr('tipSheetPrint'), style: const TextStyle(color: Colors.white, fontSize: 12)),
                            style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.cardBorder)),
                          ),
                          FilledButton.icon(
                            key: const ValueKey('closing_tips_mark_paid'),
                            onPressed: () async {
                              await TipSheetHelpers.showMarkTipsPaidDialog(context, state, desk);
                              if (mounted) setState(() {});
                            },
                            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFCD34D), foregroundColor: Colors.black),
                            icon: const Icon(PhosphorIconsRegular.camera, size: 15),
                            label: Text(state.tr('tipSheetMarkPaidButton'),
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                          ),
                        ],
                      ),
                    ],
                  ],
                  key: const ValueKey('closing_tips_to_pay'),
                );
              }),

              // 5b. Retail items the desk took from the Storekeeper: confirm the list with his code.
              const RetailCardConfirmSection(),

              // 6. Manager only: money in his own account not yet sent on.
              if (widget.isManagerClosing) ...[
                const SizedBox(height: 12),
                Builder(builder: (_) {
                  final notSent = (state.monthAccountSummary).managerNotSent;
                  return _section(
                    state.tr('acctManagerAccountTitle'),
                    PhosphorIconsRegular.bank,
                    [
                      _buildClosingRow(state.tr('acctNotYetSent'), CurrencyFormatter.format(notSent),
                          isBold: true, valueColor: notSent > 0 ? Colors.orangeAccent : AppColors.statusCompleted),
                      if (notSent > 0)
                        Text(state.tr('closingSendAccountReminder'),
                            style: const TextStyle(fontSize: 10.5, color: Colors.white70)),
                    ],
                    key: const ValueKey('closing_manager_account'),
                  );
                }),
              ],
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
                const SizedBox(height: 8),
                // Keep the cash with me and settle it later (deposit with a photo, or next closing).
                InkWell(
                  key: const ValueKey('handover_keep_with_me'),
                  onTap: () => setState(() => _handoverMethod = 'keep_with_me'),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: _handoverMethod == 'keep_with_me' ? Colors.orangeAccent.withValues(alpha: 0.15) : const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _handoverMethod == 'keep_with_me' ? Colors.orangeAccent : AppColors.cardBorder,
                        width: _handoverMethod == 'keep_with_me' ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _handoverMethod == 'keep_with_me' ? PhosphorIconsFill.radioButton : PhosphorIconsRegular.circle,
                          color: _handoverMethod == 'keep_with_me' ? Colors.orangeAccent : AppColors.textMuted,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                state.tr('keepWithMeOption'),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: _handoverMethod == 'keep_with_me' ? Colors.orangeAccent : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                state.tr('keepWithMeSub'),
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

              // Washer commission is recorded automatically at each payment (no disburse step).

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
                  text: state.tr('confirmDailyClosing'),
                  icon: PhosphorIconsRegular.checkCircle,
                  backgroundColor: AppColors.cashGreen,
                  isLoading: _isSubmitting,
                  onPressed: _isSubmitting ? null : _handleClosingConfirm,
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

  String _accountName(dynamic state, String id) {
    if (id == DigitalPaymentEntry.noAccount) return state.tr('payGuardNoAccountTicked') as String;
    final phone = state.payGuardPhoneById(id);
    return phone != null ? phone.displayName as String : id;
  }

  Widget _buildDigitalCheck(dynamic state, DigitalCheckSummary check, bool isAlreadyClosed) {
    final mismatch = check.hasMismatch;
    final color = mismatch ? const Color(0xFFF59E0B) : AppColors.cashGreen;
    final accounts = check.amountByAccount.keys.toList()..sort();
    return Container(
      key: const ValueKey('closing_digital_check'),
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(mismatch ? PhosphorIconsRegular.warning : PhosphorIconsRegular.sealCheck, color: color, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  state.tr('dcTitle'),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
              ),
              Text(
                CurrencyFormatter.format(check.recordedDigital),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final id in accounts)
            _buildClosingRow(
              '  • ${_accountName(state, id)} (${check.countByAccount[id] ?? 0})',
              CurrencyFormatter.format(check.amountByAccount[id] ?? 0),
            ),
          const Divider(height: 14),
          _buildClosingRow(
            '${state.tr('dcConfirmed')} (${check.confirmedCount})',
            CurrencyFormatter.format(check.confirmedAmount),
            valueColor: AppColors.cashGreen,
          ),
          if (check.pendingCount > 0)
            _buildClosingRow(
              '${state.tr('dcWaiting')} (${check.pendingCount})',
              CurrencyFormatter.format(check.pendingAmount),
              valueColor: const Color(0xFFF59E0B),
            ),
          if (check.notReceivedCount > 0)
            _buildClosingRow(
              '${state.tr('dcNotReceived')} (${check.notReceivedCount})',
              CurrencyFormatter.format(check.notReceivedAmount),
              valueColor: Colors.redAccent,
            ),
          if (check.withoutAccountAmount > 0)
            _buildClosingRow(
              state.tr('dcNoAccount'),
              CurrencyFormatter.format(check.withoutAccountAmount),
              valueColor: const Color(0xFFF59E0B),
            ),
          const SizedBox(height: 8),
          Text(
            state.tr(mismatch ? 'dcMismatchWarn' : 'dcBalanced'),
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: color, height: 1.35),
          ),
          if (mismatch && !isAlreadyClosed) ...[
            const SizedBox(height: 8),
            CustomTextField(
              key: const ValueKey('closing_digital_reason'),
              controller: _digitalReasonController,
              label: state.tr('dcReasonLabel'),
              hint: state.tr('dcReasonHint'),
              prefixIcon: PhosphorIconsRegular.notePencil,
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _handleClosingConfirm() async {
    final state = AppStateProvider.read(context);

    // Retail items taken from the Storekeeper must be confirmed (with his code) first.
    if (state.retailCardNeedsConfirm == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.tr('rdConfirmFirst')), backgroundColor: Colors.redAccent),
      );
      return;
    }

    // Once more just before saving: the closing must hold the server's numbers.
    await state.refreshBeforeClosing();
    if (!mounted) return;

    final staffName = _cashierNameController.text.trim().isNotEmpty
        ? _cashierNameController.text.trim()
        : (widget.isManagerClosing ? 'Dawit Manager' : 'Cashier On Duty');

    // Cash count is required; any difference needs a reason.
    final counted = double.tryParse(_countedController.text.trim());
    if (counted == null || counted < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.tr('closingCountedRequired')), backgroundColor: Colors.redAccent),
      );
      return;
    }
    final floatAmount = (state.floatStartFor(widget.isManagerClosing ? 'manager' : 'cashier'));
    final heldBack = _includeHeld
        ? (state.openHeldCashFor(widget.isManagerClosing ? 'manager' : 'cashier') as List)
            .cast<HeldCash>()
            .fold<double>(0, (a, h) => a + h.amount)
        : 0.0;
    final expected = (widget.isManagerClosing ? state.managerCustodyCashETB : state.cashierDrawerBalanceETB) + floatAmount + heldBack;
    if ((counted - expected).abs() >= 0.5 && _varianceReasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.tr('closingVarianceReasonRequired')), backgroundColor: Colors.redAccent),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      String targetRecipient = 'Operational Manager';
      if (widget.isManagerClosing) {
        targetRecipient = 'Admin / Owner';
      } else if (_handoverMethod == 'admin_otp') {
        targetRecipient = 'Admin / Owner';
      } else if (_handoverMethod == 'bank_deposit') {
        targetRecipient = 'Bank Deposit';
      } else if (_handoverMethod == 'keep_with_me') {
        targetRecipient = 'Kept by Cashier';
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
        digitalCheckReason: _digitalReasonController.text.trim().isNotEmpty ? _digitalReasonController.text.trim() : null,
        countedCash: counted,
        varianceReason: _varianceReasonController.text.trim(),
        includeHeldCash: _includeHeld,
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
              content: Text(state.tr(_handoverMethod == 'keep_with_me' ? 'heldCashRecorded' : 'bankDepositRecorded')),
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
            content: Text('${AppStateProvider.read(context).tr('closingSaveError')}: ${e is StateError ? e.message : e}'),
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
                  color: AppColors.primary.withValues(alpha: 0.1),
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
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1.5),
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
                    Text(AppStateProvider.read(context).tr('physicalHandoverCash'), style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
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
