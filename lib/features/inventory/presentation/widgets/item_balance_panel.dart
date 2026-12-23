import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';
import 'package:bishe_car_wash/core/widgets/app_date_picker.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/consumable_item.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/store_request.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';

String _q(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

/// Storekeeper: one screen for every store item: full in the store, with the head washer,
/// empties kept, used in a chosen period. Tap an item for its history with running
/// balances. Low items can be sent to the Admin (one or several).
class ItemBalancePanel extends StatefulWidget {
  final dynamic state;
  final bool isMobile;
  /// Opens the existing Exchange (or, for maintenance items, Issue) dialog.
  final void Function(ConsumableItem item) onAction;
  const ItemBalancePanel({super.key, required this.state, required this.onAction, this.isMobile = false});

  @override
  State<ItemBalancePanel> createState() => _ItemBalancePanelState();
}

class _ItemBalancePanelState extends State<ItemBalancePanel> {
  late DateTime _from;
  late DateTime _to;
  bool _selecting = false;
  final Set<String> _picked = {};
  String _filter = 'all'; // all | low

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _from = DateTime(now.year, now.month, 1);
    _to = DateTime(now.year, now.month, now.day);
  }

  dynamic get state => widget.state;
  String tr(String k) => state.tr(k) as String;

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final r = await AppDatePicker.pickDateRange(
      context,
      firstDate: DateTime(now.year - 1),
      lastDate: now,
      initialDateRange: DateTimeRange(start: _from, end: _to),
    );
    if (r != null) setState(() {
      _from = r.start;
      _to = r.end;
    });
  }

  Future<void> _send(List<String> ids) async {
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('lsNotifyTitle')),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${tr('lsItemsSelected')}: ${ids.length}'),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('ls_note'),
            controller: note,
            decoration: InputDecoration(labelText: tr('lsNoteOptional')),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('cancel'))),
          FilledButton(
            key: const ValueKey('ls_send_confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('lsSend')),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final r = await state.sendStoreRequest(ids, note: note.text);
    if (!context.mounted) return;
    setState(() {
      _selecting = false;
      _picked.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(r == null ? tr('lsSendFailed') : tr('lsSentOk'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = (state.itemBalances(from: _from, to: _to) as List).cast<ItemBalance>();
    final requested = state.requestedItemIds as Set<String>;
    final lowCount = all.where((b) => b.item.isLowStock).length;
    final rows = _filter == 'low' ? all.where((b) => b.item.isLowStock).toList() : all;
    final pad = widget.isMobile ? 12.0 : 24.0;

    return Column(children: [
      Expanded(
        child: ListView(
          padding: EdgeInsets.fromLTRB(pad, pad, pad, 12),
          children: [
            Text(tr('ibHint'), style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              OutlinedButton.icon(
                key: const ValueKey('ib_range'),
                onPressed: _pickRange,
                icon: const Icon(PhosphorIconsRegular.calendarBlank, size: 16),
                label: Text('${tr('ibUsed')}: ${DateFormatter.formatRange(_from, _to)}'),
              ),
              ChoiceChip(
                key: const ValueKey('ib_filter_all'),
                label: Text(tr('ibAllItems')),
                selected: _filter == 'all',
                onSelected: (_) => setState(() => _filter = 'all'),
              ),
              ChoiceChip(
                key: const ValueKey('ib_filter_low'),
                label: Text('${tr('storeLowStock')} ($lowCount)'),
                selected: _filter == 'low',
                onSelected: (_) => setState(() => _filter = 'low'),
              ),
              if (lowCount > 0)
                FilledButton.icon(
                  key: const ValueKey('ib_select_mode'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _selecting ? AppColors.textSecondary : const Color(0xFFF59E0B),
                  ),
                  onPressed: () => setState(() {
                    _selecting = !_selecting;
                    _picked.clear();
                    if (_selecting) {
                      _filter = 'low';
                      _picked.addAll(all.where((b) => b.item.isLowStock && !requested.contains(b.item.id)).map((b) => b.item.id));
                    }
                  }),
                  icon: Icon(_selecting ? PhosphorIconsRegular.x : PhosphorIconsRegular.bellRinging, size: 16),
                  label: Text(_selecting ? tr('cancel') : tr('lsNotifyAdmin')),
                ),
            ]),
            const SizedBox(height: 12),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(child: Text(tr('ibNothing'), style: const TextStyle(color: AppColors.textSecondary))),
              ),
            for (final b in rows) _row(context, b, requested.contains(b.item.id)),
          ],
        ),
      ),
      if (_selecting)
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(pad, 6, pad, 10),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const ValueKey('ls_send_selected'),
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFF59E0B), padding: const EdgeInsets.all(14)),
                onPressed: _picked.isEmpty ? null : () => _send(_picked.toList()),
                icon: const Icon(PhosphorIconsRegular.paperPlaneTilt, size: 18),
                label: Text('${tr('lsSendToAdmin')} (${_picked.length})'),
              ),
            ),
          ),
        ),
    ]);
  }

  Widget _row(BuildContext context, ItemBalance b, bool requested) {
    final item = b.item;
    final low = item.isLowStock;
    final out = item.currentStock <= 0;
    final color = out ? Colors.redAccent : (low ? Colors.amber : const Color(0xFF34D399));
    final unit = item.unit;

    Widget fig(String label, String value, Color c, {Key? key}) => Container(
          key: key,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: c.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: c.withValues(alpha: 0.35)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(label, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
            Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: c)),
          ]),
        );

    return Card(
      key: ValueKey('ib_row_${item.id}'),
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: low ? color.withValues(alpha: 0.6) : Colors.white12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _selecting
            ? (low ? () => setState(() => _picked.contains(item.id) ? _picked.remove(item.id) : _picked.add(item.id)) : null)
            : () => _showLedger(context, b),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              if (_selecting)
                Checkbox(
                  key: ValueKey('ls_pick_${item.id}'),
                  value: _picked.contains(item.id),
                  onChanged: low ? (v) => setState(() => v == true ? _picked.add(item.id) : _picked.remove(item.id)) : null,
                ),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item.name,
                      style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w700),
                      overflow: TextOverflow.ellipsis),
                  Text(
                    '${tr(_groupKey(item.group))}${low ? ' • ${tr('ibMin')} ${_q(item.minThreshold)} $unit' : ''}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ]),
              ),
              if (requested)
                Container(
                  key: ValueKey('ls_requested_${item.id}'),
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: const Color(0x3322C55E), borderRadius: BorderRadius.circular(6)),
                  child: Text(tr('lsRequested'), style: const TextStyle(fontSize: 10.5, color: Color(0xFF34D399))),
                )
              else if (low && !_selecting)
                IconButton(
                  key: ValueKey('ls_notify_${item.id}'),
                  tooltip: tr('lsNotifyAdmin'),
                  icon: const Icon(PhosphorIconsRegular.bellRinging, color: Colors.amber, size: 20),
                  onPressed: () => _send([item.id]),
                ),
              if (!_selecting)
                FilledButton(
                  key: ValueKey('ib_action_${item.id}'),
                  onPressed: out ? null : () => widget.onAction(item),
                  style: FilledButton.styleFrom(
                    backgroundColor: item.isMaintenance ? const Color(0xFF7C3AED) : const Color(0xFF0D9488),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(tr(item.isMaintenance ? 'skIssueWord' : 'skExchangeWord'),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                ),
            ]),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              fig(tr('ibInStore'), '${_q(b.inStore)} $unit', color, key: ValueKey('ib_store_${item.id}')),
              if (item.isMaintenance)
                fig(tr('ibIssuedTo'), b.issuedTo.isEmpty ? '—' : b.issuedTo.toSet().join(', '), const Color(0xFFD8B4FE))
              else ...[
                fig(tr('ibWithWasher'), _q(b.withWasher), const Color(0xFF38BDF8), key: ValueKey('ib_washer_${item.id}')),
                fig(tr('ibEmptiesKept'), _q(b.emptiesHeld), const Color(0xFFF59E0B), key: ValueKey('ib_empties_${item.id}')),
              ],
              fig(tr('ibUsed'), _q(b.usedInRange), const Color(0xFFFB7185), key: ValueKey('ib_used_${item.id}')),
              if (!item.isMaintenance)
                fig(tr('ibTotal'), _q(b.accounted), Colors.white70, key: ValueKey('ib_total_${item.id}')),
            ]),
          ]),
        ),
      ),
    );
  }

  static String _groupKey(String group) => switch (group) {
        ConsumableItem.groupWear => 'skGroupWear',
        ConsumableItem.groupMaintenance => 'skGroupMaintenance',
        ConsumableItem.groupShower => 'skGroupShower',
        _ => 'skGroupWash',
      };

  String _typeLabel(String type) => tr(switch (type) {
        'receiveStock' => 'ibTxReceived',
        'initialFloatIssue' => 'ibTxFloat',
        'emptyExchangeConsumption' => 'ibTxExchange',
        'maintenanceIssue' => 'ibTxIssued',
        'emptiesCleared' => 'ibTxEmptiesCleared',
        'writeOff' => 'ibTxWriteOff',
        'showerSoap' => 'ibTxShower',
        'washerSpotCheck' => 'ibTxSpotCheck',
        _ => 'ibTxOther',
      });

  void _showLedger(BuildContext context, ItemBalance b) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        builder: (ctx, scroll) {
          final lines = (state.itemLedger(b.item.id) as List).cast<ItemLedgerLine>();
          return ListView(
            controller: scroll,
            padding: const EdgeInsets.all(16),
            children: [
              Text(b.item.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 4),
              Text(tr('ibLedgerHint'), style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
              if (!b.item.isMaintenance && b.emptiesHeld > 0) ...[
                const SizedBox(height: 10),
                FilledButton.icon(
                  key: const ValueKey('ib_clear_empties'),
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFF59E0B)),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await _clearEmpties(context, b);
                  },
                  icon: const Icon(PhosphorIconsRegular.checks, size: 16),
                  label: Text('${tr('ibClearEmpties')} (${_q(b.emptiesHeld)})'),
                ),
              ],
              const SizedBox(height: 12),
              if (lines.isEmpty) Text(tr('ibNoHistory'), style: const TextStyle(color: AppColors.textSecondary)),
              for (final l in lines)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.04), borderRadius: BorderRadius.circular(8)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                        child: Text('${_typeLabel(l.tx.type)} • ${_q(l.tx.quantity)} ${l.tx.unit}',
                            style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 12.5)),
                      ),
                      Text(DateFormatter.formatShortDateTime(l.tx.date),
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ]),
                    if (l.tx.notes.isNotEmpty || l.tx.supplier.isNotEmpty)
                      Text(l.tx.notes.isNotEmpty ? l.tx.notes : l.tx.supplier,
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    const SizedBox(height: 3),
                    Text(
                      '${tr('ibInStore')}: ${_q(l.store)}'
                      '${b.item.isMaintenance ? '' : '  •  ${tr('ibWithWasher')}: ${_q(l.washer)}  •  ${tr('ibEmptiesKept')}: ${_q(l.empties)}'}',
                      style: const TextStyle(fontSize: 11.5, color: Color(0xFF38BDF8), fontWeight: FontWeight.w600),
                    ),
                  ]),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _clearEmpties(BuildContext context, ItemBalance b) async {
    final qty = TextEditingController(text: _q(b.emptiesHeld));
    final who = TextEditingController();
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('ibClearEmpties')),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('ibClearHint'), style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('ib_clear_qty'),
              controller: qty,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: tr('ibEmptiesKept')),
            ),
            TextField(
              key: const ValueKey('ib_clear_who'),
              controller: who,
              decoration: InputDecoration(labelText: tr('ibAuditedBy')),
            ),
            TextField(
              key: const ValueKey('ib_clear_note'),
              controller: note,
              decoration: InputDecoration(labelText: tr('lsNoteOptional')),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('cancel'))),
          FilledButton(
            key: const ValueKey('ib_clear_confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('confirm')),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final q = double.tryParse(qty.text.trim()) ?? 0;
    if (who.text.trim().isEmpty || q <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('ibAuditedByNeeded'))));
      return;
    }
    final done = await state.clearEmpties(itemId: b.item.id, quantity: q, auditedBy: who.text.trim(), note: note.text);
    if (!context.mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(done == true ? tr('ibClearedOk') : tr('ibClearFailed'))));
  }
}

/// Admin: the low stock items now (stock / minimum) and the Storekeeper's requests.
void showLowStockSheet(BuildContext context, dynamic state) {
  String tr(String k) => state.tr(k) as String;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) {
        final low = (state.lowStoreItems as List).cast<ConsumableItem>();
        final open = (state.openStoreRequests as List).cast<StoreRequest>();
        final requested = state.requestedItemIds as Set<String>;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75,
          builder: (ctx, scroll) => ListView(
            key: const ValueKey('low_stock_sheet'),
            controller: scroll,
            padding: const EdgeInsets.all(16),
            children: [
              Text('${tr('storeLowStock')} (${low.length})',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 10),
              if (low.isEmpty) Text(tr('healthyStock'), style: const TextStyle(color: AppColors.textSecondary)),
              for (final c in low)
                ListTile(
                  key: ValueKey('ls_admin_item_${c.id}'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    c.currentStock <= 0 ? PhosphorIconsRegular.warningCircle : PhosphorIconsRegular.warning,
                    color: c.currentStock <= 0 ? Colors.redAccent : Colors.amber,
                  ),
                  title: Text(c.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  subtitle: Text('${tr('ibInStore')}: ${_q(c.currentStock)} ${c.unit} • ${tr('ibMin')} ${_q(c.minThreshold)}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  trailing: requested.contains(c.id)
                      ? Text(tr('lsRequested'), style: const TextStyle(color: Color(0xFF34D399), fontSize: 11.5))
                      : null,
                ),
              if (open.isNotEmpty) ...[
                const Divider(height: 24),
                Text(tr('lsOpenRequests'), style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 6),
                for (final r in open)
                  Container(
                    key: ValueKey('ls_request_${r.id}'),
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${r.requestedBy} • ${DateFormatter.formatShortDateTime(r.requestedAt)}',
                          style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                      for (final i in r.items)
                        Text(
                            i['kind'] == StoreRequest.repairKind
                                ? '• ${i['name']}: ${tr('assetNeedsRepairRequest')}'
                                : '• ${i['name']}: ${i['stock']} ${i['unit']} (${tr('ibMin')} ${i['min']})',
                            style: const TextStyle(color: Colors.white, fontSize: 12.5)),
                      if (r.note.isNotEmpty)
                        Text(r.note, style: const TextStyle(fontSize: 11.5, fontStyle: FontStyle.italic, color: AppColors.textSecondary)),
                      if (state.currentRole == UserRole.admin)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            key: ValueKey('ls_done_${r.id}'),
                            onPressed: () async {
                              await state.closeStoreRequest(r.id);
                              setSheet(() {});
                            },
                            icon: const Icon(PhosphorIconsRegular.check, size: 16),
                            label: Text(tr('lsMarkDone')),
                          ),
                        ),
                    ]),
                  ),
              ],
            ],
          ),
        );
      },
    ),
  );
}
