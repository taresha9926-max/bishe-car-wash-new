import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/features/admin/domain/models/account_transfer.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';

String _d(DateTime d) => DateFormatter.formatCompactDate(d);
String _dt(DateTime d) => DateFormatter.formatShortDateTime(d);

Widget _row(String label, double value, {Color color = Colors.white, bool bold = false, Key? key}) => Padding(
      key: key,
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: TextStyle(fontSize: 12, fontWeight: bold ? FontWeight.w800 : FontWeight.w600, color: Colors.white70)),
          ),
          Text(CurrencyFormatter.format(value),
              style: TextStyle(fontSize: bold ? 13.5 : 12.5, fontWeight: bold ? FontWeight.w900 : FontWeight.w800, color: color)),
        ],
      ),
    );

Widget _transfersList(dynamic state, List<AccountTransfer> transfers) {
  if (transfers.isEmpty) {
    return Text(state.tr('acctTransfersNone') as String, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted));
  }
  return Column(
    children: [
      for (final t in transfers)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Icon(
                t.toAccount == AccountTransfer.toBrighten ? PhosphorIconsRegular.buildings : PhosphorIconsRegular.user,
                size: 14,
                color: t.toAccount == AccountTransfer.toBrighten ? const Color(0xFF60A5FA) : AppColors.oromiaGold,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${_dt(t.at)} • ${state.tr(t.toAccount == AccountTransfer.toBrighten ? 'acctToBrighten' : 'acctToOwner')}'
                  ' • ${t.method.toUpperCase()}${(t.reference ?? '').isNotEmpty ? ' • ${t.reference}' : ''} • ${t.recordedBy}',
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(CurrencyFormatter.format(t.amount),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)),
            ],
          ),
        ),
    ],
  );
}

BoxDecoration _box(Color c) => BoxDecoration(
      color: const Color(0xFF111827),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: c.withValues(alpha: 0.5), width: 1.2),
    );

/// Manager desk: money customers paid into his own account this month (tips included),
/// what he already sent on to the owner (no VAT) and to Brighten (VAT), and a form to
/// record a new transfer.
class ManagerAccountCard extends StatefulWidget {
  final dynamic state;
  const ManagerAccountCard({super.key, required this.state});

  @override
  State<ManagerAccountCard> createState() => _ManagerAccountCardState();
}

class _ManagerAccountCardState extends State<ManagerAccountCard> {
  final _owner = TextEditingController();
  final _brighten = TextEditingController();
  final _ref = TextEditingController();
  String _method = 'telebirr';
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
    _owner.dispose();
    _brighten.dispose();
    _ref.dispose();
    super.dispose();
  }

  InputDecoration _dec(String label) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70, fontSize: 12),
        isDense: true,
        filled: true,
        fillColor: const Color(0xFF0F172A),
        prefixText: 'ETB  ',
        prefixStyle: const TextStyle(color: Colors.white70),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.oromiaGold),
        ),
      );

  Future<void> _save() async {
    final state = widget.state;
    final o = double.tryParse(_owner.text.trim()) ?? 0;
    final b = double.tryParse(_brighten.text.trim()) ?? 0;
    if (o <= 0 && b <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.tr('acctTransferNeedAmount') as String), backgroundColor: Colors.redAccent),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await state.recordAccountTransfers(
        toOwner: o,
        toBrighten: b,
        method: _method,
        reference: _ref.text.trim().isEmpty ? null : _ref.text.trim(),
      );
      _owner.clear();
      _brighten.clear();
      _ref.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.tr('acctTransferSaved') as String), backgroundColor: AppColors.cashGreen),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${state.tr('acctTransferFailed')}: $e'), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final s = state.monthAccountSummary as AccountMoneySummary;
    final transfers = (state.monthTransfers as List).cast<AccountTransfer>();
    return Container(
      key: const Key('manager_account_card'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: _box(AppColors.oromiaGold),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(PhosphorIconsRegular.wallet, color: AppColors.oromiaGold, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(state.tr('acctManagerAccountTitle') as String,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
            ],
          ),
          Text('${_d(state.monthFrom as DateTime)} – ${_d(state.monthTo as DateTime)}',
              style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(state.tr('acctManagerAccountSub') as String, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
          if (state.washerMonthLoading == true) const LinearProgressIndicator(minHeight: 2),
          const SizedBox(height: 8),
          _row(state.tr('acctReceivedFromCustomers') as String, s.managerReceived),
          _row(state.tr('acctTipsInAccount') as String, s.managerTips, color: AppColors.oromiaGold),
          _row(state.tr('acctSentToOwner') as String, s.sentToOwner),
          _row(state.tr('acctSentToBrighten') as String, s.sentToBrighten, color: const Color(0xFF60A5FA)),
          const Divider(color: AppColors.cardBorder),
          _row(state.tr('acctNotYetSent') as String, s.managerNotSent,
              bold: true, color: s.managerNotSent > 0 ? Colors.orangeAccent : AppColors.statusCompleted, key: const Key('manager_not_sent')),
          const SizedBox(height: 10),
          Text(state.tr('acctRecordTransfer') as String,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('transfer_to_owner'),
                  controller: _owner,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  decoration: _dec(state.tr('acctToOwner') as String),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  key: const Key('transfer_to_brighten'),
                  controller: _brighten,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  decoration: _dec(state.tr('acctToBrighten') as String),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final (id, label) in [('telebirr', state.tr('payTelebirr') as String), ('cbe', state.tr('payCbeBirr') as String)])
                ChoiceChip(
                  label: Text(label),
                  selected: _method == id,
                  onSelected: (_) => setState(() => _method = id),
                ),
              SizedBox(
                width: 200,
                child: TextField(
                  key: const Key('transfer_reference'),
                  controller: _ref,
                  style: const TextStyle(color: Colors.white),
                  decoration: _dec(state.tr('acctTransferRef') as String).copyWith(prefixText: ''),
                ),
              ),
              FilledButton.icon(
                key: const Key('transfer_save'),
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(backgroundColor: AppColors.oromiaGold, foregroundColor: Colors.black),
                icon: const Icon(PhosphorIconsRegular.paperPlaneTilt, size: 16),
                label: Text(state.tr('acctTransferSave') as String, style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(state.tr('acctTransfersThisMonth') as String,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 4),
          _transfersList(state, transfers),
        ],
      ),
    );
  }
}

/// Admin / Accountant: the period's money in Brighten's and the Manager's accounts and
/// the VAT (15% of all station money that reached Brighten's accounts; tips excluded).
class AccountsVatCard extends StatefulWidget {
  final dynamic state;
  const AccountsVatCard({super.key, required this.state});

  @override
  State<AccountsVatCard> createState() => _AccountsVatCardState();
}

class _AccountsVatCardState extends State<AccountsVatCard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.state.loadMonthMoney();
    });
  }

  Future<void> _month(int delta) async {
    await widget.state.loadPayrollMonthOffset(delta);
    await widget.state.loadMonthMoney();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final s = state.monthAccountSummary as AccountMoneySummary;
    final transfers = (state.monthTransfers as List).cast<AccountTransfer>();
    return Container(
      key: const Key('accounts_vat_card'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: _box(const Color(0xFF60A5FA)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(PhosphorIconsRegular.bank, color: Color(0xFF60A5FA), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(state.tr('acctAccountsVatTitle') as String,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
            ],
          ),
          Text('${_d(state.monthFrom as DateTime)} – ${_d(state.monthTo as DateTime)}',
              style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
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
          Text(state.tr('acctBrightenSection') as String,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF60A5FA))),
          _row(state.tr('acctBrightenFromCustomers') as String, s.brightenFromCustomers),
          _row(state.tr('acctSentToBrighten') as String, s.sentToBrighten),
          _row(state.tr('acctVatBase') as String, s.brightenVatBase, bold: true),
          _row(state.tr('acctVat15') as String, s.vat, bold: true, color: Colors.orangeAccent, key: const Key('accounts_vat_amount')),
          if (s.brightenTips > 0)
            Text('${state.tr('acctTipsNotVat')}: ${CurrencyFormatter.format(s.brightenTips)}',
                style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
          const Divider(color: AppColors.cardBorder),
          Text(state.tr('acctManagerAccountTitle') as String,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.oromiaGold)),
          _row(state.tr('acctReceivedFromCustomers') as String, s.managerReceived),
          _row(state.tr('acctTipsInAccount') as String, s.managerTips, color: AppColors.oromiaGold),
          _row(state.tr('acctSentToOwner') as String, s.sentToOwner),
          _row(state.tr('acctSentToBrighten') as String, s.sentToBrighten, color: const Color(0xFF60A5FA)),
          _row(state.tr('acctNotYetSent') as String, s.managerNotSent,
              bold: true, color: s.managerNotSent > 0 ? Colors.orangeAccent : AppColors.statusCompleted),
          const SizedBox(height: 8),
          Text(state.tr('acctTransfersThisMonth') as String,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 4),
          _transfersList(state, transfers),
        ],
      ),
    );
  }
}
