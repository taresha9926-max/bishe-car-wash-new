import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/core/utils/print_export_helper.dart';
import 'package:bishe_car_wash/features/admin/domain/models/daily_financial_closing.dart';
import 'package:bishe_car_wash/features/admin/domain/models/salary_payment.dart';
import 'package:bishe_car_wash/features/admin/domain/models/washer_pool_row.dart';
import 'package:bishe_car_wash/core/widgets/app_date_picker.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';

/// Washer shares of the month (new pay rules), for the Admin and the Accountant.
/// One row per washer: cars, car shares (pre-commission), tips paid in cash, part of the
/// month's expenses, base (shares − expenses), own rate and the washer's pay
/// (base × rate). Tap a washer for their cars. The same range as Monthly payroll, so
/// both cards always agree. The latest shift closings are shown on top.
class WasherSharesMonthCard extends StatefulWidget {
  final dynamic state;
  final bool initiallyExpanded;
  const WasherSharesMonthCard({super.key, required this.state, this.initiallyExpanded = false});

  @override
  State<WasherSharesMonthCard> createState() => _WasherSharesMonthCardState();
}

class _WasherSharesMonthCardState extends State<WasherSharesMonthCard> {
  late bool _open = widget.initiallyExpanded;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await widget.state.loadPayrollRange(widget.state.payrollFrom as DateTime, widget.state.payrollTo as DateTime);
      if (_open && mounted) widget.state.loadWasherMonthRows();
    });
  }

  String _d(DateTime d) => DateFormatter.formatCompactDate(d);
  String _dt(DateTime d) => DateFormatter.formatShortDateTime(d);

  Future<void> _setMonth(int delta) async {
    await widget.state.loadPayrollMonthOffset(delta);
    widget.state.loadWasherMonthRows();
  }

  Future<void> _pickRange() async {
    final picked = await AppDatePicker.pickDateRange(
      context,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime.now().add(const Duration(days: 31)),
      initialDateRange: DateTimeRange(start: widget.state.payrollFrom as DateTime, end: widget.state.payrollTo as DateTime),
    );
    if (picked == null) return;
    await widget.state.loadPayrollRange(picked.start, picked.end);
    widget.state.loadWasherMonthRows();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final lines = (state.payrollLines as List).cast<PayrollLine>().where((l) => l.isWasher).toList();
    final rows = (state.washerMonthRows as List).cast<WasherPoolRow>();
    final loading = (state.payrollLoading as bool) || (state.washerMonthLoading as bool);
    final from = state.payrollFrom as DateTime;
    final to = state.payrollTo as DateTime;

    double expensesOf(String id) => state.washerExpenseShare(id) as double;
    double rateOf(String id) => state.washerOwnRate(id) as double;
    int carsOf(String id) => rows.where((r) => r.washerId == id && r.share > 0).length;
    final totalShares = lines.fold<double>(0, (s, l) => s + l.carShares);
    final totalTips = lines.fold<double>(0, (s, l) => s + l.tipsPaidCash);
    final totalPay = lines.fold<double>(0, (s, l) => s + (state.washerPayrollCommission(l.staffId) as double));

    // Latest shift closings (last 2 days): the note for the Admin and Accountant.
    final now = DateTime.now();
    final recent = (state.dailyFinancialClosings as List)
        .cast<DailyFinancialClosing>()
        .where((c) => now.difference(c.closedAt).inHours < 48)
        .toList()
      ..sort((a, b) => b.closedAt.compareTo(a.closedAt));

    return Container(
      key: const Key('washer_shares_month_card'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.oromiaGold.withValues(alpha: 0.5), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            key: const Key('washer_shares_month_toggle'),
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              setState(() => _open = !_open);
              if (_open) state.loadWasherMonthRows();
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(PhosphorIconsRegular.usersThree, color: AppColors.oromiaGold, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.tr('washerSharesMonthTitle') as String,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_d(from)} – ${_d(to)} • ${state.tr('payrollColCarShares')}: ${CurrencyFormatter.format(totalShares)}'
                          ' • ${state.tr('washerPayCol')}: ${CurrencyFormatter.format(totalPay)}',
                          style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Icon(_open ? PhosphorIconsRegular.caretUp : PhosphorIconsRegular.caretDown, color: AppColors.oromiaGold),
                ],
              ),
            ),
          ),
          if (recent.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final c in recent.take(4))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(PhosphorIconsRegular.bellRinging, size: 14, color: Color(0xFFFCD34D)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${state.tr(c.shiftType == 'night' ? 'closingNoticeNight' : 'closingNoticeDay')} '
                              '${_dt(c.closedAt)} • ${c.cashierName} • ${state.tr('poolColCars')}: ${c.carsWashedCount + c.carpetsCleanedCount}'
                              ' • ${state.tr('kpiWasherCommission')}: ${CurrencyFormatter.format(c.commissionPool)}'
                              ' • ${state.tr('poolColTip')}: ${CurrencyFormatter.format(c.totalTipsAmount)}',
                              style: const TextStyle(fontSize: 11, color: Colors.white70, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          if (_open)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ActionChip(
                        key: const Key('washer_month_this'),
                        label: Text(state.tr('filterThisMonth') as String),
                        onPressed: () => _setMonth(0),
                      ),
                      ActionChip(
                        key: const Key('washer_month_last'),
                        label: Text(state.tr('payrollLastMonth') as String),
                        onPressed: () => _setMonth(-1),
                      ),
                      ActionChip(
                        key: const Key('washer_month_range'),
                        avatar: const Icon(PhosphorIconsRegular.calendarBlank, size: 14),
                        label: Text(state.tr('payrollPickRange') as String),
                        onPressed: _pickRange,
                      ),
                      OutlinedButton.icon(
                        key: const Key('washer_month_print'),
                        icon: const Icon(PhosphorIconsRegular.printer, size: 14),
                        label: Text(state.tr('printPayroll') as String),
                        onPressed: () => PrintExportHelper.printTableReport(
                          title: state.tr('washerSharesMonthTitle') as String,
                          subtitle: 'BISHE Auto Care • ${_d(from)} – ${_d(to)}',
                          headers: _headers(state),
                          rows: [
                            for (final l in lines)
                              [
                                l.name,
                                '${carsOf(l.staffId)}',
                                CurrencyFormatter.format(l.carShares),
                                CurrencyFormatter.format(l.tipsPaidCash),
                                CurrencyFormatter.format(expensesOf(l.staffId)),
                                CurrencyFormatter.format(_base(l.carShares, expensesOf(l.staffId))),
                                '${(rateOf(l.staffId) * 100).toStringAsFixed(0)}%',
                                CurrencyFormatter.format(state.washerPayrollCommission(l.staffId) as double),
                              ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(state.tr('washerSharesMonthSub') as String,
                      style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  if (loading) const LinearProgressIndicator(minHeight: 2),
                  _table(context, state, lines, carsOf, expensesOf, rateOf, totalShares, totalTips, totalPay),
                ],
              ),
            ),
        ],
      ),
    );
  }

  double _base(double shares, double expenses) => (shares - expenses) > 0 ? shares - expenses : 0.0;

  List<String> _headers(dynamic state) => [
        state.tr('poolColWasher') as String,
        state.tr('poolColCars') as String,
        state.tr('poolColShare') as String,
        state.tr('payrollColTipsCash') as String,
        state.tr('washerExpensePartCol') as String,
        state.tr('washerBaseCol') as String,
        state.tr('washerRateCol') as String,
        state.tr('washerPayCol') as String,
      ];

  Widget _table(
    BuildContext context,
    dynamic state,
    List<PayrollLine> lines,
    int Function(String) carsOf,
    double Function(String) expensesOf,
    double Function(String) rateOf,
    double totalShares,
    double totalTips,
    double totalPay,
  ) {
    Widget cell(String t, {bool end = false, Color color = AppColors.textPrimary, FontWeight w = FontWeight.w600}) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Text(t, textAlign: end ? TextAlign.right : TextAlign.left, style: TextStyle(fontSize: 11.5, color: color, fontWeight: w)),
        );
    final headers = _headers(state);
    return LayoutBuilder(
      builder: (context, constraints) {
        const minWidth = 760.0;
        final width = constraints.maxWidth > minWidth ? constraints.maxWidth : minWidth;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: width,
            child: Table(
              columnWidths: const {0: FlexColumnWidth(1.6)},
              defaultColumnWidth: const FlexColumnWidth(1),
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.cardBorder))),
                  children: [
                    for (var i = 0; i < headers.length; i++)
                      cell(headers[i], end: i > 0, color: AppColors.textSecondary, w: FontWeight.w800),
                  ],
                ),
                for (final l in lines)
                  TableRow(
                    key: ValueKey('washer_month_row_${l.staffId}'),
                    children: [
                      InkWell(
                        key: Key('washer_month_open_${l.staffId}'),
                        onTap: () => _showCars(context, state, l),
                        child: Row(
                          children: [
                            Flexible(child: cell(l.name, w: FontWeight.w800)),
                            const Icon(PhosphorIconsRegular.caretRight, size: 12, color: AppColors.textMuted),
                          ],
                        ),
                      ),
                      cell('${carsOf(l.staffId)}', end: true),
                      cell(CurrencyFormatter.format(l.carShares), end: true),
                      cell(CurrencyFormatter.format(l.tipsPaidCash), end: true, color: AppColors.oromiaGold),
                      cell(CurrencyFormatter.format(expensesOf(l.staffId)), end: true, color: Colors.orangeAccent),
                      cell(CurrencyFormatter.format(_base(l.carShares, expensesOf(l.staffId))), end: true),
                      cell('${(rateOf(l.staffId) * 100).toStringAsFixed(0)}%', end: true),
                      cell(CurrencyFormatter.format(state.washerPayrollCommission(l.staffId) as double),
                          end: true, color: AppColors.statusCompleted, w: FontWeight.w900),
                    ],
                  ),
                TableRow(
                  decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.oromiaGold))),
                  children: [
                    cell(state.tr('payrollTotals') as String, color: AppColors.oromiaGold, w: FontWeight.w900),
                    cell('', end: true),
                    cell(CurrencyFormatter.format(totalShares), end: true, w: FontWeight.w900),
                    cell(CurrencyFormatter.format(totalTips), end: true, color: AppColors.oromiaGold, w: FontWeight.w900),
                    cell('', end: true),
                    cell('', end: true),
                    cell('', end: true),
                    cell(CurrencyFormatter.format(totalPay), end: true, color: AppColors.statusCompleted, w: FontWeight.w900),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCars(BuildContext context, dynamic state, PayrollLine l) {
    final rows = (state.washerMonthRows as List).cast<WasherPoolRow>().where((r) => r.washerId == l.staffId).toList();
    final headers = [
      state.tr('poolColTime') as String,
      state.tr('poolColPlate') as String,
      state.tr('poolColPrice') as String,
      state.tr('poolColShare') as String,
      state.tr('poolColTip') as String,
      state.tr('poolColTotal') as String,
    ];
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640, maxHeight: 620),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('${l.name} • ${rows.length} ${state.tr('poolColCars')}',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white)),
                    ),
                    IconButton(
                      icon: const Icon(PhosphorIconsRegular.printer, size: 18, color: Colors.white70),
                      onPressed: () => PrintExportHelper.printTableReport(
                        title: '${state.tr('washerSharesMonthTitle')} • ${l.name}',
                        subtitle: 'BISHE Auto Care',
                        headers: headers,
                        rows: [
                          for (final r in rows)
                            [
                              _dt(r.at),
                              r.plate,
                              CurrencyFormatter.format(r.pricePaid),
                              CurrencyFormatter.format(r.share),
                              CurrencyFormatter.format(r.tip),
                              CurrencyFormatter.format(r.total),
                            ],
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(PhosphorIconsRegular.x, size: 18, color: Colors.white70),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const Divider(color: AppColors.cardBorder),
                Flexible(
                  child: rows.isEmpty
                      ? Text(state.tr('washerPoolEmpty') as String, style: const TextStyle(color: Colors.white70))
                      : SingleChildScrollView(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              headingRowHeight: 32,
                              dataRowMinHeight: 28,
                              dataRowMaxHeight: 32,
                              columns: [
                                for (var i = 0; i < headers.length; i++)
                                  DataColumn(
                                    numeric: i >= 2,
                                    label: Text(headers[i],
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white70)),
                                  ),
                              ],
                              rows: [
                                for (final r in rows)
                                  DataRow(cells: [
                                    DataCell(Text(_dt(r.at), style: const TextStyle(fontSize: 11, color: Colors.white70))),
                                    DataCell(Text(r.plate, style: const TextStyle(fontSize: 11, color: Colors.white))),
                                    DataCell(Text(CurrencyFormatter.format(r.pricePaid), style: const TextStyle(fontSize: 11, color: Colors.white))),
                                    DataCell(Text(CurrencyFormatter.format(r.share), style: const TextStyle(fontSize: 11, color: Colors.white))),
                                    DataCell(Text(CurrencyFormatter.format(r.tip), style: const TextStyle(fontSize: 11, color: AppColors.oromiaGold))),
                                    DataCell(Text(CurrencyFormatter.format(r.total),
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.statusCompleted))),
                                  ]),
                              ],
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
