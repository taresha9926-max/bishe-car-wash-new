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
  // Rent, chemicals, government tax, misc and VAT, then the Admin's own lines (added as needed).
  final Map<String, TextEditingController> _ctrl = {
    for (final c in [...MonthlyExpense.categories, MonthlyExpense.vat]) c: TextEditingController(),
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

  List<String> get _fixed => [...MonthlyExpense.categories, MonthlyExpense.vat];

  void _fill() {
    final state = widget.state;
    final customs = (state.monthCustomExpenses as List<MonthlyExpense>);
    final key = '${state.monthFrom}|${state.monthTo}|${(state.monthExpenses as List).length}|'
        '${_fixed.map((c) => (state.monthExpenseAmount(c) as double).toStringAsFixed(0)).join(',')}|'
        '${customs.map((e) => '${e.category}:${e.amount}').join(',')}';
    if (_filledFor == key) return;
    _filledFor = key;
    for (final c in _fixed) {
      final v = state.monthExpenseAmount(c) as double;
      _ctrl[c]!.text = v > 0 ? v.toStringAsFixed(0) : '';
    }
    for (final e in customs) {
      (_ctrl[e.category] ??= TextEditingController()).text = e.amount > 0 ? e.amount.toStringAsFixed(0) : '';
    }
  }

  Future<void> _addCustom() async {
    final state = widget.state;
    final label = TextEditingController();
    final amount = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111827),
        title: Text(state.tr('expenseCustomTitle') as String, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('custom_expense_label'),
              controller: label,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(labelText: state.tr('expenseCustomLabel') as String),
            ),
            TextField(
              key: const Key('custom_expense_amount'),
              controller: amount,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(labelText: state.tr('expenseCustomAmount') as String, prefixText: 'ETB '),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(state.tr('cancel') as String)),
          FilledButton(
            key: const Key('custom_expense_add'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(state.tr('expenseAddBtn') as String),
          ),
        ],
      ),
    );
    final amt = double.tryParse(amount.text.trim()) ?? 0.0;
    final text = label.text;
    label.dispose();
    amount.dispose();
    if (ok != true) return;
    final saved = await state.addCustomMonthlyExpense(text, amt);
    if (saved == true) _filledFor = null;
  }

  Future<void> _save() async {
    final state = widget.state;
    setState(() => _saving = true);
    var deferred = false;
    try {
      final customs = (state.monthCustomExpenses as List<MonthlyExpense>);
      for (final c in [..._fixed, ...customs.map((e) => e.category)]) {
        final v = double.tryParse(_ctrl[c]!.text.trim()) ?? 0.0;
        final current = customs.where((e) => e.category == c).firstOrNull?.amount ?? (state.monthExpenseAmount(c) as double);
        if ((v - current).abs() < 0.005) continue;
        await state.saveMonthlyExpense(c, v, note: customs.where((e) => e.category == c).firstOrNull?.note);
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

  Widget _fieldRow(dynamic state, String c, bool canEdit, {String? label}) {
    final isAuto = state.monthExpenseIsAuto(c) == true;
    final hint = switch (c) {
      MonthlyExpense.chemicals => 'expenseHintChemicals',
      MonthlyExpense.misc => 'expenseHintMisc',
      MonthlyExpense.vat => 'expenseHintVat',
      _ => null,
    };
    return Padding(
      key: Key('expense_row_$c'),
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label ?? (c == MonthlyExpense.vat ? state.tr('expenseVatAuto') as String : state.tr('expense_$c') as String),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                if (hint != null)
                  Text(
                    '${isAuto ? '${state.tr('expenseAutoWord')}: ' : ''}${state.tr(hint)}',
                    style: TextStyle(fontSize: 10, color: isAuto ? const Color(0xFF60A5FA) : AppColors.textSecondary),
                  ),
              ],
            ),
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
                : Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(CurrencyFormatter.format(state.monthExpenseAmount(c) as double),
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    _fill();
    final canEdit = (state.currentRole as UserRole) == UserRole.admin && state.payrollIsSingleMonth == true;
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
          for (final c in _fixed) _fieldRow(state, c, canEdit),
          for (final e in (state.monthCustomExpenses as List<MonthlyExpense>))
            if (e.amount > 0 || canEdit) _fieldRow(state, e.category, canEdit, label: e.note ?? e.category),
          if (canEdit)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('expense_add_custom'),
                onPressed: _addCustom,
                icon: const Icon(PhosphorIconsRegular.plusCircle, size: 16, color: Colors.orangeAccent),
                label: Text(state.tr('expenseAddCustom') as String,
                    style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.w700, fontSize: 12)),
              ),
            ),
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
