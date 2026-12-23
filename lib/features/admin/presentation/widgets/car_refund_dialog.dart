import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/financial_totals_service.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../booking_service/domain/models/wash_booking.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';

/// "Refund a car" (Admin only): pick a paid car of the last 7 days, write the reason and
/// choose the desk drawer the cash comes from today. The washers lose that car's
/// commission; the tip stays with them.
Future<void> showCarRefundDialog(BuildContext context) {
  return showDialog<void>(context: context, builder: (_) => const CarRefundDialog());
}

class CarRefundDialog extends StatefulWidget {
  const CarRefundDialog({super.key});

  @override
  State<CarRefundDialog> createState() => _CarRefundDialogState();
}

class _CarRefundDialogState extends State<CarRefundDialog> {
  final _search = TextEditingController();
  final _reason = TextEditingController();
  String? _bookingId;
  String _desk = 'cashier';
  bool _saving = false;

  @override
  void dispose() {
    _search.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final lang = state.currentLang;
    final q = _search.text.trim().toUpperCase();
    final cars = (state.refundCandidates() as List)
        .cast<WashBooking>()
        .where((b) => q.isEmpty || b.licensePlate.toUpperCase().contains(q) || b.customerName.toUpperCase().contains(q))
        .take(30)
        .toList();
    final picked = cars.where((b) => b.id == _bookingId).firstOrNull;

    return AlertDialog(
      key: const Key('refund_dialog'),
      backgroundColor: AppColors.surface,
      title: Text(state.tr('refundTitle'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(state.tr('refundHelp'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 10),
              TextField(
                key: const Key('refund_search'),
                controller: _search,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: const Icon(PhosphorIconsRegular.magnifyingGlass, size: 16),
                  hintText: state.tr('refundSearchHint'),
                ),
              ),
              const SizedBox(height: 6),
              if (cars.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(state.tr('refundNone'), style: const TextStyle(color: AppColors.textSecondary)),
                )
              else
                for (final b in cars)
                  ListTile(
                    key: ValueKey('refund_car_${b.id}'),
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
                              final r = (b.payment.collectedByRole ?? '').toLowerCase();
                              _desk = (r == 'operationalmanager' || r == 'manager') ? 'manager' : 'cashier';
                            }),
                    title: Text(
                      '${b.licensePlate.trim().isNotEmpty ? b.licensePlate : b.customerName} • '
                      '${CurrencyFormatter.format(FinancialTotalsService.bookingAmount(b))}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    subtitle: Text(
                      '${DateFormatter.formatShortDateTime(FinancialTotalsService.revenueMoment(b))} • '
                      '${b.payment.method.localizedName(lang)} • ${b.localizedServiceDisplayName(lang)}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
                    ),
                  ),
              if (picked != null) ...[
                const Divider(height: 20),
                TextField(
                  key: const Key('refund_reason'),
                  controller: _reason,
                  onChanged: (_) => setState(() {}),
                  maxLines: 2,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(isDense: true, labelText: state.tr('refundReasonLabel')),
                ),
                const SizedBox(height: 10),
                Text(state.tr('refundFromDrawer'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Wrap(spacing: 6, children: [
                  ChoiceChip(
                    key: const Key('refund_desk_cashier'),
                    label: Text(state.tr('refundDeskCashier')),
                    selected: _desk == 'cashier',
                    onSelected: _saving ? null : (_) => setState(() => _desk = 'cashier'),
                  ),
                  ChoiceChip(
                    key: const Key('refund_desk_manager'),
                    label: Text(state.tr('refundDeskManager')),
                    selected: _desk == 'manager',
                    onSelected: _saving ? null : (_) => setState(() => _desk = 'manager'),
                  ),
                ]),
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
          key: const Key('refund_save'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
          onPressed: _saving || picked == null || _reason.text.trim().isEmpty
              ? null
              : () async {
                  setState(() => _saving = true);
                  final messenger = ScaffoldMessenger.of(context);
                  final navigator = Navigator.of(context);
                  try {
                    await state.refundCarPayment(picked.id, reason: _reason.text, desk: _desk);
                    navigator.pop();
                    messenger.showSnackBar(SnackBar(
                      content: Text(state.tr('refundSaved')),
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
          icon: const Icon(PhosphorIconsRegular.arrowCounterClockwise, size: 16),
          label: Text(state.tr('refundSave')),
        ),
      ],
    );
  }
}
