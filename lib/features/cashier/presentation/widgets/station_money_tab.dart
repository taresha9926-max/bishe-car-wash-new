import 'package:flutter/material.dart';
import '../../../../core/widgets/motion.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/services/financial_totals_service.dart';
import '../../../admin/domain/models/daily_financial_closing.dart';
import '../../../booking_service/domain/models/payment_info.dart';
import '../../../booking_service/presentation/screens/financial_reports_view.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import '../screens/bank_deposit_dialog.dart';
import '../screens/daily_closing_dialog.dart';
import '../screens/petty_cash_dialog.dart';
import 'missed_car_widgets.dart';
import 'digital_payments_confirm_card.dart';
import 'desk_money_table.dart';
import 'payment_method_fix_dialog.dart';
import '../../../../core/widgets/petty_cash_list_card.dart';
import '../../../../core/utils/station_time.dart';
import '../../domain/models/desk_money_row.dart';
import 'package:bishe_car_wash/core/widgets/account_money_cards.dart';
import 'package:bishe_car_wash/core/widgets/desk_float_card.dart';
import 'package:bishe_car_wash/core/widgets/held_cash_card.dart';

/// Shared Station Money & Shift Closing workbench used by both Cashier
/// (day shift closing, no custody carry) and Operational Manager
/// (night shift closing, day custody carry, minus Cashier-only Public Shower).
class StationMoneyTab extends StatefulWidget {
  final bool isManager;
  final bool isMobile;
  final VoidCallback onSwitchToTeamTab;

  const StationMoneyTab({
    super.key,
    required this.isManager,
    required this.isMobile,
    required this.onSwitchToTeamTab,
  });

  @override
  State<StationMoneyTab> createState() => _StationMoneyTabState();
}

class _StationMoneyTabState extends State<StationMoneyTab> {
  bool _isDigitalBreakdownExpanded = false;
  bool _isCashListExpanded = false;
  bool _isCashierCashExpanded = false;
  bool _isCashierDigitalExpanded = false;
  bool _showShiftReports = false;

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final cashierDrawerCash = state.cashierDrawerBalanceETB;
    final managerCustodyCash = state.managerCustodyCashETB;
    final activeDrawerCash = widget.isManager
        ? managerCustodyCash
        : cashierDrawerCash;
    final pendingCashierOtp = state.pendingCashierHandover ?? state.pendingCashierAdminHandover;
    final pendingNightOtp = state.pendingAdminNightHandover;
    final latestDayClosing = state.latestDayClosing;
    final isDayClosed = state.isTodayDayShiftClosed;
    final isNightClosed = state.isTodayNightShiftClosed;
    final isClosed = widget.isManager ? isNightClosed : isDayClosed;
    final activePendingOtp = widget.isManager ? pendingNightOtp : pendingCashierOtp;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Ambiguity-free Physical Cash in Drawer Focus Card
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(widget.isMobile ? 14 : 18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      state.tr('physicalCashInDrawer'),
                      style: const TextStyle(color: Color(0xFFFCD34D), fontSize: 12, fontWeight: FontWeight.w800),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      state.tr('filterToday'),
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                CurrencyFormatter.format(activeDrawerCash),
                style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900),
              ),
              if (widget.isManager) ...[
                if (isClosed || pendingNightOtp != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: pendingNightOtp != null
                          ? const Color(0xFFD97706).withValues(alpha: 0.25)
                          : Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: pendingNightOtp != null
                          ? Border.all(color: const Color(0xFFD97706), width: 1)
                          : null,
                    ),
                    child: Text(
                      pendingNightOtp != null
                          ? state.tr('pendingAdminReceipt')
                          : state.tr('drawerEmptyHandedOver'),
                      style: TextStyle(
                        color: pendingNightOtp != null ? const Color(0xFFFCD34D) : const Color(0xFFCBD5E1),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ] else if (managerCustodyCash <= 0.01) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: pendingCashierOtp != null
                          ? const Color(0xFFD97706).withValues(alpha: 0.25)
                          : Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: pendingCashierOtp != null
                          ? Border.all(color: const Color(0xFFD97706), width: 1)
                          : null,
                    ),
                    child: Text(
                      pendingCashierOtp != null
                          ? state.tr('pendingCashierHandoverOtp')
                          : (!isDayClosed
                              ? state.tr('cashWithDayCashier')
                              : state.tr('drawerEmptyHandedOver')),
                      style: TextStyle(
                        color: pendingCashierOtp != null ? const Color(0xFFFCD34D) : const Color(0xFFCBD5E1),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ] else if (isDayClosed || pendingCashierOtp != null) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: pendingCashierOtp != null
                        ? const Color(0xFFD97706).withValues(alpha: 0.25)
                        : Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: pendingCashierOtp != null
                        ? Border.all(color: const Color(0xFFD97706), width: 1)
                        : null,
                  ),
                  child: Text(
                    pendingCashierOtp != null
                        ? state.tr('pendingCashierHandoverOtp')
                        : state.tr('drawerEmptyHandedOver'),
                    style: TextStyle(
                      color: pendingCashierOtp != null ? const Color(0xFFFCD34D) : const Color(0xFFCBD5E1),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 1a. The desk's float (emergency cash): start of today, in the drawer now.
        DeskFloatCard(state: state, desk: widget.isManager ? 'manager' : 'cashier'),
        const SizedBox(height: 12),

        // 1b. Manager: digital payments to check by hand (money sent to his account, and what he collected)
        if (widget.isManager) ...[
          DigitalPaymentsConfirmCard(forAdmin: false, isMobile: widget.isMobile),
          const SizedBox(height: 12),
        ],

        // 2. Station Today KPI Strip
        _buildShiftSummaryBanner(state, widget.isMobile),
        const SizedBox(height: 12),

        // 3. Closing & Financial Actions (Bank Deposit, Petty Cash, Prerequisite-Gated Shift Closing) + Digital Breakdown
        _buildFinancialActionDesk(
          context,
          state,
          widget.isMobile,
          activePendingOtp,
          latestDayClosing,
          isClosed,
        ),
        const SizedBox(height: 14),

        // 3b. Manager: the day cashier's own collections today, kept apart from his.
        if (widget.isManager) ...[
          _buildCashierCollectionsForManager(state),
          const SizedBox(height: 14),
          // Petty cash paid today by the Cashier and by himself, with who paid each.
          PettyCashListCard(inPeriod: (m) => StationTime.isToday(m)),
          const SizedBox(height: 14),
          // His own account: money customers paid into it and what he sent on.
          ManagerAccountCard(state: state),
          const SizedBox(height: 14),
        ] else ...[
          // Cashier: only her own petty cash today.
          PettyCashListCard(inPeriod: (m) => StationTime.isToday(m), onlyRole: 'cashier'),
          const SizedBox(height: 14),
          // Cash she kept after closing, until deposited (photo) or brought to a closing.
          HeldCashCard(state: state, deskRole: 'cashier'),
        ],

        // 4. Missed cars: washed and paid but never registered (Admin approves)
        const MissedCarsDeskCard(),
        const SizedBox(height: 14),

        // 5. Shift Closing Logs & Bank Deposits (Admin net profit / salary hidden for floor staff)
        Container(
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
            children: [
              Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  onTap: () => setState(() => _showShiftReports = !_showShiftReports),
                  leading: const Icon(PhosphorIconsRegular.fileText, color: AppColors.primary),
                  title: Text(
                    state.tr('dailyFinancialReportsTab'),
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                  ),
                  trailing: Icon(
                    _showShiftReports ? PhosphorIconsRegular.caretUp : PhosphorIconsRegular.caretDown,
                  ),
                ),
              ),
              if (_showShiftReports)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: FinancialReportsView(
                    isEmbedded: true,
                    isCashierMode: true,
                    scope: widget.isManager ? MoneyScope.manager : MoneyScope.cashier,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShiftSummaryBanner(dynamic state, bool isMobile) {
    final commissionTitle = state.tr('commissionShort');
    final commissionSub = '${(state.teamCommissionRate * 100).toInt()}% (${state.presentWashersCount} ${state.tr("dutyWorkers")})';
    // This desk's own money today (the Admin and Accountant see the station totals by desk).
    final FinancialTotals desk =
        (widget.isManager ? state.managerTodayTotals : state.cashierTodayTotals) as FinancialTotals;
    final revenueSub = state.isCarpetDivisionActive
        ? '${desk.carpetsCleaned} ${state.tr("myCarpetCleanings")}'
        : '${desk.carsWashed} ${state.tr("carsWashed")}';

    final cols = [
      // Revenue and commission as on the Admin / Accountant screens: tips belong to the washers.
      _buildKPIColumn(state.tr('todayRevenue'), desk.grossRevenue - desk.tips, revenueSub, AppColors.liquidCyanNeon, isMobile),
      _buildKPIColumn(state.tr('digitalPay'), desk.digital, state.tr('digitalPayments'), const Color(0xFF38BDF8), isMobile),
      _buildKPIColumn(state.tr('cashCollected'), desk.cash, state.tr('atFrontDesk'), const Color(0xFF34D399), isMobile),
      _buildKPIColumn(commissionTitle, desk.commissionPool, commissionSub, const Color(0xFFFCD34D), isMobile),
    ];

    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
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
      child: isMobile
          ? Column(
              children: [
                Row(children: [Expanded(child: cols[0]), const SizedBox(width: 8), Expanded(child: cols[1])]),
                const Divider(height: 16, color: AppColors.cardBorder),
                Row(children: [Expanded(child: cols[2]), const SizedBox(width: 8), Expanded(child: cols[3])]),
              ],
            )
          : Row(
              children: [
                Expanded(child: cols[0]),
                Container(width: 1, height: 36, color: AppColors.cardBorder),
                Expanded(child: cols[1]),
                Container(width: 1, height: 36, color: AppColors.cardBorder),
                Expanded(child: cols[2]),
                Container(width: 1, height: 36, color: AppColors.cardBorder),
                Expanded(child: cols[3]),
              ],
            ),
    );
  }

  Widget _buildKPIColumn(String title, double value, String sub, Color color, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: isMobile ? 12 : 12.5, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: CountUpText(
            value: value,
            format: CurrencyFormatter.formatShort,
            style: TextStyle(fontSize: isMobile ? 17 : 19, fontWeight: FontWeight.w900, color: color),
          ),
        ),
        const SizedBox(height: 1),
        Text(
          sub,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: isMobile ? 11 : 11.5, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Future<void> _onClosingPressed(BuildContext context, dynamic state, bool isClosed) async {
    // Commission is recorded automatically at each payment; record any remainder before closing.
    if (!isClosed) {
      state.autoRecordDeskCommission(widget.isManager ? 'manager' : 'cashier');
    }
    DailyClosingDialog.show(context, isManagerClosing: widget.isManager);
  }

  Widget _buildFinancialActionDesk(
    BuildContext context,
    dynamic state,
    bool isMobile,
    dynamic pendingHandover,
    DailyFinancialClosing? latestDayClosing,
    bool isClosed,
  ) {
    // Today only (station day), this desk's own collections (same totals as its closing).
    final deskTotals = widget.isManager ? state.managerTodayTotals : state.cashierTodayTotals;
    final methodRevenue = deskTotals.byMethod as Map<PaymentMethod, double>;
    final methodCounts = deskTotals.countByMethod as Map<PaymentMethod, int>;
    // The Manager also holds the cash the day cashier handed over with the OTP.
    final handoverCash = widget.isManager ? (state.managerCarriedCashETB as double) : 0.0;
    final cashRevenue = (methodRevenue[PaymentMethod.cash] ?? 0.0) + handoverCash;
    final cashCount = (methodCounts[PaymentMethod.cash] ?? 0) + (handoverCash > 0 ? 1 : 0);
    final moneyRows = state.deskMoneyRows(manager: widget.isManager) as List;

    final digitalProviders = [
      (method: PaymentMethod.telebirr, label: state.tr('payTelebirr'), color: AppColors.telebirrBlue),
      (method: PaymentMethod.cbeBirr, label: state.tr('payCbeBirr'), color: AppColors.cbeBirrPurple),
      (method: PaymentMethod.bankOfAbyssinia, label: state.tr('payBankOfAbyssinia'), color: const Color(0xFFF59E0B)),
      (method: PaymentMethod.awashBank, label: state.tr('payAwashBank'), color: const Color(0xFFEA580C)),
      (method: PaymentMethod.dashenBank, label: state.tr('payDashenBank'), color: const Color(0xFF0284C7)),
      (method: PaymentMethod.otherBankTransfer, label: state.tr('payBank'), color: Colors.indigo),
    ];

    double digitalRevenue = 0.0;
    int digitalCount = 0;
    for (final p in digitalProviders) {
      digitalRevenue += methodRevenue[p.method] ?? 0.0;
      digitalCount += methodCounts[p.method] ?? 0;
    }

    final closingTitle = pendingHandover != null
        ? 'OTP: [ ${pendingHandover.handoverOtp} ]'
        : (isClosed
            ? (widget.isManager ? state.tr('nightClosingConfirmed') : state.tr('dailyClosingConfirmed'))
            : (widget.isManager ? state.tr('initiateNightShiftClosing') : state.tr('confirmDailyClosing')));

    final closingSubtitle = pendingHandover != null
        ? state.tr('viewVoucher')
        : (isClosed
            ? state.tr('shiftLockedLabel')
            : state.tr('reconcileAndCloseShift'));

    final cashierCanDeposit = !isClosed && pendingHandover == null && (state.cashierDrawerBalanceETB as double) > 0.01;
    final managerCanDeposit = !isClosed && pendingHandover == null && (state.managerCustodyCashETB as double) > 0.01;
    final canDeposit = widget.isManager ? managerCanDeposit : cashierCanDeposit;

    final depositSubtitle = widget.isManager
        ? ((isClosed || pendingHandover != null)
            ? state.tr('drawerEmptyHandedOver')
            : ((state.managerCustodyCashETB as double) > 0.01
                ? CurrencyFormatter.formatShort(state.managerCustodyCashETB as double)
                : state.tr('noCustodyCashToDeposit')))
        : ((isClosed || pendingHandover != null)
            ? state.tr('drawerEmptyHandedOver')
            : CurrencyFormatter.formatShort(state.cashierDrawerBalanceETB as double));

    final canPettyCash = !isClosed && pendingHandover == null;

    final actions = [
      _buildDeskActionButton(
        onPressed: canDeposit ? () => BankDepositDialog.show(context, isManager: widget.isManager) : null,
        color: Colors.indigo,
        icon: PhosphorIconsRegular.bank,
        title: state.tr('depositCashToBank'),
        subtitle: depositSubtitle,
      ),
      _buildDeskActionButton(
        onPressed: canPettyCash ? () => PettyCashDialog.show(context) : null,
        color: Colors.deepOrange,
        icon: PhosphorIconsRegular.tray,
        title: state.tr('logPettyCash'),
        subtitle: canPettyCash
            ? CurrencyFormatter.formatShort(state.todayPettyCashExpensesETB as double)
            : state.tr('drawerEmptyHandedOver'),
      ),
      _buildDeskActionButton(
        onPressed: () => _onClosingPressed(context, state, isClosed),
        color: pendingHandover != null
            ? const Color(0xFFD97706)
            : (isClosed
                ? AppColors.statusCompleted
                : AppColors.primary),
        icon: (isClosed || pendingHandover != null)
            ? PhosphorIconsRegular.sealCheck
            : PhosphorIconsRegular.password,
        title: closingTitle,
        subtitle: closingSubtitle,
      ),
    ];

    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 14),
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
          if (isMobile) ...[
            SizedBox(width: double.infinity, child: actions[0]),
            const SizedBox(height: 8),
            SizedBox(width: double.infinity, child: actions[1]),
            const SizedBox(height: 8),
            SizedBox(width: double.infinity, child: actions[2]),
          ] else
            Row(
              children: [
                Expanded(child: actions[0]),
                const SizedBox(width: 8),
                Expanded(child: actions[1]),
                const SizedBox(width: 8),
                Expanded(child: actions[2]),
              ],
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  key: const Key('desk_cash_tile'),
                  onTap: () => setState(() => _isCashListExpanded = !_isCashListExpanded),
                  borderRadius: BorderRadius.circular(10),
                  child: _buildPaymentSummaryTile(
                    label: state.tr('cashCollected'),
                    value: '${CurrencyFormatter.formatShort(cashRevenue)} ($cashCount)',
                    color: AppColors.cashGreen,
                    icon: PhosphorIconsRegular.money,
                    trailingIcon: _isCashListExpanded
                        ? PhosphorIconsRegular.caretUp
                        : PhosphorIconsRegular.caretDown,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  key: const Key('desk_digital_tile'),
                  onTap: () => setState(() => _isDigitalBreakdownExpanded = !_isDigitalBreakdownExpanded),
                  borderRadius: BorderRadius.circular(10),
                  child: _buildPaymentSummaryTile(
                    label: state.tr('digitalMoneyTransfer'),
                    value: '${CurrencyFormatter.formatShort(digitalRevenue)} ($digitalCount)',
                    color: AppColors.telebirrBlue,
                    icon: PhosphorIconsRegular.deviceMobileSpeaker,
                    trailingIcon: _isDigitalBreakdownExpanded
                        ? PhosphorIconsRegular.caretUp
                        : PhosphorIconsRegular.caretDown,
                  ),
                ),
              ),
            ],
          ),
          if (_isCashListExpanded) ...[
            const SizedBox(height: 8),
            DeskMoneyTable(rows: moneyRows.cast<DeskMoneyRow>(), digital: false),
          ],
          if (_isDigitalBreakdownExpanded) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: digitalProviders.map((c) {
                  final amt = methodRevenue[c.method] ?? 0.0;
                  final cnt = methodCounts[c.method] ?? 0;
                  final hasPayments = amt > 0;
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: hasPayments ? c.color.withValues(alpha: 0.15) : const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: hasPayments ? c.color.withValues(alpha: 0.35) : AppColors.cardBorder),
                    ),
                    child: Text(
                      '${c.label}: ${CurrencyFormatter.formatShort(amt)} ($cnt)',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: hasPayments ? c.color : AppColors.textMuted,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            DeskMoneyTable(rows: moneyRows.cast<DeskMoneyRow>(), digital: true),
          ],
          // A payment saved with the wrong method: the desk fixes it (also after closing).
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: const Key('desk_fix_method'),
              onPressed: () => showPaymentMethodFixDialog(context),
              icon: const Icon(PhosphorIconsRegular.arrowsLeftRight, size: 15),
              label: Text(state.tr('methodFixButton'), style: const TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCashierCollectionsForManager(dynamic state) {
    final FinancialTotals c = state.cashierTodayTotals as FinancialTotals;
    final rows = (state.deskMoneyRows(manager: false) as List).cast<DeskMoneyRow>();
    return Container(
      key: const Key('manager_cashier_collections'),
      padding: EdgeInsets.all(widget.isMobile ? 12 : 14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            state.tr('cashierCollectionsTitle'),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 2),
          Text(
            '${state.tr('todayRevenue')}: ${CurrencyFormatter.format(c.grossRevenue - c.tips)} • ${c.carsWashed} ${state.tr('carsWashed')}',
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  key: const Key('manager_cashier_cash_tile'),
                  onTap: () => setState(() => _isCashierCashExpanded = !_isCashierCashExpanded),
                  borderRadius: BorderRadius.circular(10),
                  child: _buildPaymentSummaryTile(
                    label: state.tr('cashCollected'),
                    value: CurrencyFormatter.formatShort(c.cash),
                    color: AppColors.cashGreen,
                    icon: PhosphorIconsRegular.money,
                    trailingIcon: _isCashierCashExpanded ? PhosphorIconsRegular.caretUp : PhosphorIconsRegular.caretDown,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  key: const Key('manager_cashier_digital_tile'),
                  onTap: () => setState(() => _isCashierDigitalExpanded = !_isCashierDigitalExpanded),
                  borderRadius: BorderRadius.circular(10),
                  child: _buildPaymentSummaryTile(
                    label: state.tr('digitalMoneyTransfer'),
                    value: CurrencyFormatter.formatShort(c.digital),
                    color: AppColors.telebirrBlue,
                    icon: PhosphorIconsRegular.deviceMobileSpeaker,
                    trailingIcon: _isCashierDigitalExpanded ? PhosphorIconsRegular.caretUp : PhosphorIconsRegular.caretDown,
                  ),
                ),
              ),
            ],
          ),
          if (_isCashierCashExpanded) ...[
            const SizedBox(height: 8),
            DeskMoneyTable(rows: rows, digital: false),
          ],
          if (_isCashierDigitalExpanded) ...[
            const SizedBox(height: 8),
            DeskMoneyTable(rows: rows, digital: true),
          ],
        ],
      ),
    );
  }

  Widget _buildDeskActionButton({
    required VoidCallback? onPressed,
    required Color color,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final isEnabled = onPressed != null;
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
          Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: isEnabled ? Colors.white70 : Colors.white60)),
        ],
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: isEnabled ? color : Colors.grey.shade400,
        foregroundColor: Colors.white,
        disabledBackgroundColor: Colors.grey.shade400,
        disabledForegroundColor: Colors.white70,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 0,
      ),
    );
  }

  Widget _buildPaymentSummaryTile({
    required String label,
    required String value,
    required Color color,
    required IconData icon,
    IconData? trailingIcon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: color)),
                Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
              ],
            ),
          ),
          if (trailingIcon != null) Icon(trailingIcon, size: 18, color: color),
        ],
      ),
    );
  }
}
