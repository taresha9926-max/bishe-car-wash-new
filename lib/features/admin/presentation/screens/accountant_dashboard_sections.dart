part of 'accountant_dashboard_screen.dart';

// The screen's sections, moved out of the main file (same library: they use the
// screen state's fields and helpers directly).
// ignore_for_file: invalid_use_of_protected_member

extension _AccountantSections on _AccountantDashboardScreenState {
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
            key: const ValueKey('acct_section_credit'),
            icon: PhosphorIconsRegular.handshake,
            color: const Color(0xFF5EEAD4),
            label: (state.unseenCreditWashes as List).isEmpty
                ? state.tr('creditCarWashService') as String
                : '${state.tr('creditCarWashService')} (${(state.unseenCreditWashes as List).length} ${state.tr('creditNewShort')})',
            fact1: '${state.tr('creditInstitutions')}: ${(state.creditCustomers as List).length}',
            fact2: '${state.tr('creditTotalOwed')}: ${money(state.totalCreditOwed as double)}',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreditWashAccountsScreen())),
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
        .where((d) => predicate(d.depositedAt) && _auditDeskOk(_AccountantDashboardScreenState._deskOfRole(state.depositRoleOf(d) as String?)))
        .toList();
    final filteredPetty = pettyExpenses
        .where((p) => predicate(p.loggedAt) && _auditDeskOk(_AccountantDashboardScreenState._deskOfRole(state.pettyRoleOf(p) as String?)))
        .toList();
    final filteredDigitalBookings = allBookings.where((b) {
      if (!b.payment.isPaid || !b.payment.method.isDigital) return false;
      final d = b.payment.paidAt ?? b.createdAt;
      return predicate(d) && _auditDeskOk(_AccountantDashboardScreenState._deskOfRole(b.payment.collectedByRole));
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
          '(${state.tr(_AccountantDashboardScreenState._deskOfRole(state.depositRoleOf(d) as String?) == 'manager' ? 'byDeskManager' : 'byDeskCashier')})',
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
            '${b.payment.collectedByName ?? ''} (${state.tr(_AccountantDashboardScreenState._deskOfRole(b.payment.collectedByRole) == 'manager' ? 'byDeskManager' : 'byDeskCashier')})',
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
}
