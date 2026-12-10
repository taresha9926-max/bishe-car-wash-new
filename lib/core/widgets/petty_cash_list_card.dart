import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';
import 'package:bishe_car_wash/core/utils/receipt_image_helper.dart';
import 'package:bishe_car_wash/features/admin/domain/models/petty_cash_expense.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';

/// Petty cash expenses of a period, with who paid them (Cashier or Manager).
/// Shared by the Manager desk (today), the Admin and the Accountant (their period).
/// Collapsed it shows the totals per desk; open it lists every expense with a
/// filter (All / Cashier / Manager) and the voucher photo.
class PettyCashListCard extends StatefulWidget {
  final bool Function(DateTime moment) inPeriod;
  final bool initiallyExpanded;

  /// 'cashier' or 'manager': show only that desk's expenses (no desk split, no filter).
  /// Null: both desks, with the All / Cashier / Manager filter.
  final String? onlyRole;

  const PettyCashListCard({super.key, required this.inPeriod, this.initiallyExpanded = false, this.onlyRole});

  @override
  State<PettyCashListCard> createState() => _PettyCashListCardState();
}

class _PettyCashListCardState extends State<PettyCashListCard> {
  late bool _open = widget.initiallyExpanded;
  String _filter = 'all'; // 'all', 'cashier', 'manager'

  bool _isManager(String role) {
    final r = role.toLowerCase();
    return r == 'manager' || r == 'operationalmanager';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    String roleOf(PettyCashExpense e) => state.pettyRoleOf(e) as String;
    final only = widget.onlyRole;
    final all = (state.pettyCashExpenses as List)
        .cast<PettyCashExpense>()
        .where((e) => widget.inPeriod(e.loggedAt))
        .where((e) => only == null || _isManager(roleOf(e)) == _isManager(only))
        .toList()
      ..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
    final cashierTotal = all.where((e) => !_isManager(roleOf(e))).fold<double>(0, (s, e) => s + e.amount);
    final managerTotal = all.where((e) => _isManager(roleOf(e))).fold<double>(0, (s, e) => s + e.amount);
    final shown = all.where((e) {
      if (_filter == 'all') return true;
      return _filter == 'manager' ? _isManager(roleOf(e)) : !_isManager(roleOf(e));
    }).toList();
    final shownTotal = shown.fold<double>(0, (s, e) => s + e.amount);

    return Container(
      key: const Key('petty_cash_list_card'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.deepOrangeAccent.withValues(alpha: 0.45), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            key: const Key('petty_cash_list_toggle'),
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(PhosphorIconsRegular.tray, color: Colors.deepOrangeAccent, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${state.tr('pettyListTitle')} (${all.length})',
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          only != null
                              ? '${state.tr('moneyGrandTotal')}: ${CurrencyFormatter.format(cashierTotal + managerTotal)}'
                              : '${state.tr('byDeskCashier')}: ${CurrencyFormatter.format(cashierTotal)} • '
                                  '${state.tr('byDeskManager')}: ${CurrencyFormatter.format(managerTotal)} • '
                                  '${state.tr('moneyGrandTotal')}: ${CurrencyFormatter.format(cashierTotal + managerTotal)}',
                          style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Icon(_open ? PhosphorIconsRegular.caretUp : PhosphorIconsRegular.caretDown, color: Colors.deepOrangeAccent),
                ],
              ),
            ),
          ),
          if (_open)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (only == null) ...[
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final (id, label) in [
                        ('all', state.tr('dpAll') as String),
                        ('cashier', state.tr('byDeskCashier') as String),
                        ('manager', state.tr('byDeskManager') as String),
                      ])
                        ChoiceChip(
                          key: Key('petty_filter_$id'),
                          label: Text(label, style: const TextStyle(fontSize: 11.5)),
                          selected: _filter == id,
                          onSelected: (_) => setState(() => _filter = id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ],
                  if (shown.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(state.tr('pettyNone'), style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                    )
                  else
                    _table(context, state, shown, shownTotal, roleOf),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _table(BuildContext context, dynamic state, List<PettyCashExpense> rows, double total, String Function(PettyCashExpense) roleOf) {
    Widget cell(String t, {bool end = false, Color color = AppColors.textPrimary, FontWeight w = FontWeight.w600}) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Text(t, textAlign: end ? TextAlign.right : TextAlign.left, style: TextStyle(fontSize: 11.5, color: color, fontWeight: w)),
        );
    final headers = [
      state.tr('moneyColTime'),
      state.tr('moneyColAmount'),
      state.tr('pettyColCategory'),
      state.tr('pettyColReason'),
      state.tr('pettyColBy'),
      state.tr('acctVoucher'),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        const minWidth = 640.0;
        final width = constraints.maxWidth > minWidth ? constraints.maxWidth : minWidth;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: width,
            child: Table(
              columnWidths: const {
                0: IntrinsicColumnWidth(),
                1: IntrinsicColumnWidth(),
                2: FlexColumnWidth(1.1),
                3: FlexColumnWidth(2),
                4: FlexColumnWidth(1.4),
                5: IntrinsicColumnWidth(),
              },
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.cardBorder))),
                  children: [
                    for (var i = 0; i < headers.length; i++)
                      cell(headers[i] as String, end: i == 1, color: AppColors.textSecondary, w: FontWeight.w800),
                  ],
                ),
                for (final e in rows)
                  TableRow(
                    children: [
                      cell(DateFormatter.formatDateTime(e.loggedAt), color: AppColors.textSecondary),
                      cell(CurrencyFormatter.format(e.amount), end: true, w: FontWeight.w800),
                      cell(e.category),
                      cell(e.reason.isEmpty ? '—' : e.reason, color: AppColors.textSecondary),
                      cell('${e.cashierName} (${state.tr(_isManager(roleOf(e)) ? 'byDeskManager' : 'byDeskCashier')})'),
                      (e.voucherScreenshot != null && e.voucherScreenshot!.isNotEmpty)
                          ? TextButton.icon(
                              key: Key('petty_voucher_${e.id}'),
                              icon: const Icon(PhosphorIconsRegular.image, size: 14),
                              label: Text(state.tr('acctVoucher') as String, style: const TextStyle(fontSize: 11.5)),
                              onPressed: () => _showVoucher(context, state, e),
                            )
                          : cell(state.tr('acctNoPhoto') as String, color: AppColors.textMuted),
                    ],
                  ),
                TableRow(
                  decoration: const BoxDecoration(border: Border(top: BorderSide(color: Colors.deepOrangeAccent))),
                  children: [
                    cell('${state.tr('moneyGrandTotal')} (${rows.length})', color: Colors.deepOrangeAccent, w: FontWeight.w900),
                    cell(CurrencyFormatter.format(total), end: true, color: Colors.deepOrangeAccent, w: FontWeight.w900),
                    cell(''),
                    cell(''),
                    cell(''),
                    cell(''),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showVoucher(BuildContext context, dynamic state, PettyCashExpense e) {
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
                        '${e.category} • ${CurrencyFormatter.format(e.amount)}',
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
                  e.voucherScreenshot,
                  fit: BoxFit.contain,
                  fallback: Center(
                    child: Text(state.tr('noReceiptImageAvailable') as String, style: const TextStyle(color: Colors.white70)),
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
