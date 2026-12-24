import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/phosphor_icons.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../booking_service/domain/models/loyalty.dart';

/// Booking screen (Cashier and Manager alike): the car's loyalty level as soon as the plate is
/// typed, the discount of this wash and the price after it. Shows nothing when the programme is
/// off, the plate is too short or the lookup fails.
class LoyaltyBadgeCard extends StatefulWidget {
  final dynamic state;
  final String plate;

  /// Price before the loyalty discount (negotiated price included).
  final double basePrice;

  const LoyaltyBadgeCard({super.key, required this.state, required this.plate, required this.basePrice});

  static Color colorOf(LoyaltyLevel l) => switch (l) {
        LoyaltyLevel.none => AppColors.textSecondary,
        LoyaltyLevel.silver => const Color(0xFFCBD5E1),
        LoyaltyLevel.gold => const Color(0xFFFBBF24),
        LoyaltyLevel.platinum => const Color(0xFFA5F3FC),
      };

  @override
  State<LoyaltyBadgeCard> createState() => _LoyaltyBadgeCardState();
}

class _LoyaltyBadgeCardState extends State<LoyaltyBadgeCard> {
  Timer? _debounce;
  LoyaltyStatus? _status;
  String _lookedUp = '';

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(covariant LoyaltyBadgeCard old) {
    super.didUpdateWidget(old);
    if (old.plate != widget.plate) _schedule();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _schedule() {
    _debounce?.cancel();
    final plate = widget.plate.trim();
    if (plate.length < 3) {
      if (_status != null) setState(() => _status = null);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 600), () async {
      if (plate == _lookedUp) return;
      final s = await widget.state.loyaltyFor(plate) as LoyaltyStatus?;
      if (!mounted || widget.plate.trim() != plate) return;
      setState(() {
        _status = s;
        _lookedUp = plate;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = _status;
    if (s == null || widget.plate.trim().length < 3) return const SizedBox.shrink();
    final state = widget.state;
    final color = LoyaltyBadgeCard.colorOf(s.level);
    final pctText = s.percent == s.percent.roundToDouble() ? s.percent.toStringAsFixed(0) : s.percent.toStringAsFixed(1);
    final after = s.discounted(widget.basePrice);
    final next = s.nextLevel;
    String lvl(LoyaltyLevel l) => state.tr(l.trKey) as String;
    final lines = <String>[
      if (s.dropped)
        (state.tr('loyaltyDroppedNote') as String)
            .replaceAll('{days}', '${DateTime.now().difference(s.lastVisit!).inDays}')
            .replaceAll('{from}', lvl(s.levelBeforeDrop))
            .replaceAll('{to}', lvl(s.level)),
      if (next != null)
        (state.tr('loyaltyToNext') as String)
            .replaceAll('{washes}', '${s.washesToNext}')
            .replaceAll('{money}', CurrencyFormatter.format(s.moneyToNext))
            .replaceAll('{level}', lvl(next)),
    ];
    return Container(
      key: const ValueKey('loyalty_badge_card'),
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(PhosphorIconsFill.star, size: 18, color: color),
              const SizedBox(width: 6),
              Text(
                '${state.tr('loyaltyTitle')}: ${lvl(s.level)}',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: color),
              ),
              const Spacer(),
              Text(
                s.percent > 0
                    ? (state.tr('loyaltyDiscountThisWash') as String).replaceAll('{pct}', pctText)
                    : state.tr('loyaltyNoDiscountThisWash') as String,
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ],
          ),
          if (s.percent > 0 && widget.basePrice > 0) ...[
            const SizedBox(height: 6),
            Text(
              (state.tr('loyaltyPriceLine') as String)
                  .replaceAll('{from}', CurrencyFormatter.format(widget.basePrice))
                  .replaceAll('{to}', CurrencyFormatter.format(after)),
              key: const ValueKey('loyalty_price_line'),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
            ),
          ],
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ),
        ],
      ),
    );
  }
}

/// Right after a payment that takes a car to a new level (Cashier and Manager alike): offer the
/// congratulations SMS. The desk's SMS app opens with the text ready; it is also copied.
Future<void> offerLoyaltyLevelSms(BuildContext context, dynamic state, String bookingId, LoyaltyLevel level, String plate) async {
  final color = LoyaltyBadgeCard.colorOf(level);
  final send = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      key: const ValueKey('loyalty_level_up_dialog'),
      title: Row(
        children: [
          Icon(PhosphorIconsFill.star, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              (state.tr('loyaltyLevelUpTitle') as String).replaceAll('{plate}', plate).replaceAll('{level}', state.tr(level.trKey) as String),
            ),
          ),
        ],
      ),
      content: Text(state.tr('loyaltyLevelUpBody') as String),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(state.tr('loyaltyLater') as String)),
        ElevatedButton(
          key: const ValueKey('loyalty_send_sms'),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(state.tr('loyaltySendSms') as String),
        ),
      ],
    ),
  );
  if (send != true) return;
  final ok = await state.sendLoyaltyLevelSms(bookingId, level) as bool;
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.tr('loyaltyNoPhone') as String)));
  }
}


/// Small level badge (history rows and lists): a star and the level name in its colour.
class LoyaltyLevelChip extends StatelessWidget {
  final dynamic state;
  final LoyaltyLevel level;
  const LoyaltyLevelChip({super.key, required this.state, required this.level});

  @override
  Widget build(BuildContext context) {
    final color = LoyaltyBadgeCard.colorOf(level);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(PhosphorIconsFill.star, size: 11, color: color),
          const SizedBox(width: 3),
          Text(state.tr(level.trKey) as String, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}
