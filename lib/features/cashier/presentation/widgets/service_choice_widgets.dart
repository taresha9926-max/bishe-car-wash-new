import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/auto_care_assets.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../booking_service/domain/models/bay_station.dart';
import '../../../booking_service/domain/models/car_wash_service_item.dart';
import '../../../booking_service/domain/models/wash_package.dart';

/// Service choice pieces with the look of the New vehicle booking screen, used by the credit
/// car wash booking (Cashier and Manager alike): Custom detailing / Preset packages switch,
/// a service row with its price, a package card, and the bay cards.

/// "Custom detailing" | "Preset packages" switch.
class ServiceModeToggle extends StatelessWidget {
  final dynamic state;
  final bool useChecklist;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  const ServiceModeToggle({
    super.key,
    required this.state,
    required this.useChecklist,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget button(bool checklist, IconData icon, String label, Key key) {
      final on = useChecklist == checklist;
      return Expanded(
        child: GestureDetector(
          key: key,
          onTap: enabled ? () => onChanged(checklist) : null,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: BoxDecoration(
              color: on ? AppColors.primary : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: on ? AppColors.primary : AppColors.cardBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: on ? Colors.white : AppColors.textSecondary),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: on ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        button(true, PhosphorIconsRegular.listChecks, state.tr('customDetailingTab') as String,
            const ValueKey('service_mode_checklist')),
        const SizedBox(width: 8),
        button(false, PhosphorIconsRegular.package, state.tr('presetPackagesTab') as String,
            const ValueKey('service_mode_packages')),
      ],
    );
  }
}

/// One single service to tick: name, category, description and its price.
class ServiceChecklistTile extends StatelessWidget {
  final dynamic state;
  final CarWashServiceItem item;
  final double price;
  final bool checked;
  final ValueChanged<bool>? onChanged;

  const ServiceChecklistTile({
    super.key,
    required this.state,
    required this.item,
    required this.price,
    required this.checked,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: checked ? AppColors.primary.withValues(alpha: 0.18) : const Color(0xFF111827),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: checked ? AppColors.liquidCyanNeon : AppColors.cardBorder,
          width: checked ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: CheckboxListTile(
          value: checked,
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
          activeColor: AppColors.primary,
          title: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.localizedName(state.currentLang),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: checked ? FontWeight.w800 : FontWeight.w600,
                        color: checked ? AppColors.liquidCyanNeon : Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.localizedCategory(state.currentLang),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: checked ? AppColors.primary : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  CurrencyFormatter.format(price),
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
                ),
              ),
            ],
          ),
          subtitle: item.description != null && item.description!.isNotEmpty
              ? Text(item.description!, style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted))
              : null,
          onChanged: onChanged == null ? null : (v) => onChanged!(v == true),
        ),
      ),
    );
  }
}

/// One preset package to pick: picture with duration, name, description, its features when
/// picked, and its price.
class PackageChoiceCard extends StatelessWidget {
  final dynamic state;
  final WashPackage pkg;
  final double price;
  final bool selected;
  final VoidCallback? onTap;

  const PackageChoiceCard({
    super.key,
    required this.state,
    required this.pkg,
    required this.price,
    required this.selected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final lang = state.currentLang as String;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.18) : const Color(0xFF111827),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.liquidCyanNeon : AppColors.cardBorder,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12, right: 8),
              child: Icon(
                selected ? PhosphorIconsFill.radioButton : PhosphorIconsRegular.circle,
                size: 20,
                color: selected ? AppColors.liquidCyanNeon : AppColors.textSecondary,
              ),
            ),
            AutoCareAssets.buildPhotoThumbnail(
              imageUrl: AutoCareAssets.getPackageImage(pkg),
              width: 48,
              height: 48,
              borderRadius: 8,
              durationBadge: '${pkg.durationMinutes}m',
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pkg.localizedName(lang),
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: selected ? AppColors.liquidCyanNeon : Colors.white,
                    ),
                  ),
                  Text(
                    '${pkg.durationMinutes} mins • ${pkg.localizedDescription(lang)}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                  if (selected && pkg.features.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    for (final f in pkg.localizedFeatures(lang))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(PhosphorIconsRegular.checkCircle, size: 12, color: AppColors.primary),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(f,
                                  style: const TextStyle(
                                      fontSize: 10.5, color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              CurrencyFormatter.format(price),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bay cards (Bay 1, Bay 2, and the van unless [stationOnly]) with "available now" /
/// "busy washing".
class StationBayPicker extends StatelessWidget {
  final dynamic state;
  final BayType selected;
  final ValueChanged<BayType>? onChanged;
  /// Only the station bays (no mobile van), e.g. credit cars, always washed at the station.
  final bool stationOnly;

  const StationBayPicker({
    super.key,
    required this.state,
    required this.selected,
    this.onChanged,
    this.stationOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final bays = (state.bays as List).cast<StationBay>();
    final types = stationOnly ? BayType.values.where((b) => b != BayType.mobileVan).toList() : BayType.values;
    return Row(
      children: types.map((bay) {
        final isSelected = bay == selected;
        final bayData = bays.firstWhere((b) => b.type == bay, orElse: () => StationBay(type: bay));
        return Expanded(
          child: GestureDetector(
            key: ValueKey('bay_pick_${bay.name}'),
            onTap: onChanged == null ? null : () => onChanged!(bay),
            child: Container(
              margin: EdgeInsets.only(right: bay != types.last ? 8 : 0),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
              decoration: BoxDecoration(
                color: isSelected ? bay.color.withValues(alpha: 0.20) : const Color(0xFF111827),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isSelected ? bay.color : AppColors.cardBorder, width: isSelected ? 2 : 1),
              ),
              child: Column(
                children: [
                  Icon(bay.icon, color: bay.color, size: 22),
                  const SizedBox(height: 4),
                  Text(
                    bay.shortName,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? bay.color : Colors.white,
                    ),
                  ),
                  Text(
                    bayData.isVacant ? state.tr('availableNow') as String : state.tr('busyWashing') as String,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: bayData.isVacant ? AppColors.statusReady : AppColors.statusPending,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
