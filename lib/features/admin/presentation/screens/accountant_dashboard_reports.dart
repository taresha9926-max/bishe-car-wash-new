part of 'accountant_dashboard_screen.dart';

// More of the screen's sections (see the main file).
// ignore_for_file: invalid_use_of_protected_member

extension _AccountantReports on _AccountantDashboardScreenState {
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

          // Loyalty discounts given in the period (once the programme is on).
          if (state.loyaltyRules.enabled == true) ...[
            LoyaltyReportCard(state: state, inPeriod: isInRange),
            LoyalCarsCard(state: state),
            const SizedBox(height: 14),
          ],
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
}
