import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';
import 'package:bishe_car_wash/core/utils/image_picker_helper.dart';
import 'package:bishe_car_wash/core/utils/receipt_image_helper.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/consumable_item.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_item.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_purchase.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_write_off.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/storekeeper_closing.dart';
import 'package:bishe_car_wash/features/inventory/presentation/widgets/storekeeper_closing_panel.dart' show storekeeperIssueText;

String _q(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

InputDecoration _dec(String label) => InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
      filled: true,
      fillColor: const Color(0xFF0F172A),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      isDense: true,
    );

/// A dark expandable card (own Material so the tile paints on the dark box).
Widget _shell({
  required Key key,
  required IconData icon,
  required Color color,
  required String title,
  required String subtitle,
  required bool initiallyExpanded,
  required List<Widget> children,
}) {
  return Container(
    key: key,
    margin: const EdgeInsets.only(bottom: 12),
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: const Color(0xFF111827),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withValues(alpha: 0.4)),
    ),
    child: Material(
      type: MaterialType.transparency,
      child: Builder(
        builder: (context) => Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          leading: Icon(icon, color: color, size: 22),
          title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5)),
          subtitle: Text(subtitle, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
      ),
    ),
  );
}

/// Purchases: the Admin records what was bought; each one waits until the Storekeeper
/// counts and signs. A count different from the purchase is shown in red.
/// The Accountant sees the list (read only).
class StockPurchasesCard extends StatelessWidget {
  final dynamic state;
  final bool initiallyExpanded;
  const StockPurchasesCard({super.key, required this.state, this.initiallyExpanded = false});

  String _t(String k) => state.tr(k) as String;

  @override
  Widget build(BuildContext context) {
    final list = state.stockPurchases as List<StockPurchase>;
    final pending = list.where((p) => p.isPending).length;
    final diffs = list.where((p) => p.hasDifference).length;
    final canRecord = state.currentRole == UserRole.admin;
    return _shell(
      key: const Key('stock_purchases_card'),
      icon: PhosphorIconsRegular.shoppingCart,
      color: const Color(0xFF38BDF8),
      title: '${_t('puTitle')} (${list.length})',
      subtitle: diffs > 0
          ? '$diffs ${_t('puDifference')}'
          : (pending > 0 ? '$pending ${_t('puPending')}' : _t('healthyStock')),
      initiallyExpanded: initiallyExpanded,
      children: [
        if (canRecord)
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              key: const Key('record_purchase_btn'),
              onPressed: () => showRecordPurchaseDialog(context, state),
              icon: const Icon(PhosphorIconsRegular.plus, size: 16),
              label: Text(_t('puRecordBtn')),
            ),
          ),
        const SizedBox(height: 8),
        if (list.isEmpty) Text(_t('puNone'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        for (final p in list.take(40)) _row(context, p),
      ],
    );
  }

  Widget _row(BuildContext context, StockPurchase p) {
    final color = p.isPending ? Colors.orangeAccent : (p.hasDifference ? Colors.redAccent : AppColors.cashGreen);
    return Container(
      key: Key('purchase_row_${p.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('${p.supplier.isEmpty ? '-' : p.supplier} • ${DateFormatter.formatDate(p.createdAt)}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
              ),
              Text(CurrencyFormatter.format(p.totalCost),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
            ],
          ),
          const SizedBox(height: 4),
          for (final l in p.lines)
            Text(
              p.isReceived
                  ? '${l.itemName}: ${_t('puOrdered')} ${_q(l.qtyOrdered)} • ${_t('puCounted')} ${_q(l.qtyReceived ?? 0)} ${l.unit}'
                  : '${l.itemName}: ${_q(l.qtyOrdered)} ${l.unit} × ${CurrencyFormatter.format(l.unitCost)}',
              style: TextStyle(
                color: p.isReceived && l.difference.abs() > 0.0001 ? Colors.redAccent : Colors.white70,
                fontSize: 12,
              ),
            ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  p.isPending
                      ? _t('puPending')
                      : '${_t('puReceived')}: ${p.receivedBy ?? '-'}${p.receivedAt != null ? ' • ${DateFormatter.formatDate(p.receivedAt!)}' : ''}'
                          '${(p.receiveNote ?? '').isNotEmpty ? ' • ${p.receiveNote}' : ''}',
                  style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w700),
                ),
              ),
              if (p.hasInvoice)
                TextButton(
                  onPressed: () => _showInvoice(context, p),
                  child: Text(_t('puViewInvoice'), style: const TextStyle(fontSize: 12)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showInvoice(BuildContext context, StockPurchase p) async {
    final img = await state.stockPurchaseInvoice(p.id) as String?;
    if (!context.mounted || img == null || img.isEmpty) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(child: InteractiveViewer(child: ReceiptImageHelper.buildImage(img))),
    );
  }
}

/// The Admin records a purchase: supplier, items (store or shop), quantities, unit cost,
/// optional invoice photo. Nothing changes in the store until the Storekeeper signs.
/// [preselect]: store item ids to start with (e.g. from an item below its minimum).
Future<void> showRecordPurchaseDialog(BuildContext context, dynamic state, {List<String> preselect = const []}) async {
  String tr(String k) => state.tr(k) as String;
  final consumables = (state.consumables as List<ConsumableItem>).where((c) => !c.isDecommissioned).toList();
  final retail = (state.allRetailItems as List<RetailItem>).toList();
  final options = <String, (String, String, String, double)>{
    for (final c in consumables) 'c:${c.id}': (StockPurchaseLine.consumable, c.name, c.unit, c.unitCostEtb),
    for (final r in retail) 'r:${r.id}': (StockPurchaseLine.retail, '${r.name} (${tr('puShop')})', 'pcs', r.unitCostEtb),
  };
  final supplierCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  String? invoice;
  final rows = <({TextEditingController qty, TextEditingController cost})>[];
  void addRow() => rows.add((qty: TextEditingController(), cost: TextEditingController()));
  final picked = <int, String>{};
  for (final id in preselect) {
    final key = options.containsKey('c:$id') ? 'c:$id' : (options.containsKey('r:$id') ? 'r:$id' : null);
    if (key == null || picked.containsValue(key)) continue;
    addRow();
    picked[rows.length - 1] = key;
    final cost = options[key]!.$4;
    if (cost > 0) rows.last.cost.text = cost.toStringAsFixed(0);
  }
  if (rows.isEmpty) addRow();

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        backgroundColor: const Color(0xFF111827),
        title: Text(tr('puRecordBtn'), style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  key: const Key('purchase_supplier'),
                  controller: supplierCtrl,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: _dec(tr('puSupplier')),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < rows.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      children: [
                        DropdownButtonFormField<String>(
                          key: Key('purchase_item_$i'),
                          isExpanded: true,
                          value: picked[i],
                          dropdownColor: const Color(0xFF0F172A),
                          style: const TextStyle(color: Colors.white, fontSize: 12.5),
                          decoration: _dec(tr('puItem')),
                          items: [
                            for (final e in options.entries)
                              DropdownMenuItem(value: e.key, child: Text(e.value.$2, maxLines: 1, overflow: TextOverflow.ellipsis)),
                          ],
                          onChanged: (v) => setD(() {
                            if (v == null) return;
                            picked[i] = v;
                            final cost = options[v]!.$4;
                            if (rows[i].cost.text.trim().isEmpty && cost > 0) rows[i].cost.text = cost.toStringAsFixed(0);
                          }),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                key: Key('purchase_qty_$i'),
                                controller: rows[i].qty,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: const TextStyle(color: Colors.white, fontSize: 13),
                                decoration: _dec('${tr('puQty')}${picked[i] != null ? ' (${options[picked[i]]!.$3})' : ''}'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                key: Key('purchase_cost_$i'),
                                controller: rows[i].cost,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: const TextStyle(color: Colors.white, fontSize: 13),
                                decoration: _dec(tr('puUnitCost')),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                TextButton.icon(
                  key: const Key('purchase_add_line'),
                  onPressed: () => setD(addRow),
                  icon: const Icon(PhosphorIconsRegular.plus, size: 15),
                  label: Text(tr('puAddLine')),
                ),
                TextField(
                  controller: noteCtrl,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: _dec(tr('puNote')),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => ImagePickerHelper.pickImage(onPicked: (img) => setD(() => invoice = img.base64Data)),
                  icon: Icon(invoice == null ? PhosphorIconsRegular.camera : PhosphorIconsFill.checkCircle, size: 15),
                  label: Text(invoice == null ? tr('puInvoice') : tr('puInvoiceAttached')),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('cancel'))),
          FilledButton(key: const Key('purchase_save'), onPressed: () => Navigator.pop(ctx, true), child: Text(tr('puSave'))),
        ],
      ),
    ),
  );
  final lines = <StockPurchaseLine>[];
  for (var i = 0; i < rows.length; i++) {
    final k = picked[i];
    final qty = double.tryParse(rows[i].qty.text.trim().replaceAll(',', '.')) ?? 0;
    final cost = double.tryParse(rows[i].cost.text.trim().replaceAll(',', '.')) ?? 0;
    if (k == null || qty <= 0) continue;
    final o = options[k]!;
    lines.add(StockPurchaseLine(
      kind: o.$1,
      itemId: k.substring(2),
      itemName: o.$1 == StockPurchaseLine.retail ? o.$2.replaceAll(' (${tr('puShop')})', '') : o.$2,
      unit: o.$3,
      qtyOrdered: o.$1 == StockPurchaseLine.retail ? qty.roundToDouble() : qty,
      unitCost: cost,
    ));
  }
  final supplier = supplierCtrl.text.trim();
  final note = noteCtrl.text.trim();
  if (ok != true) return;
  if (lines.isEmpty) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('puNoLines'))));
    return;
  }
  final p = await state.recordStockPurchase(supplier: supplier, lines: lines, note: note, invoicePhoto: invoice);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(p == null ? tr('puNoLines') : tr('puSaved')),
    backgroundColor: p == null ? Colors.redAccent : AppColors.statusCompleted,
  ));
}

/// Write-off requests from the Storekeeper. Only the Super Admin approves or rejects.
class StockWriteOffsCard extends StatelessWidget {
  final dynamic state;
  final bool initiallyExpanded;
  const StockWriteOffsCard({super.key, required this.state, this.initiallyExpanded = false});

  String _t(String k) => state.tr(k) as String;

  @override
  Widget build(BuildContext context) {
    final list = state.stockWriteOffs as List<StockWriteOff>;
    final pending = list.where((w) => w.isPending).toList();
    final isSuper = state.isSuperAdmin == true;
    return _shell(
      key: const Key('stock_write_offs_card'),
      icon: PhosphorIconsRegular.archive,
      color: Colors.orangeAccent,
      title: '${_t('woListTitle')} (${pending.length})',
      subtitle: pending.isEmpty ? _t('woNone') : (isSuper ? '${pending.length} ${_t('woWaiting')}' : _t('woOnlySuper')),
      initiallyExpanded: initiallyExpanded || pending.isNotEmpty,
      children: [
        if (list.isEmpty) Text(_t('woNone'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        for (final w in list.take(30))
          Container(
            key: Key('write_off_row_${w.id}'),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${w.itemName}${w.qty > 0 ? ' • ${_q(w.qty)} ${w.unit} (${CurrencyFormatter.format(w.cost)})' : ''}${w.takeOutOfUse ? ' • ${_t('woOutOfUseShort')}' : ''}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5),
                ),
                Text('${w.reason} • ${w.requestedBy} • ${DateFormatter.formatDate(w.requestedAt)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 4),
                if (w.isPending && isSuper)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        key: Key('wo_reject_${w.id}'),
                        onPressed: () => state.decideWriteOff(w.id, approve: false),
                        child: Text(_t('woReject'), style: const TextStyle(color: Colors.redAccent)),
                      ),
                      const SizedBox(width: 6),
                      FilledButton(
                        key: Key('wo_approve_${w.id}'),
                        onPressed: () => state.decideWriteOff(w.id, approve: true),
                        child: Text(_t('woApprove')),
                      ),
                    ],
                  )
                else
                  Text(
                    w.isPending
                        ? _t('woWaiting')
                        : '${w.status == StockWriteOff.approved ? _t('woApproved') : _t('woRejected')}: ${w.decidedBy ?? '-'}',
                    style: TextStyle(
                      color: w.isPending ? Colors.orangeAccent : (w.status == StockWriteOff.approved ? AppColors.cashGreen : Colors.redAccent),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The Storekeeper's daily closings: open items in orange, the signed stock card photo.
class StorekeeperClosingsCard extends StatelessWidget {
  final dynamic state;
  final bool initiallyExpanded;
  const StorekeeperClosingsCard({super.key, required this.state, this.initiallyExpanded = false});

  String _t(String k) => state.tr(k) as String;

  @override
  Widget build(BuildContext context) {
    final list = state.storekeeperClosings as List<StorekeeperClosing>;
    final withIssues = list.where((c) => c.issues.isNotEmpty).length;
    return _shell(
      key: const Key('storekeeper_closings_card'),
      icon: PhosphorIconsRegular.lock,
      color: const Color(0xFF0D9488),
      title: '${_t('skcListTitle')} (${list.length})',
      subtitle: state.storekeeperClosingToday != null ? _t('skcClosedToday') : _t('skcNotClosed'),
      initiallyExpanded: initiallyExpanded || withIssues > 0,
      children: [
        if (list.isEmpty) Text(_t('skcNone'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        for (final c in list.take(30))
          Container(
            key: Key('skc_row_${c.id}'),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: (c.issues.isEmpty ? AppColors.cashGreen : Colors.orangeAccent).withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${DateFormatter.formatDate(c.closedAt)} • ${c.closedBy}${c.headWasher.isNotEmpty ? ' • ${_t('skcHeadWasher')}: ${c.headWasher}' : ''}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
                Text(
                  '${_t('skcSoapTitle')}: ${_q(((c.summary['soap_used'] as num?) ?? 0).toDouble())} • '
                  '${_t('skcDeliveriesTitle')}: ${c.summary['deliveries_signed'] ?? 0} • '
                  '${_t('skcLowTitle')}: ${((c.summary['low_items'] as List?) ?? const []).length}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                for (final i in c.issues)
                  Text('• ${storekeeperIssueText(state, i)}', style: const TextStyle(color: Colors.orangeAccent, fontSize: 12)),
                if (c.note.isNotEmpty) Text(c.note, style: const TextStyle(color: Colors.white60, fontSize: 12)),
                if (c.hasSheet)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => _showSheet(context, c.id),
                      child: Text(_t('skcViewSheet'), style: const TextStyle(fontSize: 12)),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _showSheet(BuildContext context, String id) async {
    final img = await state.storekeeperClosingSheet(id) as String?;
    if (!context.mounted || img == null || img.isEmpty) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(child: InteractiveViewer(child: ReceiptImageHelper.buildImage(img))),
    );
  }
}
