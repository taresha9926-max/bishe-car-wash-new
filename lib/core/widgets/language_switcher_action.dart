import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../constants/app_colors.dart';
import '../../features/booking_service/presentation/state/app_state_provider.dart';

/// Universal Language Translation Button that renders across all screens,
/// supporting both dark headers (AppRoleHeader) and light headers (AppBar).
class LanguageSwitcherAction extends StatelessWidget {
  final bool isDark;
  final EdgeInsetsGeometry? margin;

  const LanguageSwitcherAction({
    super.key,
    this.isDark = true,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final currentLang = state.currentLang;
    final isMobile = MediaQuery.sizeOf(context).width < 600;

    final bgColor = const Color(0xFF1E293B);
    final borderColor = AppColors.cardBorder;
    const textColor = Colors.white;
    const iconColor = Color(0xFF38BDF8);

    return Container(
      margin: margin ?? EdgeInsets.symmetric(vertical: isMobile ? 12 : 14, horizontal: 4),
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 6 : 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // One click: Ethiopian (ዓ.ም) <-> Gregorian (G.C.) calendar for the whole app.
          Tooltip(
            message: state.tr('calendarSwitchTip') as String,
            child: InkWell(
              key: const Key('calendar_switch'),
              borderRadius: BorderRadius.circular(6),
              onTap: state.toggleCalendar,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 1 : 4, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // On phones only the short label, so the header still fits.
                    if (!isMobile) ...[
                      const Icon(PhosphorIconsRegular.calendarBlank, size: 14, color: Color(0xFFFCD34D)),
                      const SizedBox(width: 3),
                    ],
                    Text(
                      state.useEthiopianCalendar == true ? 'ዓ.ም' : 'G.C.',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5, color: Color(0xFFFCD34D)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(width: 1, height: 18, margin: EdgeInsets.symmetric(horizontal: isMobile ? 2 : 4), color: AppColors.cardBorder),
          DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentLang,
          dropdownColor: const Color(0xFF1E293B),
          icon: const Icon(PhosphorIconsRegular.globe, size: 15, color: iconColor),
          items: [
            DropdownMenuItem(
              value: 'EN',
              child: Text('EN', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5, color: textColor)),
            ),
            DropdownMenuItem(
              value: 'OM',
              child: Text('OM', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5, color: textColor)),
            ),
            DropdownMenuItem(
              value: 'AM',
              child: Text('AM', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5, color: textColor)),
            ),
          ],
          onChanged: (lang) {
            if (lang != null && lang != currentLang) {
              state.setLanguage(lang);
            }
          },
        ),
      ),
        ],
      ),
    );
  }
}
