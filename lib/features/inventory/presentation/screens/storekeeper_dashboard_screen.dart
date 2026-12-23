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
import '../../domain/models/store_request.dart';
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

part 'storekeeper_dashboard_sections.dart';
part 'storekeeper_dashboard_stock.dart';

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



  // ==========================================
  // TAB 1: 🔄 RAPID REFILL DESK (ዕቃ በዕቃ መመዝገቢያ)
  // ==========================================


  /// Stock compared with 3× its reorder level (0 = empty, 1/3 = at reorder level).
  double _stockRatio(ConsumableItem c) {
    if (c.currentStock <= 0) return 0;
    if (c.minThreshold <= 0) return 1;
    return (c.currentStock / (c.minThreshold * 3)).clamp(0.0, 1.0);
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



  // ==========================================
  // TAB 3: 🛠️ FIXED ASSETS (የመሳሪያዎች ሁኔታ)
  // ==========================================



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


}
