import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/receipt_image_helper.dart';
import '../../../auth_roles/domain/models/user_role.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import '../../domain/models/digital_payment_entry.dart';

/// Digital payments the account owners check by hand (PayGuard on hold).
///
/// Manager desk ([forAdmin] false): money sent to his own account (he confirms) and the
/// payments he collected himself (view only when sent to Brighten / Owner: the Owner confirms).
/// Admin ([forAdmin] true): every digital payment, from every desk and account; the Owner
/// confirms the Brighten and Owner ones.
class DigitalPaymentsConfirmCard extends StatefulWidget {
  final bool forAdmin;
  final bool isMobile;

  const DigitalPaymentsConfirmCard({super.key, required this.forAdmin, this.isMobile = false});

  @override
  State<DigitalPaymentsConfirmCard> createState() => _DigitalPaymentsConfirmCardState();
}

class _DigitalPaymentsConfirmCardState extends State<DigitalPaymentsConfirmCard> {
  /// null = decide from data (waiting first when something waits).
  bool? _showWaitingOnly;
  int _limit = 30;
  final Set<String> _busy = {};

  String get _roleName => widget.forAdmin ? UserRole.admin.name : UserRole.manager.name;

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final all = widget.forAdmin ? state.adminDigitalPayments : state.managerDigitalPayments;
    final waitingForMe = all.where((e) => e.isPending && e.canBeConfirmedBy(_roleName)).toList();
    final waitingOnly = _showWaitingOnly ?? waitingForMe.isNotEmpty;
    final rows = waitingOnly ? waitingForMe : all;
    final shown = rows.take(_limit).toList();

    return Container(
      key: ValueKey(widget.forAdmin ? 'admin_digital_payments_card' : 'manager_digital_payments_card'),
      width: double.infinity,
      padding: EdgeInsets.all(widget.isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: waitingForMe.isNotEmpty ? const Color(0xFFF59E0B).withValues(alpha: 0.6) : AppColors.cardBorder,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(PhosphorIconsRegular.sealCheck, color: AppColors.accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  state.tr(widget.forAdmin ? 'dpTitleAdmin' : 'dpTitleManager'),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white),
                ),
              ),
              if (waitingForMe.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${waitingForMe.length} ${state.tr('dpWaiting')}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFFFCD34D)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            state.tr(widget.forAdmin ? 'dpSubtitleAdmin' : 'dpSubtitleManager'),
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.35),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                key: const ValueKey('dp_filter_waiting'),
                label: Text('${state.tr('dpWaiting')} (${waitingForMe.length})'),
                selected: waitingOnly,
                onSelected: (_) => setState(() {
                  _showWaitingOnly = true;
                  _limit = 30;
                }),
              ),
              ChoiceChip(
                key: const ValueKey('dp_filter_all'),
                label: Text('${state.tr('dpAll')} (${all.length})'),
                selected: !waitingOnly,
                onSelected: (_) => setState(() {
                  _showWaitingOnly = false;
                  _limit = 30;
                }),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                state.tr(waitingOnly ? 'dpNoneWaiting' : 'dpNone'),
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            )
          else
            for (final e in shown) _buildRow(context, state, e),
          if (rows.length > shown.length)
            Center(
              child: TextButton(
                onPressed: () => setState(() => _limit += 30),
                child: Text('${state.tr('dpShowMore')} (${rows.length - shown.length})'),
              ),
            ),
        ],
      ),
    );
  }

  String _accountLabel(dynamic state, String id) {
    if (id == DigitalPaymentEntry.noAccount) return state.tr('payGuardNoAccountTicked') as String;
    final phone = state.payGuardPhoneById(id);
    if (phone != null) return phone.displayName as String;
    return id.isEmpty ? id : '${id[0].toUpperCase()}${id.substring(1)}';
  }

  String _collectorLabel(dynamic state, DigitalPaymentEntry e) {
    final role = e.collectedByManager ? UserRole.manager : UserRole.cashier;
    return '${e.collectedByName} (${role.localizedName(state.currentLang as String)})';
  }

  IconData _kindIcon(DigitalPaymentKind kind) {
    switch (kind) {
      case DigitalPaymentKind.car:
        return PhosphorIconsRegular.car;
      case DigitalPaymentKind.carpet:
        return PhosphorIconsRegular.stack;
      case DigitalPaymentKind.retail:
        return PhosphorIconsRegular.shoppingBag;
      case DigitalPaymentKind.shower:
        return PhosphorIconsRegular.shower;
    }
  }

  Widget _buildRow(BuildContext context, dynamic state, DigitalPaymentEntry e) {
    final canCheck = e.canBeConfirmedBy(_roleName);
    final busy = _busy.contains(e.id);
    final (Color statusColor, String statusText) = switch (e.status) {
      PaymentConfirmStatus.confirmed => (AppColors.cashGreen, state.tr('dpStatusConfirmed') as String),
      PaymentConfirmStatus.notReceived => (Colors.redAccent, state.tr('dpStatusNotReceived') as String),
      PaymentConfirmStatus.pending => (const Color(0xFFF59E0B), state.tr('dpStatusPending') as String),
    };
    final methodName = e.method.localizedName(state.currentLang as String);

    return Container(
      key: ValueKey('dp_row_${e.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_kindIcon(e.kind), size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  e.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
                ),
              ),
              Text(
                CurrencyFormatter.format(e.amount),
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: e.method.color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '$methodName → ${_accountLabel(state, e.paidToPhone)}',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
                ),
              ),
              if (e.isSplit)
                Text(state.tr('dpSplit'), style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
              Text(
                DateFormatter.formatDateTime(e.at),
                style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            '${state.tr('dpCollectedBy')}: ${_collectorLabel(state, e)}'
            '${(e.transactionRef ?? '').isNotEmpty ? ' • Ref: ${e.transactionRef}' : ''}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    e.isPending
                        ? (canCheck
                            ? statusText
                            : '$statusText • ${state.tr(DigitalPaymentEntry.managerConfirms(e.paidToPhone) ? 'dpManagerChecks' : 'dpOwnerChecks')}')
                        : '$statusText${e.confirmedBy != null ? ' • ${e.confirmedBy}' : ''}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: statusColor),
                  ),
                ),
              ),
              const Spacer(),
              if ((e.receiptScreenshot ?? '').isNotEmpty)
                IconButton(
                  tooltip: state.tr('dpPhoto'),
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(PhosphorIconsRegular.image, size: 18, color: Color(0xFF38BDF8)),
                  onPressed: () => _showPhoto(context, state, e),
                ),
            ],
          ),
          if (canCheck) ...[
            const SizedBox(height: 6),
            if (e.isPending)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      key: ValueKey('dp_confirm_${e.id}'),
                      onPressed: busy ? null : () => _set(context, state, e, PaymentConfirmStatus.confirmed),
                      icon: const Icon(PhosphorIconsRegular.checkCircle, size: 16),
                      label: Text(state.tr('dpReceived'), style: const TextStyle(fontWeight: FontWeight.w800)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.cashGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: ValueKey('dp_not_received_${e.id}'),
                      onPressed: busy ? null : () => _askNotReceived(context, state, e),
                      icon: const Icon(PhosphorIconsRegular.xCircle, size: 16, color: Colors.redAccent),
                      label: Text(
                        state.tr('dpNotReceived'),
                        style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.redAccent),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.redAccent),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              )
            else
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: ValueKey('dp_undo_${e.id}'),
                  onPressed: busy ? null : () => _set(context, state, e, PaymentConfirmStatus.pending),
                  child: Text(state.tr('dpUndo')),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Future<void> _set(BuildContext context, dynamic state, DigitalPaymentEntry e, PaymentConfirmStatus status) async {
    setState(() => _busy.add(e.id));
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ok = await state.setDigitalPaymentStatus(e, status) as bool;
      if (!ok) {
        messenger.showSnackBar(SnackBar(content: Text(state.tr('dpNotAllowed'))));
      }
    } finally {
      if (mounted) setState(() => _busy.remove(e.id));
    }
  }

  Future<void> _askNotReceived(BuildContext context, dynamic state, DigitalPaymentEntry e) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text(state.tr('dpNotReceivedConfirmTitle'), style: const TextStyle(color: Colors.white, fontSize: 16)),
        content: Text(
          '${e.title} • ${CurrencyFormatter.format(e.amount)}\n\n${state.tr('dpNotReceivedConfirmBody')}',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(state.tr('cancel'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(state.tr('dpNotReceived')),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      await _set(context, state, e, PaymentConfirmStatus.notReceived);
    }
  }

  void _showPhoto(BuildContext context, dynamic state, DigitalPaymentEntry e) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF1E293B),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${e.title} • ${CurrencyFormatter.format(e.amount)}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Colors.white),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(PhosphorIconsRegular.x, size: 20, color: Colors.white70),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ReceiptImageHelper.buildImage(
                  e.receiptScreenshot,
                  fit: BoxFit.contain,
                  fallback: Center(
                    child: Text(state.tr('noReceiptImageAvailable'), style: const TextStyle(color: Colors.white70)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

