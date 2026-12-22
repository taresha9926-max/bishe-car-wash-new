import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// A desk's float (emergency cash from the Admin, kept in the drawer): what it started
/// the day with, what is in the drawer now, and how much is missing from the full float.
class DeskFloatCard extends StatelessWidget {
  final dynamic state;
  final String desk; // 'cashier' or 'manager'
  final bool compact;
  const DeskFloatCard({super.key, required this.state, required this.desk, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final start = state.floatStartFor(desk) as double;
    final now = state.floatNowFor(desk) as double;
    const target = AppStateNotifier.floatTargetETB;
    final closed = state.deskClosingToday(desk) != null;
    final short = target - (closed ? now : start);
    final low = short > 0.5;
    final deskName = state.tr(desk == 'manager' ? 'floatDeskManager' : 'floatDeskCashier') as String;
    Widget row(String label, String value, {Color color = Colors.white, Key? key}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 11.5, color: Colors.white70))),
            Text(value, key: key, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: color)),
          ]),
        );
    return Container(
      key: Key('desk_float_$desk'),
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 10 : 14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(compact ? 12 : 16),
        border: Border.all(color: (low ? Colors.orangeAccent : AppColors.statusCompleted).withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(PhosphorIconsRegular.wallet, size: 18, color: low ? Colors.orangeAccent : AppColors.statusCompleted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                compact ? '${state.tr('floatTitle')} • $deskName' : state.tr('floatTitle') as String,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
              ),
            ),
          ]),
          const SizedBox(height: 6),
          row(state.tr('floatStartToday') as String, CurrencyFormatter.format(start),
              color: start < target - 0.5 ? Colors.orangeAccent : Colors.white, key: Key('float_start_$desk')),
          row(state.tr(closed ? 'floatKeptAtClosing' : 'floatInDrawerNow') as String, CurrencyFormatter.format(now),
              color: now < 0 ? Colors.redAccent : Colors.white, key: Key('float_now_$desk')),
          if (low)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                (state.tr('floatShortNote') as String)
                    .replaceAll('{short}', CurrencyFormatter.format(short))
                    .replaceAll('{full}', CurrencyFormatter.format(target)),
                key: Key('float_short_$desk'),
                style: const TextStyle(fontSize: 10.5, color: Colors.orangeAccent),
              ),
            )
          else if (!compact)
            Text(state.tr('floatFullNote') as String, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
