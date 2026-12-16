import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';
import 'package:bishe_car_wash/core/utils/image_picker_helper.dart';
import 'package:bishe_car_wash/core/utils/receipt_image_helper.dart';
import 'package:bishe_car_wash/features/admin/domain/models/held_cash.dart';

/// Cash a desk kept after closing ("Keep with me").
/// [deskRole] 'cashier' / 'manager': that desk's open amounts with "Settle by deposit".
/// Null (Admin / Accountant): every open amount (red when overdue) and recent settlements
/// with their deposit photos. Shows nothing when there is nothing to show.
class HeldCashCard extends StatefulWidget {
  final dynamic state;
  final String? deskRole;
  const HeldCashCard({super.key, required this.state, this.deskRole});

  @override
  State<HeldCashCard> createState() => _HeldCashCardState();
}

class _HeldCashCardState extends State<HeldCashCard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.state.loadHeldCash();
    });
  }

  String _accountLabel(String? k) => widget.state.tr(switch (k) {
        'manager' => 'tipFromManagerAccount',
        'brighten' => 'tipFromBrightenAccount',
        _ => 'tipFromOwnerAccount',
      }) as String;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final all = (state.heldCash as List).cast<HeldCash>();
    final desk = widget.deskRole;
    final open = all.where((h) => !h.settled && (desk == null || h.heldByRole == desk)).toList();
    final settled = desk == null
        ? (all.where((h) => h.settled).toList()..sort((a, b) => (b.settledAt ?? b.heldSince).compareTo(a.settledAt ?? a.heldSince)))
        : const <HeldCash>[];
    if (open.isEmpty && settled.isEmpty) return const SizedBox.shrink();
    final anyOverdue = open.any((h) => state.isHeldCashOverdue(h) as bool);
    final color = anyOverdue ? Colors.redAccent : (open.isNotEmpty ? Colors.orangeAccent : AppColors.statusCompleted);
    final total = open.fold<double>(0, (a, h) => a + h.amount);

    return Container(
      key: const Key('held_cash_card'),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color, width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(PhosphorIconsRegular.money, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  open.isEmpty
                      ? state.tr('heldCashSettledTitle') as String
                      : '${state.tr('heldCashTitle')}: ${CurrencyFormatter.format(total)}',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: color),
                ),
              ),
            ],
          ),
          if (open.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(state.tr(desk == null ? 'heldCashAdminSub' : 'heldCashDeskSub') as String,
                style: const TextStyle(fontSize: 10.5, color: Colors.white70)),
          ],
          const SizedBox(height: 6),
          for (final h in open)
            Padding(
              key: Key('held_open_${h.id}'),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${h.heldBy} • ${DateFormatter.formatShortDateTime(h.heldSince)}'
                      '${(h.reason ?? '').isNotEmpty ? ' • ${h.reason}' : ''}'
                      '${(state.isHeldCashOverdue(h) as bool) ? ' • ${state.tr('heldCashOverdue')}' : ''}',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: (state.isHeldCashOverdue(h) as bool) ? Colors.redAccent : Colors.white,
                      ),
                    ),
                  ),
                  Text(CurrencyFormatter.format(h.amount),
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: Colors.white)),
                  if (desk != null) ...[
                    const SizedBox(width: 8),
                    FilledButton(
                      key: Key('held_settle_${h.id}'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.orangeAccent,
                        foregroundColor: Colors.black,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () => _settleDialog(context, h),
                      child: Text(state.tr('heldCashSettleDeposit') as String,
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800)),
                    ),
                  ],
                ],
              ),
            ),
          if (desk != null && open.isNotEmpty)
            Text(state.tr('heldCashOrNextClosing') as String, style: const TextStyle(fontSize: 10.5, color: Colors.white60)),
          if (settled.isNotEmpty) ...[
            const Divider(color: AppColors.cardBorder),
            Text(state.tr('heldCashSettledTitle') as String,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)),
            for (final h in settled.take(8))
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${h.heldBy} • ${DateFormatter.formatShortDate(h.settledAt ?? h.heldSince)} • '
                      '${h.settledHow == 'deposit' ? '${state.tr('heldCashDeposited')} ${_accountLabel(h.settledTo)}${(h.settledRef ?? '').isNotEmpty ? ' (${h.settledRef})' : ''}' : state.tr('heldCashBroughtToClosing')}',
                      style: const TextStyle(fontSize: 11, color: Colors.white70),
                    ),
                  ),
                  Text(CurrencyFormatter.format(h.amount),
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.statusCompleted)),
                  if (h.settledHow == 'deposit')
                    IconButton(
                      key: Key('held_proof_${h.id}'),
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(PhosphorIconsRegular.image, size: 16, color: AppColors.statusCompleted),
                      onPressed: () => _showProof(context, h.id),
                    ),
                ],
              ),
          ],
        ],
      ),
    );
  }

  Future<void> _showProof(BuildContext context, String id) async {
    final state = widget.state;
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF1E293B),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 640),
          child: FutureBuilder<String?>(
            future: state.heldCashProof(id) as Future<String?>,
            builder: (c, snap) => snap.connectionState != ConnectionState.done
                ? const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
                : ReceiptImageHelper.buildImage(
                    snap.data,
                    fit: BoxFit.contain,
                    fallback: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(state.tr('noReceiptImageAvailable') as String, style: const TextStyle(color: Colors.white70)),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _settleDialog(BuildContext context, HeldCash h) async {
    final state = widget.state;
    String account = 'owner';
    final ref = TextEditingController();
    String? image;
    String? imageName;
    var saving = false;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          title: Text('${state.tr('heldCashSettleDeposit')} • ${CurrencyFormatter.format(h.amount)}',
              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(state.tr('heldCashDepositTo') as String, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final k in const ['owner', 'manager', 'brighten'])
                      ChoiceChip(
                        key: Key('held_to_$k'),
                        label: Text(_accountLabel(k)),
                        selected: account == k,
                        onSelected: (_) => setLocal(() => account = k),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('held_ref'),
                  controller: ref,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: state.tr('acctTransferRef') as String,
                    labelStyle: const TextStyle(color: Colors.white70),
                    isDense: true,
                    filled: true,
                    fillColor: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  key: const Key('held_proof_upload'),
                  onTap: () => ImagePickerHelper.pickImage(onPicked: (img) {
                    setLocal(() {
                      image = img.base64Data;
                      imageName = img.name;
                    });
                  }),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: image != null ? AppColors.cashGreen : Colors.redAccent),
                    ),
                    child: Text(imageName ?? (state.tr('heldCashProofRequired') as String),
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: image != null ? AppColors.cashGreen : Colors.redAccent)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(state.tr('cancel') as String, style: const TextStyle(color: Colors.white70)),
            ),
            FilledButton(
              key: const Key('held_confirm'),
              onPressed: (saving || image == null)
                  ? null
                  : () async {
                      setLocal(() => saving = true);
                      final ok = await state.settleHeldCashByDeposit(h.id,
                          toAccount: account, reference: ref.text, proofImage: image!) as bool;
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(state.tr(ok ? 'heldCashSettled' : 'heldCashSettleFailed') as String),
                          backgroundColor: ok ? AppColors.cashGreen : Colors.redAccent,
                        ));
                      }
                    },
              child: Text(state.tr('tipSheetConfirm') as String),
            ),
          ],
        ),
      ),
    );
    ref.dispose();
  }
}
