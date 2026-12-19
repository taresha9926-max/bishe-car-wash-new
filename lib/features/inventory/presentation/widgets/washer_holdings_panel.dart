import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_transaction.dart';

String _q(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

/// Storekeeper: what the head washer holds from the store, item by item: the float, who got
/// it and when, the exchanges, when a check is due, and the spot check.
class WasherHoldingsPanel extends StatelessWidget {
  final dynamic state;
  final bool isMobile;
  const WasherHoldingsPanel({super.key, required this.state, this.isMobile = false});

  @override
  Widget build(BuildContext context) {
    final holdings = (state.washerHoldings as List).cast<WasherHolding>();
    return ListView(
      padding: EdgeInsets.all(isMobile ? 12 : 24),
      children: [
        Text(state.tr('whTitleHint') as String, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(height: 10),
        if (state.washerSpotCheckDue as bool)
          Container(
            key: const ValueKey('wh_weekly_due'),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.orangeAccent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.6)),
            ),
            child: Text(state.tr('whWeeklyDue') as String,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.orangeAccent)),
          ),
        if (holdings.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(state.tr('whNothing') as String,
                textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
          ),
        for (final h in holdings) _HoldingCard(state: state, h: h),
      ],
    );
  }
}

class _HoldingCard extends StatelessWidget {
  final dynamic state;
  final WasherHolding h;
  const _HoldingCard({required this.state, required this.h});

  @override
  Widget build(BuildContext context) {
    final flag = h.checkReason;
    final color = flag == null ? const Color(0xFF14B8A6) : Colors.orangeAccent;
    final last = h.lastExchange;
    final check = h.lastSpotCheck;
    return Container(
      key: ValueKey('wh_item_${h.itemId}'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(h.itemName,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              ),
              Text('${_q(h.holding)} ${h.unit}',
                  key: ValueKey('wh_holding_${h.itemId}'),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: color)),
            ],
          ),
          const SizedBox(height: 6),
          _line(state.tr('whGiven') as String,
              '${DateFormatter.formatDate(h.lastFloat.date)} • ${h.lastFloat.supplier} • ${state.tr('whBy')} ${h.lastFloat.recordedBy}'),
          _line(state.tr('whExchanges') as String, '${h.exchanges.length}'),
          _line(state.tr('whLastExchange') as String,
              last == null ? '—' : '${DateFormatter.formatDateTime(last.date)} • ${last.supplier}'),
          _line(state.tr('whUsualDays') as String, h.usualDays == null ? '—' : h.usualDays!.toStringAsFixed(1)),
          _line(state.tr('whLastCheck') as String, check == null ? '—' : '${DateFormatter.formatDate(check.date)} • ${check.notes}'),
          if (flag != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                state.tr(flag == 'slow' ? 'whCheckSlow' : 'whCheckFast') as String,
                key: ValueKey('wh_flag_${h.itemId}'),
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.orangeAccent),
              ),
            ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                key: ValueKey('wh_history_${h.itemId}'),
                icon: const Icon(PhosphorIconsRegular.clockCounterClockwise, size: 15),
                label: Text(state.tr('whHistory') as String, style: const TextStyle(fontSize: 12)),
                onPressed: () => _showHistory(context),
              ),
              TextButton.icon(
                key: ValueKey('wh_spot_${h.itemId}'),
                icon: const Icon(PhosphorIconsRegular.checkCircle, size: 15),
                label: Text(state.tr('whSpotCheck') as String, style: const TextStyle(fontSize: 12)),
                onPressed: () => showWasherSpotCheckDialog(context, state, h),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _line(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 1.5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 130, child: Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary))),
            Expanded(child: Text(value, style: const TextStyle(fontSize: 11.5, color: AppColors.textPrimary))),
          ],
        ),
      );

  void _showHistory(BuildContext context) {
    final rows = <StockTransaction>[...h.floats, ...h.exchanges, if (h.lastSpotCheck != null) h.lastSpotCheck!]
      ..sort((a, b) => b.date.compareTo(a.date));
    String kind(StockTransaction t) => state.tr(switch (t.type) {
          'initialFloatIssue' => 'whKindFloat',
          'washerSpotCheck' => 'whKindCheck',
          _ => 'whKindExchange',
        }) as String;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text(h.itemName, style: const TextStyle(color: Colors.white, fontSize: 15)),
        content: SizedBox(
          width: 440,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final t in rows)
                ListTile(
                  dense: true,
                  title: Text('${kind(t)} • ${_q(t.quantity)} ${t.unit} • ${t.supplier}',
                      style: const TextStyle(color: Colors.white, fontSize: 12.5)),
                  subtitle: Text(
                    '${DateFormatter.formatDateTime(t.date)} • ${state.tr('whBy')} ${t.recordedBy}'
                    '${t.type == 'emptyExchangeConsumption' ? ' • ${CurrencyFormatter.format(t.totalCostEtb)}' : ''}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                  ),
                ),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('close') as String))],
      ),
    );
  }
}

/// Spot check: she counts what the head washer holds (full, partly used and empty containers).
Future<void> showWasherSpotCheckDialog(BuildContext context, dynamic state, WasherHolding h) async {
  final countCtrl = TextEditingController(text: _q(h.holding));
  final nameCtrl = TextEditingController(text: h.lastFloat.supplier);
  final noteCtrl = TextEditingController();
  final messenger = ScaffoldMessenger.of(context);
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) {
        final counted = double.tryParse(countCtrl.text.trim());
        final diff = counted == null ? 0.0 : counted - h.holding;
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          title: Text('${state.tr('whSpotCheck')} • ${h.itemName}', style: const TextStyle(color: Colors.white, fontSize: 15)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${state.tr('whFloat')}: ${_q(h.holding)} ${h.unit}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(state.tr('whCountHint') as String, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5)),
                TextField(
                  key: const ValueKey('wh_counted'),
                  controller: countCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(labelText: '${state.tr('whCounted')} (${h.unit})'),
                  onChanged: (_) => setD(() {}),
                ),
                TextField(
                  controller: nameCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(labelText: state.tr('whHeadWasher') as String),
                ),
                if (diff.abs() > 0.0001) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${state.tr(diff < 0 ? 'showerBatchMissing' : 'showerBatchExtra')}: ${_q(diff.abs())} ${h.unit}'
                    ' (${CurrencyFormatter.format(diff.abs() * h.unitCost)})',
                    key: const ValueKey('wh_difference'),
                    style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.w800),
                  ),
                  TextField(
                    key: const ValueKey('wh_reason'),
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
              key: const ValueKey('wh_save'),
              onPressed: counted == null
                  ? null
                  : () async {
                      try {
                        await state.recordWasherSpotCheck(
                          itemId: h.itemId,
                          counted: counted,
                          headWasherName: nameCtrl.text,
                          reason: noteCtrl.text,
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                        messenger.showSnackBar(SnackBar(content: Text(state.tr('whSaved') as String)));
                      } catch (e) {
                        messenger.showSnackBar(SnackBar(
                          content: Text(e is StateError ? e.message : '$e'),
                          backgroundColor: Colors.redAccent,
                        ));
                      }
                    },
              child: Text(state.tr('whSave') as String),
            ),
          ],
        );
      },
    ),
  );
}
