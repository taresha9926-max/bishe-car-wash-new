import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/features/admin/domain/models/monthly_expense.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';

/// The month's expenses: house rent, chemicals, government tax and misc (entered by the
/// Admin) and the VAT (worked out from Brighten's accounts). The washers carry 25% of the
/// total, shared equally; it is taken off their car shares before their rate is applied.
/// Admin edits (one picked month); the Accountant only sees it.
class MonthlyExpensesCard extends StatefulWidget {
  final dynamic state;
  const MonthlyExpensesCard({super.key, required this.state});

  @override
  State<MonthlyExpensesCard> createState() => _MonthlyExpensesCardState();
}

class _MonthlyExpensesCardState extends State<MonthlyExpensesCard> {
  final Map<String, TextEditingController> _ctrl = {
    for (final c in MonthlyExpense.categories) c: TextEditingController(),
  };
  String? _filledFor; // month key the fields were filled for
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.state.loadMonthMoney();
    });
  }

  @override
  void dispose() {
    for (final c in _ctrl.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _d(DateTime d) => DateFormatter.formatCompactDate(d);

  Future<void> _month(int delta) async {
    await widget.state.loadPayrollMonthOffset(delta);
    await widget.state.loadMonthMoney();
  }

  void _fill() {
    final state = widget.state;
    final key = '${state.monthFrom}|${state.monthTo}|${(state.monthExpenses as List).length}';
    if (_filledFor == key) return;
    _filledFor = key;
    for (final c in MonthlyExpense.categories) {
      final v = state.monthExpenseAmount(c) as double;
      _ctrl[c]!.text = v > 0 ? v.toStringAsFixed(0) : '';
    }
  }

  Future<void> _save() async {
    final state = widget.state;
    setState(() => _saving = true);
    var deferred = false;
    try {
      for (final c in MonthlyExpense.categories) {
        final v = double.tryParse(_ctrl[c]!.text.trim()) ?? 0.0;
        if ((v - (state.monthExpenseAmount(c) as double)).abs() < 0.005) continue;
        await state.saveMonthlyExpense(c, v);
        if (state.isSuperAdmin != true) deferred = true;
      }
      _filledFor = null;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(state.tr(deferred ? 'expensesSentForApproval' : 'expensesSaved') as String),
          backgroundColor: AppColors.cashGreen,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${state.tr('expensesSaveFailed')}: $e'), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    _fill();
    final canEdit = (state.currentRole as UserRole) == UserRole.admin && state.payrollIsSingleMonth == true;
    final vat = (state.monthAccountSummary).vat as double;
    final total = state.monthExpensesTotal as double;
    final part = state.washersExpensePart as double;
    final n = state.expenseSharingWasherCount as int;
    Widget money(String label, double v, {Color color = Colors.white, bool bold = false, Key? key}) => Padding(
          key: key,
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Expanded(
                child: Text(label,
                    style: TextStyle(fontSize: 12, color: Colors.white70, fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
              ),
              Text(CurrencyFormatter.format(v),
                  style: TextStyle(fontSize: bold ? 13.5 : 12.5, fontWeight: bold ? FontWeight.w900 : FontWeight.w800, color: color)),
            ],
          ),
        );

    return Container(
      key: const Key('monthly_expenses_card'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.5), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(PhosphorIconsRegular.receipt, color: Colors.orangeAccent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(state.tr('expensesTitle') as String,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
            ],
          ),
          Text('${_d(state.monthFrom as DateTime)} – ${_d(state.monthTo as DateTime)}',
              style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(state.tr('expensesSub') as String, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: [
              ActionChip(label: Text(state.tr('filterThisMonth') as String), onPressed: () => _month(0)),
              ActionChip(label: Text(state.tr('payrollLastMonth') as String), onPressed: () => _month(-1)),
            ],
          ),
          if (state.washerMonthLoading == true) const LinearProgressIndicator(minHeight: 2),
          const SizedBox(height: 8),
          for (final c in MonthlyExpense.categories)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(
                    child: Text(state.tr('expense_$c') as String,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                  SizedBox(
                    width: 150,
                    child: canEdit
                        ? TextField(
                            key: Key('expense_field_$c'),
                            controller: _ctrl[c],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.right,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                            decoration: InputDecoration(
                              isDense: true,
                              filled: true,
                              fillColor: const Color(0xFF0F172A),
                              prefixText: 'ETB ',
                              prefixStyle: const TextStyle(color: Colors.white70),
                              hintText: '0',
                              hintStyle: const TextStyle(color: Colors.white38),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppColors.cardBorder),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Colors.orangeAccent),
                              ),
                            ),
                          )
                        : Text(CurrencyFormatter.format(state.monthExpenseAmount(c) as double),
                            textAlign: TextAlign.right,
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                ],
              ),
            ),
          money(state.tr('expenseVatAuto') as String, vat, color: const Color(0xFF60A5FA), key: const Key('expense_vat')),
          const Divider(color: AppColors.cardBorder),
          money(state.tr('expensesTotal') as String, total, bold: true, key: const Key('expenses_total')),
          money(state.tr('expensesWashersPart') as String, part, color: Colors.orangeAccent, key: const Key('expenses_washers_part')),
          money('${state.tr('expensesPerWasher')} ($n)', n > 0 ? part / n : 0.0,
              bold: true, color: Colors.orangeAccent, key: const Key('expenses_per_washer')),
          if (canEdit) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                key: const Key('expenses_save'),
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(backgroundColor: Colors.orangeAccent, foregroundColor: Colors.black),
                icon: const Icon(PhosphorIconsRegular.checkCircle, size: 16),
                label: Text(state.tr('expensesSave') as String, style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ] else if ((state.currentRole as UserRole) == UserRole.admin)
            Text(state.tr('expensesPickOneMonth') as String,
                style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
