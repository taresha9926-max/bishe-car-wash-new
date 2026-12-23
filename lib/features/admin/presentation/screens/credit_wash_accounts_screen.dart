import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/print_export_helper.dart';
import '../../../../core/widgets/language_switcher_action.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import '../../domain/models/credit_customer.dart';
import '../widgets/credit_accounts_widgets.dart';

enum _CreditPeriod { today, thisMonth, lastMonth, custom }

/// "Credit car wash" (Admin and Accountant, from the front page): every institution with
/// its credit cars and payments for the chosen period (today by default), the total
/// owed, and per institution: the full car list, Print bill, Export and Record payment.
class CreditWashAccountsScreen extends StatefulWidget {
  const CreditWashAccountsScreen({super.key});

  @override
  State<CreditWashAccountsScreen> createState() => _CreditWashAccountsScreenState();
}

class _CreditWashAccountsScreenState extends State<CreditWashAccountsScreen> {
  _CreditPeriod _period = _CreditPeriod.today;
  DateTimeRange? _custom;
  Future<(List<CreditWash>, List<CreditPayment>)>? _loading;
  final Set<String> _open = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = AppStateProvider.read(context);
      state.markCreditWashesSeen();
      state.loadCreditData();
    });
  }

  (DateTime, DateTime) _range() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (_period) {
      case _CreditPeriod.today:
        return (today, today.add(const Duration(days: 1)));
      case _CreditPeriod.thisMonth:
        final end = DateFormatter.monthEndOf(now);
        return (DateFormatter.monthStartOf(now), DateTime(end.year, end.month, end.day + 1));
      case _CreditPeriod.lastMonth:
        final start = DateFormatter.previousMonthStartOf(now);
        final end = DateFormatter.monthEndOf(start);
        return (start, DateTime(end.year, end.month, end.day + 1));
      case _CreditPeriod.custom:
        final r = _custom ?? DateTimeRange(start: today, end: today);
        return (
          DateTime(r.start.year, r.start.month, r.start.day),
          DateTime(r.end.year, r.end.month, r.end.day + 1),
        );
    }
  }

  String _periodLabel(dynamic state) {
    final (from, to) = _range();
    final last = to.subtract(const Duration(days: 1));
    return from == last ? DateFormatter.formatDate(from) : DateFormatter.formatRange(from, last);
  }

  void _reload() => setState(() => _loading = null);

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final (from, to) = _range();
    _loading ??= state.creditActivity(from, to);
    final customers = state.creditCustomers;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(state.tr('creditCarWashService'), key: const ValueKey('credit_accounts_title')),
        actions: [
          IconButton(
            tooltip: state.tr('refresh'),
            icon: const Icon(PhosphorIconsRegular.arrowsClockwise),
            onPressed: () async {
              await state.loadCreditData();
              _reload();
            },
          ),
          const LanguageSwitcherAction(isDark: true),
        ],
      ),
      body: FutureBuilder<(List<CreditWash>, List<CreditPayment>)>(
        future: _loading,
        builder: (context, snap) {
          final loading = snap.connectionState != ConnectionState.done;
          final (washes, pays) = snap.data ?? (const <CreditWash>[], const <CreditPayment>[]);
          final washedTotal = washes.fold<double>(0, (s, w) => s + w.amount);
          final paidTotal = pays.fold<double>(0, (s, p) => s + p.amount);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _periodBar(context, state),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _stat(state.tr('creditCarsInPeriod'), '${washes.length}', const Color(0xFF5EEAD4)),
                        _stat(state.tr('creditWashedTotal'), CurrencyFormatter.format(washedTotal), Colors.white),
                        _stat(state.tr('creditPaidTotal'), CurrencyFormatter.format(paidTotal), AppColors.statusCompleted),
                        _stat(state.tr('creditTotalOwedAll'), CurrencyFormatter.format(state.totalCreditOwed), Colors.orangeAccent),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text('${customers.length} ${state.tr('creditInstitutions')} • ${_periodLabel(state)}',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
                        ),
                        OutlinedButton.icon(
                          key: const ValueKey('credit_export_all'),
                          onPressed: washes.isEmpty ? null : () => _exportCsv(state, null, washes),
                          icon: const Icon(PhosphorIconsRegular.downloadSimple, size: 16),
                          label: Text(state.tr('creditExportAll')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (loading)
                      const Padding(
                        padding: EdgeInsets.all(30),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (customers.isEmpty)
                      Text(state.tr('creditNoInstitutions'), style: const TextStyle(color: AppColors.textSecondary))
                    else
                      for (final c in customers)
                        _institutionCard(
                          context,
                          state,
                          c,
                          washes.where((w) => w.customerId == c.id).toList(),
                          pays.where((p) => p.customerId == c.id).toList(),
                        ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _periodBar(BuildContext context, dynamic state) {
    Widget chip(_CreditPeriod p, String label) => ChoiceChip(
          key: ValueKey('credit_period_${p.name}'),
          label: Text(label),
          selected: _period == p,
          onSelected: (_) async {
            if (p == _CreditPeriod.custom) {
              final now = DateTime.now();
              final r = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2026, 1, 1),
                lastDate: now,
                initialDateRange: _custom ?? DateTimeRange(start: now.subtract(const Duration(days: 6)), end: now),
              );
              if (r == null) return;
              _custom = r;
            }
            setState(() {
              _period = p;
              _loading = null;
            });
          },
        );
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        chip(_CreditPeriod.today, state.tr('creditPeriodToday')),
        chip(_CreditPeriod.thisMonth, state.tr('creditPeriodThisMonth')),
        chip(_CreditPeriod.lastMonth, state.tr('creditPeriodLastMonth')),
        chip(_CreditPeriod.custom, state.tr('creditPeriodCustom')),
      ],
    );
  }

  Widget _stat(String label, String value, Color color) => Container(
        constraints: const BoxConstraints(minWidth: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5)),
            const SizedBox(height: 2),
            Text(value, style: TextStyle(color: color, fontSize: 17, fontWeight: FontWeight.w900)),
          ],
        ),
      );

  Widget _institutionCard(
      BuildContext context, dynamic state, CreditCustomer c, List<CreditWash> washes, List<CreditPayment> pays) {
    final CreditBalance bal = state.creditBalanceOf(c.id);
    final washed = washes.fold<double>(0, (s, w) => s + w.amount);
    final paid = pays.fold<double>(0, (s, p) => s + p.amount);
    final isOpen = _open.contains(c.id);
    final lang = state.currentLang as String;

    return Container(
      key: ValueKey('credit_accounts_inst_${c.id}'),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF14B8A6).withValues(alpha: isOpen ? 0.9 : 0.45), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => isOpen ? _open.remove(c.id) : _open.add(c.id)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(PhosphorIconsRegular.buildings, color: Color(0xFF5EEAD4)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.isActive ? c.name : '${c.name} (${state.tr('creditInactive')})',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14.5)),
                        Text(
                          [
                            if (c.tin.isNotEmpty) 'TIN ${c.tin}',
                            if (c.terms.isNotEmpty) c.terms,
                            if (c.contactPerson.isNotEmpty || c.phone.isNotEmpty)
                              [c.contactPerson, c.phone].where((x) => x.isNotEmpty).join(' '),
                          ].join(' • '),
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${state.tr('creditCarsInPeriod')}: ${washes.length} • ${CurrencyFormatter.format(washed)}'
                          '${paid > 0 ? ' • ${state.tr('creditPaidTotal')}: ${CurrencyFormatter.format(paid)}' : ''}',
                          style: const TextStyle(color: Color(0xFF99F6E4), fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(state.tr('creditBalanceOwed'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5)),
                      Text(CurrencyFormatter.format(bal.balance),
                          style: TextStyle(
                            color: bal.balance > 0.5 ? Colors.orangeAccent : AppColors.statusCompleted,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                          )),
                    ],
                  ),
                  const SizedBox(width: 6),
                  Icon(isOpen ? PhosphorIconsRegular.caretUp : PhosphorIconsRegular.caretDown, color: AppColors.textSecondary),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  key: ValueKey('credit_print_bill_${c.id}'),
                  onPressed: () => _printBill(state, c, washes, pays, bal),
                  icon: const Icon(PhosphorIconsRegular.printer, size: 15),
                  label: Text(state.tr('creditPrintBill')),
                ),
                TextButton.icon(
                  key: ValueKey('credit_export_${c.id}'),
                  onPressed: washes.isEmpty ? null : () => _exportCsv(state, c, washes),
                  icon: const Icon(PhosphorIconsRegular.downloadSimple, size: 15),
                  label: Text(state.tr('creditExport')),
                ),
                TextButton.icon(
                  key: ValueKey('credit_accounts_pay_${c.id}'),
                  onPressed: () async {
                    await showRecordCreditPaymentDialog(context, c);
                    if (mounted) _reload();
                  },
                  icon: const Icon(PhosphorIconsRegular.money, size: 15),
                  label: Text(state.tr('creditRecordPayment')),
                ),
              ],
            ),
          ),
          if (isOpen) ...[
            const Divider(height: 1, color: AppColors.cardBorder),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (washes.isEmpty)
                    Text(state.tr('creditNoCarsInPeriod'), style: const TextStyle(color: AppColors.textMuted, fontSize: 12))
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        key: ValueKey('credit_wash_table_${c.id}'),
                        headingRowHeight: 34,
                        dataRowMinHeight: 32,
                        dataRowMaxHeight: 48,
                        columnSpacing: 18,
                        headingTextStyle:
                            const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w800, fontSize: 11.5),
                        dataTextStyle: const TextStyle(color: Colors.white, fontSize: 12),
                        columns: [
                          DataColumn(label: Text(state.tr('moneyColTime'))),
                          DataColumn(label: Text(state.tr('licensePlate'))),
                          DataColumn(label: Text(state.tr('creditCarType'))),
                          DataColumn(label: Text(state.tr('creditServices'))),
                          DataColumn(label: Text(state.tr('creditCouponShort'))),
                          DataColumn(label: Text(state.tr('creditDriverName'))),
                          DataColumn(label: Text(state.tr('creditDesk'))),
                          DataColumn(label: Text(state.tr('moneyColAmount')), numeric: true),
                        ],
                        rows: [
                          for (final w in washes)
                            DataRow(cells: [
                              DataCell(Text(DateFormatter.formatShortDateTime(w.washedAt))),
                              DataCell(Text(w.plate, style: const TextStyle(fontWeight: FontWeight.w800))),
                              DataCell(Text(w.carType.localizedName(lang))),
                              DataCell(SizedBox(width: 200, child: Text(w.services.join(', ')))),
                              DataCell(
                                Row(mainAxisSize: MainAxisSize.min, children: [
                                  Text(w.couponLabel),
                                  if (w.couponPhoto != null) ...[
                                    const SizedBox(width: 4),
                                    const Icon(PhosphorIconsRegular.image, size: 14, color: Color(0xFF5EEAD4)),
                                  ],
                                ]),
                                onTap: w.couponPhoto == null ? null : () => _showCoupon(context, state, w),
                              ),
                              DataCell(Text(w.driverName)),
                              DataCell(Text(state.tr(w.desk == 'manager' ? 'refundDeskManager' : 'refundDeskCashier'))),
                              DataCell(Text(CurrencyFormatter.format(w.amount), style: const TextStyle(fontWeight: FontWeight.w800))),
                            ]),
                        ],
                      ),
                    ),
                  if (pays.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(state.tr('creditPaymentsInPeriod'),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
                    for (final p in pays)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${DateFormatter.formatShortDate(p.paidAt)} • ${CurrencyFormatter.format(p.amount)} • '
                          '${state.tr('creditAccount_${p.account}')}${p.reference.isNotEmpty ? ' • ${p.reference}' : ''} • ${p.recordedBy}',
                          style: const TextStyle(color: AppColors.statusCompleted, fontSize: 12),
                        ),
                      ),
                  ],
                  const Divider(height: 18, color: AppColors.cardBorder),
                  Text(
                    '${state.tr('creditWashedTotal')}: ${CurrencyFormatter.format(washed)} (${washes.length}) • '
                    '${state.tr('creditPaidTotal')}: ${CurrencyFormatter.format(paid)} • '
                    '${state.tr('creditBalanceOwed')}: ${CurrencyFormatter.format(bal.balance)}',
                    style: const TextStyle(color: Color(0xFF5EEAD4), fontWeight: FontWeight.w800, fontSize: 12.5),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showCoupon(BuildContext context, dynamic state, CreditWash w) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        content: SizedBox(width: 420, child: CreditWashLine(wash: w)),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('close')))],
      ),
    );
  }

  /// The institution's bill for the chosen period: every credit car, totals and balance.
  void _printBill(dynamic state, CreditCustomer c, List<CreditWash> washes, List<CreditPayment> pays, CreditBalance bal) {
    final washed = washes.fold<double>(0, (s, w) => s + w.amount);
    final paid = pays.fold<double>(0, (s, p) => s + p.amount);
    final lang = state.currentLang as String;
    PrintExportHelper.printTableReport(
      title: '${state.tr('creditBillTitle')} • ${c.name}',
      subtitle: [
        _periodLabel(state),
        if (c.tin.isNotEmpty) 'TIN ${c.tin}',
        if (c.terms.isNotEmpty) c.terms,
        if (c.contactPerson.isNotEmpty) c.contactPerson,
        if (c.phone.isNotEmpty) c.phone,
      ].join(' • '),
      headers: [
        state.tr('moneyColTime'),
        state.tr('licensePlate'),
        state.tr('creditCarType'),
        state.tr('creditServices'),
        state.tr('creditCouponShort'),
        state.tr('creditDriverName'),
        '${state.tr('moneyColAmount')} (ETB)',
      ],
      rows: [
        for (final w in washes.reversed)
          [
            DateFormatter.formatShortDateTime(w.washedAt),
            w.plate,
            w.carType.localizedName(lang),
            w.services.join(', '),
            w.couponLabel,
            w.driverName,
            w.amount.toStringAsFixed(2),
          ],
      ],
      summaryTotals: {
        state.tr('creditCarsInPeriod'): '${washes.length}',
        state.tr('creditWashedTotal'): '${washed.toStringAsFixed(2)} ETB',
        if (paid > 0) state.tr('creditPaidTotal'): '${paid.toStringAsFixed(2)} ETB',
        state.tr('creditBalanceOwed'): '${bal.balance.toStringAsFixed(2)} ETB',
      },
      signatureLines: [state.tr('creditPreparedBy'), state.tr('creditReceivedBy')],
    );
  }

  /// CSV (opens in Excel): one institution, or all of them when [c] is null.
  void _exportCsv(dynamic state, CreditCustomer? c, List<CreditWash> washes) {
    final (from, to) = _range();
    final last = to.subtract(const Duration(days: 1));
    String d(DateTime x) => '${x.year}-${x.month.toString().padLeft(2, '0')}-${x.day.toString().padLeft(2, '0')}';
    final who = c == null ? 'all' : c.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    PrintExportHelper.exportCsv(
      fileName: 'bishe_credit_${who}_${d(from)}_${d(last)}.csv',
      headers: const ['Date', 'Institution', 'Plate', 'Car type', 'Services', 'Coupon', 'Driver', 'Desk', 'Amount (ETB)'],
      rows: [
        for (final w in washes.reversed)
          [
            DateFormatter.formatShortDateTime(w.washedAt),
            w.customerName,
            w.plate,
            w.carType.name,
            w.services.join(', '),
            w.couponLabel,
            w.driverName,
            w.desk,
            w.amount.toStringAsFixed(2),
          ],
      ],
    );
  }
}
