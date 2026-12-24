import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/phosphor_icons.dart';
import '../../../../core/services/financial_totals_service.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../booking_service/domain/models/loyalty.dart';
import '../../../booking_service/domain/models/wash_booking.dart';
import '../../../cashier/presentation/widgets/loyalty_badge_card.dart';

/// Admin and Accountant: what the loyalty programme cost in the chosen period (discounts given,
/// per level and per day) and the regular cars with the level of their last visit. Built from the
/// washes already on this device, so it costs no extra download.
class LoyaltyReportCard extends StatelessWidget {
  final dynamic state;
  final bool Function(DateTime moment) inPeriod;
  const LoyaltyReportCard({super.key, required this.state, required this.inPeriod});

  @override
  Widget build(BuildContext context) {
    final paid = (state.bookings as List<WashBooking>)
        .where((b) => b.payment.isPaid && !b.payment.isRefunded && b.loyaltyLevel != null)
        .toList();
    final discounted = paid
        .where((b) => b.loyaltyDiscount > 0 && inPeriod(FinancialTotalsService.revenueMoment(b)))
        .toList()
      ..sort((a, b) => FinancialTotalsService.revenueMoment(b).compareTo(FinancialTotalsService.revenueMoment(a)));
    final total = discounted.fold<double>(0, (s, b) => s + b.loyaltyDiscount);
    final perLevel = <LoyaltyLevel, (int, double)>{};
    final perDay = <String, double>{};
    for (final b in discounted) {
      final l = LoyaltyLevel.values.where((x) => x.name == b.loyaltyLevel).firstOrNull ?? LoyaltyLevel.none;
      final cur = perLevel[l] ?? (0, 0.0);
      perLevel[l] = (cur.$1 + 1, cur.$2 + b.loyaltyDiscount);
      final m = FinancialTotalsService.revenueMoment(b);
      final day = '${m.year}-${m.month.toString().padLeft(2, '0')}-${m.day.toString().padLeft(2, '0')}';
      perDay[day] = (perDay[day] ?? 0) + b.loyaltyDiscount;
    }
    // Regular cars: the level of each plate's last visit (newest first).
    final lastVisit = <String, WashBooking>{};
    for (final b in paid) {
      final key = b.licensePlate.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
      final cur = lastVisit[key];
      if (cur == null || b.createdAt.isAfter(cur.createdAt)) lastVisit[key] = b;
    }
    final cars = lastVisit.values.where((b) => b.loyaltyLevel != LoyaltyLevel.none.name).toList()
      ..sort((a, b) {
        final la = LoyaltyLevel.values.indexWhere((x) => x.name == a.loyaltyLevel);
        final lb = LoyaltyLevel.values.indexWhere((x) => x.name == b.loyaltyLevel);
        return lb != la ? lb.compareTo(la) : b.createdAt.compareTo(a.createdAt);
      });
    String lvl(String? name) {
      final l = LoyaltyLevel.values.where((x) => x.name == name).firstOrNull ?? LoyaltyLevel.none;
      return state.tr(l.trKey) as String;
    }

    TextStyle small([Color c = AppColors.textSecondary]) => TextStyle(fontSize: 11.5, color: c);
    const bold = TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white);
    final days = perDay.entries.toList()..sort((a, b) => b.key.compareTo(a.key));

    return Container(
      key: const ValueKey('loyalty_report_card'),
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(PhosphorIconsFill.star, size: 18, color: Color(0xFFFBBF24)),
              const SizedBox(width: 6),
              Expanded(child: Text(state.tr('loyaltyReportTitle'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white))),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${state.tr('loyaltyDiscountsGiven')}: ${CurrencyFormatter.format(total)} • ${state.tr('loyaltyDiscountedWashes')}: ${discounted.length}',
            key: const ValueKey('loyalty_report_total'),
            style: bold,
          ),
          const SizedBox(height: 6),
          for (final l in [LoyaltyLevel.silver, LoyaltyLevel.gold, LoyaltyLevel.platinum])
            if (perLevel[l] != null)
              Text(
                '${state.tr(l.trKey)}: ${perLevel[l]!.$1} • ${CurrencyFormatter.format(perLevel[l]!.$2)}',
                style: small(LoyaltyBadgeCard.colorOf(l)),
              ),
          if (days.length > 1) ...[
            const SizedBox(height: 8),
            Text(state.tr('loyaltyPerDay'), style: bold),
            for (final d in days.take(31)) Text('${d.key}: ${CurrencyFormatter.format(d.value)}', style: small()),
          ],
          const SizedBox(height: 12),
          Text('${state.tr('loyaltyRegularCars')} (${cars.length})', style: bold),
          Text(state.tr('loyaltyRegularCarsHint'), style: small(AppColors.textMuted)),
          const SizedBox(height: 4),
          if (cars.isEmpty)
            Text(state.tr('loyaltyNoCarsYet'), style: small())
          else
            for (final b in cars.take(100))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(PhosphorIconsFill.star, size: 12,
                        color: LoyaltyBadgeCard.colorOf(LoyaltyLevel.values.where((x) => x.name == b.loyaltyLevel).firstOrNull ?? LoyaltyLevel.none)),
                    const SizedBox(width: 6),
                    Expanded(child: Text('${b.licensePlate} • ${lvl(b.loyaltyLevel)}', style: small(Colors.white))),
                    Text(
                      '${b.createdAt.day.toString().padLeft(2, '0')}/${b.createdAt.month.toString().padLeft(2, '0')}',
                      style: small(),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
