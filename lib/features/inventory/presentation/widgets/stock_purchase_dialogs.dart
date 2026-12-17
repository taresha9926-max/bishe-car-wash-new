import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/consumable_item.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_purchase.dart';

const Color _bg = Color(0xFF111827);
const Color _field = Color(0xFF0F172A);
const TextStyle _titleStyle = TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800);

InputDecoration _dec(String label) => InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
      filled: true,
      fillColor: _field,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      isDense: true,
    );

String _q(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

/// The deliveries the Admin recorded and the Storekeeper has not signed for yet.
Future<void> showIncomingDeliveriesDialog(BuildContext context, dynamic state) async {
  String tr(String k) => state.tr(k) as String;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AnimatedBuilder(
      animation: state,
      builder: (ctx, _) {
        final pending = state.pendingPurchases as List<StockPurchase>;
        return AlertDialog(
          backgroundColor: _bg,
          title: Text(tr('puIncomingTitle'), style: _titleStyle),
          content: SizedBox(
            width: 420,
            child: pending.isEmpty
                ? Text(tr('puNoIncoming'), key: const Key('no_incoming'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5))
                : SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final p in pending)
                          Container(
                            key: Key('incoming_${p.id}'),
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
                                Text('${p.supplier.isEmpty ? '-' : p.supplier} • ${DateFormatter.formatDate(p.createdAt)}',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
                                const SizedBox(height: 4),
                                for (final l in p.lines)
                                  Text('${l.itemName}: ${_q(l.qtyOrdered)} ${l.unit}',
                                      style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                const SizedBox(height: 6),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: FilledButton(
                                    key: Key('count_sign_${p.id}'),
                                    style: FilledButton.styleFrom(backgroundColor: Colors.green.shade700),
                                    onPressed: () => showReceivePurchaseDialog(ctx, state, p),
                                    child: Text(tr('puCountSign')),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('close')))],
        );
      },
    ),
  );
}

/// The Storekeeper counts each line and signs with her name; the stock goes up by
/// what she counted and the items are hers from then on.
Future<void> showReceivePurchaseDialog(BuildContext context, dynamic state, StockPurchase p) async {
  String tr(String k) => state.tr(k) as String;
  final ctrls = [for (final l in p.lines) TextEditingController(text: _q(l.qtyOrdered))];
  final nameCtrl = TextEditingController(text: (state.activeStaffFullName as String?) ?? '');
  final noteCtrl = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: _bg,
      title: Text('${tr('puCountSign')} • ${p.supplier}', style: _titleStyle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < p.lines.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('${p.lines[i].itemName}\n${tr('puOrdered')}: ${_q(p.lines[i].qtyOrdered)} ${p.lines[i].unit}',
                            style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 96,
                        child: TextField(
                          key: Key('purchase_count_$i'),
                          controller: ctrls[i],
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                          decoration: _dec(tr('puCounted')),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
              TextField(
                key: const Key('purchase_note'),
                controller: noteCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: _dec(tr('puNote')),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('purchase_sign_name'),
                controller: nameCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: _dec(tr('puSignName')),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('cancel'))),
        FilledButton(
          key: const Key('purchase_sign_btn'),
          style: FilledButton.styleFrom(backgroundColor: Colors.green.shade700),
          onPressed: () {
            if (nameCtrl.text.trim().isEmpty) {
              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(tr('puSignNeedName'))));
              return;
            }
            Navigator.pop(ctx, true);
          },
          child: Text(tr('puSignBtn')),
        ),
      ],
    ),
  );
  final counted = <int, double>{
    for (var i = 0; i < ctrls.length; i++) i: double.tryParse(ctrls[i].text.trim().replaceAll(',', '.')) ?? p.lines[i].qtyOrdered,
  };
  final name = nameCtrl.text.trim();
  final note = noteCtrl.text.trim();
  if (ok != true) return;
  final done = await state.receivePurchase(purchaseId: p.id, signedBy: name, counted: counted, note: note) as bool;
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(done ? tr('puSigned') : tr('puSignNeedName')),
    backgroundColor: done ? AppColors.statusCompleted : Colors.redAccent,
  ));
}

/// The Storekeeper asks to write off stock and/or take an item out of use.
/// Only the Super Admin decides (his own request is done at once).
Future<void> showWriteOffRequestDialog(BuildContext context, dynamic state, ConsumableItem item) async {
  String tr(String k) => state.tr(k) as String;
  final qtyCtrl = TextEditingController(text: '0');
  final reasonCtrl = TextEditingController();
  var outOfUse = false;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        backgroundColor: _bg,
        title: Text('${tr('woTitle')} • ${item.name}', style: _titleStyle),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${tr('skStockWord')}: ${_q(item.currentStock)} ${item.unit} • ${CurrencyFormatter.format(item.unitCostEtb)} / ${item.unit}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 10),
              TextField(
                key: const Key('wo_qty'),
                controller: qtyCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: _dec('${tr('woQty')} (${item.unit})'),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('wo_reason'),
                controller: reasonCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: _dec(tr('woReason')),
              ),
              SwitchListTile(
                key: const Key('wo_out_of_use'),
                contentPadding: EdgeInsets.zero,
                value: outOfUse,
                onChanged: (v) => setD(() => outOfUse = v),
                title: Text(tr('woOutOfUse'), style: const TextStyle(color: Colors.white, fontSize: 12.5)),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('cancel'))),
          FilledButton(
            key: const Key('wo_send'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('woSend')),
          ),
        ],
      ),
    ),
  );
  final qty = double.tryParse(qtyCtrl.text.trim().replaceAll(',', '.')) ?? 0;
  final reason = reasonCtrl.text.trim();
  if (ok != true) return;
  final w = await state.requestWriteOff(itemId: item.id, qty: qty, reason: reason, takeOutOfUse: outOfUse);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(w == null ? tr('woNeedReason') : (state.isSuperAdmin == true ? tr('woDone') : tr('woSent'))),
    backgroundColor: w == null ? Colors.redAccent : AppColors.statusCompleted,
  ));
}
