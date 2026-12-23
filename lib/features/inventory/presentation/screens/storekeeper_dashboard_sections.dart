part of 'storekeeper_dashboard_screen.dart';

// The screen's sections, moved out of the main file (same library: they use the
// screen state's fields and helpers directly).
// ignore_for_file: invalid_use_of_protected_member

extension _StorekeeperSections on _StorekeeperDashboardScreenState {
  Widget _buildHomeRangeBar(BuildContext context, dynamic state) {
    return Wrap(
      key: const ValueKey('store_home_range_bar'),
      spacing: 8,
      runSpacing: 8,
      children: [
        DeskFilterChip(
          label: state.tr('filterToday'),
          icon: PhosphorIconsRegular.calendarBlank,
          isSelected: _homeRange == 'today',
          onTap: () => setState(() => _homeRange = 'today'),
        ),
        DeskFilterChip(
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
              setState(() {
                _homeCustomRange = picked;
                _homeRange = 'custom';
              });
              // Finished cars of older days feed the supplies check: load that range once.
              state.fetchBookingsForDateRange(
                DateTime(picked.start.year, picked.start.month, picked.start.day),
                DateTime(picked.end.year, picked.end.month, picked.end.day, 23, 59, 59),
              );
            }
          },
        ),
      ],
    );
  }

  Widget _buildFrontScreen(BuildContext context, dynamic state, bool isMobile) {
    final consumables = (state.consumables as List<ConsumableItem>).where((c) => !c.isDecommissioned).toList();
    final assets = state.fixedAssets as List<FixedAsset>;
    final transactions = state.stockTransactions as List<StockTransaction>;
    // Figures that depend on time follow the period picked on this screen.
    bool isToday(DateTime d) => _inHomeRange(d);

    final outOfStock = consumables.where((c) => c.currentStock <= 0).length;
    final lowStock = consumables.where((c) => c.isLowStock && c.currentStock > 0).length;
    final needService = assets
        .where((a) => a.condition == AssetCondition.needsService || a.condition == AssetCondition.underRepair)
        .length;
    final working = assets.where((a) => a.condition == AssetCondition.operational).length;
    final handedOutToday = transactions
        .where((t) => (t.type == 'emptyExchangeConsumption' || t.type == 'initialFloatIssue') && isToday(t.date))
        .length;
    final stockValue = consumables.fold<double>(0, (s, c) => s + (c.currentStock > 0 ? c.currentStock * c.unitCostEtb : 0));
    final restockToday = transactions
        .where((t) => t.type == 'receiveStock' && isToday(t.date))
        .fold<double>(0, (s, t) => s + t.totalCostEtb);
    final usedValue = transactions
        .where((t) => (t.type == 'emptyExchangeConsumption' || t.type == 'dailyConsumption') && isToday(t.date))
        .fold<double>(0, (s, t) => s + t.totalCostEtb);
    final periodLabel = _homeRangeLabel(state);
    final washerToCheck = (state.washerHoldingsToCheck as List).length;
    final washerHeld = (state.washerHoldings as List).length;
    final spotCheckDue = state.washerSpotCheckDue as bool;
    final actionCount = (outOfStock > 0 ? 1 : 0) + (lowStock > 0 ? 1 : 0) + (needService > 0 ? 1 : 0) +
        (washerToCheck > 0 ? 1 : 0) + (spotCheckDue ? 1 : 0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final wide = w >= 900;
        final medium = w >= 600;

        final tiles = <Widget>[
          GlanceStatTile(
            icon: PhosphorIconsRegular.arrowsClockwise,
            color: const Color(0xFF14B8A6),
            label: '${state.tr('storeHandedOut')} · $periodLabel',
            value: handedOutToday.toDouble(),
          ),
          GlanceStatTile(
            icon: PhosphorIconsRegular.package,
            color: AppColors.liquidCyanNeon,
            label: state.tr('storeItemsInStore'),
            value: consumables.length.toDouble(),
            sub: lowStock + outOfStock > 0 ? '${lowStock + outOfStock} ↓' : state.tr('healthyStock'),
          ),
          GlanceStatTile(
            icon: PhosphorIconsRegular.coins,
            color: const Color(0xFFFCD34D),
            label: state.tr('storeStockValue'),
            value: stockValue,
            format: CurrencyFormatter.format,
          ),
          GlanceStatTile(
            icon: PhosphorIconsRegular.wrench,
            color: const Color(0xFFD8B4FE),
            label: state.tr('storeFixedAssets'),
            value: assets.length.toDouble(),
            sub: '$working ${state.tr('storeWorking')}',
          ),
          GlanceStatTile(
            icon: PhosphorIconsRegular.receipt,
            color: const Color(0xFF38BDF8),
            label: '${state.tr('glanceRestockSpend')} · $periodLabel',
            value: restockToday,
            format: CurrencyFormatter.format,
          ),
          GlanceStatTile(
            icon: PhosphorIconsRegular.drop,
            color: const Color(0xFFF59E0B),
            label: '${state.tr('storeSuppliesUsedValue')} · $periodLabel',
            value: usedValue,
            format: CurrencyFormatter.format,
          ),
        ];

        final sections = <Widget>[
          GlanceSectionTile(
            key: const ValueKey('store_section_balance'),
            icon: PhosphorIconsRegular.stack,
            color: const Color(0xFF38BDF8),
            label: state.tr('ibTitle'),
            fact1: '${state.tr('storeItemsInStore')}: ${consumables.length}',
            fact2: state.tr('ibTitleHint'),
            onTap: () => _open('balance'),
          ),
          GlanceSectionTile(
            key: const ValueKey('store_section_closing'),
            icon: PhosphorIconsRegular.lock,
            color: const Color(0xFF0D9488),
            label: state.tr('skcTitle'),
            fact1: state.storekeeperClosingToday != null ? state.tr('skcClosedToday') : state.tr('skcNotClosed'),
            fact2: state.tr('skcHint'),
            onTap: () => _open('closing'),
          ),
          GlanceSectionTile(
            key: const ValueKey('store_section_washer'),
            icon: PhosphorIconsRegular.handshake,
            color: const Color(0xFF22C55E),
            label: state.tr('whTitle'),
            fact1: '${state.tr('whItemsHeld')}: $washerHeld',
            fact2: washerToCheck > 0 ? '${state.tr('whToCheck')}: $washerToCheck' : state.tr('whTitleShortHint'),
            onTap: () => _open('washer'),
          ),
          GlanceSectionTile(
            key: const ValueKey('store_section_refill'),
            icon: PhosphorIconsRegular.arrowsClockwise,
            color: const Color(0xFF14B8A6),
            label: state.tr('rapidRefillTab'),
            fact1: '${state.tr('storeHandedOut')} · $periodLabel: $handedOutToday',
            fact2: state.tr('storeRefillHint'),
            onTap: () => _open('refill'),
          ),
          GlanceSectionTile(
            key: const ValueKey('store_section_stock'),
            icon: PhosphorIconsRegular.package,
            color: AppColors.liquidCyanNeon,
            label: state.tr('storeroomStockTab'),
            fact1: '${state.tr('storeItemsInStore')}: ${consumables.length}',
            fact2: '${state.tr('storeLowStock')}: ${lowStock + outOfStock}',
            onTap: () => _open('stock'),
          ),
          GlanceSectionTile(
            key: const ValueKey('store_section_assets'),
            icon: PhosphorIconsRegular.wrench,
            color: const Color(0xFFD8B4FE),
            label: state.tr('fixedAssetsTab'),
            fact1: '${state.tr('storeFixedAssets')}: ${assets.length}',
            fact2: '${state.tr('storeAssetsNeedService')}: $needService',
            onTap: () => _open('assets'),
          ),
          GlanceSectionTile(
            key: const ValueKey('store_section_supplies'),
            icon: PhosphorIconsRegular.flask,
            color: const Color(0xFFFBBF24),
            label: state.tr('supSectionStore'),
            fact1: '${state.tr('supExpected')} · $periodLabel',
            fact2: state.tr('supSectionStoreHint'),
            onTap: () => _open('supplies'),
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
                  if (outOfStock > 0)
                    FadeSlideIn(
                      index: 0,
                      child: GlanceActionRow(
                        icon: PhosphorIconsRegular.warningCircle,
                        color: const Color(0xFFEF4444),
                        title: '${state.tr('storeOutOfStock')} ($outOfStock)',
                        buttonLabel: state.tr('glanceOpen'),
                        buttonKey: const ValueKey('store_action_out'),
                        onTap: () {
                          _stockLevelFilter = 'Low Stock';
                          _open('stock');
                        },
                      ),
                    ),
                  if (lowStock > 0)
                    FadeSlideIn(
                      index: 1,
                      child: GlanceActionRow(
                        icon: PhosphorIconsRegular.warning,
                        color: const Color(0xFFFCD34D),
                        title: '${state.tr('storeLowStock')} ($lowStock)',
                        buttonLabel: state.tr('glanceOpen'),
                        buttonKey: const ValueKey('store_action_low'),
                        onTap: () {
                          _stockLevelFilter = 'Low Stock';
                          _open('stock');
                        },
                      ),
                    ),
                  if (needService > 0)
                    FadeSlideIn(
                      index: 2,
                      child: GlanceActionRow(
                        icon: PhosphorIconsRegular.wrench,
                        color: const Color(0xFFD8B4FE),
                        title: '${state.tr('storeAssetsNeedService')} ($needService)',
                        buttonLabel: state.tr('glanceOpen'),
                        buttonKey: const ValueKey('store_action_service'),
                        onTap: () {
                          _assetConditionFilter = 'needsService';
                          _open('assets');
                        },
                      ),
                    ),
                  if (washerToCheck > 0 || spotCheckDue)
                    FadeSlideIn(
                      index: 3,
                      child: GlanceActionRow(
                        icon: PhosphorIconsRegular.handshake,
                        color: const Color(0xFF22C55E),
                        title: spotCheckDue && washerToCheck == 0
                            ? state.tr('whWeeklyDue')
                            : '${state.tr('whToCheck')} ($washerToCheck)',
                        buttonLabel: state.tr('glanceOpen'),
                        buttonKey: const ValueKey('store_action_washer'),
                        onTap: () => _open('washer'),
                      ),
                    ),
                  if (actionCount == 0) GlanceAllClear(label: state.tr('allClearNothingWaiting')),
                  const SizedBox(height: 12),
                  // Shower soaps batch: one soap per shower person paid at either desk.
                  ShowerBatchBanner(state: state, holder: ShowerBatch.storekeeper),
                  const SizedBox(height: 6),
                  _buildHomeRangeBar(context, state),
                  const SizedBox(height: 12),
                  GlanceGrid(columns: wide ? 3 : (medium ? 3 : 2), children: tiles),
                  const SizedBox(height: 22),
                  GlanceHeading(title: state.tr('glanceOpenDetails')),
                  GlanceGrid(columns: medium ? 2 : 1, children: sections),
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
      'refill' => (state.tr('rapidRefillTab') as String, PhosphorIconsRegular.arrowsClockwise, const Color(0xFF14B8A6)),
      'stock' => (state.tr('storeroomStockTab') as String, PhosphorIconsRegular.package, AppColors.liquidCyanNeon),
      'supplies' => (state.tr('supSectionStore') as String, PhosphorIconsRegular.flask, const Color(0xFFFBBF24)),
      'closing' => (state.tr('skcTitle') as String, PhosphorIconsRegular.lock, const Color(0xFF0D9488)),
      'washer' => (state.tr('whTitle') as String, PhosphorIconsRegular.handshake, const Color(0xFF22C55E)),
      'balance' => (state.tr('ibTitle') as String, PhosphorIconsRegular.stack, const Color(0xFF38BDF8)),
      _ => (state.tr('fixedAssetsTab') as String, PhosphorIconsRegular.wrench, const Color(0xFFD8B4FE)),
    };
    final Widget content = switch (id) {
      'refill' => _buildRapidRefillTab(context, state, isMobile),
      'stock' => _buildStoreroomStockTab(context, state, isMobile),
      'closing' => StorekeeperClosingPanel(state: state, isMobile: isMobile),
      'washer' => WasherHoldingsPanel(state: state, isMobile: isMobile),
      'balance' => ItemBalancePanel(
          state: state,
          isMobile: isMobile,
          onAction: (item) => item.isMaintenance
              ? _showMaintenanceIssueDialog(context, state, item)
              : _showSlowItemExchangeDialog(context, state, item),
        ),
      'supplies' => Column(children: [
          Padding(
            padding: EdgeInsets.fromLTRB(isMobile ? 12 : 24, 12, isMobile ? 12 : 24, 0),
            child: _buildHomeRangeBar(context, state),
          ),
          Expanded(
            child: SupplyCheckPanel(
              state: state,
              inPeriod: _inHomeRange,
              periodLabel: _homeRangeLabel(state),
              isMobile: isMobile,
            ),
          ),
        ]),
      _ => _buildFixedAssetsTab(context, state, isMobile),
    };
    return Column(
      children: [
        GlanceSectionBar(
          backKey: const ValueKey('store_back_to_overview'),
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

  Widget _buildRapidRefillTab(BuildContext context, dynamic state, bool isMobile) {
    final transactions = state.stockTransactions as List<StockTransaction>;
    final today = DateTime.now();
    final todayExchanges = transactions.where((t) {
      final isExchange = t.type == 'emptyExchangeConsumption' || t.type == 'initialFloatIssue' || t.type == 'maintenanceIssue';
      final isSameDay = t.date.year == today.year && t.date.month == today.month && t.date.day == today.day;
      return isExchange && isSameDay;
    }).toList();

    final allConsumables = (state.consumables as List<ConsumableItem>).where((c) => !c.isDecommissioned).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Top Action & Summary Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder.withValues(alpha: 0.7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D9488).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(PhosphorIconsRegular.lightning, color: Color(0xFF14B8A6), size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${todayExchanges.length} ${state.tr('skExchangesToday')}',
                            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            state.tr('fastRefillSubtitle'),
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(PhosphorIconsRegular.listPlus, size: 15, color: Color(0xFF38BDF8)),
                      label: Text(state.tr('issueInitialFloat'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF38BDF8))),
                      style: deskOutlinedStyle(Color(0xFF38BDF8)),
                      // The float is for washing and wear items only (not maintenance supplies).
                      onPressed: () => _showInitialFloatDialog(context, state, allConsumables.where((c) => c.goesByExchange).toList()),
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(PhosphorIconsRegular.printer, size: 14, color: AppColors.primary),
                      label: Text(state.tr('printReport'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                      style: deskOutlinedStyle(AppColors.primary),
                      onPressed: () => _printExchangeReport(todayExchanges),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. Receiver (Head Washer) Selector Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF0D9488).withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                const Icon(PhosphorIconsRegular.userFocus, color: Color(0xFF14B8A6), size: 18),
                const SizedBox(width: 6),
                Flexible(
                  flex: 2,
                  child: Text(
                    '${state.tr('receiverLabel')}:',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: InkWell(
                    onTap: () => _showReceiverSelectionDialog(context, state),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              _selectedReceiver,
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Icon(PhosphorIconsRegular.caretDown, color: AppColors.textSecondary, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3. All items in one list with a search bar (⚡ fast-turnover, 🕒 slow-moving)
          _buildAllItemsList(context, state, allConsumables),
          const SizedBox(height: 14),

          // 5. Chemical Reconciliation Audit (Live cars washed vs chemicals consumed)
          ExpandableActionCard(
            icon: Icon(PhosphorIconsRegular.arrowsLeftRight, color: Colors.amber, size: 22),
            iconBackgroundColor: (Colors.amber).withValues(alpha: 0.14),
            borderColor: Colors.amber,
            title: state.tr('reconciliationTitle'),
            subtitle: state.tr('reconciliationSub'),
            badge: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
              child: Text(state.tr('skLiveAudit'), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: Colors.amber)),
            ),
            initiallyExpanded: false,
            child: StorekeeperChemicalReconciliationCard(
              state: state,
              isMobile: isMobile,
              // Today's paid cars and carpets only (the phone also holds yesterday's).
              carsWashedCount: (state.todayTotals as FinancialTotals).carsWashed,
              carpetsWashedCount: (state.todayTotals as FinancialTotals).carpetsCleaned,
              rangeDays: 1,
              rangeStart: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
              rangeEnd: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 59),
            ),
          ),
          const SizedBox(height: 14),

          // 6. Today's Returned Empties & Exchanges Audit Timeline
          Row(
            children: [
              const Icon(PhosphorIconsRegular.clockCounterClockwise, color: Color(0xFF38BDF8), size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  state.tr('todayExchangesTitle'),
                  style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w900),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${todayExchanges.length} ${state.tr('skRecorded')}',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          todayExchanges.isEmpty
              ? _buildEmptyState(state.tr('skNoExchangesToday'), PhosphorIconsRegular.arrowsClockwise)
              : Column(
                  children: todayExchanges.map((ex) => _buildTodayExchangeTile(context, state, ex)).toList(),
                ),
        ],
      ),
    );
  }

  /// Fast and slow items in one list with a search bar; ⚡ = fast-turnover, 🕒 = slow-moving.
  Widget _buildAllItemsList(BuildContext context, dynamic state, List<ConsumableItem> all) {
    final q = _exchangeSearchCtrl.text.trim().toLowerCase();
    final items = all.where((c) {
      return q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.nameAmharic.toLowerCase().contains(q) ||
          c.category.toLowerCase().contains(q) ||
          c.id.toLowerCase().contains(q);
    }).toList()
      ..sort((a, b) {
        final fa = _StorekeeperDashboardScreenState._fastItemIds.contains(a.id) ? 0 : 1;
        final fb = _StorekeeperDashboardScreenState._fastItemIds.contains(b.id) ? 0 : 1;
        return fa != fb ? fa.compareTo(fb) : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    return Column(
      key: const Key('all_items_list'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          key: const Key('exchange_search'),
          controller: _exchangeSearchCtrl,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: InputDecoration(
            hintText: state.tr('searchInventoryHint'),
            hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
            prefixIcon: const Icon(PhosphorIconsRegular.magnifyingGlass, size: 18, color: AppColors.textSecondary),
            suffixIcon: _exchangeSearchCtrl.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(PhosphorIconsRegular.x, size: 16),
                    onPressed: () => setState(() => _exchangeSearchCtrl.clear()),
                  )
                : null,
            isDense: true,
            filled: true,
            fillColor: const Color(0xFF1E293B),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 8),
        // What the two icons mean.
        Wrap(
          spacing: 14,
          children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(PhosphorIconsRegular.lightning, color: Colors.amber, size: 14),
              const SizedBox(width: 4),
              Text(state.tr('fastTurnoverItems'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5)),
            ]),
            Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(PhosphorIconsRegular.clock, color: Colors.deepPurpleAccent, size: 14),
              const SizedBox(width: 4),
              Text(state.tr('slowTurnoverItems'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5)),
            ]),
          ],
        ),
        const SizedBox(height: 8),
        if (items.isEmpty) _buildEmptyState(state.tr('skNoItemsMatch'), PhosphorIconsRegular.package),
        for (final item in items)
          Container(
            key: Key('exchange_row_${item.id}'),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: item.currentStock <= 0 ? Colors.red.withValues(alpha: 0.5) : AppColors.cardBorder.withValues(alpha: 0.6)),
            ),
            child: Row(
              children: [
                AutoCareAssets.buildPhotoThumbnail(
                  imageUrl: AutoCareAssets.getConsumableImage(item.name, id: item.id),
                  width: 32,
                  height: 32,
                  borderRadius: 6,
                  fallbackIcon: AutoCareAssets.getInventoryFallbackIcon(item.name, id: item.id),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: _StorekeeperDashboardScreenState._fastItemIds.contains(item.id)
                                ? Tooltip(
                                    message: state.tr('fastTurnoverItems'),
                                    child: const Icon(PhosphorIconsRegular.lightning, key: Key('fast_icon'), color: Colors.amber, size: 14),
                                  )
                                : Tooltip(
                                    message: state.tr('slowTurnoverItems'),
                                    child: const Icon(PhosphorIconsRegular.clock, key: Key('slow_icon'), color: Colors.deepPurpleAccent, size: 14),
                                  ),
                          ),
                          Expanded(
                            child: Text(item.name,
                                style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
                                overflow: TextOverflow.ellipsis),
                          ),
                        ],
                      ),
                      Text(
                        '${state.tr(_StorekeeperDashboardScreenState._groupKey(item.group))} • ${item.currentStock <= 0
                            ? state.tr('outOfStock')
                            : '${item.currentStock.toStringAsFixed(item.currentStock % 1 == 0 ? 0 : 1)} ${item.unit} ${state.tr('skInStore')}'}',
                        style: TextStyle(
                          color: item.currentStock <= 0 ? Colors.redAccent : (item.isLowStock ? Colors.amber : AppColors.textSecondary),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  key: Key('exchange_btn_${item.id}'),
                  // Maintenance supplies are issued on request; the rest go by the exchange.
                  onPressed: item.currentStock <= 0
                      ? null
                      : () => item.isMaintenance
                          ? _showMaintenanceIssueDialog(context, state, item)
                          : _showSlowItemExchangeDialog(context, state, item),
                  style: FilledButton.styleFrom(
                    backgroundColor: item.isMaintenance ? const Color(0xFF7C3AED) : const Color(0xFF0D9488),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(state.tr(item.isMaintenance ? 'skIssueWord' : 'skExchangeWord'),
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // --- Today's Exchange Tile with Undo Action ---
  Widget _buildTodayExchangeTile(BuildContext context, dynamic state, StockTransaction ex) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder.withValues(alpha: 0.7)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: AutoCareAssets.buildPhotoThumbnail(
          imageUrl: AutoCareAssets.getInventoryImage(ex.itemName),
          width: 38,
          height: 38,
          borderRadius: 8,
          fallbackIcon: PhosphorIconsRegular.arrowsClockwise,
          fallbackColor: const Color(0xFF14B8A6),
        ),
        title: Text(
          ex.itemName,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
        ),
        subtitle: Text(
          '${ex.quantity} ${ex.unit} • ${ex.supplier} • ${_formatTime(ex.date)}\n${ex.notes ?? ""}',
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        trailing: OutlinedButton.icon(
          icon: const Icon(PhosphorIconsRegular.arrowCounterClockwise, size: 13, color: Colors.amberAccent),
          label: Text(state.tr('undoExchange'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.amberAccent)),
          style: deskOutlinedStyle(Colors.amberAccent),
          onPressed: () => _confirmUndoExchange(context, state, ex),
        ),
      ),
    );
  }
}
