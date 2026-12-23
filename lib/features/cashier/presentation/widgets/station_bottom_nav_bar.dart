import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../booking_service/presentation/state/app_state_notifier.dart';

/// Shared 4-item Bottom App Bar for Cashier (Day Shift) and Operational Manager (Night Shift).
/// Eliminates redundant top navigation: Queue / Service View, Money / Closing, Daily Washer Pool, Wash History.
class StationBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final bool isCarpet;
  final int activeQueueCount;
  final double drawerOrCustodyCash;
  final bool isManager;
  final dynamic state;

  /// Laptop / desktop: show the same four sections as a side rail on the left.
  final bool vertical;

  const StationBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    required this.isCarpet,
    required this.activeQueueCount,
    required this.drawerOrCustodyCash,
    required this.isManager,
    required this.state,
    this.vertical = false,
  });

  @override
  Widget build(BuildContext context) {
    final deskDiv = state.stationDeskDivision as StationDeskDivision;
    final IconData primaryIcon;
    final IconData primaryFill;
    final IconData primaryDuo;
    final Color primaryColor;
    final String primaryBadge;

    switch (deskDiv) {
      case StationDeskDivision.carWash:
        primaryIcon = PhosphorIconsRegular.car;
        primaryFill = PhosphorIconsFill.car;
        primaryDuo = PhosphorIconsDuotone.car;
        primaryColor = AppColors.primary;
        primaryBadge = '$activeQueueCount';
        break;
      case StationDeskDivision.carpetWash:
        primaryIcon = PhosphorIconsRegular.rug;
        primaryFill = PhosphorIconsFill.rug;
        primaryDuo = PhosphorIconsDuotone.rug;
        primaryColor = const Color(0xFF7C3AED);
        primaryBadge = '$activeQueueCount';
        break;
      case StationDeskDivision.shower:
        primaryIcon = PhosphorIconsRegular.shower;
        primaryFill = PhosphorIconsFill.shower;
        primaryDuo = PhosphorIconsDuotone.shower;
        primaryColor = const Color(0xFF0EA5E9);
        primaryBadge = '${state.myDeskTodayTotals.showerUsers}';
        break;
      case StationDeskDivision.retail:
        primaryIcon = PhosphorIconsRegular.shoppingBag;
        primaryFill = PhosphorIconsFill.shoppingBag;
        primaryDuo = PhosphorIconsDuotone.shoppingBag;
        primaryColor = const Color(0xFFD97706);
        primaryBadge = '${state.myDeskTodayTotals.retailItems}';
        break;
      case StationDeskDivision.creditWash:
        primaryIcon = PhosphorIconsRegular.handshake;
        primaryFill = PhosphorIconsRegular.handshake;
        primaryDuo = PhosphorIconsRegular.handshake;
        primaryColor = const Color(0xFF14B8A6);
        primaryBadge = '$activeQueueCount';
        break;
    }

    final items = [
      _NavItemData(
        key: const ValueKey('station_bottom_tab_0'),
        icon: primaryIcon,
        fillIcon: primaryFill,
        duoIcon: primaryDuo,
        label: state.tr('cashierTabQueue') as String,
        badge: primaryBadge,
        activeColor: primaryColor,
      ),
      _NavItemData(
        key: const ValueKey('station_bottom_tab_1'),
        icon: PhosphorIconsRegular.wallet,
        fillIcon: PhosphorIconsFill.wallet,
        duoIcon: PhosphorIconsDuotone.wallet,
        label: isManager
            ? state.tr('managerTabHandoverClose') as String
            : state.tr('cashierTabMoney') as String,
        badge: CurrencyFormatter.formatShort(drawerOrCustodyCash),
        activeColor: const Color(0xFF0EA5E9),
      ),
      _NavItemData(
        key: const ValueKey('station_bottom_tab_2'),
        icon: PhosphorIconsRegular.usersThree,
        fillIcon: PhosphorIconsFill.usersThree,
        duoIcon: PhosphorIconsDuotone.usersThree,
        label: state.tr('bottomTabPool') as String,
        activeColor: const Color(0xFF10B981),
      ),
      _NavItemData(
        key: const ValueKey('station_bottom_tab_3'),
        icon: PhosphorIconsRegular.clockCounterClockwise,
        fillIcon: PhosphorIconsFill.clockCounterClockwise,
        duoIcon: PhosphorIconsDuotone.clockCounterClockwise,
        label: state.tr('cashierTabHistory') as String,
        activeColor: const Color(0xFFF59E0B),
      ),
    ];

    Widget buildItem(int i) {
      final item = items[i];
      final selected = selectedIndex == i;
      final icon = Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 60,
            height: 32,
            decoration: BoxDecoration(
              color: selected ? item.activeColor.withValues(alpha: 0.22) : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: selected
                ? Icon(item.fillIcon, size: 24, color: item.activeColor)
                : PhosphorIcon(item.duoIcon, size: 24, color: AppColors.textSecondary),
          ),
          if (item.badge != null)
            Positioned(
              right: -14,
              top: -6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                decoration: BoxDecoration(
                  color: selected ? item.activeColor : const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: selected ? item.activeColor : AppColors.cardBorder,
                    width: 0.8,
                  ),
                ),
                child: Text(
                  item.badge!,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
        ],
      );
      final label = Text(
        item.label,
        maxLines: vertical ? 2 : 1,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12.5,
          height: 1.15,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          color: selected ? Colors.white : AppColors.textSecondary,
        ),
      );
      return Material(
        color: Colors.transparent,
        child: InkWell(
          key: item.key,
          onTap: () => onTap(i),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: vertical ? 12 : 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                icon,
                const SizedBox(height: 5),
                vertical ? label : FittedBox(fit: BoxFit.scaleDown, child: label),
              ],
            ),
          ),
        ),
      );
    }

    if (vertical) {
      return Container(
        width: 104,
        decoration: const BoxDecoration(
          color: Color(0xFF0F172A),
          border: Border(right: BorderSide(color: AppColors.cardBorder, width: 1.2)),
        ),
        child: SafeArea(
          right: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
            child: Column(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  buildItem(i),
                  const SizedBox(height: 6),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        border: Border(top: BorderSide(color: AppColors.cardBorder, width: 1.2)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: List.generate(items.length, (i) => Expanded(child: buildItem(i))),
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  final Key key;
  final IconData icon;
  final IconData fillIcon;
  final IconData duoIcon;
  final String label;
  final String? badge;
  final Color activeColor;

  const _NavItemData({
    required this.key,
    required this.icon,
    required this.fillIcon,
    required this.duoIcon,
    required this.label,
    required this.activeColor,
    this.badge,
  });
}
