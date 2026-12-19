import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_batch.dart';

/// Colour of each holder's batch: red tickets (Cashier), blue tickets (Manager), soaps (store).
Color showerBatchColor(String holder) => switch (holder) {
      ShowerBatch.manager => const Color(0xFF3B82F6),
      ShowerBatch.storekeeper => const Color(0xFF14B8A6),
      _ => const Color(0xFFEF4444),
    };

String showerBatchHolderLabel(dynamic state, String holder) => state.tr(switch (holder) {
      ShowerBatch.manager => 'showerBatchBlueManager',
      ShowerBatch.storekeeper => 'showerBatchSoapsStore',
      _ => 'showerBatchRedCashier',
    }) as String;

/// The holder's counter: "Red tickets left: 312 of 500" (desk) or "Soaps left" (store),
/// a warning when few are left, and "Finish batch" to reconcile it. Same on the Cashier
/// and the Manager desk.
class ShowerBatchBanner extends StatelessWidget {
  final dynamic state;
  final String holder;
  const ShowerBatchBanner({super.key, required this.state, required this.holder});

  @override
  Widget build(BuildContext context) {
    final ShowerBatch? open = state.openShowerBatch(holder) as ShowerBatch?;
    final color = showerBatchColor(holder);
    final isStore = holder == ShowerBatch.storekeeper;
    if (open == null) {
      return Container(
        key: ValueKey('shower_batch_none_$holder'),
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.orangeAccent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.5)),
        ),
        child: Text(
          state.tr(isStore ? 'showerBatchNoSoaps' : 'showerBatchNoTickets') as String,
          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Colors.orangeAccent),
        ),
      );
    }
    final left = open.leftByApp;
    final low = left <= (state.showerBatchLowAtValue as int);
    final label = state.tr(isStore ? 'showerBatchSoapsLeft' : 'showerBatchTicketsLeft') as String;
    return Container(
      key: ValueKey('shower_batch_$holder'),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: low ? Colors.orangeAccent : color.withValues(alpha: 0.6), width: 1.2),
      ),
      child: Row(
        children: [
          Icon(isStore ? PhosphorIconsRegular.drop : PhosphorIconsRegular.ticket, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${showerBatchHolderLabel(state, holder)} • $label: $left / ${open.quantity}',
                  key: ValueKey('shower_batch_left_$holder'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
                if (low)
                  Text(
                    state.tr('showerBatchLow') as String,
                    style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.orangeAccent),
                  ),
              ],
            ),
          ),
          TextButton(
            key: ValueKey('shower_batch_finish_$holder'),
            onPressed: () => showShowerBatchCloseDialog(context, state, holder),
            child: Text(state.tr('showerBatchFinish') as String, style: TextStyle(fontSize: 11.5, color: color)),
          ),
        ],
      ),
    );
  }
}

/// Reconciliation: given, recorded in the app, physically left; a reason when they differ.
Future<void> showShowerBatchCloseDialog(BuildContext context, dynamic state, String holder) async {
  final ShowerBatch? open = state.openShowerBatch(holder) as ShowerBatch?;
  if (open == null) return;
  final leftCtrl = TextEditingController(text: open.leftByApp < 0 ? '0' : '${open.leftByApp}');
  final noteCtrl = TextEditingController();
  final isStore = holder == ShowerBatch.storekeeper;
  final messenger = ScaffoldMessenger.of(context);
  final price = (state.showerPricePerPerson as num).toDouble();
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) {
        final counted = int.tryParse(leftCtrl.text.trim());
        final missing = counted == null ? 0 : open.leftByApp - counted;
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          title: Text(state.tr('showerBatchReconcileTitle') as String,
              style: const TextStyle(color: Colors.white, fontSize: 15)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(showerBatchHolderLabel(state, holder),
                    style: TextStyle(color: showerBatchColor(holder), fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                _line(state.tr('showerBatchGiven') as String, '${open.quantity}'),
                _line(state.tr('showerBatchRecorded') as String, '${open.usedPersons}'),
                if (!isStore) _line(state.tr('showerBatchMoneyRecorded') as String, CurrencyFormatter.format(open.usedAmount)),
                _line(state.tr('showerBatchLeftByApp') as String, '${open.leftByApp}'),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('shower_batch_counted'),
                  controller: leftCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: state.tr(isStore ? 'showerBatchCountSoaps' : 'showerBatchCountTickets') as String,
                  ),
                  onChanged: (_) => setD(() {}),
                ),
                if (missing != 0) ...[
                  const SizedBox(height: 8),
                  Text(
                    missing > 0
                        ? '${state.tr('showerBatchMissing')}: $missing'
                            '${isStore ? '' : ' (${CurrencyFormatter.format(missing * price)})'}'
                        : '${state.tr('showerBatchExtra')}: ${-missing}',
                    key: const ValueKey('shower_batch_difference'),
                    style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.w800),
                  ),
                  TextField(
                    key: const ValueKey('shower_batch_note'),
                    controller: noteCtrl,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(labelText: state.tr('showerBatchReason') as String),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('cancel') as String)),
            FilledButton(
              key: const ValueKey('shower_batch_confirm'),
              onPressed: counted == null
                  ? null
                  : () async {
                      try {
                        await state.closeShowerBatch(holder: holder, countedLeft: counted, note: noteCtrl.text);
                        if (ctx.mounted) Navigator.pop(ctx);
                        messenger.showSnackBar(SnackBar(content: Text(state.tr('showerBatchClosedOk') as String)));
                      } catch (e) {
                        messenger.showSnackBar(SnackBar(
                          content: Text(e is StateError ? e.message : '$e'),
                          backgroundColor: Colors.redAccent,
                        ));
                      }
                    },
              child: Text(state.tr('showerBatchConfirm') as String),
            ),
          ],
        );
      },
    ),
  );
}

Widget _line(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800)),
        ],
      ),
    );

/// Admin: the three holders' batches (give the next one when a batch is reconciled) and the
/// last reconciliations with what was missing.
class ShowerBatchesAdminCard extends StatelessWidget {
  final dynamic state;
  const ShowerBatchesAdminCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final closed = (state.closedShowerBatches as List).cast<ShowerBatch>();
    final price = (state.showerPricePerPerson as num).toDouble();
    return Container(
      key: const ValueKey('shower_batches_admin'),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(PhosphorIconsRegular.ticket, color: Color(0xFF38BDF8), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(state.tr('showerBatchesTitle') as String,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(state.tr('showerBatchesHint') as String,
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          for (final holder in const [ShowerBatch.cashier, ShowerBatch.manager, ShowerBatch.storekeeper])
            _holderRow(context, holder),
          if (closed.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(state.tr('showerBatchHistory') as String,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
            for (final b in closed.take(6))
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${showerBatchHolderLabel(state, b.holder)} • ${DateFormatter.formatDate(b.closedAt ?? b.issuedAt)} • '
                  '${b.usedPersons}/${b.quantity}'
                  '${b.isTickets ? ' • ${CurrencyFormatter.format(b.usedAmount)}' : ''}'
                  '${b.missing != 0 ? ' • ${state.tr(b.missing > 0 ? 'showerBatchMissing' : 'showerBatchExtra')}: ${b.missing.abs()}'
                      '${b.isTickets && b.missing > 0 ? ' (${CurrencyFormatter.format(b.missing * price)})' : ''}' : ''}'
                  '${b.note != null ? ' • ${b.note}' : ''}',
                  key: ValueKey('shower_batch_hist_${b.id}'),
                  style: TextStyle(
                    fontSize: 11,
                    color: b.missing != 0 ? Colors.orangeAccent : AppColors.textSecondary,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _holderRow(BuildContext context, String holder) {
    final ShowerBatch? open = state.openShowerBatch(holder) as ShowerBatch?;
    final color = showerBatchColor(holder);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              open == null
                  ? '${showerBatchHolderLabel(state, holder)} • ${state.tr('showerBatchNoneOpen')}'
                  : '${showerBatchHolderLabel(state, holder)} • ${open.leftByApp} / ${open.quantity}',
              style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, fontWeight: FontWeight.w700),
            ),
          ),
          if (open == null)
            TextButton(
              key: ValueKey('shower_batch_give_$holder'),
              onPressed: () => _give(context, holder),
              child: Text(state.tr('showerBatchGive') as String, style: TextStyle(color: color, fontSize: 11.5)),
            ),
        ],
      ),
    );
  }

  Future<void> _give(BuildContext context, String holder) async {
    final ctrl = TextEditingController(text: holder == ShowerBatch.storekeeper ? '1000' : '500');
    final messenger = ScaffoldMessenger.of(context);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text(showerBatchHolderLabel(state, holder), style: const TextStyle(color: Colors.white, fontSize: 15)),
        content: TextField(
          key: const ValueKey('shower_batch_qty'),
          controller: ctrl,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(labelText: state.tr('showerBatchQty') as String),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('cancel') as String)),
          FilledButton(
            key: const ValueKey('shower_batch_give_confirm'),
            onPressed: () async {
              try {
                await state.issueShowerBatch(holder: holder, quantity: int.tryParse(ctrl.text.trim()) ?? 0);
                if (ctx.mounted) Navigator.pop(ctx);
              } catch (e) {
                messenger.showSnackBar(SnackBar(
                  content: Text(e is StateError ? e.message : '$e'),
                  backgroundColor: Colors.redAccent,
                ));
              }
            },
            child: Text(state.tr('showerBatchGive') as String),
          ),
        ],
      ),
    );
  }
}
