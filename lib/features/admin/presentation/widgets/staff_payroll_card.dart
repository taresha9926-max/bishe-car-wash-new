import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/models/salary_payment.dart';
import 'package:bishe_car_wash/core/widgets/app_date_picker.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';
import 'package:bishe_car_wash/core/utils/ethiopian_calendar.dart';

/// Payroll for every staff member: salary for all, plus the commission the desks
/// recorded for washers, for any date range (default: this month). Payments are
/// monthly: with one calendar month picked, the Accountant (or the Super Admin)
/// records each payment. Shown in the Accountant payroll section and on the Admin dashboard.
class StaffPayrollCard extends StatefulWidget {
  final dynamic state;

  const StaffPayrollCard({super.key, required this.state});

  @override
  State<StaffPayrollCard> createState() => _StaffPayrollCardState();
}

class _StaffPayrollCardState extends State<StaffPayrollCard> {
  static const _wName = 190.0;
  static const _wAbsent = 80.0;
  static const _wMoney = 110.0;
  static const _wStatus = 170.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.state.loadPayrollRange(widget.state.payrollFrom as DateTime, widget.state.payrollTo as DateTime);
      }
    });
  }

  void _pickMonth(int delta) {
    widget.state.loadPayrollMonthOffset(delta);
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await AppDatePicker.pickDateRange(
      context,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: DateTimeRange(
        start: widget.state.payrollFrom as DateTime,
        end: widget.state.payrollTo as DateTime,
      ),
    );
    if (picked != null) widget.state.loadPayrollRange(picked.start, picked.end);
  }

  static String _d(DateTime d) => DateFormatter.formatCompactDate(d);

  Widget _cell(String text, double width,
      {bool bold = false, Color color = AppColors.textPrimary, TextAlign align = TextAlign.left}) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        textAlign: align,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 12, fontWeight: bold ? FontWeight.w800 : FontWeight.w600, color: color),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final from = state.payrollFrom as DateTime;
    final to = state.payrollTo as DateTime;
    final singleMonth = state.payrollIsSingleMonth as bool;
    final now = DateTime.now();
    final isThisMonth = singleMonth && from == EthiopianCalendar.payMonthStart(now);
    final isLastMonth = singleMonth && from == EthiopianCalendar.shiftPayMonth(now, -1);
    final lines = (state.payrollLines as List).cast<PayrollLine>();
    final canPay = state.canPaySalaries as bool;
    final loading = state.payrollLoading as bool;

    final totalSalary = lines.fold<double>(0.0, (s, l) => s + l.baseSalary);
    final totalCommission = lines.fold<double>(0.0, (s, l) => s + l.commission);
    final totalDue = lines.fold<double>(0.0, (s, l) => s + l.totalDue);
    final totalPaid = lines.fold<double>(0.0, (s, l) => s + l.paidAmount);
    final totalTipsCash = lines.fold<double>(0.0, (s, l) => s + l.tipsPaidCash);

    return Container(
      key: const ValueKey('staff_payroll_card'),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(PhosphorIconsRegular.wallet, color: AppColors.oromiaGold, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  state.tr('payrollAllStaffTitle'),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ChoiceChip(
                key: const ValueKey('payroll_this_month'),
                label: Text(state.tr('filterThisMonth')),
                selected: isThisMonth,
                onSelected: (_) => _pickMonth(0),
              ),
              ChoiceChip(
                key: const ValueKey('payroll_last_month'),
                label: Text(state.tr('payrollLastMonth')),
                selected: isLastMonth,
                onSelected: (_) => _pickMonth(-1),
              ),
              OutlinedButton.icon(
                key: const ValueKey('payroll_range_pick'),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  side: BorderSide(color: (!isThisMonth && !isLastMonth) ? AppColors.primary : AppColors.cardBorder),
                ),
                icon: const Icon(PhosphorIconsRegular.calendar, size: 14, color: AppColors.primary),
                label: Text('${_d(from)} – ${_d(to)}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                onPressed: _pickRange,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            state.tr('payrollAllStaffSub'),
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          if (!singleMonth) ...[
            const SizedBox(height: 4),
            Text(
              '${state.tr('payrollRangeNote')} (${state.payrollMonthsInRange} ${state.tr('payrollMonthsWord')})',
              key: const ValueKey('payroll_range_note'),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFFCD34D)),
            ),
          ],
          const SizedBox(height: 10),
          if (loading) ...[
            const LinearProgressIndicator(minHeight: 2),
            const SizedBox(height: 6),
          ],
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  _cell(state.tr('payrollColStaff'), _wName, bold: true, color: AppColors.textMuted),
                  _cell(state.tr('payrollColAbsent'), _wAbsent, bold: true, color: AppColors.textMuted, align: TextAlign.right),
                  _cell(state.tr('payrollColSalary'), _wMoney, bold: true, color: AppColors.textMuted, align: TextAlign.right),
                  _cell(state.tr('payrollColCarShares'), _wMoney, bold: true, color: AppColors.textMuted, align: TextAlign.right),
                  _cell(state.tr('payrollColCommission'), _wMoney, bold: true, color: AppColors.textMuted, align: TextAlign.right),
                  _cell(state.tr('payrollColDue'), _wMoney, bold: true, color: AppColors.textMuted, align: TextAlign.right),
                  _cell(state.tr('payrollColTipsCash'), _wMoney, bold: true, color: AppColors.textMuted, align: TextAlign.right),
                  const SizedBox(width: 12),
                  _cell(state.tr('payrollColStatus'), _wStatus, bold: true, color: AppColors.textMuted),
                ]),
                const Divider(height: 12),
                ...lines.map((l) => Padding(
                      key: ValueKey('payroll_row_${l.staffId}'),
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(children: [
                        SizedBox(
                          width: _wName,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                              Text(l.roleLabel,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        _cell('${l.absentDays}', _wAbsent,
                            color: l.absentDays > 0 ? Colors.redAccent : AppColors.textSecondary, align: TextAlign.right),
                        _cell(CurrencyFormatter.format(l.baseSalary), _wMoney, align: TextAlign.right),
                        _cell(l.isWasher ? CurrencyFormatter.format(l.carShares) : '—', _wMoney,
                            color: AppColors.textSecondary, align: TextAlign.right),
                        _cell(l.isWasher ? CurrencyFormatter.format(l.commission) : '—', _wMoney,
                            color: AppColors.oromiaGold, align: TextAlign.right),
                        _cell(CurrencyFormatter.format(l.totalDue), _wMoney, bold: true, align: TextAlign.right),
                        _cell(l.isWasher ? CurrencyFormatter.format(l.tipsPaidCash) : '—', _wMoney,
                            color: AppColors.textSecondary, align: TextAlign.right),
                        const SizedBox(width: 12),
                        SizedBox(width: _wStatus, child: _statusCell(context, l, canPay && singleMonth, singleMonth)),
                      ]),
                    )),
                const Divider(height: 12),
                Row(children: [
                  _cell(state.tr('payrollTotals'), _wName, bold: true),
                  _cell('', _wAbsent),
                  _cell(CurrencyFormatter.format(totalSalary), _wMoney, bold: true, align: TextAlign.right),
                  _cell(CurrencyFormatter.format(lines.fold<double>(0.0, (s, l) => s + l.carShares)), _wMoney,
                      bold: true, color: AppColors.textSecondary, align: TextAlign.right),
                  _cell(CurrencyFormatter.format(totalCommission), _wMoney,
                      bold: true, color: AppColors.oromiaGold, align: TextAlign.right),
                  _cell(CurrencyFormatter.format(totalDue), _wMoney, bold: true, align: TextAlign.right),
                  _cell(CurrencyFormatter.format(totalTipsCash), _wMoney, bold: true, color: AppColors.textSecondary, align: TextAlign.right),
                  const SizedBox(width: 12),
                  _cell('${state.tr('payrollTotalPaid')}: ${CurrencyFormatter.format(totalPaid)}', _wStatus,
                      bold: true, color: AppColors.statusCompleted),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusCell(BuildContext context, PayrollLine l, bool canPay, bool singleMonth) {
    final state = widget.state;
    final p = l.payment;
    if (!singleMonth) {
      // Several months: show what was paid in the range (payments are recorded per month).
      return Text(
        l.paidAmount > 0 ? CurrencyFormatter.format(l.paidAmount) : state.tr('payrollNotPaid') as String,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: l.paidAmount > 0 ? AppColors.statusCompleted : AppColors.textMuted,
        ),
      );
    }
    if (p == null) {
      if (!canPay) {
        return Text(state.tr('payrollNotPaid'),
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.textMuted));
      }
      return Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton(
          key: ValueKey('payroll_pay_${l.staffId}'),
          style: OutlinedButton.styleFrom(
            visualDensity: VisualDensity.compact,
            side: const BorderSide(color: AppColors.primary),
          ),
          onPressed: () => _showPayDialog(context, l),
          child: Text(state.tr('payrollPayButton'),
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.primary)),
        ),
      );
    }
    final method = state.tr(p.method == 'bank' ? 'payrollMethodBank' : 'payrollMethodCash');
    return Row(
      children: [
        Expanded(
          child: Text(
            '${CurrencyFormatter.format(p.netPaid)} • $method • ${DateFormatter.formatShortDate(p.paidAt)}',
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.statusCompleted),
          ),
        ),
        if (canPay)
          IconButton(
            key: ValueKey('payroll_correct_${l.staffId}'),
            tooltip: state.tr('payrollCorrect'),
            visualDensity: VisualDensity.compact,
            icon: const Icon(PhosphorIconsRegular.pencilSimple, size: 14, color: AppColors.textSecondary),
            onPressed: () => _showPayDialog(context, l),
          ),
      ],
    );
  }

  void _showPayDialog(BuildContext context, PayrollLine l) {
    final state = widget.state;
    final dedCtrl = TextEditingController(text: (l.payment?.deductions ?? 0).toStringAsFixed(0));
    final noteCtrl = TextEditingController(text: l.payment?.deductionNote ?? '');
    var method = l.payment?.method ?? 'cash';
    var saving = false;
    String? error;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setD) {
          final ded = double.tryParse(dedCtrl.text.trim()) ?? 0.0;
          final net = l.totalDue - ded;
          Widget line(String k, String v, {bool bold = false}) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(children: [
                  Expanded(child: Text(k, style: const TextStyle(fontSize: 12.5))),
                  Text(v, style: TextStyle(fontSize: 12.5, fontWeight: bold ? FontWeight.w900 : FontWeight.w700)),
                ]),
              );
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('${state.tr('payrollPayTitle')}: ${l.name}'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  line(state.tr('payrollColSalary'), CurrencyFormatter.format(l.baseSalary)),
                  if (l.isWasher) line(state.tr('payrollColCommission'), CurrencyFormatter.format(l.commission)),
                  line(state.tr('payrollColDue'), CurrencyFormatter.format(l.totalDue), bold: true),
                  if (l.absentDays > 0) line(state.tr('payrollColAbsent'), '${l.absentDays}'),
                  const SizedBox(height: 10),
                  TextField(
                    key: const ValueKey('payroll_deduction'),
                    controller: dedCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: state.tr('payrollDeductions')),
                    onChanged: (_) => setD(() {}),
                  ),
                  TextField(
                    key: const ValueKey('payroll_note'),
                    controller: noteCtrl,
                    decoration: InputDecoration(labelText: state.tr('payrollDeductionNote')),
                  ),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, children: [
                    ChoiceChip(
                      key: const ValueKey('payroll_method_cash'),
                      label: Text(state.tr('payrollMethodCash')),
                      selected: method == 'cash',
                      onSelected: (_) => setD(() => method = 'cash'),
                    ),
                    ChoiceChip(
                      key: const ValueKey('payroll_method_bank'),
                      label: Text(state.tr('payrollMethodBank')),
                      selected: method == 'bank',
                      onSelected: (_) => setD(() => method = 'bank'),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  line(state.tr('payrollNetPay'), CurrencyFormatter.format(net), bold: true),
                  if (error != null) ...[
                    const SizedBox(height: 8),
                    Text(error!, style: const TextStyle(fontSize: 12, color: Colors.redAccent, fontWeight: FontWeight.w700)),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialogCtx), child: Text(state.tr('cancel'))),
              ElevatedButton(
                key: const ValueKey('payroll_pay_confirm'),
                onPressed: saving
                    ? null
                    : () async {
                        setD(() {
                          saving = true;
                          error = null;
                        });
                        final res = await state.recordSalaryPayment(
                          staffId: l.staffId,
                          deductions: double.tryParse(dedCtrl.text.trim()) ?? -1.0,
                          note: noteCtrl.text,
                          method: method,
                        ) as String?;
                        if (res == null) {
                          if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text(state.tr('payrollSavedToast')),
                              backgroundColor: AppColors.statusCompleted,
                            ));
                          }
                        } else {
                          setD(() {
                            saving = false;
                            error = state.tr(res) as String;
                          });
                        }
                      },
                child: Text(state.tr('payrollPayConfirm')),
              ),
            ],
          );
        },
      ),
    );
  }
}
