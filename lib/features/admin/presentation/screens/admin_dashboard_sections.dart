part of 'admin_dashboard_screen.dart';

// The screen's sections, moved out of the main file (same library: they use the
// screen state's fields and helpers directly).
// ignore_for_file: invalid_use_of_protected_member

extension _AdminDashboardSections on _AdminDashboardScreenState {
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
            key: const ValueKey('admin_section_credit'),
            icon: PhosphorIconsRegular.handshake,
            color: const Color(0xFF5EEAD4),
            label: (state.unseenCreditWashes as List).isEmpty
                ? state.tr('creditCarWashService') as String
                : '${state.tr('creditCarWashService')} (${(state.unseenCreditWashes as List).length} ${state.tr('creditNewShort')})',
            fact1: '${state.tr('creditInstitutions')}: ${(state.creditCustomers as List).length}',
            fact2: '${state.tr('creditTotalOwed')}: ${CurrencyFormatter.format(state.totalCreditOwed as double)}',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreditWashAccountsScreen())),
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
}
