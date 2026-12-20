import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../constants/app_colors.dart';
import '../../features/booking_service/presentation/state/app_state_notifier.dart';
import '../../features/booking_service/presentation/state/app_state_provider.dart';

/// Top 4-Card Service Switcher for Cashier (Day Shift) and Operational Manager (Night Shift):
/// [Car Washing Service] [Carpet Washing Service] [Shower Service] [Retail Item Sales].
/// Tapping any card switches the active station desk exclusively to that service.
class DualServiceEntranceTabBar extends StatelessWidget {
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onServiceSelected;

  const DualServiceEntranceTabBar({
    super.key,
    this.padding,
    this.onServiceSelected,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final active = state.stationDeskDivision;

    final cards = [
      _ServiceCardConfig(
        key: const ValueKey('desk_service_card_car'),
        division: StationDeskDivision.carWash,
        label: state.tr('carWashingService'),
        icon: PhosphorIconsRegular.car,
        fillIcon: PhosphorIconsFill.car,
        duoIcon: PhosphorIconsDuotone.car,
        accent: const Color(0xFF22D3EE),
        // Like showers and shop sales: what this desk did today (paid cars).
        badgeCount: state.myDeskTodayTotals.carsWashed as int,
        // Cars still open (in the queue, washing, or waiting for payment): a small second badge.
        waitingCount: state.bookings
            .where((b) => !b.isCarpet && b.status.name != 'cancelled' && !(b.status.name == 'completed' && b.payment.isPaid) && !(b.status.name == 'readyForPickup' && b.payment.isPaid))
            .length,
      ),
      _ServiceCardConfig(
        key: const ValueKey('desk_service_card_carpet'),
        division: StationDeskDivision.carpetWash,
        label: state.tr('carpetWashingService'),
        icon: PhosphorIconsRegular.rug,
        fillIcon: PhosphorIconsFill.rug,
        duoIcon: PhosphorIconsDuotone.rug,
        accent: const Color(0xFF7C3AED),
        badgeCount: state.myDeskTodayTotals.carpetsCleaned as int,
        waitingCount: state.bookings
            .where((b) => b.isCarpet && b.status.name != 'cancelled' && !(b.status.name == 'completed' && b.payment.isPaid) && !(b.status.name == 'readyForPickup' && b.payment.isPaid))
            .length,
      ),
      _ServiceCardConfig(
        key: const ValueKey('desk_service_card_shower'),
        division: StationDeskDivision.shower,
        label: state.tr('stationShowerService'),
        icon: PhosphorIconsRegular.shower,
        fillIcon: PhosphorIconsFill.shower,
        duoIcon: PhosphorIconsDuotone.shower,
        accent: const Color(0xFF0EA5E9),
        badgeCount: state.myDeskTodayTotals.showerUsers as int,
      ),
      _ServiceCardConfig(
        key: const ValueKey('desk_service_card_retail'),
        division: StationDeskDivision.retail,
        label: state.tr('retailSalesTitle'),
        icon: PhosphorIconsRegular.shoppingBag,
        fillIcon: PhosphorIconsFill.shoppingBag,
        duoIcon: PhosphorIconsDuotone.shoppingBag,
        accent: const Color(0xFFD97706),
        badgeCount: state.myDeskTodayTotals.retailItems as int,
      ),
    ];

    Widget buildCard(_ServiceCardConfig cfg) {
      final isSelected = active == cfg.division;
      return Material(
        color: Colors.transparent,
        child: InkWell(
          key: cfg.key,
          onTap: () {
            state.selectStationDeskDivision(cfg.division);
            onServiceSelected?.call();
          },
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? LinearGradient(
                      colors: [
                        cfg.accent.withValues(alpha: 0.28),
                        cfg.accent.withValues(alpha: 0.14),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: isSelected ? null : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? cfg.accent : Colors.transparent,
                width: isSelected ? 1.6 : 1.0,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: cfg.accent.withValues(alpha: 0.22),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            // Narrow spaces (e.g. a side panel or a small phone): stack the icon over the
            // label and shrink to fit, so the card never overflows.
            child: LayoutBuilder(
              builder: (context, box) {
                final iconBox = Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: cfg.accent.withValues(alpha: isSelected ? 0.25 : 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: isSelected
                      ? Icon(cfg.fillIcon, size: 20, color: Colors.white)
                      : PhosphorIcon(cfg.duoIcon, size: 20, color: cfg.accent),
                );
                final badge = cfg.badgeCount > 0
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isSelected ? cfg.accent : cfg.accent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${cfg.badgeCount}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            color: isSelected ? Colors.white : cfg.accent,
                          ),
                        ),
                      )
                    : null;
                // Open items (cars / carpets not finished yet): outlined, with an hourglass.
                final waiting = cfg.waitingCount > 0
                    ? Container(
                        key: ValueKey('${(cfg.key as ValueKey).value}_waiting'),
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: cfg.accent.withValues(alpha: 0.7)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(PhosphorIconsRegular.hourglass, size: 10, color: cfg.accent),
                            const SizedBox(width: 2),
                            Text(
                              '${cfg.waitingCount}',
                              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: cfg.accent),
                            ),
                          ],
                        ),
                      )
                    : null;
                final labelStyle = TextStyle(
                  fontSize: 13.5,
                  height: 1.15,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                );

                if (box.maxWidth < 110) {
                  final labelWidth = box.maxWidth < 64 ? 64.0 : box.maxWidth;
                  return FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            iconBox,
                            if (badge != null) ...[const SizedBox(width: 4), badge],
                            if (waiting != null) ...[const SizedBox(width: 3), waiting],
                          ],
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: labelWidth,
                          child: Text(
                            cfg.label,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: labelStyle,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Row(
                  children: [
                    iconBox,
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        cfg.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: labelStyle,
                      ),
                    ),
                    if (badge != null || waiting != null)
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (badge != null) badge,
                          if (badge != null && waiting != null) const SizedBox(height: 3),
                          if (waiting != null) waiting,
                        ],
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.cardBorder, width: 1.1),
        ),
        child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 680) {
            return Row(
              children: [
                for (int i = 0; i < cards.length; i++) ...[
                  Expanded(child: buildCard(cards[i])),
                  if (i < cards.length - 1) const SizedBox(width: 6),
                ],
              ],
            );
          }
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: buildCard(cards[0])),
                  const SizedBox(width: 6),
                  Expanded(child: buildCard(cards[1])),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: buildCard(cards[2])),
                  const SizedBox(width: 6),
                  Expanded(child: buildCard(cards[3])),
                ],
              ),
            ],
          );
        },
      ),
      ),
    );
  }
}

class _ServiceCardConfig {
  final Key key;
  final StationDeskDivision division;
  final String label;
  final IconData icon;
  final IconData fillIcon;
  final IconData duoIcon;
  final Color accent;
  final int badgeCount;
  final int waitingCount;

  const _ServiceCardConfig({
    required this.key,
    required this.division,
    required this.label,
    required this.icon,
    required this.fillIcon,
    required this.duoIcon,
    required this.accent,
    required this.badgeCount,
    this.waitingCount = 0,
  });
}
