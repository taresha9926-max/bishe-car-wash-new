import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/print_export_helper.dart';
import '../../../../core/utils/receipt_image_helper.dart';
import '../../../auth_roles/domain/models/user_role.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import '../../domain/models/credit_customer.dart';

/// Credit car wash for the Admin and the Accountant: what each institution owes, the new
/// credit cars (with their signed coupons), recording a payment and the monthly statement.
class CreditAccountsCard extends StatelessWidget {
  /// Only this institution (the Admin's institution page); null: all of them.
  final String? onlyCustomerId;

  const CreditAccountsCard({super.key, this.onlyCustomerId});

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final customers = state.creditCustomers.where((c) => onlyCustomerId == null || c.id == onlyCustomerId).toList();
    final unseen = onlyCustomerId == null ? state.unseenCreditWashes : const <CreditWash>[];

    return Container(
      key: ValueKey('credit_accounts_card_${onlyCustomerId ?? 'all'}'),
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF14B8A6).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onlyCustomerId == null) ...[
            Row(
              children: [
                const Icon(PhosphorIconsRegular.handshake, color: Color(0xFF5EEAD4), size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(state.tr('creditAccountsTitle'),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14.5)),
                ),
                Text('${state.tr('creditTotalOwed')}: ${CurrencyFormatter.format(state.totalCreditOwed)}',
                    style: const TextStyle(color: Color(0xFF5EEAD4), fontWeight: FontWeight.w900, fontSize: 12.5)),
              ],
            ),
            const SizedBox(height: 8),
          ],
          if (unseen.isNotEmpty) ...[
            Container(
              key: const ValueKey('credit_new_washes'),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF042F2E),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('${state.tr('creditNewWashes')} (${unseen.length})',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                      ),
                      TextButton(
                        key: const ValueKey('credit_mark_seen'),
                        onPressed: state.markCreditWashesSeen,
                        child: Text(state.tr('creditMarkSeen')),
                      ),
                    ],
                  ),
                  for (final w in unseen.take(8)) CreditWashLine(wash: w),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (customers.isEmpty)
            Text(state.tr('creditNoInstitutions'), style: const TextStyle(color: AppColors.textSecondary))
          else
            for (final c in customers) _balanceRow(context, state, c),
        ],
      ),
    );
  }

  Widget _balanceRow(BuildContext context, dynamic state, CreditCustomer c) {
    final CreditBalance bal = state.creditBalanceOf(c.id);
    return Container(
      key: ValueKey('credit_balance_${c.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(c.name + (c.isActive ? '' : ' (${state.tr('creditInactive')})'),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5)),
              ),
              Text(CurrencyFormatter.format(bal.balance),
                  style: TextStyle(
                    color: bal.balance > 0.5 ? Colors.orangeAccent : AppColors.statusCompleted,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  )),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '${state.tr('creditWashedTotal')}: ${CurrencyFormatter.format(bal.washed)} (${bal.cars}) • '
            '${state.tr('creditPaidTotal')}: ${CurrencyFormatter.format(bal.paid)}'
            '${c.terms.isNotEmpty ? ' • ${c.terms}' : ''}',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            children: [
              TextButton.icon(
                key: ValueKey('credit_record_payment_${c.id}'),
                onPressed: () => showRecordCreditPaymentDialog(context, c),
                icon: const Icon(PhosphorIconsRegular.money, size: 15),
                label: Text(state.tr('creditRecordPayment')),
              ),
              TextButton.icon(
                key: ValueKey('credit_statement_${c.id}'),
                onPressed: () => showCreditStatementDialog(context, c),
                icon: const Icon(PhosphorIconsRegular.fileText, size: 15),
                label: Text(state.tr('creditStatement')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One credit car: time, institution, plate, coupon, driver, amount; tap shows the coupon photo.
class CreditWashLine extends StatelessWidget {
  final CreditWash wash;

  const CreditWashLine({super.key, required this.wash});

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    return InkWell(
      onTap: wash.couponPhoto == null
          ? null
          : () => showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: AppColors.surface,
                  title: Text('${state.tr('creditCouponShort')} ${wash.couponLabel} • ${wash.plate}',
                      style: const TextStyle(color: Colors.white)),
                  content: SizedBox(
                    width: 420,
                    height: 420,
                    child: ReceiptImageHelper.buildImage(wash.couponPhoto, fit: BoxFit.contain),
                  ),
                  actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('close')))],
                ),
              ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(wash.couponPhoto == null ? PhosphorIconsRegular.ticket : PhosphorIconsRegular.image,
                size: 15, color: const Color(0xFF5EEAD4)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${DateFormatter.formatShortDateTime(wash.washedAt)} • ${wash.customerName} • ${wash.plate} • '
                '${state.tr('creditCouponShort')} ${wash.couponLabel} • ${wash.driverName}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(CurrencyFormatter.format(wash.amount),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

/// Admin or Accountant: money an institution paid (amount, date, account, reference).
Future<void> showRecordCreditPaymentDialog(BuildContext context, CreditCustomer c) {
  final amount = TextEditingController();
  final reference = TextEditingController();
  final note = TextEditingController();
  var account = 'brighten';
  var paidAt = DateTime.now();
  var saving = false;
  return showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(builder: (ctx, setD) {
      final state = AppStateProvider.of(ctx);
      final bal = state.creditBalanceOf(c.id);
      return AlertDialog(
        key: const Key('credit_payment_dialog'),
        backgroundColor: AppColors.surface,
        title: Text('${state.tr('creditRecordPayment')} • ${c.name}', style: const TextStyle(color: Colors.white)),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${state.tr('creditBalanceOwed')}: ${CurrencyFormatter.format(bal.balance)}',
                    style: const TextStyle(color: Color(0xFF5EEAD4), fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('credit_payment_amount'),
                  controller: amount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: Colors.white),
                  onChanged: (_) => setD(() {}),
                  decoration: InputDecoration(isDense: true, labelText: '${state.tr('creditPaymentAmount')} (ETB)'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text('${state.tr('creditPaidOn')}: ${DateFormatter.formatShortDate(paidAt)}',
                          style: const TextStyle(color: Colors.white)),
                    ),
                    TextButton(
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: ctx,
                          initialDate: paidAt,
                          firstDate: DateTime(2026, 1, 1),
                          lastDate: DateTime.now(),
                        );
                        if (d != null) setD(() => paidAt = d);
                      },
                      child: Text(state.tr('creditChangeDate')),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(state.tr('creditPaidInto'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final a in CreditPayment.accounts)
                      ChoiceChip(
                        key: ValueKey('credit_account_$a'),
                        label: Text(state.tr('creditAccount_$a')),
                        selected: account == a,
                        onSelected: (_) => setD(() => account = a),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: reference,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(isDense: true, labelText: state.tr('creditPaymentReference')),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: note,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(isDense: true, labelText: '${state.tr('creditNote')} (${state.tr('optional')})'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: saving ? null : () => Navigator.pop(ctx), child: Text(state.tr('cancel'))),
          ElevatedButton(
            key: const Key('credit_payment_save'),
            onPressed: saving || (double.tryParse(amount.text.trim()) ?? 0) <= 0
                ? null
                : () async {
                    setD(() => saving = true);
                    final messenger = ScaffoldMessenger.of(ctx);
                    final nav = Navigator.of(ctx);
                    try {
                      await state.recordCreditPayment(
                        customerId: c.id,
                        amount: double.parse(amount.text.trim()),
                        paidAt: paidAt,
                        account: account,
                        reference: reference.text,
                        note: note.text,
                      );
                      nav.pop();
                      messenger.showSnackBar(SnackBar(
                        backgroundColor: AppColors.statusCompleted,
                        content: Text(state.tr('creditPaymentSaved')),
                      ));
                    } catch (e) {
                      setD(() => saving = false);
                      messenger.showSnackBar(SnackBar(
                        backgroundColor: Colors.redAccent,
                        content: Text(e is StateError ? e.message : '$e'),
                      ));
                    }
                  },
            child: Text(state.tr('save')),
          ),
        ],
      );
    }),
  );
}

/// The institution's statement for one month: its credit cars (coupon, plate, services,
/// amount) and payments, with totals. Printable, to send as the bill.
Future<void> showCreditStatementDialog(BuildContext context, CreditCustomer c) {
  // Months follow the calendar in use (Ethiopian pay months, or Gregorian).
  var month = DateFormatter.monthStartOf(DateTime.now());
  Future<(List<CreditWash>, List<CreditPayment>)>? loading;
  return showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(builder: (ctx, setD) {
      final state = AppStateProvider.of(ctx);
      final end = DateFormatter.monthEndOf(month);
      final next = DateTime(end.year, end.month, end.day + 1);
      loading ??= state.creditStatement(c.id, month, next);
      final monthLabel = DateFormatter.formatPayMonth(month);
      return AlertDialog(
        key: const Key('credit_statement_dialog'),
        backgroundColor: AppColors.surface,
        title: Row(
          children: [
            Expanded(
              child: Text('${state.tr('creditStatement')} • ${c.name}', style: const TextStyle(color: Colors.white)),
            ),
            IconButton(
              icon: const Icon(PhosphorIconsRegular.caretLeft, color: Colors.white),
              onPressed: () => setD(() {
                month = DateFormatter.previousMonthStartOf(month);
                loading = null;
              }),
            ),
            Text(monthLabel, style: const TextStyle(color: Colors.white, fontSize: 13)),
            IconButton(
              icon: const Icon(PhosphorIconsRegular.caretRight, color: Colors.white),
              onPressed: next.isAfter(DateTime.now())
                  ? null
                  : () => setD(() {
                        month = next;
                        loading = null;
                      }),
            ),
          ],
        ),
        content: SizedBox(
          width: 560,
          child: FutureBuilder<(List<CreditWash>, List<CreditPayment>)>(
            future: loading,
            builder: (_, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
              }
              final (washes, pays) = snap.data ?? (const <CreditWash>[], const <CreditPayment>[]);
              final washed = washes.fold<double>(0, (s, w) => s + w.amount);
              final paid = pays.fold<double>(0, (s, p) => s + p.amount);
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (washes.isEmpty)
                      Text(state.tr('creditNoneThisMonth'), style: const TextStyle(color: AppColors.textSecondary))
                    else
                      for (final w in washes) CreditWashLine(wash: w),
                    const Divider(color: AppColors.cardBorder),
                    _line(state.tr('creditWashedTotal'), '${CurrencyFormatter.format(washed)} (${washes.length})'),
                    for (final p in pays)
                      _line('${state.tr('creditPaymentReceived')} ${DateFormatter.formatShortDate(p.paidAt)}',
                          '- ${CurrencyFormatter.format(p.amount)}'),
                    _line(state.tr('creditBalanceOwed'), CurrencyFormatter.format(state.creditBalanceOf(c.id).balance),
                        strong: true),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        key: const Key('credit_statement_print'),
                        onPressed: () => PrintExportHelper.printTableReport(
                          title: '${state.tr('creditStatement')} • ${c.name}',
                          subtitle: '$monthLabel${c.tin.isNotEmpty ? ' • TIN ${c.tin}' : ''}',
                          headers: [
                            state.tr('moneyColTime'),
                            state.tr('licensePlate'),
                            state.tr('creditCouponShort'),
                            state.tr('creditServices'),
                            state.tr('creditDriverName'),
                            state.tr('moneyColAmount'),
                          ],
                          rows: [
                            for (final w in washes.reversed)
                              [
                                DateFormatter.formatShortDateTime(w.washedAt),
                                w.plate,
                                w.couponLabel,
                                w.services.join(', '),
                                w.driverName,
                                w.amount.toStringAsFixed(2),
                              ],
                          ],
                          summaryTotals: {
                            state.tr('creditWashedTotal'): '${washed.toStringAsFixed(2)} ETB',
                            state.tr('creditPaidThisMonth'): '${paid.toStringAsFixed(2)} ETB',
                            state.tr('creditBalanceOwed'): '${state.creditBalanceOf(c.id).balance.toStringAsFixed(2)} ETB',
                          },
                          signatureLines: [state.tr('creditPreparedBy'), state.tr('creditReceivedBy')],
                        ),
                        icon: const Icon(PhosphorIconsRegular.printer, size: 16),
                        label: Text(state.tr('print')),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('close')))],
      );
    }),
  );
}

Widget _line(String label, String value, {bool strong = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5))),
          Text(value,
              style: TextStyle(
                color: strong ? const Color(0xFF5EEAD4) : Colors.white,
                fontWeight: strong ? FontWeight.w900 : FontWeight.w700,
              )),
        ],
      ),
    );

/// True for the roles that see the credit accounts.
bool seesCreditAccounts(dynamic state) =>
    state.currentRole == UserRole.admin || state.currentRole == UserRole.accountant;
