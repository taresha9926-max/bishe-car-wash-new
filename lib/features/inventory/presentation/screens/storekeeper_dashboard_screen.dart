import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/features/inventory/presentation/widgets/washer_holdings_panel.dart';
import 'package:bishe_car_wash/core/widgets/shower_batch_widgets.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_batch.dart';
import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/auto_care_assets.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/station_time.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/image_picker_helper.dart';
import '../../../../core/utils/print_export_helper.dart';
import '../../../../core/widgets/app_role_header.dart';
import '../../../../core/widgets/desk_ui.dart';
import '../../../../core/widgets/motion.dart';
import 'package:bishe_car_wash/features/admin/presentation/widgets/admin_glance_widgets.dart';
import '../../../../core/widgets/expandable_action_card.dart';
import '../../../../core/widgets/liquid_level_gauge.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/storekeeper_chemical_reconciliation_card.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import '../../domain/models/consumable_item.dart';
import '../../domain/models/fixed_asset.dart';
import '../../domain/models/retail_item.dart';
import '../../domain/models/stock_transaction.dart';
import '../widgets/supply_estimate_panels.dart';
import '../widgets/retail_store_panel.dart';
import '../widgets/stock_purchase_dialogs.dart';
import '../widgets/storekeeper_closing_panel.dart';
import '../widgets/item_balance_panel.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/admin/presentation/widgets/bishe_ai_executive_sheet.dart';
import 'package:bishe_car_wash/core/widgets/app_date_picker.dart';

class StorekeeperDashboardScreen extends StatefulWidget {
  const StorekeeperDashboardScreen({super.key});

  @override
  State<StorekeeperDashboardScreen> createState() => _StorekeeperDashboardScreenState();
}

class _StorekeeperDashboardScreenState extends State<StorekeeperDashboardScreen> {
  /// null = front screen (summary); otherwise 'refill', 'stock' or 'assets'
  /// (the former tabs, unchanged inside).
  String? _openSection;

  void _open(String? id) => setState(() => _openSection = id);

  // Period shown on the front screen: 'today' or 'custom' (picked with the date range picker).
  String _homeRange = 'today';
  DateTimeRange? _homeCustomRange;

  bool _inHomeRange(DateTime d) {
    if (_homeRange == 'custom' && _homeCustomRange != null) {
      return StationTime.isWithinDays(d, _homeCustomRange!.start, _homeCustomRange!.end);
    }
    return StationTime.isToday(d);
  }

  String _homeRangeLabel(dynamic state) {
    final r = _homeCustomRange;
    if (_homeRange == 'custom' && r != null) {
      return DateFormatter.formatRange(r.start, r.end);
    }
    return state.tr('filterToday');
  }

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

  // Tab 1 (Rapid Refill) state
  String _selectedReceiver = 'Washer Team Leader';
  final TextEditingController _exchangeSearchCtrl = TextEditingController();

  // Tab 2 (Storeroom Stock) state
  final TextEditingController _consumableSearchCtrl = TextEditingController();
  String _consumableCategoryFilter = 'All';
  String _stockLevelFilter = 'All';

  // Tab 3 (Fixed Assets) state
  final TextEditingController _assetSearchCtrl = TextEditingController();
  String _assetConditionFilter = 'All';
  bool _showRetailShopStock = false;

  // Fast-turnover item codes
  static const Set<String> _fastItemIds = {
    'CS-009',  // Car Shampoo
    'CS-004',  // Foaming Tire Cleaner
    'CS-003',  // Dashboard Protectant
    'CS-010A', // Dashboard Sprays
    'CS-006',  // Air Freshener Perfume
    'CS-013',  // Microfiber Towels
  };

  @override
  void dispose() {
    _consumableSearchCtrl.dispose();
    _exchangeSearchCtrl.dispose();
    _assetSearchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final isMobile = ResponsiveLayout.isMobile(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppRoleHeader(
        title: state.tr('storekeeperRole'),
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(PhosphorIconsRegular.sparkle, color: AppColors.liquidCyanNeon, size: 21),
            tooltip: state.tr('aiExecutiveTitle'),
            onPressed: () => BisheAiExecutiveSheet.show(context),
          ),
        ],
      ),
      body: PopScope(
        canPop: _openSection == null,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && _openSection != null) _open(null);
        },
        child: SoftSwitcher(
          childKey: _openSection ?? 'home',
          child: _openSection == null
              ? _buildFrontScreen(context, state, isMobile)
              : _buildOpenSection(context, state, isMobile),
        ),
      ),
    );
  }

  // ==========================================
  // FRONT SCREEN — stock health + what needs the storekeeper.
  // The former tabs open from the tiles at the bottom (nothing removed).
  // ==========================================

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

  // ==========================================
  // TAB 1: 🔄 RAPID REFILL DESK (ዕቃ በዕቃ መመዝገቢያ)
  // ==========================================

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

  /// Stock compared with 3× its reorder level (0 = empty, 1/3 = at reorder level).
  double _stockRatio(ConsumableItem c) {
    if (c.currentStock <= 0) return 0;
    if (c.minThreshold <= 0) return 1;
    return (c.currentStock / (c.minThreshold * 3)).clamp(0.0, 1.0);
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
        final fa = _fastItemIds.contains(a.id) ? 0 : 1;
        final fb = _fastItemIds.contains(b.id) ? 0 : 1;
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
                            child: _fastItemIds.contains(item.id)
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
                        '${state.tr(_groupKey(item.group))} • ${item.currentStock <= 0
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

  static String _groupKey(String group) => switch (group) {
        ConsumableItem.groupWear => 'skGroupWear',
        ConsumableItem.groupMaintenance => 'skGroupMaintenance',
        ConsumableItem.groupShower => 'skGroupShower',
        _ => 'skGroupWash',
      };

  /// A maintenance supply handed out on request (not an exchange): who asked, how many, why.
  void _showMaintenanceIssueDialog(BuildContext context, dynamic state, ConsumableItem item) {
    final qtyCtrl = TextEditingController(text: '1');
    final whoCtrl = TextEditingController();
    final whyCtrl = TextEditingController();
    bool busy = false;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          scrollable: true,
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: Text('${state.tr('skIssueWord')}: ${item.name}',
              style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w800)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${state.tr('skCurrentStock')}: ${item.currentStock.toStringAsFixed(item.currentStock % 1 == 0 ? 0 : 1)} ${item.unit}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
              const SizedBox(height: 4),
              Text(state.tr('skMaintenanceHint'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5)),
              const SizedBox(height: 10),
              TextField(
                key: const Key('mnt_qty'),
                controller: qtyCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(labelText: '${state.tr('puQty')} (${item.unit})'),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('mnt_who'),
                controller: whoCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(labelText: state.tr('skRequestedBy')),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: whyCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(labelText: state.tr('skPurpose')),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('cancel'), style: const TextStyle(color: Colors.white60))),
            ElevatedButton(
              key: const Key('mnt_confirm'),
              onPressed: busy
                  ? null
                  : () async {
                      final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0;
                      if (qty <= 0 || whoCtrl.text.trim().isEmpty) return;
                      setDlg(() => busy = true);
                      final ok = await state.issueMaintenanceItem(
                        itemId: item.id,
                        quantity: qty,
                        receiverName: whoCtrl.text.trim(),
                        purpose: whyCtrl.text.trim(),
                      ) as bool;
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(state.tr(ok ? 'skIssuedOk' : 'saveFailedTryAgain')),
                          backgroundColor: ok ? const Color(0xFF7C3AED) : Colors.redAccent,
                        ));
                      }
                    },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7C3AED), foregroundColor: Colors.white),
              child: Text(state.tr('skIssueWord'), style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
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

  void _confirmUndoExchange(BuildContext context, dynamic state, StockTransaction ex) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Row(
          children: [
            const Icon(PhosphorIconsRegular.warning, color: Colors.amber, size: 22),
            const SizedBox(width: 8),
            Text(state.tr('undoExchange'), style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
          ],
        ),
        content: Text(
          '${state.tr('undoExchangeConfirm')}\n\n${state.tr('skItemWord')}: ${ex.itemName}\n${state.tr('skQtyWord')}: ${ex.quantity} ${ex.unit}\n${state.tr('skReceiverWord')}: ${ex.supplier}',
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(state.tr('cancel'), style: const TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            onPressed: () async {
              await state.undoExchangeConsumable(ex.id);
              if (context.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.tr('undoSuccessMsg')), backgroundColor: Colors.blueGrey),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber.shade800, foregroundColor: Colors.white),
            child: Text(state.tr('undoExchange'), style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 2: 📦 STOREROOM STOCK (አጠቃላይ ክምችት)
  // ==========================================

  Widget _buildStoreroomStockTab(BuildContext context, dynamic state, bool isMobile) {
    final consumables = (state.consumables as List<ConsumableItem>).where((c) => !c.isDecommissioned).toList();
    final searchQuery = _consumableSearchCtrl.text.trim().toLowerCase();

    final filtered = consumables.where((c) {
      final matchesSearch = searchQuery.isEmpty ||
          c.name.toLowerCase().contains(searchQuery) ||
          c.nameAmharic.toLowerCase().contains(searchQuery) ||
          c.id.toLowerCase().contains(searchQuery) ||
          c.category.toLowerCase().contains(searchQuery);

      final matchesCategory = _consumableCategoryFilter == 'All' ||
          c.category.toLowerCase().contains(_consumableCategoryFilter.toLowerCase());

      final matchesStock = _stockLevelFilter == 'All' ||
          (_stockLevelFilter == 'Low Stock' && c.isLowStock) ||
          (_stockLevelFilter == 'Healthy' && !c.isLowStock);

      return matchesSearch && matchesCategory && matchesStock;
    }).toList();

    final lowStockCount = consumables.where((c) => c.isLowStock).length;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Top Action Bar
        Container(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            border: Border(bottom: BorderSide(color: AppColors.cardBorder.withValues(alpha: 0.8), width: 1.2)),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${consumables.length} ${state.tr('storeroomStockTab')}',
                    style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  if (lowStockCount > 0)
                    Row(
                      children: [
                        const Icon(PhosphorIconsRegular.warning, size: 13, color: Colors.redAccent),
                        const SizedBox(width: 4),
                        Text(
                          '$lowStockCount ${state.tr('skBelowReorder')}',
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.redAccent),
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        const Icon(PhosphorIconsFill.checkCircle, size: 13, color: Colors.green),
                        const SizedBox(width: 4),
                        Text(state.tr('healthyStock'), style: const TextStyle(fontSize: 12.5, color: Colors.green)),
                      ],
                    ),
                ],
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ElevatedButton.icon(
                    key: const Key('receive_delivery_btn'),
                    // Deliveries come only from purchases the Admin recorded.
                    onPressed: () => showIncomingDeliveriesDialog(context, state),
                    icon: const Icon(PhosphorIconsRegular.storefront, size: 15),
                    label: Text(
                      (state.pendingPurchases as List).isEmpty
                          ? state.tr('receiveDeliveryBtn')
                          : '${state.tr('receiveDeliveryBtn')} (${(state.pendingPurchases as List).length})',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900),
                    ),
                    style: deskFilledStyle(Colors.green.shade700),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(PhosphorIconsRegular.printer, size: 14, color: AppColors.primary),
                    label: Text(state.tr('print'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    style: deskOutlinedStyle(AppColors.primary),
                    onPressed: () => _printConsumablesReport(consumables),
                  ),
                  if (state.currentRole == UserRole.admin)
                  ElevatedButton.icon(
                    onPressed: () => _showAddConsumableDialog(context, state),
                    style: deskFilledStyle(const Color(0xFF0D9488)),
                    icon: const Icon(PhosphorIconsRegular.plus, size: 15),
                    label: Text(state.tr('skAddItem'), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Search Bar & Filter Chips
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
          child: TextField(
            controller: _consumableSearchCtrl,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(color: Colors.white, fontSize: 12.5),
            decoration: InputDecoration(
              hintText: state.tr('searchInventoryHint'),
              hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              prefixIcon: const Icon(PhosphorIconsRegular.magnifyingGlass, color: AppColors.textSecondary, size: 18),
              suffixIcon: _consumableSearchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(PhosphorIconsRegular.xCircle, color: AppColors.textSecondary, size: 16),
                      onPressed: () => setState(() => _consumableSearchCtrl.clear()),
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFF1E293B),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Low Stock', 'Healthy'].map((flt) {
                final isSel = _stockLevelFilter == flt;
                Color chipColor = const Color(0xFF0D9488);
                if (flt == 'Low Stock') chipColor = Colors.redAccent;
                if (flt == 'Healthy') chipColor = Colors.green;

                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(flt == 'All' ? state.tr('skFilterAll') : (flt == 'Low Stock' ? state.tr('skFilterLow') : state.tr('skFilterHealthy')), style: TextStyle(fontSize: 12, fontWeight: isSel ? FontWeight.w800 : FontWeight.w600, color: isSel ? Colors.white : AppColors.textSecondary)),
                    selected: isSel,
                    onSelected: (_) => setState(() => _stockLevelFilter = flt),
                    selectedColor: chipColor,
                    backgroundColor: const Color(0xFF1E293B),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    checkmarkColor: Colors.white,
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        // 3D Animated Chemical Tank Gauges (top 6 items)
        if (consumables.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              border: Border(bottom: BorderSide(color: AppColors.cardBorder.withValues(alpha: 0.6))),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                // Real stock, most urgent first: the tank shows how many units are left
                // and fills relative to 3× the reorder level (empty = 0, at reorder = 1/3).
                children: (List<ConsumableItem>.of(consumables)
                      ..sort((a, b) => _stockRatio(a).compareTo(_stockRatio(b))))
                    .take(6)
                    .map((c) {
                  final ratio = _stockRatio(c);
                  final color = c.currentStock <= 0 || c.isLowStock
                      ? Colors.redAccent
                      : (c.currentStock <= c.minThreshold * 2 ? AppColors.warmAmberSunset : AppColors.liquidCyanNeon);
                  final stockText = c.currentStock == c.currentStock.roundToDouble()
                      ? c.currentStock.toStringAsFixed(0)
                      : c.currentStock.toStringAsFixed(1);
                  return Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: SizedBox(
                      width: 128,
                      child: LiquidLevelGauge(
                        title: c.name,
                        currentLevel: ratio,
                        currentAmountStr: '$stockText ${c.unit}',
                        maxAmountStr: '${c.minThreshold.toStringAsFixed(0)} ${c.unit}',
                        centerLabel: stockText,
                        subtitle: '$stockText ${c.unit} · ${state.tr('skReorderAt')} ${c.minThreshold.toStringAsFixed(0)}',
                        fluidColor: color,
                        height: 90,
                        width: 54,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

        // Retail Shop Inventory (Station Merchandise for Customer Sale)
        _buildRetailStockSection(context, state, isMobile),

        // Consumables List
        Padding(
          padding: EdgeInsets.all(isMobile ? 12 : 16),
          child: filtered.isEmpty
              ? _buildEmptyState(state.tr('skNoItemsMatch'), PhosphorIconsRegular.package)
              : Column(
                  children: filtered.map((item) => _buildConsumableItemTile(context, state, item, isMobile)).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildConsumableItemTile(BuildContext context, dynamic state, ConsumableItem item, bool isMobile) {
    final isLow = item.isLowStock;
    final isOutOfStock = item.currentStock <= 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kDeskCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isOutOfStock
              ? Colors.red.withValues(alpha: 0.6)
              : (isLow ? Colors.amber.withValues(alpha: 0.6) : AppColors.cardBorder.withValues(alpha: 0.7)),
          width: isLow ? 1.4 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AutoCareAssets.buildPhotoThumbnail(
                imageUrl: AutoCareAssets.getConsumableImage(item.name, id: item.id),
                width: 42,
                height: 42,
                borderRadius: 9,
                fallbackIcon: AutoCareAssets.getInventoryFallbackIcon(item.name, id: item.id),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w800),
                    ),
                    if (item.nameAmharic.isNotEmpty)
                      Text(item.nameAmharic, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isOutOfStock
                      ? Colors.red.withValues(alpha: 0.2)
                      : (isLow ? Colors.amber.withValues(alpha: 0.2) : Colors.green.withValues(alpha: 0.15)),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isOutOfStock
                        ? Colors.redAccent
                        : (isLow ? Colors.amber : Colors.green),
                    width: 0.8,
                  ),
                ),
                child: Text(
                  isOutOfStock
                      ? state.tr('skEmptyZero')
                      : (isLow ? state.tr('skReorderAlert') : state.tr('skHealthy')),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: isOutOfStock
                        ? Colors.redAccent
                        : (isLow ? Colors.amber : Colors.greenAccent),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(4)),
                child: Text(item.category, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
              Text(
                '${state.tr('skStockWord')}: ${item.currentStock.toStringAsFixed(1)} ${item.unit}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: isLow ? Colors.redAccent : Colors.white,
                ),
              ),
              Text('(${state.tr('skMinWord')}: ${item.minThreshold.toStringAsFixed(0)} ${item.unit})', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              Text('ETB ${item.unitCostEtb.toStringAsFixed(0)} / ${item.unit}', style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () => showIncomingDeliveriesDialog(context, state),
                icon: const Icon(PhosphorIconsRegular.shoppingCart, size: 14),
                label: Text(state.tr('receiveDeliveryBtn'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  side: const BorderSide(color: Colors.green),
                  foregroundColor: Colors.greenAccent,
                ),
              ),
              if (state.writeOffPendingFor(item.id) == true)
                Text(state.tr('woWaiting'),
                    key: Key('wo_waiting_${item.id}'),
                    style: const TextStyle(color: Colors.orangeAccent, fontSize: 12, fontWeight: FontWeight.w700))
              else
                TextButton.icon(
                  key: Key('write_off_${item.id}'),
                  // The Super Admin decides; a request waits for him.
                  onPressed: () => showWriteOffRequestDialog(context, state, item),
                  icon: const Icon(PhosphorIconsRegular.archive, size: 14),
                  label: Text(state.tr('woWriteOffBtn'), style: const TextStyle(fontSize: 12.5)),
                  style: TextButton.styleFrom(foregroundColor: Colors.orange.shade400),
                ),
              if (state.isSuperAdmin)
                IconButton(
                  icon: const Icon(PhosphorIconsRegular.trashSimple, size: 17, color: Colors.redAccent),
                  tooltip: state.tr('skSuperDelete'),
                  onPressed: () => _showDeleteConsumableDialog(context, state, item),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 3: 🛠️ FIXED ASSETS (የመሳሪያዎች ሁኔታ)
  // ==========================================

  Widget _buildFixedAssetsTab(BuildContext context, dynamic state, bool isMobile) {
    final assets = state.fixedAssets as List<FixedAsset>;
    final searchQuery = _assetSearchCtrl.text.trim().toLowerCase();

    final filtered = assets.where((a) {
      final matchesSearch = searchQuery.isEmpty ||
          a.name.toLowerCase().contains(searchQuery) ||
          a.nameAmharic.toLowerCase().contains(searchQuery) ||
          a.id.toLowerCase().contains(searchQuery) ||
          a.serialNumber.toLowerCase().contains(searchQuery) ||
          a.assignedLocation.toLowerCase().contains(searchQuery);

      final matchesCondition = _assetConditionFilter == 'All' ||
          a.condition.name.toLowerCase() == _assetConditionFilter.toLowerCase();

      return matchesSearch && matchesCondition;
    }).toList();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Top Action Bar
        Container(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            border: Border(bottom: BorderSide(color: AppColors.cardBorder.withValues(alpha: 0.8), width: 1.2)),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${assets.length} ${state.tr('allFixedAssetsCount')}',
                style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: Colors.white),
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(PhosphorIconsRegular.printer, size: 14, color: AppColors.primary),
                    label: Text(state.tr('print'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    style: deskOutlinedStyle(AppColors.primary),
                    onPressed: () => _printFixedAssetsReport(filtered),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showAddFixedAssetDialog(context, state),
                    style: deskFilledStyle(const Color(0xFF0D9488)),
                    icon: const Icon(PhosphorIconsRegular.plus, size: 15),
                    label: Text(state.tr('skAddAsset'), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Search Bar & Condition Filter Chips
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
          child: TextField(
            controller: _assetSearchCtrl,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(color: Colors.white, fontSize: 12.5),
            decoration: InputDecoration(
              hintText: state.tr('skSearchMachinery'),
              hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              prefixIcon: const Icon(PhosphorIconsRegular.magnifyingGlass, color: AppColors.textSecondary, size: 18),
              suffixIcon: _assetSearchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(PhosphorIconsRegular.xCircle, color: AppColors.textSecondary, size: 16),
                      onPressed: () => setState(() => _assetSearchCtrl.clear()),
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFF1E293B),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'operational', 'needsService', 'decommissioned'].map((cond) {
                final isSel = _assetConditionFilter == cond;
                String label = cond;
                if (cond == 'operational') label = state.tr('itemOperational');
                if (cond == 'needsService') label = state.tr('itemNeedsRepair');
                if (cond == 'decommissioned') label = 'Decommissioned';

                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(label, style: TextStyle(fontSize: 12, fontWeight: isSel ? FontWeight.w800 : FontWeight.w600, color: isSel ? Colors.white : AppColors.textSecondary)),
                    selected: isSel,
                    onSelected: (_) => setState(() => _assetConditionFilter = cond),
                    selectedColor: cond == 'needsService' ? Colors.amber.shade800 : const Color(0xFF0D9488),
                    backgroundColor: const Color(0xFF1E293B),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    checkmarkColor: Colors.white,
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        // Assets List
        Padding(
          padding: EdgeInsets.all(isMobile ? 12 : 16),
          child: filtered.isEmpty
              ? _buildEmptyState(state.tr('skNoMachinery'), PhosphorIconsRegular.wrench)
              : Column(
                  children: filtered.map((asset) => _buildFixedAssetCard(context, state, asset, isMobile)).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildFixedAssetCard(BuildContext context, dynamic state, FixedAsset asset, bool isMobile) {
    final isOperational = asset.condition == AssetCondition.operational;
    final isNeedsRepair = asset.condition == AssetCondition.needsService || asset.condition == AssetCondition.underRepair;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kDeskCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isOperational
              ? Colors.green.withValues(alpha: 0.4)
              : (isNeedsRepair ? Colors.amber.withValues(alpha: 0.6) : Colors.white24),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AutoCareAssets.buildPhotoThumbnail(
                imageUrl: AutoCareAssets.getFixedAssetImage(asset.name, id: asset.id),
                width: 42,
                height: 42,
                borderRadius: 9,
                fallbackIcon: AutoCareAssets.getInventoryFallbackIcon(asset.name, id: asset.id),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${asset.id} • ${asset.name}',
                      style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w800),
                    ),
                    if (asset.nameAmharic.isNotEmpty)
                      Text(asset.nameAmharic, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isOperational
                      ? Colors.green.withValues(alpha: 0.15)
                      : (isNeedsRepair ? Colors.amber.withValues(alpha: 0.2) : Colors.white12),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isOperational
                        ? Colors.greenAccent
                        : (isNeedsRepair ? Colors.amber : Colors.white30),
                    width: 0.8,
                  ),
                ),
                child: Text(
                  isOperational
                      ? state.tr('itemOperational').toUpperCase()
                      : (isNeedsRepair ? state.tr('itemNeedsRepair').toUpperCase() : 'DECOMMISSIONED'),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: isOperational
                        ? Colors.greenAccent
                        : (isNeedsRepair ? Colors.amberAccent : Colors.white70),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(PhosphorIconsRegular.mapPin, size: 13, color: Color(0xFF14B8A6)),
              const SizedBox(width: 4),
              Text(asset.assignedLocation, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700)),
              const SizedBox(width: 12),
              Text('${state.tr('skQtyWord')}: ${asset.quantity} • ${asset.category}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
            ],
          ),
          if (asset.notes.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(asset.notes, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
          const SizedBox(height: 10),

          // 1-Tap Toggle & Details Buttons
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // 1-Tap Operational / Needs Repair Toggle
              ElevatedButton.icon(
                onPressed: () async {
                  final newCond = isOperational ? AssetCondition.needsService : AssetCondition.operational;
                  await state.saveFixedAsset(asset.copyWith(condition: newCond));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          newCond == AssetCondition.operational
                              ? '${asset.name} ${state.tr('skMarkedOperational')}'
                              : '${asset.name} ${state.tr('skFlaggedRepair')}',
                        ),
                        backgroundColor: newCond == AssetCondition.operational ? Colors.green : Colors.amber.shade800,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
                icon: Icon(
                  isOperational ? PhosphorIconsRegular.wrench : PhosphorIconsFill.checkCircle,
                  size: 14,
                ),
                label: Text(
                  isOperational ? state.tr('markNeedsRepair') : state.tr('markOperational'),
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                ),
                style: deskFilledStyle(isOperational ? Colors.amber.shade800 : Colors.green.shade700),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => _showUpdateAssetConditionDialog(context, state, asset),
                icon: const Icon(PhosphorIconsRegular.slidersHorizontal, size: 14),
                label: Text(state.tr('editAssetDetails'), style: const TextStyle(fontSize: 12.5)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  side: const BorderSide(color: AppColors.cardBorder),
                  foregroundColor: Colors.white70,
                ),
              ),
              if (state.isSuperAdmin) ...[
                const SizedBox(width: 6),
                IconButton(
                  icon: const Icon(PhosphorIconsRegular.trashSimple, size: 17, color: Colors.redAccent),
                  tooltip: state.tr('skSuperDelete'),
                  onPressed: () => _showDeleteAssetDialog(context, state, asset),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // DIALOGS & ACTION HANDLERS
  // ==========================================

  void _showReceiverSelectionDialog(BuildContext context, dynamic state) {
    final staff = state.staff as List;
    // Only staff saved as Washer.
    final washerStaff = staff.where((s) => s.isWasher as bool).toList();

    final customCtrl = TextEditingController(text: _selectedReceiver);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true, // fits small phones and an open keyboard
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Row(
          children: [
            const Icon(PhosphorIconsRegular.userFocus, color: Color(0xFF14B8A6), size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(state.tr('receiverLabel'), style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(state.tr('skSelectLeader'), style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  'Washer Team Leader',
                  ...washerStaff.map((s) => s.name.toString()),
                ].map((name) {
                  final isSel = _selectedReceiver == name;
                  return ActionChip(
                    label: Text(name, style: TextStyle(color: isSel ? Colors.white : Colors.white70, fontSize: 12.5, fontWeight: isSel ? FontWeight.w800 : FontWeight.w600)),
                    backgroundColor: isSel ? const Color(0xFF0D9488) : const Color(0xFF0F172A),
                    onPressed: () {
                      setState(() => _selectedReceiver = name);
                      Navigator.pop(ctx);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: customCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 12.5),
                decoration: InputDecoration(
                  labelText: state.tr('skCustomReceiver'),
                  labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  filled: true,
                  fillColor: const Color(0xFF0F172A),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(state.tr('cancel'), style: const TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            onPressed: () {
              if (customCtrl.text.trim().isNotEmpty) {
                setState(() => _selectedReceiver = customCtrl.text.trim());
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9488), foregroundColor: Colors.white),
            child: Text(state.tr('skSetReceiver')),
          ),
        ],
      ),
    );
  }

  void _showSlowItemExchangeDialog(BuildContext context, dynamic state, ConsumableItem item) {
    final qtyCtrl = TextEditingController(text: '1.0');
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true, // fits small phones and an open keyboard
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Row(
          children: [
            const Icon(PhosphorIconsRegular.arrowsLeftRight, color: Color(0xFF14B8A6), size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${state.tr('skExchangeWord')}: ${item.name}',
                style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${state.tr('skCurrentStock')}: ${item.currentStock.toStringAsFixed(1)} ${item.unit} • ${state.tr('skReceiverWord')}: $_selectedReceiver',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: qtyCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  labelText: '${state.tr('skQtyExchanged')} (${item.unit})',
                  labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  filled: true,
                  fillColor: const Color(0xFF0F172A),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  labelText: state.tr('skNotesOptional'),
                  labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  filled: true,
                  fillColor: const Color(0xFF0F172A),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(state.tr('cancel'), style: const TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            onPressed: () async {
              final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0.0;
              if (qty <= 0) return;
              await state.exchangeConsumableEmptyForNew(
                itemId: item.id,
                quantity: qty,
                washerTeamLeaderName: _selectedReceiver,
                notes: notesCtrl.text.trim(),
              );
              if (context.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.tr('exchangeSuccessMsg')), backgroundColor: const Color(0xFF0D9488)),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9488), foregroundColor: Colors.white),
            child: Text(state.tr('confirmExchangeBtn'), style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _showInitialFloatDialog(BuildContext context, dynamic state, List<ConsumableItem> items) {
    if (items.isEmpty) return;
    String selectedItemId = items.first.id;
    final qtyCtrl = TextEditingController(text: '1.0');
    final receiverCtrl = TextEditingController(text: _selectedReceiver);
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final selItem = items.firstWhere((c) => c.id == selectedItemId, orElse: () => items.first);
          return AlertDialog(
            scrollable: true, // fits small phones and an open keyboard
            backgroundColor: const Color(0xFF1E293B),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            title: Row(
              children: [
                const Icon(PhosphorIconsRegular.listPlus, color: Color(0xFF38BDF8), size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(state.tr('issueInitialFloat'), style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
            content: SizedBox(
              width: 380,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(state.tr('skSelectItemIssue'), style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                                        isExpanded: true,
value: selectedItemId,
                    dropdownColor: const Color(0xFF0F172A),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFF0F172A),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                    items: items.map((c) => DropdownMenuItem(value: c.id, child: Text('${c.name} (${c.currentStock.toStringAsFixed(1)} ${c.unit})', maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => selectedItemId = val);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: qtyCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      labelText: '${state.tr('skQtyToIssue')} (${selItem.unit})',
                      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      filled: true,
                      fillColor: const Color(0xFF0F172A),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: receiverCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      labelText: state.tr('skReceiverName'),
                      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      filled: true,
                      fillColor: const Color(0xFF0F172A),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: notesCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      labelText: state.tr('skNotesFloat'),
                      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      filled: true,
                      fillColor: const Color(0xFF0F172A),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(state.tr('cancel'), style: const TextStyle(color: Colors.white60)),
              ),
              ElevatedButton(
                onPressed: () async {
                  final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0.0;
                  if (qty <= 0) return;
                  await state.issueInitialFloat(
                    itemId: selectedItemId,
                    quantity: qty,
                    receiverName: receiverCtrl.text.trim().isNotEmpty ? receiverCtrl.text.trim() : 'Washer Team Leader',
                    notes: notesCtrl.text.trim(),
                  );
                  if (context.mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${state.tr('skIssued')} $qty ${selItem.unit} ${state.tr('skOf')} ${selItem.name} ${state.tr('skSuccessfully')}'), backgroundColor: const Color(0xFF0D9488)),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9488), foregroundColor: Colors.white),
                child: Text(state.tr('skConfirmIssue'), style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showReceiveDeliveryForAnyItemDialog(BuildContext context, dynamic state, List<ConsumableItem> items) {
    if (items.isEmpty) return;
    String selectedItemId = items.first.id;
    final qtyCtrl = TextEditingController();
    final costCtrl = TextEditingController();
    final supplierCtrl = TextEditingController(text: 'Local Bishoftu Supplier');
    String? invoiceName;
    String? invoiceBase64;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final selItem = items.firstWhere((c) => c.id == selectedItemId, orElse: () => items.first);
          final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0.0;
          final unitCost = double.tryParse(costCtrl.text.trim()) ?? selItem.unitCostEtb;
          final totalCost = qty * unitCost;

          return AlertDialog(
            backgroundColor: const Color(0xFF1E293B),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            title: Row(
              children: [
                const Icon(PhosphorIconsRegular.storefront, color: Colors.greenAccent, size: 20),
                const SizedBox(width: 8),
                Text(state.tr('receiveDeliveryBtn'), style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
              ],
            ),
            content: SizedBox(
              width: 380,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(state.tr('skSelectItemReceived'), style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                                            isExpanded: true,
value: selectedItemId,
                      dropdownColor: const Color(0xFF0F172A),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFF0F172A),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                      items: items.map((c) => DropdownMenuItem(value: c.id, child: Text('${c.name} (${c.unit})', maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedItemId = val;
                            costCtrl.text = items.firstWhere((c) => c.id == val, orElse: () => items.first).unitCostEtb.toStringAsFixed(0);
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: qtyCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setDialogState(() {}),
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: '${state.tr('skQtyToAdd')} (${selItem.unit}) *',
                        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        filled: true,
                        fillColor: const Color(0xFF0F172A),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: costCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setDialogState(() {}),
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: state.tr('skUnitCostReq'),
                        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        filled: true,
                        fillColor: const Color(0xFF0F172A),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(state.tr('skTotalCalculated'), style: TextStyle(color: Colors.greenAccent, fontSize: 12.5, fontWeight: FontWeight.w700)),
                          Text(CurrencyFormatter.format(totalCost), style: const TextStyle(color: Colors.greenAccent, fontSize: 13.5, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: supplierCtrl,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: state.tr('skSupplierVendor'),
                        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        filled: true,
                        fillColor: const Color(0xFF0F172A),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: () {
                        ImagePickerHelper.pickImage(onPicked: (img) {
                          setDialogState(() {
                            invoiceName = img.name;
                            invoiceBase64 = img.base64Data;
                          });
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: invoiceName != null ? Colors.green.withValues(alpha: 0.15) : const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: invoiceName != null ? Colors.green : AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            Icon(invoiceName != null ? PhosphorIconsFill.checkCircle : PhosphorIconsRegular.camera, size: 16, color: invoiceName != null ? Colors.greenAccent : AppColors.textSecondary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                invoiceName ?? state.tr('skAttachSlip'),
                                style: TextStyle(color: invoiceName != null ? Colors.greenAccent : AppColors.textSecondary, fontSize: 12.5),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(state.tr('cancel'), style: const TextStyle(color: Colors.white60)),
              ),
              ElevatedButton(
                onPressed: () async {
                  final validQty = double.tryParse(qtyCtrl.text.trim()) ?? 0.0;
                  final validCost = double.tryParse(costCtrl.text.trim()) ?? selItem.unitCostEtb;
                  if (validQty <= 0) return;
                  await state.receiveStock(
                    itemId: selectedItemId,
                    quantity: validQty,
                    unitCostEtb: validCost,
                    supplier: supplierCtrl.text.trim().isNotEmpty ? supplierCtrl.text.trim() : 'Local Supplier',
                    unit: selItem.unit,
                    invoiceScreenshot: invoiceBase64,
                  );
                  if (context.mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${state.tr('skReceived')} $validQty ${selItem.unit} ${state.tr('skOf')} ${selItem.name} ${state.tr('skSuccessfully')}'), backgroundColor: Colors.green),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white),
                child: Text(state.tr('skConfirmReceive'), style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showReceiveStockDialog(BuildContext context, dynamic state, ConsumableItem item) {
    final qtyCtrl = TextEditingController();
    final costCtrl = TextEditingController(text: item.unitCostEtb > 0 ? item.unitCostEtb.toStringAsFixed(0) : '');
    final supplierCtrl = TextEditingController();
    String? invoiceName;
    String? invoiceBase64;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0.0;
          final unitCost = double.tryParse(costCtrl.text.trim()) ?? item.unitCostEtb;
          final totalCost = qty * unitCost;

          return AlertDialog(
            backgroundColor: const Color(0xFF1E293B),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            title: Text('${state.tr('skReceiveWord')}: ${item.name}', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
            content: SizedBox(
              width: 380,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: qtyCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setDialogState(() {}),
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: '${state.tr('skQtyToAdd')} (${item.unit}) *',
                        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        filled: true,
                        fillColor: const Color(0xFF0F172A),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: costCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setDialogState(() {}),
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: state.tr('skUnitCostReq'),
                        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        filled: true,
                        fillColor: const Color(0xFF0F172A),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(state.tr('skTotalCost'), style: TextStyle(color: Colors.greenAccent, fontSize: 12.5, fontWeight: FontWeight.w700)),
                          Text(CurrencyFormatter.format(totalCost), style: const TextStyle(color: Colors.greenAccent, fontSize: 13.5, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: supplierCtrl,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: state.tr('skSupplierName'),
                        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        filled: true,
                        fillColor: const Color(0xFF0F172A),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: () {
                        ImagePickerHelper.pickImage(onPicked: (img) {
                          setDialogState(() {
                            invoiceName = img.name;
                            invoiceBase64 = img.base64Data;
                          });
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: invoiceName != null ? Colors.green.withValues(alpha: 0.15) : const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: invoiceName != null ? Colors.green : AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            Icon(invoiceName != null ? PhosphorIconsFill.checkCircle : PhosphorIconsRegular.camera, size: 16, color: invoiceName != null ? Colors.greenAccent : AppColors.textSecondary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                invoiceName ?? state.tr('skAttachNote'),
                                style: TextStyle(color: invoiceName != null ? Colors.greenAccent : AppColors.textSecondary, fontSize: 12.5),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(state.tr('cancel'), style: const TextStyle(color: Colors.white60)),
              ),
              ElevatedButton(
                onPressed: () async {
                  final validQty = double.tryParse(qtyCtrl.text.trim()) ?? 0.0;
                  final validCost = double.tryParse(costCtrl.text.trim()) ?? item.unitCostEtb;
                  if (validQty <= 0) return;
                  await state.receiveStock(
                    itemId: item.id,
                    quantity: validQty,
                    unitCostEtb: validCost,
                    supplier: supplierCtrl.text.trim().isNotEmpty ? supplierCtrl.text.trim() : 'Local Supplier',
                    unit: item.unit,
                    invoiceScreenshot: invoiceBase64,
                  );
                  if (context.mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${state.tr('skReceived')} $validQty ${item.unit} ${state.tr('skSuccessfully')}'), backgroundColor: Colors.green),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white),
                child: Text(state.tr('skConfirmReceive'), style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddConsumableDialog(BuildContext context, dynamic state) {
    final nameCtrl = TextEditingController();
    final amharicCtrl = TextEditingController();
    final categoryCtrl = TextEditingController(text: 'Wash Station Core');
    final unitCtrl = TextEditingController(text: 'Liters');
    final stockCtrl = TextEditingController(text: '10');
    final minCtrl = TextEditingController(text: '5');
    final costCtrl = TextEditingController(text: '250');
    String group = ConsumableItem.groupWash;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setDlg) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(state.tr('skAddConsumable'), style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: InputDecoration(labelText: state.tr('skNameEn'), labelStyle: TextStyle(color: AppColors.textSecondary))),
              const SizedBox(height: 8),
              TextField(controller: amharicCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: InputDecoration(labelText: state.tr('skNameAm'), labelStyle: TextStyle(color: AppColors.textSecondary))),
              const SizedBox(height: 8),
              TextField(controller: categoryCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: InputDecoration(labelText: state.tr('skCategory'), labelStyle: TextStyle(color: AppColors.textSecondary))),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                key: const Key('sk_add_group'),
                value: group, // ignore: deprecated_member_use
                dropdownColor: const Color(0xFF1E293B),
                isExpanded: true,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(labelText: state.tr('skUsedFor'), labelStyle: TextStyle(color: AppColors.textSecondary)),
                items: [
                  for (final g in ConsumableItem.groups)
                    DropdownMenuItem(value: g, child: Text(state.tr(_groupKey(g)), overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setDlg(() => group = v ?? group),
              ),
              const SizedBox(height: 8),
              TextField(controller: unitCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: InputDecoration(labelText: state.tr('skUnitHint'), labelStyle: TextStyle(color: AppColors.textSecondary))),
              const SizedBox(height: 8),
              TextField(controller: stockCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: InputDecoration(labelText: state.tr('skInitialStock'), labelStyle: TextStyle(color: AppColors.textSecondary))),
              const SizedBox(height: 8),
              TextField(controller: minCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: InputDecoration(labelText: state.tr('skMinReorder'), labelStyle: TextStyle(color: AppColors.textSecondary))),
              const SizedBox(height: 8),
              TextField(controller: costCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: InputDecoration(labelText: state.tr('skUnitCost'), labelStyle: TextStyle(color: AppColors.textSecondary))),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('cancel'), style: const TextStyle(color: Colors.white60))),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isNotEmpty) {
                final newItem = ConsumableItem(
                  id: 'CS-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
                  name: nameCtrl.text.trim(),
                  nameAmharic: amharicCtrl.text.trim(),
                  category: categoryCtrl.text.trim(),
                  unit: unitCtrl.text.trim(),
                  currentStock: double.tryParse(stockCtrl.text.trim()) ?? 0.0,
                  minThreshold: double.tryParse(minCtrl.text.trim()) ?? 5.0,
                  unitCostEtb: double.tryParse(costCtrl.text.trim()) ?? 0.0,
                  usageGroup: group,
                );
                await state.saveConsumable(newItem);
              }
              if (context.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9488), foregroundColor: Colors.white),
            child: Text(state.tr('skSaveItem'), style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      )),
    );
  }

  void _showDecommissionConsumableDialog(BuildContext context, dynamic state, ConsumableItem item) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text('${state.tr('skDecommission')} ${item.name}', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(state.tr('skDecommissionInfo'), style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
            const SizedBox(height: 10),
            TextField(
              controller: reasonCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                labelText: state.tr('skDecommissionReason'),
                labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                filled: true,
                fillColor: const Color(0xFF0F172A),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('cancel'), style: const TextStyle(color: Colors.white60))),
          ElevatedButton(
            onPressed: () async {
              if (reasonCtrl.text.trim().isNotEmpty) {
                await state.decommissionConsumable(item.id, reasonCtrl.text.trim());
              }
              if (context.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade800, foregroundColor: Colors.white),
            child: const Text('Decommission'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConsumableDialog(BuildContext context, dynamic state, ConsumableItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text(state.tr('skDeleteConsumableTitle'), style: TextStyle(color: Colors.redAccent, fontSize: 15, fontWeight: FontWeight.w800)),
        content: Text('${state.tr('skDeleteConfirm')} "${item.name}"?', style: const TextStyle(color: Colors.white70, fontSize: 12)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('cancel'), style: const TextStyle(color: Colors.white60))),
          ElevatedButton(
            onPressed: () async {
              await state.deleteConsumable(item.id);
              if (context.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: Text(state.tr('skDeletePermanently')),
          ),
        ],
      ),
    );
  }

  void _showAddFixedAssetDialog(BuildContext context, dynamic state) {
    final nameCtrl = TextEditingController();
    final amharicCtrl = TextEditingController();
    final catCtrl = TextEditingController(text: 'Wash Machinery');
    final snCtrl = TextEditingController(text: 'SN-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}');
    final locCtrl = TextEditingController(text: 'Bay 1');
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(state.tr('skAddFixedAsset'), style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: InputDecoration(labelText: state.tr('skAssetNameEn'), labelStyle: TextStyle(color: AppColors.textSecondary))),
              const SizedBox(height: 8),
              TextField(controller: amharicCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: InputDecoration(labelText: state.tr('skAssetNameAm'), labelStyle: TextStyle(color: AppColors.textSecondary))),
              const SizedBox(height: 8),
              TextField(controller: catCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: InputDecoration(labelText: state.tr('skCategory'), labelStyle: TextStyle(color: AppColors.textSecondary))),
              const SizedBox(height: 8),
              TextField(controller: snCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: InputDecoration(labelText: state.tr('skSerial'), labelStyle: TextStyle(color: AppColors.textSecondary))),
              const SizedBox(height: 8),
              TextField(controller: locCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: InputDecoration(labelText: state.tr('skLocation'), labelStyle: TextStyle(color: AppColors.textSecondary))),
              const SizedBox(height: 8),
              TextField(controller: notesCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: InputDecoration(labelText: state.tr('skNotesSpecs'), labelStyle: TextStyle(color: AppColors.textSecondary))),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('cancel'), style: const TextStyle(color: Colors.white60))),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isNotEmpty) {
                final newAsset = FixedAsset(
                  id: 'FA-${(state.fixedAssets.length + 1).toString().padLeft(3, '0')}',
                  name: nameCtrl.text.trim(),
                  nameAmharic: amharicCtrl.text.trim(),
                  category: catCtrl.text.trim(),
                  serialNumber: snCtrl.text.trim(),
                  assignedLocation: locCtrl.text.trim(),
                  condition: AssetCondition.operational,
                  notes: notesCtrl.text.trim(),
                );
                await state.saveFixedAsset(newAsset);
              }
              if (context.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9488), foregroundColor: Colors.white),
            child: Text(state.tr('skSaveAsset'), style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _showUpdateAssetConditionDialog(BuildContext context, dynamic state, FixedAsset asset) {
    AssetCondition selectedCondition = asset.condition;
    final locCtrl = TextEditingController(text: asset.assignedLocation);
    final notesCtrl = TextEditingController(text: asset.notes);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: Text('${state.tr('skEdit')} ${asset.name}', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<AssetCondition>(
                value: selectedCondition,
                dropdownColor: const Color(0xFF0F172A),
                style: const TextStyle(color: Colors.white, fontSize: 12),
                decoration: InputDecoration(
                  labelText: state.tr('skCondition'),
                  labelStyle: const TextStyle(color: AppColors.textSecondary),
                  filled: true,
                  fillColor: const Color(0xFF0F172A),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                items: AssetCondition.values.map((cond) {
                  return DropdownMenuItem(value: cond, child: Text(cond.displayName));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setDialogState(() => selectedCondition = val);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: locCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  labelText: state.tr('skLocation'),
                  labelStyle: const TextStyle(color: AppColors.textSecondary),
                  filled: true,
                  fillColor: const Color(0xFF0F172A),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  labelText: state.tr('skMaintNotes'),
                  labelStyle: const TextStyle(color: AppColors.textSecondary),
                  filled: true,
                  fillColor: const Color(0xFF0F172A),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('cancel'), style: const TextStyle(color: Colors.white60))),
            ElevatedButton(
              onPressed: () async {
                final updated = asset.copyWith(
                  condition: selectedCondition,
                  assignedLocation: locCtrl.text.trim(),
                  notes: notesCtrl.text.trim(),
                );
                await state.saveFixedAsset(updated);
                if (context.mounted) Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9488), foregroundColor: Colors.white),
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteAssetDialog(BuildContext context, dynamic state, FixedAsset asset) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text(state.tr('skDeleteAssetTitle'), style: TextStyle(color: Colors.redAccent, fontSize: 15, fontWeight: FontWeight.w800)),
        content: Text('${state.tr('skDeleteConfirm')} "${asset.name}" (${asset.id})?', style: const TextStyle(color: Colors.white70, fontSize: 12)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('cancel'), style: const TextStyle(color: Colors.white60))),
          ElevatedButton(
            onPressed: () async {
              await state.deleteFixedAsset(asset.id);
              if (context.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: Text(state.tr('skDeletePermanently')),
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
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 36, color: AppColors.textSecondary),
          const SizedBox(height: 10),
          Text(msg, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  void _printExchangeReport(List<StockTransaction> exchanges) {
    PrintExportHelper.printTableReport(
      title: 'Rapid Refill (ዕቃ በዕቃ) Ledger',
      subtitle: 'BISHE Auto Care Storekeeper • Bishoftu',
      headers: ['Date', 'Item', 'Quantity', 'Unit', 'Receiver', 'Total Cost (ETB)', 'Notes'],
      rows: exchanges.map((ex) => [
        DateFormatter.formatDate(ex.date),
        ex.itemName,
        ex.quantity,
        ex.unit,
        ex.supplier,
        CurrencyFormatter.format(ex.totalCostEtb),
        ex.notes ?? '-',
      ]).toList(),
    );
  }

  void _printConsumablesReport(List<ConsumableItem> consumables) {
    PrintExportHelper.printTableReport(
      title: 'Consumables Stockroom Inventory (አላቂ እቃዎች)',
      subtitle: 'BISHE Auto Care Storekeeper • Bishoftu',
      headers: ['Item Name', 'Category', 'Current Stock', 'Unit', 'Min Threshold', 'Unit Cost (ETB)', 'Status'],
      rows: consumables.map((c) => [
        c.name,
        c.category,
        c.currentStock.toStringAsFixed(1),
        c.unit,
        c.minThreshold.toStringAsFixed(1),
        CurrencyFormatter.format(c.unitCostEtb),
        c.isLowStock ? 'LOW STOCK' : 'Healthy',
      ]).toList(),
    );
  }

  void _printFixedAssetsReport(List<FixedAsset> assets) {
    PrintExportHelper.printTableReport(
      title: 'Fixed Assets & Machinery Register (ቋሚ እቃዎች)',
      subtitle: 'BISHE Auto Care Storekeeper • Bishoftu',
      headers: ['Asset ID', 'Name', 'Category', 'Location', 'Condition', 'Notes'],
      rows: assets.map((a) => [
        a.id,
        a.name,
        a.category,
        a.assignedLocation,
        a.condition.displayName,
        a.notes,
      ]).toList(),
    );
  }

  Widget _buildRetailStockSection(BuildContext context, dynamic state, bool isMobile) {
    final retailItems = state.allRetailItems as List<RetailItem>;
    // Store stock = shop stock + items the desks gave back at closing.
    final lowRetailItems = retailItems.where((r) => state.retailStoreLow(r) == true).toList();
    final lowRetailCount = lowRetailItems.length;

    return Padding(
      padding: EdgeInsets.fromLTRB(isMobile ? 12 : 16, 10, isMobile ? 12 : 16, 0),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _showRetailShopStock ? const Color(0xFFF59E0B).withValues(alpha: 0.5) : AppColors.cardBorder,
            width: 1.2,
          ),
        ),
        child: Column(
          children: [
            Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                onTap: () => setState(() => _showRetailShopStock = !_showRetailShopStock),
                leading: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(PhosphorIconsRegular.shoppingBag, color: Color(0xFFF59E0B), size: 20),
                ),
                title: Text(
                  '${state.tr("retailStockSection")} (${retailItems.length})',
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                subtitle: Text(
                  lowRetailCount > 0 ? '$lowRetailCount ${state.tr("lowStockLabel")}' : state.tr('healthyStock'),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: lowRetailCount > 0 ? FontWeight.w700 : FontWeight.normal,
                    color: lowRetailCount > 0 ? Colors.orange : Colors.green,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (state.currentRole == UserRole.admin)
                    ElevatedButton.icon(
                      onPressed: () => _showAddOrEditRetailItemDialog(context, state),
                      icon: const Icon(PhosphorIconsRegular.plus, size: 14),
                      label: Text(
                        state.tr('addRetailItem'),
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD97706),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      _showRetailShopStock ? PhosphorIconsRegular.caretUp : PhosphorIconsRegular.caretDown,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
            if (_showRetailShopStock) ...[
              const Divider(height: 1, color: AppColors.cardBorder),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    // Low Stock Alert Notification Banner
                    if (lowRetailCount > 0)
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          children: [
                            const Icon(PhosphorIconsRegular.warning, color: Colors.orange, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${state.tr("retailLowStockAlertTitle")}: ${lowRetailItems.map((r) => "${r.localizedName(state.currentLang)} (${state.retailStoreStock(r.id)})").join(", ")}',
                                style: const TextStyle(color: Colors.orangeAccent, fontSize: 12.5, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Empty placeholder if no retail items exist yet
                    if (retailItems.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(PhosphorIconsRegular.shoppingBag, size: 36, color: Colors.white.withValues(alpha: 0.3)),
                              const SizedBox(height: 8),
                              Text(
                                state.tr('noRetailItemsAvailable'),
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                              ),
                              const SizedBox(height: 12),
                              if (state.currentRole == UserRole.admin)
                              ElevatedButton.icon(
                                onPressed: () => _showAddOrEditRetailItemDialog(context, state),
                                icon: const Icon(PhosphorIconsRegular.plus, size: 14),
                                label: Text(
                                  state.tr('addRetailItem'),
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                                ),
                                style: deskFilledStyle(const Color(0xFFD97706)),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...retailItems.map((item) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: (state.retailStoreLow(item) == true) ? Colors.orange.withValues(alpha: 0.5) : AppColors.cardBorder,
                            ),
                          ),
                          child: Row(
                            children: [
                              AutoCareAssets.buildPhotoThumbnail(
                                imageUrl: AutoCareAssets.getConsumableImage(item.name, id: item.id),
                                width: 36,
                                height: 36,
                                borderRadius: 8,
                                fallbackIcon: PhosphorIconsRegular.shoppingBag,
                                fallbackColor: const Color(0xFFF59E0B),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.localizedName(state.currentLang),
                                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (item.nameAmharic.isNotEmpty && state.currentLang != AppLanguage.am)
                                      Text(
                                        item.nameAmharic,
                                        style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.5)),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    const SizedBox(height: 2),
                                    Wrap(
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      spacing: 6,
                                      children: [
                                        Text(
                                          CurrencyFormatter.format(item.sellingPriceEtb),
                                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white),
                                        ),
                                        Text(
                                          '• ${state.tr("inStockLabel")}: ${state.retailStoreStock(item.id)}',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: (state.retailStoreLow(item) == true) ? Colors.orangeAccent : AppColors.cashGreen,
                                          ),
                                        ),
                                        if (item.unitCostEtb > 0)
                                          Text(
                                            '• ${state.tr("costShortLabel")}: ${CurrencyFormatter.format(item.unitCostEtb)}',
                                            style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.5)),
                                          ),
                                        if ((state.retailStoreLow(item) == true))
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                            decoration: BoxDecoration(
                                              color: Colors.orange.withValues(alpha: 0.2),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              state.tr('lowStockLabel'),
                                              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Colors.orangeAccent),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              if (state.currentRole == UserRole.admin)
                              IconButton(
                                icon: const Icon(PhosphorIconsRegular.pencilSimple, size: 16, color: Colors.white60),
                                tooltip: state.tr('editRetailItem'),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                onPressed: () => _showAddOrEditRetailItemDialog(context, state, existingItem: item),
                              ),
                              const SizedBox(width: 4),
                              OutlinedButton.icon(
                                key: Key('retail_hand_out_${item.id}'),
                                // Stock comes in only through purchases; here it goes out to a desk card.
                                onPressed: () => showRetailHandOutDialog(context, state, item),
                                icon: const Icon(PhosphorIconsRegular.handTap, size: 14, color: Color(0xFFF59E0B)),
                                label: Text(
                                  state.tr('rdHandOut'),
                                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFFF59E0B)),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Color(0xFFF59E0B)),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    const SizedBox(height: 6),
                    RetailDeskCardsSection(state: state),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showAddOrEditRetailItemDialog(BuildContext context, dynamic state, {RetailItem? existingItem}) {
    final isEditing = existingItem != null;
    final nameEnCtrl = TextEditingController(text: existingItem?.name ?? '');
    final nameAmCtrl = TextEditingController(text: existingItem?.nameAmharic ?? '');
    final nameOmCtrl = TextEditingController(text: existingItem?.nameOromoo ?? '');
    final priceCtrl = TextEditingController(
      text: existingItem != null ? existingItem.sellingPriceEtb.toStringAsFixed(0) : '',
    );
    final costCtrl = TextEditingController(
      text: existingItem != null && existingItem.unitCostEtb > 0
          ? existingItem.unitCostEtb.toStringAsFixed(0)
          : '',
    );
    final stockCtrl = TextEditingController(
      text: existingItem != null ? existingItem.currentStock.toString() : '10',
    );
    final thresholdCtrl = TextEditingController(
      text: existingItem != null ? existingItem.minThreshold.toString() : '3',
    );

    showDialog(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFD97706).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(PhosphorIconsRegular.shoppingBag, color: Color(0xFFF59E0B), size: 18),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isEditing ? state.tr('editRetailItem') : state.tr('addRetailItem'),
                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameEnCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  labelText: state.tr('itemNameEnLabel'),
                  labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  isDense: true,
                  filled: true,
                  fillColor: const Color(0xFF0F172A),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameAmCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  labelText: state.tr('itemNameAmLabel'),
                  labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  isDense: true,
                  filled: true,
                  fillColor: const Color(0xFF0F172A),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameOmCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  labelText: state.tr('itemNameOmLabel'),
                  labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  isDense: true,
                  filled: true,
                  fillColor: const Color(0xFF0F172A),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: state.tr('sellingPriceLabel'),
                        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                        isDense: true,
                        filled: true,
                        fillColor: const Color(0xFF0F172A),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: costCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: state.tr('unitCostEtbLabel'),
                        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                        isDense: true,
                        filled: true,
                        fillColor: const Color(0xFF0F172A),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: stockCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: state.tr('inStockLabel'),
                        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                        isDense: true,
                        filled: true,
                        fillColor: const Color(0xFF0F172A),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: thresholdCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: state.tr('minThresholdLabel'),
                        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                        isDense: true,
                        filled: true,
                        fillColor: const Color(0xFF0F172A),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dlgCtx),
            child: Text(state.tr('cancel'), style: const TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD97706),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              final nameEn = nameEnCtrl.text.trim();
              if (nameEn.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.tr('skEnterNameEn')), backgroundColor: Colors.red),
                );
                return;
              }
              final sellingPrice = double.tryParse(priceCtrl.text.trim()) ?? 0.0;
              if (sellingPrice <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.tr('skEnterPrice')), backgroundColor: Colors.red),
                );
                return;
              }
              final unitCost = double.tryParse(costCtrl.text.trim()) ?? 0.0;
              final stock = int.tryParse(stockCtrl.text.trim()) ?? 0;
              final threshold = int.tryParse(thresholdCtrl.text.trim()) ?? 3;

              final item = RetailItem(
                id: existingItem?.id ?? 'ret_${DateTime.now().millisecondsSinceEpoch}',
                name: nameEn,
                nameAmharic: nameAmCtrl.text.trim(),
                nameOromoo: nameOmCtrl.text.trim(),
                category: existingItem?.category ?? 'Retail Sales',
                sellingPriceEtb: sellingPrice,
                unitCostEtb: unitCost,
                currentStock: stock,
                minThreshold: threshold,
                isActive: true,
              );

              Navigator.pop(dlgCtx);
              await AppStateProvider.read(context).addOrUpdateRetailItem(item);

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppColors.statusCompleted,
                    content: Text('${item.localizedName(state.currentLang)} ${state.tr('skSaved')}'),
                  ),
                );
              }
            },
            child: Text(state.tr('save'), style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _showRestockRetailItemDialog(BuildContext context, dynamic state, RetailItem item) {
    final qtyCtrl = TextEditingController(text: '10');
    final costCtrl = TextEditingController(text: item.unitCostEtb > 0 ? item.unitCostEtb.toStringAsFixed(0) : '');
    final supplierCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('${state.tr("restockRetailItem")}: ${item.name}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: '${state.tr("qtyLabel")} (+)',
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: costCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: state.tr('skUnitCostOpt'),
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: supplierCtrl,
              decoration: InputDecoration(
                labelText: state.tr('skSupplierOpt'),
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dlgCtx), child: Text(state.tr('cancel'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD97706), foregroundColor: Colors.white),
            onPressed: () async {
              final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
              if (qty <= 0) return;
              final unitCost = double.tryParse(costCtrl.text.trim());
              final staff = (state.activeStaffFullName != null && (state.activeStaffFullName as String).isNotEmpty)
                  ? state.activeStaffFullName as String
                  : 'Storekeeper';
              Navigator.pop(dlgCtx);
              await AppStateProvider.read(context).restockRetailItem(
                itemId: item.id,
                addedQuantity: qty,
                unitCostEtb: unitCost,
                supplier: supplierCtrl.text.trim(),
                recordedBy: staff,
              );
            },
            child: Text(state.tr('save')),
          ),
        ],
      ),
    );
  }
}
