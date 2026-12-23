part of 'admin_dashboard_screen.dart';

// More of the screen's sections (see the main file).
// ignore_for_file: invalid_use_of_protected_member

extension _AdminDashboardTabs on _AdminDashboardScreenState {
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
        const SizedBox(height: 10),
        // Refund a paid car (Admin only): cash back from a desk drawer, no washer commission.
        if (state.isAdminRole as bool)
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              key: const Key('admin_refund_car'),
              onPressed: () => showCarRefundDialog(context),
              icon: const Icon(PhosphorIconsRegular.arrowCounterClockwise, size: 15, color: Colors.redAccent),
              label: Text(state.tr('refundButton'), style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w700)),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.redAccent)),
            ),
          ),
        // Credit car wash: institutions' balances, new credit cars (with coupons), payments.
        if ((state.creditCustomers as List).isNotEmpty) ...[
          const SizedBox(height: 10),
          const CreditAccountsCard(),
        ],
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
}
