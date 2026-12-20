import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_desk_line.dart';

/// The signed-in desk's temporary stock card (Cashier and Operational Manager alike):
/// the items the Storekeeper handed over. New lines wait for the desk's signature; only
/// signed items can be sold. At closing the list is confirmed with the Storekeeper's code.
class RetailDeskCard extends StatelessWidget {
  const RetailDeskCard({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    String t(String k) => state.tr(k) as String;
    final desk = (state.currentRole as UserRole) == UserRole.manager ? 'manager' : 'cashier';
    final lines = (state.retailDeskLinesOf(desk) as List<RetailDeskLine>).where((l) => !l.isConfirmed).toList();
    if (lines.isEmpty) return const SizedBox.shrink();
    final waiting = lines.where((l) => l.status == RetailDeskLine.issued).toList();
    final onCard = lines.where((l) => l.isSigned).toList();
    return Container(
      key: const Key('retail_desk_card_mine'),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t('rdMyCard'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5)),
          if (waiting.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(t('rdSignHint'), style: const TextStyle(color: Colors.orangeAccent, fontSize: 11.5)),
            for (final l in waiting)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('${l.itemName} × ${l.qtyTaken}',
                          style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700)),
                    ),
                    FilledButton(
                      key: Key('retail_sign_${l.id}'),
                      onPressed: () async {
                        final ok = await state.signRetailLine(l.id) as bool;
                        if (ok && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(t('rdSigned')),
                            backgroundColor: AppColors.statusCompleted,
                          ));
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFD97706),
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(t('rdSign'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ),
          ],
          if (onCard.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final l in onCard)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.isCarried ? '${l.itemName} • ${t('rdKeptOvernight')}' : l.itemName,
                        style: TextStyle(color: l.isCarried ? Colors.amber : Colors.white70, fontSize: 12),
                      ),
                    ),
                    Text('${t('rdLeft')} ${l.onHand} / ${l.qtyTaken}',
                        style: TextStyle(
                            color: l.onHand == 0 ? Colors.redAccent : Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
          ],
          // The Manager's card stays open through the night; he confirms the Storekeeper's
          // morning count here, on his desk (the Cashier confirms in her closing).
          if (desk == 'manager' && onCard.any((l) => (l.confirmOtp ?? '').isNotEmpty))
            const RetailCardConfirmSection(key: Key('retail_confirm_on_desk')),
        ],
      ),
    );
  }
}

/// Closing step: the desk counts what is left, enters the Storekeeper's code and confirms
/// the list. Used inside the daily closing dialog (same for the Cashier and the Manager).
class RetailCardConfirmSection extends StatefulWidget {
  /// Called with true when the list is confirmed (or there was nothing to confirm).
  final ValueChanged<bool>? onConfirmedChanged;
  const RetailCardConfirmSection({super.key, this.onConfirmedChanged});

  @override
  State<RetailCardConfirmSection> createState() => _RetailCardConfirmSectionState();
}

class _RetailCardConfirmSectionState extends State<RetailCardConfirmSection> {
  final TextEditingController _otp = TextEditingController();
  bool _wrong = false;

  @override
  void dispose() {
    _otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    String t(String k) => state.tr(k) as String;
    final desk = (state.currentRole as UserRole) == UserRole.manager ? 'manager' : 'cashier';
    final open = (state.retailLinesToCount(desk) as List).cast<RetailDeskLine>();
    if (open.isEmpty) return const SizedBox.shrink();
    // The Storekeeper counts what comes back when she makes the code; until then there is nothing to confirm.
    final counted = open.every((l) => (l.confirmOtp ?? '').isNotEmpty);
    return Container(
      key: const Key('retail_card_confirm'),
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t('rdConfirmTitle'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5)),
          Text(t('rdConfirmHint'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5)),
          const SizedBox(height: 6),
          if (!counted)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(t('rdWaitForCount'),
                  key: const Key('retail_wait_count'),
                  style: const TextStyle(color: Colors.orangeAccent, fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          for (final l in open)
            Padding(
              key: Key('retail_confirm_line_${l.id}'),
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Text(
                [
                  l.itemName,
                  '${t('rdTaken')} ${l.qtyTaken} • ${t('rdSold')} ${l.qtySold}'
                      '${counted ? ' • ${t('rdReturned')} ${l.qtyReturned} (${t('rdCountedByStore')})' : ''}'
                      '${counted && l.qtyKept > 0 ? ' • ${t('rdKeptShort')} ${l.qtyKept}' : ''}'
                      '${counted && l.qtyTaken - l.qtySold - l.qtyReturned - l.qtyKept > 0 ? ' • ${l.qtyTaken - l.qtySold - l.qtyReturned - l.qtyKept} ${t('rdShortWord')}' : ''}',
                ].join('\n'),
                style: TextStyle(
                  color: counted && l.qtyTaken - l.qtySold - l.qtyReturned - l.qtyKept > 0 ? Colors.redAccent : Colors.white,
                  fontSize: 12,
                ),
              ),
            ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('retail_card_otp'),
                  controller: _otp,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: t('rdOtp'),
                    errorText: _wrong ? t('rdWrongCode') : null,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: const Key('retail_card_confirm_btn'),
                onPressed: !counted
                    ? null
                    : () async {
                  final ok = await state.confirmRetailCard(enteredOtp: _otp.text) as bool;
                  if (!mounted) return;
                  setState(() => _wrong = !ok);
                  widget.onConfirmedChanged?.call(ok);
                  if (ok) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(t('rdConfirmed')),
                      backgroundColor: AppColors.statusCompleted,
                    ));
                  }
                },
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD97706)),
                child: Text(t('rdConfirmBtn'), style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
