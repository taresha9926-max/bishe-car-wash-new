import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/models/payguard_phone.dart';

/// Shared "pay to" box for Telebirr / CBE: lists every customer-facing PayGuard phone
/// (Manager, Brighten) with its number and a copy button. Used by the Cashier and the
/// Operational Manager payment screens alike. The Owner phone is never listed.
class PayGuardTargetAccounts extends StatelessWidget {
  final dynamic state;
  final bool isTelebirr;

  /// Id of the phone the desk ticked ('manager' / 'brighten'), or null. Only used with [onSelected].
  final String? selectedId;

  /// When set, each number gets a tick box; ticking reports the phone id (null when untick).
  /// When null the box is read-only (copy only), e.g. on the Admin screen.
  final ValueChanged<String?>? onSelected;

  const PayGuardTargetAccounts({
    super.key,
    required this.state,
    required this.isTelebirr,
    this.selectedId,
    this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final color = isTelebirr ? AppColors.telebirrBlue : AppColors.cbeBirrPurple;
    final title = isTelebirr ? 'Telebirr' : 'CBE';
    final targets = PayGuardPhone.customerTargets(
      state.payGuardPhones as List<PayGuardPhone>,
      telebirr: isTelebirr,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(isTelebirr ? PhosphorIconsRegular.deviceMobile : PhosphorIconsRegular.bank, color: color, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$title • ${state.tr('payGuardPayTo')}',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted),
                ),
              ),
            ],
          ),
          if (targets.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                state.tr('payGuardNoNumbers') as String,
                style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
              ),
            )
          else
            for (final t in targets)
              Row(
                key: ValueKey('payguard-target-${t.label}-${t.number}'),
                children: [
                  if (onSelected != null)
                    Checkbox(
                      value: selectedId == t.id,
                      visualDensity: VisualDensity.compact,
                      activeColor: color,
                      onChanged: (v) => onSelected!((v ?? false) ? t.id : null),
                    ),
                  Expanded(
                    child: Text(
                      '${t.label}: ${t.number}',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(PhosphorIconsRegular.copy, size: 18, color: Colors.white70),
                    tooltip: state.tr('payGuardCopyNumber') as String,
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: t.number));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${t.label} $title: ${t.number} • ${state.tr('payGuardCopied')}'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ],
              ),
        ],
      ),
    );
  }
}
