import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/phosphor_icons.dart';
import '../../../../core/services/financial_totals_service.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/print_export_helper.dart';
import '../../../booking_service/domain/models/loyalty.dart';
import '../../../booking_service/domain/models/wash_booking.dart';
import '../../../cashier/presentation/widgets/loyalty_badge_card.dart';

/// Admin and Accountant: what the loyalty programme cost in the chosen period (discounts given,
/// per level and per day). Built from the washes already on this device (no extra download).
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
        ],
      ),
    );
  }
}


/// Admin and Accountant: every car that has a loyalty level now (Platinum first), with the name
/// and phone of its latest booking, its last wash, the day to wash before to keep the level and
/// what is left to the next one. One lookup when opened (kept 10 minutes); CSV export.
class LoyalCarsCard extends StatefulWidget {
  final dynamic state;
  const LoyalCarsCard({super.key, required this.state});

  @override
  State<LoyalCarsCard> createState() => _LoyalCarsCardState();
}

class _LoyalCarsCardState extends State<LoyalCarsCard> {
  late Future<List<LoyalCar>?> _cars;

  @override
  void initState() {
    super.initState();
    _cars = widget.state.loyalCars() as Future<List<LoyalCar>?>;
  }

  String _d(DateTime? d) => d == null ? '' : '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return Container(
      key: const ValueKey('loyal_cars_card'),
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: FutureBuilder<List<LoyalCar>?>(
        future: _cars,
        builder: (context, snap) {
          final cars = snap.data;
          String lvl(LoyaltyLevel l) => state.tr(l.trKey) as String;
          final counts = {for (final l in LoyaltyLevel.values) l: cars?.where((c) => c.status.level == l).length ?? 0};
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(PhosphorIconsFill.star, size: 18, color: Color(0xFFFBBF24)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${state.tr('loyalCarsTitle')}${cars == null ? '' : ' (${cars.length})'}',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('loyal_cars_refresh'),
                    tooltip: state.tr('refresh'),
                    icon: const Icon(PhosphorIconsRegular.arrowClockwise, size: 18, color: AppColors.textSecondary),
                    onPressed: () => setState(() => _cars = state.loyalCars(refresh: true) as Future<List<LoyalCar>?>),
                  ),
                  IconButton(
                    key: const ValueKey('loyal_cars_csv'),
                    tooltip: state.tr('exportCsv'),
                    icon: const Icon(PhosphorIconsRegular.downloadSimple, size: 18, color: Color(0xFF38BDF8)),
                    onPressed: (cars == null || cars.isEmpty)
                        ? null
                        : () => PrintExportHelper.exportCsv(
                              fileName: 'bishe_loyal_cars_${DateTime.now().toIso8601String().split('T')[0]}.csv',
                              headers: const ['Plate', 'Customer', 'Phone', 'Level', 'Discount %', 'Last wash', 'Keep level until', 'Washes to next', 'ETB to next'],
                              rows: [
                                for (final c in cars)
                                  [
                                    c.plate,
                                    c.name,
                                    c.phone,
                                    c.status.level.smsName,
                                    c.status.rules.percentOf(c.status.level),
                                    _d(c.status.lastVisit),
                                    _d(c.status.keepUntil),
                                    c.status.nextLevel == null ? '' : c.status.washesToNext,
                                    c.status.nextLevel == null ? '' : c.status.moneyToNext.toStringAsFixed(0),
                                  ],
                              ],
                            ),
                  ),
                ],
              ),
              Text(state.tr('loyalCarsHint'), style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              const SizedBox(height: 8),
              if (snap.connectionState != ConnectionState.done)
                const Padding(padding: EdgeInsets.all(8), child: LinearProgressIndicator())
              else if (cars == null)
                Text(state.tr('loyalCarsCannotLoad'), style: const TextStyle(fontSize: 12, color: Color(0xFFF87171)))
              else if (cars.isEmpty)
                Text(state.tr('loyaltyNoCarsYet'), style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))
              else ...[
                Wrap(
                  spacing: 12,
                  children: [
                    for (final l in [LoyaltyLevel.platinum, LoyaltyLevel.gold, LoyaltyLevel.silver])
                      Text('${lvl(l)}: ${counts[l]}',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: LoyaltyBadgeCard.colorOf(l))),
                  ],
                ),
                const SizedBox(height: 6),
                for (final c in cars.take(300))
                  Container(
                    key: ValueKey('loyal_car_${c.plate}'),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.cardBorder))),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LoyaltyLevelChip(state: state, level: c.status.level),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${c.plate} • ${c.name}${c.phone.isEmpty ? '' : ' • ${c.phone}'}',
                                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white)),
                              Text(
                                [
                                  '${state.tr('loyalCarsLastWash')}: ${_d(c.status.lastVisit)}',
                                  (state.tr('loyaltyKeepUntil') as String)
                                      .replaceAll('{date}', _d(c.status.keepUntil))
                                      .replaceAll('{level}', lvl(c.status.level)),
                                  if (c.status.nextLevel != null)
                                    (state.tr('loyaltyToNext') as String)
                                        .replaceAll('{washes}', '${c.status.washesToNext}')
                                        .replaceAll('{money}', CurrencyFormatter.format(c.status.moneyToNext))
                                        .replaceAll('{level}', lvl(c.status.nextLevel!)),
                                ].join(' • '),
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
