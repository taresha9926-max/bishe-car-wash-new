part of 'storekeeper_dashboard_screen.dart';

// More of the screen's sections (see the main file).
// ignore_for_file: invalid_use_of_protected_member

extension _StorekeeperStock on _StorekeeperDashboardScreenState {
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
                  if (state.isAdminRole as bool)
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
              if (state.isAdminRole as bool) ...[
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
              ] else if (isOperational &&
                  !(state.requestedItemIds as Set<String>).contains(StoreRequest.assetRepairId(asset.id)))
                ElevatedButton.icon(
                  key: ValueKey('sk_asset_repair_${asset.id}'),
                  onPressed: () async {
                    final sent = await state.sendAssetRepairRequest(asset);
                    if (context.mounted && sent != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${asset.name}: ${state.tr('assetRepairRequestSent')}'),
                          backgroundColor: Colors.amber.shade800,
                        ),
                      );
                    }
                  },
                  icon: const Icon(PhosphorIconsRegular.wrench, size: 14),
                  label: Text(state.tr('markNeedsRepair'),
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                  style: deskFilledStyle(Colors.amber.shade800),
                )
              else if (isOperational)
                Text(state.tr('assetRepairRequested'),
                    style: const TextStyle(color: Color(0xFF34D399), fontSize: 12, fontWeight: FontWeight.w700)),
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
}
