import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';
import 'package:bishe_car_wash/core/utils/image_picker_helper.dart';
import 'package:bishe_car_wash/core/utils/print_export_helper.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/consumable_item.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_purchase.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_write_off.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/storekeeper_closing.dart';
import 'retail_store_panel.dart';

String _q(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

/// Text for an issue code of a closing.
String storekeeperIssueText(dynamic state, String code) => switch (code) {
      StorekeeperClosing.issueCashierOpen => state.tr('skcIssueCashier') as String,
      StorekeeperClosing.issueNoSheet => state.tr('skcIssueSheet') as String,
      StorekeeperClosing.issueDeliveryDiff => state.tr('skcIssueDiff') as String,
      StorekeeperClosing.issueDeliveryWaiting => state.tr('skcIssueWaiting') as String,
      _ => code,
    };

/// The Storekeeper's daily closing: each part of her day, then "Close my day".
class StorekeeperClosingPanel extends StatefulWidget {
  final dynamic state;
  final bool isMobile;
  const StorekeeperClosingPanel({super.key, required this.state, this.isMobile = false});

  @override
  State<StorekeeperClosingPanel> createState() => _StorekeeperClosingPanelState();
}

class _StorekeeperClosingPanelState extends State<StorekeeperClosingPanel> {
  final _washerCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String? _sheet; // photo of the signed stock card
  bool _busy = false;

  dynamic get state => widget.state;
  String _t(String k) => state.tr(k) as String;

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    // Redraw when the day changes (a desk confirms, the photo is added later...).
    (widget.state as ChangeNotifier).addListener(_changed);
  }

  @override
  void dispose() {
    (widget.state as ChangeNotifier).removeListener(_changed);
    _washerCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Widget _part(String key, IconData icon, Color color, String title, List<Widget> children) => Container(
        key: Key(key),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5))),
            ]),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      );

  Widget _line(String text, {Color color = Colors.white70, bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Text(text, style: TextStyle(color: color, fontSize: 12.5, fontWeight: bold ? FontWeight.w800 : FontWeight.w500)),
      );

  void _printWasherCard(List<({String name, double qty, String unit, String receivers})> items) {
    PrintExportHelper.printTableReport(
      title: _t('skcWasherCardTitle'),
      subtitle: DateFormatter.formatDate(DateTime.now()),
      headers: [_t('puItem'), _t('puQty'), _t('skcUnit'), _t('skcReceiver')],
      rows: [for (final i in items) [i.name, _q(i.qty), i.unit, i.receivers]],
      signatureLines: [_t('skcHeadWasher'), _t('skcStorekeeper')],
    );
  }

  Future<void> _close() async {
    setState(() => _busy = true);
    final c = await state.closeStorekeeperDay(headWasher: _washerCtrl.text, sheetPhoto: _sheet, note: _noteCtrl.text);
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(c == null ? _t('skcAlreadyClosed') : (c.issues.isEmpty ? _t('skcClosedOk') : _t('skcClosedIssues'))),
      backgroundColor: c == null ? Colors.redAccent : (c.issues.isEmpty ? AppColors.statusCompleted : Colors.orange.shade800),
    ));
  }

  /// Reopen today's closing: she enters her PIN again (nobody is signed out).
  Future<void> _reopen() async {
    final pinCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111827),
        title: Text(_t('skcReopenTitle'), style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_t('skcReopenHint'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 10),
            TextField(
              key: const Key('skc_reopen_pin'),
              controller: pinCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
              decoration: InputDecoration(isDense: true, labelText: _t('credPinWord')),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(_t('cancel'))),
          FilledButton(
            key: const Key('skc_reopen_confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(_t('skcReopenBtn')),
          ),
        ],
      ),
    );
    final pin = pinCtrl.text;
    pinCtrl.dispose();
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    final res = await state.reopenStorekeeperDay(pin) as String?;
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(res == null ? _t('skcReopenedOk') : (res == 'wrongPin' ? _t('skcWrongPin') : _t('skcAlreadyClosed'))),
      backgroundColor: res == null ? AppColors.statusCompleted : Colors.redAccent,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final saved = state.storekeeperClosingToday as StorekeeperClosing?;
    // Closed = closed today and not reopened since; a reopened day works like an open one.
    final today = (state.storekeeperDayClosed == true) ? saved : null;
    final reopened = saved != null && saved.isReopened;
    final cashierKept = state.retailKeptTonight('cashier') as int;
    final managerKept = state.retailKeptTonight('manager') as int;
    final washer = state.washerTakenToday as List<({String name, double qty, String unit, String receivers})>;
    final cashierOpen = state.cashierCardOpenLines as int;
    final cashierDone = state.cashierCardConfirmedToday == true;
    final managerOpen = state.managerCardOpenLines as int;
    final signed = state.purchasesSignedToday as List<StockPurchase>;
    final waiting = state.pendingPurchases as List<StockPurchase>;
    final wo = state.writeOffsToday as List<StockWriteOff>;
    final low = state.lowStoreItems as List<ConsumableItem>;
    final issues = today?.issues ?? (state.storekeeperClosingIssues(hasSheet: _sheet != null) as List<String>);

    return SingleChildScrollView(
      key: const Key('storekeeper_closing_panel'),
      padding: EdgeInsets.all(widget.isMobile ? 12 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (reopened)
            Container(
              key: const Key('skc_reopened_banner'),
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber),
              ),
              child: Text(
                '${_t('skcReopenedBanner')} • ${_t('skcClosedAt')}: ${DateFormatter.formatDate(saved.firstClosedAt)}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ),
          if (today != null)
            Container(
              key: const Key('skc_closed_banner'),
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (today.issues.isEmpty ? Colors.green : Colors.orange).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: today.issues.isEmpty ? Colors.green : Colors.orange),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_t('skcClosedAt')}: ${DateFormatter.formatDate(today.closedAt)} • ${today.closedBy}'
                    '${today.reopenCount > 0 ? ' • ${_t('skcReopenedTimes')}: ${today.reopenCount}' : ''}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  // After closing she can still hand out items, exchange or sign a delivery:
                  // she reopens with her PIN and closes again.
                  OutlinedButton.icon(
                    key: const Key('skc_reopen_btn'),
                    onPressed: _busy ? null : _reopen,
                    icon: const Icon(PhosphorIconsRegular.lockOpen, size: 15),
                    label: Text(_t('skcReopenBtn')),
                  ),
                ],
              ),
            ),

          // 1. Cashier's desk card: code now.
          _part('skc_cashier', PhosphorIconsRegular.storefront, const Color(0xFFF59E0B), _t('skcCashierCard'), [
            _line(
              cashierOpen > 0
                  ? '$cashierOpen ${_t('skcLinesToConfirm')}'
                  : (cashierDone ? _t('skcConfirmed') : _t('rdNoItemsOnCard')),
              color: cashierOpen > 0 ? Colors.orangeAccent : AppColors.cashGreen,
              bold: true,
            ),
            if (cashierKept > 0) _line('${_t('rdKeptOvernight')}: $cashierKept', color: Colors.amber, bold: true),
            if (cashierOpen > 0)
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  key: const Key('skc_cashier_code'),
                  onPressed: () => showRetailClosingCode(context, state, 'cashier'),
                  icon: const Icon(PhosphorIconsRegular.key, size: 15),
                  label: Text(_t('rdClosingCode')),
                ),
              ),
          ]),

          // 2. Manager's card: night shift, confirmed in the morning.
          _part('skc_manager', PhosphorIconsRegular.moon, const Color(0xFF818CF8), _t('skcManagerCard'), [
            _line(managerOpen > 0 ? '$managerOpen ${_t('skcManagerMorning')}' : _t('rdNoItemsOnCard')),
            if (managerKept > 0) _line('${_t('rdKeptOvernight')}: $managerKept', color: Colors.amber, bold: true),
            // Morning count with the Manager: she counts, he confirms with the code on his desk.
            if ((state.retailLinesToCount('manager') as List).isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  key: const Key('skc_manager_code'),
                  onPressed: () => showRetailClosingCode(context, state, 'manager'),
                  icon: const Icon(PhosphorIconsRegular.key, size: 15),
                  label: Text(_t('rdClosingCode')),
                ),
              ),
          ]),

          // 3. Head washer: printed stock card he signs; she uploads the photo.
          _part('skc_washer', PhosphorIconsRegular.usersThree, const Color(0xFF14B8A6), _t('skcWasherTitle'), [
            if (washer.isEmpty) _line(_t('skcNothingTaken')),
            for (final w in washer) _line('${w.name}: ${_q(w.qty)} ${w.unit}${w.receivers.isNotEmpty ? ' • ${w.receivers}' : ''}'),
            if (washer.isNotEmpty && today == null) ...[
              const SizedBox(height: 6),
              Wrap(spacing: 8, runSpacing: 6, children: [
                OutlinedButton.icon(
                  key: const Key('skc_print_card'),
                  onPressed: () => _printWasherCard(washer),
                  icon: const Icon(PhosphorIconsRegular.printer, size: 15),
                  label: Text(_t('skcPrintCard')),
                ),
                OutlinedButton.icon(
                  key: const Key('skc_upload_sheet'),
                  onPressed: () => ImagePickerHelper.pickImage(onPicked: (img) => setState(() => _sheet = img.base64Data)),
                  icon: Icon(_sheet == null ? PhosphorIconsRegular.camera : PhosphorIconsFill.checkCircle, size: 15),
                  label: Text(_sheet == null ? _t('skcUploadSheet') : _t('skcSheetAttached')),
                ),
              ]),
            ],
            if (today != null && !today.hasSheet && washer.isNotEmpty)
              OutlinedButton.icon(
                key: const Key('skc_upload_sheet_later'),
                onPressed: () => ImagePickerHelper.pickImage(onPicked: (img) => state.attachStorekeeperSheet(today.id, img.base64Data)),
                icon: const Icon(PhosphorIconsRegular.camera, size: 15),
                label: Text(_t('skcUploadSheet')),
              ),
            if (today != null && today.hasSheet) _line(_t('skcSheetAttached'), color: AppColors.cashGreen, bold: true),
          ]),

          // 4. Shower soap.
          _part('skc_soap', PhosphorIconsRegular.handSoap, const Color(0xFF38BDF8), _t('skcSoapTitle'), [
            _line('${_t('skcUsedToday')}: ${_q(state.showerSoapUsedToday as double)} • ${_t('skcLeft')}: ${_q(state.showerSoapLeft as double)}', bold: true),
          ]),

          // 5. Deliveries.
          _part('skc_deliveries', PhosphorIconsRegular.shoppingCart, const Color(0xFF22C55E), _t('skcDeliveriesTitle'), [
            if (signed.isEmpty) _line(_t('skcNoDeliveries')),
            for (final p in signed)
              _line('${p.supplier.isEmpty ? '-' : p.supplier} • ${p.lines.length} ${_t('puItem')}${p.hasDifference ? ' • ${_t('puDifference')}' : ''}',
                  color: p.hasDifference ? Colors.redAccent : Colors.white70),
            if (waiting.isNotEmpty) _line('${waiting.length} ${_t('puPending')}', color: Colors.orangeAccent, bold: true),
          ]),

          // 6. Write-offs.
          _part('skc_writeoffs', PhosphorIconsRegular.archive, Colors.orangeAccent, _t('woListTitle'), [
            if (wo.isEmpty) _line(_t('woNone')),
            for (final w in wo)
              _line('${w.itemName}${w.qty > 0 ? ' • ${_q(w.qty)} ${w.unit}' : ''} • ${w.isPending ? _t('woWaiting') : (w.status == StockWriteOff.approved ? _t('woApproved') : _t('woRejected'))}'),
          ]),

          // 7. Low and empty items (what the Admin should buy).
          _part('skc_low', PhosphorIconsRegular.warning, Colors.redAccent, _t('skcLowTitle'), [
            if (low.isEmpty) _line(_t('healthyStock'), color: AppColors.cashGreen),
            for (final c in low)
              _line('${c.name}: ${_q(c.currentStock)} ${c.unit}${c.currentStock <= 0 ? ' • ${_t('outOfStock')}' : ''}',
                  color: c.currentStock <= 0 ? Colors.redAccent : Colors.amber),
          ]),

          if (today == null) ...[
            TextField(
              key: const Key('skc_washer_name'),
              controller: _washerCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                labelText: _t('skcHeadWasher'),
                filled: true,
                fillColor: const Color(0xFF0F172A),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _noteCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                labelText: _t('puNote'),
                filled: true,
                fillColor: const Color(0xFF0F172A),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (issues.isNotEmpty) ...[
            Text(_t('skcOpenItems'), style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.w800, fontSize: 12.5)),
            for (final i in issues) _line('• ${storekeeperIssueText(state, i)}', color: Colors.orangeAccent),
            const SizedBox(height: 8),
          ],
          if (today == null)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('skc_close_btn'),
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0D9488), padding: const EdgeInsets.symmetric(vertical: 12)),
                onPressed: _busy ? null : _close,
                icon: const Icon(PhosphorIconsRegular.lock, size: 18),
                label: Text(_t('skcCloseBtn'), style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
        ],
      ),
    );
  }
}
