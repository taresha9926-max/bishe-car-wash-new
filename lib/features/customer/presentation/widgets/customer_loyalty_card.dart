import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/phosphor_icons.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../booking_service/domain/models/loyalty.dart';
import '../../../cashier/presentation/widgets/loyalty_badge_card.dart';

/// Customer app: a car's loyalty level, its discount, what is left to the next level and the day
/// to wash before to keep it. With [plate] it shows that car (tracking screen); without, the
/// customer types a plate and taps Check (one small lookup per tap). Shows nothing while the
/// programme is off.
class CustomerLoyaltyCard extends StatefulWidget {
  final dynamic state;
  final String? plate;
  const CustomerLoyaltyCard({super.key, required this.state, this.plate});

  @override
  State<CustomerLoyaltyCard> createState() => _CustomerLoyaltyCardState();
}

class _CustomerLoyaltyCardState extends State<CustomerLoyaltyCard> {
  final _plate = TextEditingController();
  LoyaltyStatus? _status;
  bool _checked = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.plate != null) _check(widget.plate!);
  }

  @override
  void dispose() {
    _plate.dispose();
    super.dispose();
  }

  Future<void> _check(String plate) async {
    if (plate.trim().length < 3) return;
    setState(() => _loading = true);
    final s = await widget.state.loyaltyFor(plate.trim(), useServerRules: true) as LoyaltyStatus?;
    if (!mounted) return;
    setState(() {
      _status = s;
      _checked = true;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final s = _status;
    // Tracking screen: nothing at all while the programme is off.
    if (widget.plate != null && s == null) return const SizedBox.shrink();
    final color = s == null ? AppColors.textSecondary : LoyaltyBadgeCard.colorOf(s.level);
    String lvl(LoyaltyLevel l) => state.tr(l.trKey) as String;
    String pct(double p) => p == p.roundToDouble() ? p.toStringAsFixed(0) : p.toStringAsFixed(1);
    return Container(
      key: const ValueKey('customer_loyalty_card'),
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(PhosphorIconsFill.star, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s == null ? state.tr('loyaltyCustomerTitle') : '${state.tr('loyaltyTitle')}: ${lvl(s.level)}',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: s == null ? Colors.white : color),
                ),
              ),
            ],
          ),
          if (widget.plate == null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('customer_loyalty_plate'),
                    controller: _plate,
                    textCapitalization: TextCapitalization.characters,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(isDense: true, hintText: state.tr('loyaltyPlateHint')),
                    onSubmitted: _check,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  key: const ValueKey('customer_loyalty_check'),
                  onPressed: _loading ? null : () => _check(_plate.text),
                  child: Text(state.tr('loyaltyCheck')),
                ),
              ],
            ),
            if (_checked && s == null) ...[
              const SizedBox(height: 8),
              Text(state.tr('loyaltyNotAvailable'), style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ],
          if (s != null) ...[
            const SizedBox(height: 8),
            Text(
              s.percent > 0
                  ? (state.tr('loyaltyCustomerDiscount') as String).replaceAll('{pct}', pct(s.percent))
                  : state.tr('loyaltyCustomerNoDiscount') as String,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
            ),
            if (s.nextLevel != null) ...[
              const SizedBox(height: 4),
              Text(
                (state.tr('loyaltyToNext') as String)
                    .replaceAll('{washes}', '${s.washesToNext}')
                    .replaceAll('{money}', CurrencyFormatter.format(s.moneyToNext))
                    .replaceAll('{level}', lvl(s.nextLevel!)),
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
            if (s.keepUntil != null) ...[
              const SizedBox(height: 4),
              Text(
                (state.tr('loyaltyKeepUntil') as String)
                    .replaceAll('{date}', '${s.keepUntil!.day.toString().padLeft(2, '0')}/${s.keepUntil!.month.toString().padLeft(2, '0')}/${s.keepUntil!.year}')
                    .replaceAll('{level}', lvl(s.level)),
                style: const TextStyle(fontSize: 12, color: Color(0xFFFBBF24), fontWeight: FontWeight.w700),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              (state.tr('loyaltyHowItWorks') as String)
                  .replaceAll('{s}', '${s.rules.washes[0]}')
                  .replaceAll('{g}', '${s.rules.washes[1]}')
                  .replaceAll('{p}', '${s.rules.washes[2]}')
                  .replaceAll('{sp}', pct(s.rules.percent[0]))
                  .replaceAll('{gp}', pct(s.rules.percent[1]))
                  .replaceAll('{pp}', pct(s.rules.percent[2])),
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}
