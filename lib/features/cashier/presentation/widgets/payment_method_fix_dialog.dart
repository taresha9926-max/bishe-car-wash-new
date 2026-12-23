import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/services/financial_totals_service.dart';
import '../../../booking_service/domain/models/payment_info.dart';
import '../../../booking_service/domain/models/wash_booking.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import 'payguard_target_accounts.dart';

/// "Fix a payment method" (Cashier and Manager alike, on the Money tab): the desk picks one
/// of its own paid cars of today or yesterday and the method it was really paid with.
/// Allowed after closing; the amount can't change here (that needs the Admin).
Future<void> showPaymentMethodFixDialog(BuildContext context) {
  return showDialog<void>(context: context, builder: (_) => const PaymentMethodFixDialog());
}

class PaymentMethodFixDialog extends StatefulWidget {
  const PaymentMethodFixDialog({super.key});

  @override
  State<PaymentMethodFixDialog> createState() => _PaymentMethodFixDialogState();
}

class _PaymentMethodFixDialogState extends State<PaymentMethodFixDialog> {
  String? _bookingId;
  PaymentMethod? _method;
  String? _paidTo;
  bool _saving = false;

  static const _methods = [
    PaymentMethod.cash,
    PaymentMethod.telebirr,
    PaymentMethod.cbeBirr,
    PaymentMethod.bankOfAbyssinia,
    PaymentMethod.awashBank,
    PaymentMethod.dashenBank,
    PaymentMethod.otherBankTransfer,
  ];

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final lang = state.currentLang;
    final cars = (state.paymentMethodFixCandidates() as List).cast<WashBooking>();
    final picked = cars.where((b) => b.id == _bookingId).firstOrNull;

    return AlertDialog(
      key: const Key('method_fix_dialog'),
      backgroundColor: AppColors.surface,
      title: Text(state.tr('methodFixTitle'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(state.tr('methodFixHelp'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 10),
              if (cars.isEmpty)
                Text(state.tr('methodFixNone'), style: const TextStyle(color: AppColors.textSecondary))
              else
                for (final b in cars)
                  ListTile(
                    key: ValueKey('method_fix_car_${b.id}'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    selected: _bookingId == b.id,
                    leading: Icon(
                      _bookingId == b.id ? PhosphorIconsFill.checkCircle : PhosphorIconsRegular.circle,
                      color: _bookingId == b.id ? AppColors.primary : AppColors.textSecondary,
                      size: 20,
                    ),
                    onTap: _saving
                        ? null
                        : () => setState(() {
                              _bookingId = b.id;
                              _method = null;
                              _paidTo = null;
                            }),
                    title: Text(
                      '${b.licensePlate.trim().isNotEmpty ? b.licensePlate : b.customerName} • '
                      '${CurrencyFormatter.format(b.payment.amount)}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    subtitle: Text(
                      '${DateFormatter.formatShortDateTime(FinancialTotalsService.revenueMoment(b))} • '
                      '${b.payment.method.localizedName(lang)}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
                    ),
                  ),
              if (picked != null) ...[
                const Divider(height: 20),
                Text(state.tr('methodFixNewMethod'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final m in _methods)
                      ChoiceChip(
                        key: ValueKey('method_fix_${m.name}'),
                        label: Text(m.localizedName(lang)),
                        selected: _method == m,
                        onSelected: _saving
                            ? null
                            : (_) => setState(() {
                                  _method = m;
                                  if (!m.isDigital) _paidTo = null;
                                }),
                      ),
                  ],
                ),
                if (_method != null && _method!.isDigital) ...[
                  const SizedBox(height: 10),
                  PayGuardTargetAccounts(
                    state: state,
                    isTelebirr: _method == PaymentMethod.telebirr,
                    selectedId: _paidTo,
                    onSelected: (id) => setState(() => _paidTo = id),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(state.tr('cancel')),
        ),
        ElevatedButton.icon(
          key: const Key('method_fix_save'),
          onPressed: _saving || picked == null || _method == null || (_method!.isDigital && _paidTo == null)
              ? null
              : () async {
                  setState(() => _saving = true);
                  final messenger = ScaffoldMessenger.of(context);
                  final navigator = Navigator.of(context);
                  try {
                    await state.correctPaymentMethod(picked.id, _method!, paidToPhone: _paidTo);
                    navigator.pop();
                    messenger.showSnackBar(SnackBar(
                      content: Text(state.tr('methodFixSaved')),
                      backgroundColor: AppColors.cashGreen,
                    ));
                  } catch (e) {
                    if (!mounted) return;
                    setState(() => _saving = false);
                    messenger.showSnackBar(SnackBar(
                      content: Text(e is StateError ? e.message : '$e'),
                      backgroundColor: Colors.redAccent,
                    ));
                  }
                },
          icon: const Icon(PhosphorIconsRegular.check, size: 16),
          label: Text(state.tr('methodFixSave')),
        ),
      ],
    );
  }
}
