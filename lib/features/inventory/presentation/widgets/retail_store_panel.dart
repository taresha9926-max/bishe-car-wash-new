import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_desk_line.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_item.dart';

const Color _gold = Color(0xFFF59E0B);

/// The Storekeeper hands shop items to the Cashier or Manager desk (the store stock goes
/// down; the desk signs for them on its card).
Future<void> showRetailHandOutDialog(BuildContext context, dynamic state, RetailItem item) async {
  String tr(String k) => state.tr(k) as String;
  final store = state.retailStoreStock(item.id) as int;
  var desk = 'cashier';
  final qtyCtrl = TextEditingController(text: '1');
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        backgroundColor: const Color(0xFF111827),
        title: Text('${tr('rdHandOutTitle')}: ${item.localizedName(state.currentLang)}',
            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${tr('rdInStore')}: $store', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
            const SizedBox(height: 10),
            SegmentedButton<String>(
              key: const Key('hand_out_desk'),
              segments: [
                ButtonSegment(value: 'cashier', label: Text(tr('rdCashier'))),
                ButtonSegment(value: 'manager', label: Text(tr('rdManager'))),
              ],
              selected: {desk},
              onSelectionChanged: (v) => setD(() => desk = v.first),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('hand_out_qty'),
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(labelText: tr('rdQty')),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('cancel'))),
          FilledButton(
            key: const Key('hand_out_confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('rdHandOut')),
          ),
        ],
      ),
    ),
  );
  final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
  if (ok != true || !context.mounted) return;
  final line = await state.issueRetailToDesk(desk: desk, itemId: item.id, qty: qty);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(line == null ? tr('rdNotEnough') : tr('rdHandOutDone')),
    backgroundColor: line == null ? Colors.redAccent : AppColors.statusCompleted,
  ));
}

/// The 4-digit code the desk needs to confirm its card at closing.
Future<void> showRetailClosingCode(BuildContext context, dynamic state, String desk) async {
  String tr(String k) => state.tr(k) as String;
  // She counts the unsold items the desk hands back; the code carries her count.
  final open = (state.retailLinesToCount(desk) as List).cast<RetailDeskLine>();
  if (open.isEmpty) {
    await _showCode(context, state, desk, null);
    return;
  }
  final ctrls = {for (final l in open) l.id: TextEditingController(text: '${l.qtyTaken - l.qtySold}')};
  // Items the desk keeps for the next day (e.g. a customer promised to come back): not a shortage.
  final keepCtrls = {for (final l in open) l.id: TextEditingController(text: '0')};
  final go = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF111827),
      title: Text('${tr('rdReceivedBack')} • ${desk == 'manager' ? tr('rdManager') : tr('rdCashier')}',
          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('rdReceivedHint'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 8),
              for (final l in open)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${l.itemName}\n${tr('rdTaken')} ${l.qtyTaken} • ${tr('rdSold')} ${l.qtySold} • ${tr('rdLeft')} ${l.qtyTaken - l.qtySold}',
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: TextField(
                          key: Key('retail_received_${l.id}'),
                          controller: ctrls[l.id],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                          decoration: InputDecoration(isDense: true, labelText: tr('rdReturned')),
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 80,
                        child: TextField(
                          key: Key('retail_kept_${l.id}'),
                          controller: keepCtrls[l.id],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.w800),
                          decoration: InputDecoration(isDense: true, labelText: tr('rdKeptShort')),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('cancel'))),
        FilledButton(
          key: const Key('retail_make_code'),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(tr('rdMakeCode')),
        ),
      ],
    ),
  );
  if (go != true || !context.mounted) return;
  final kept = <String, int>{
    for (final l in open) l.id: (int.tryParse(keepCtrls[l.id]!.text.trim()) ?? 0).clamp(0, l.qtyTaken - l.qtySold),
  };
  final received = <String, int>{
    for (final l in open) l.id: int.tryParse(ctrls[l.id]!.text.trim()) ?? (l.qtyTaken - l.qtySold - kept[l.id]!),
  };
  final code = await state.generateRetailCardOtp(desk, received: received, kept: kept) as String?;
  if (!context.mounted) return;
  await _showCode(context, state, desk, code);
}

Future<void> _showCode(BuildContext context, dynamic state, String desk, String? code) async {
  String tr(String k) => state.tr(k) as String;
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF111827),
      title: Text('${tr('rdClosingCode')} • ${desk == 'manager' ? tr('rdManager') : tr('rdCashier')}',
          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
      content: Text(
        code ?? tr('rdNoItemsOnCard'),
        key: const Key('retail_closing_code'),
        textAlign: TextAlign.center,
        style: TextStyle(color: code == null ? Colors.white70 : _gold, fontSize: code == null ? 14 : 38, fontWeight: FontWeight.w900, letterSpacing: 6),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('close')))],
    ),
  );
}

/// The Storekeeper's view of each desk's card (signed, sold, still held), the closing code
/// button, and the shortages recorded at closing.
class RetailDeskCardsSection extends StatelessWidget {
  final dynamic state;
  const RetailDeskCardsSection({super.key, required this.state});

  String _t(String k) => state.tr(k) as String;

  Widget _deskCard(BuildContext context, String desk) {
    final lines = (state.retailDeskLinesOf(desk) as List<RetailDeskLine>).where((l) => !l.isConfirmed).toList();
    final waiting = lines.where((l) => l.status == RetailDeskLine.issued).length;
    final title = desk == 'manager' ? _t('rdManager') : _t('rdCashier');
    return Container(
      key: Key('retail_desk_card_$desk'),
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
          Row(
            children: [
              Expanded(
                child: Text('${_t('rdDeskCards')} • $title',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
              ),
              if (lines.any((l) => l.isSigned))
                OutlinedButton(
                  key: Key('retail_code_$desk'),
                  onPressed: () => showRetailClosingCode(context, state, desk),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: _gold),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(_t('rdClosingCode'), style: const TextStyle(color: _gold, fontSize: 12, fontWeight: FontWeight.w800)),
                ),
            ],
          ),
          if (waiting > 0)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('$waiting ${_t('rdWaitingSign')}', style: const TextStyle(color: Colors.orangeAccent, fontSize: 11.5)),
            ),
          const SizedBox(height: 4),
          if (lines.isEmpty)
            Text(_t('rdNoItemsOnCard'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5))
          else
            for (final l in lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Expanded(child: Text(l.itemName, style: const TextStyle(color: Colors.white70, fontSize: 12), overflow: TextOverflow.ellipsis)),
                    Text(
                      l.isSigned
                          ? '${_t('rdTaken')} ${l.qtyTaken} • ${_t('rdSold')} ${l.qtySold} • ${_t('rdLeft')} ${l.onHand}'
                          : '${_t('rdTaken')} ${l.qtyTaken} • ${_t('rdWaitingSign')}',
                      style: TextStyle(color: l.isSigned ? Colors.white : Colors.orangeAccent, fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shortages = state.retailShortages as List<RetailDeskLine>;
    return Column(
      key: const Key('retail_desk_cards'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _deskCard(context, 'cashier'),
        _deskCard(context, 'manager'),
        if (shortages.isNotEmpty) ...[
          Text(_t('rdShortages'), style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w800, fontSize: 12.5)),
          for (final l in shortages)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                '${l.desk == 'manager' ? _t('rdManager') : _t('rdCashier')} • ${l.itemName}: ${l.shortage} ${_t('rdShortWord')} (${CurrencyFormatter.format(l.shortageCost)})',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ),
        ],
      ],
    );
  }
}
