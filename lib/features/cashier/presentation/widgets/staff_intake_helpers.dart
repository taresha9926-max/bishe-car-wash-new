import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../admin/domain/models/staff_member.dart';
import '../../../booking_service/domain/models/service_type.dart';

/// Shared editable negotiated-total card used across both Custom Detailing
/// and Preset Packages in Walk-In Registration and Phone Booking.
class StaffNegotiatedPriceCard extends StatelessWidget {
  final dynamic state;
  final TextEditingController controller;
  final double baseSuggestedPrice;
  final double deliveryAddonFee;
  final VoidCallback onUseSuggested;
  final VoidCallback onChanged;

  const StaffNegotiatedPriceCard({
    super.key,
    required this.state,
    required this.controller,
    required this.baseSuggestedPrice,
    required this.deliveryAddonFee,
    required this.onUseSuggested,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final fullSuggested = baseSuggestedPrice + deliveryAddonFee;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(PhosphorIconsRegular.handshake, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  state.tr('negotiatedTotalPriceTitle'),
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white),
                ),
              ),
              TextButton(
                onPressed: onUseSuggested,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  '${state.tr("useSuggestedPrice")} (${fullSuggested.toStringAsFixed(0)} ETB)',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primary),
                ),
              ),
            ],
          ),
          if (deliveryAddonFee > 0) ...[
            const SizedBox(height: 4),
            Text(
              '${state.tr("basePrice")}: ${CurrencyFormatter.format(baseSuggestedPrice)}  •  ${state.tr("deliveryAddonIncluded")}: +${CurrencyFormatter.format(deliveryAddonFee)}',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary),
            ),
          ],
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => onChanged(),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFF1E293B),
              suffixText: 'ETB',
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tick one or more washers for a car or carpet. Washers marked absent are greyed
/// out but can still be ticked (attendance may not be updated yet).
/// With [editAttendance], each row also has an "Absent" tick box that updates today's
/// washer attendance (the same list the commission uses).
class WasherTickList extends StatelessWidget {
  final dynamic state;
  final List<StaffMember> washers;
  final Set<String> selectedIds;
  final ValueChanged<Set<String>> onChanged;
  final bool editAttendance;

  const WasherTickList({
    super.key,
    required this.state,
    required this.washers,
    required this.selectedIds,
    required this.onChanged,
    this.editAttendance = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: washers.map((w) {
        final ticked = selectedIds.contains(w.id);
        final present = state.isWasherPresentToday(w.id) as bool;
        void toggleAssigned() {
          final next = Set<String>.from(selectedIds);
          if (ticked) {
            next.remove(w.id);
          } else {
            next.add(w.id);
            // Only washers at work can be assigned: assigning marks the washer present.
            if (editAttendance && !present) state.setWasherAttendance(w.id, true);
          }
          onChanged(next);
        }

        return InkWell(
          key: ValueKey('washer-tick-${w.id}'),
          borderRadius: BorderRadius.circular(10),
          onTap: toggleAssigned,
          child: Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: ticked ? AppColors.liquidCyanNeon.withOpacity(0.10) : const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: ticked ? AppColors.liquidCyanNeon : AppColors.cardBorder),
            ),
            child: Row(
              children: [
                Checkbox(
                  value: ticked,
                  activeColor: AppColors.liquidCyanNeon,
                  checkColor: Colors.black,
                  onChanged: (_) => toggleAssigned(),
                ),
                Expanded(
                  child: Text(
                    w.name,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: present ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ),
                if (editAttendance)
                  // Absent tick box: ticked = absent today (not in the commission for cars started now).
                  // Disabled while the washer is assigned to this car: an assigned washer is at work.
                  InkWell(
                    key: ValueKey('washer-absent-${w.id}'),
                    borderRadius: BorderRadius.circular(8),
                    onTap: ticked ? null : () => state.setWasherAttendance(w.id, !present),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.tr('absentTickLabel'),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: ticked
                                ? AppColors.textMuted
                                : (present ? AppColors.textSecondary : AppColors.statusCancelled),
                          ),
                        ),
                        Checkbox(
                          value: !present,
                          activeColor: AppColors.statusCancelled,
                          visualDensity: VisualDensity.compact,
                          onChanged: ticked ? null : (absent) => state.setWasherAttendance(w.id, !(absent ?? false)),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Text(
                    state.tr(present ? 'onDutyBadge' : 'absentBadge'),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: present ? AppColors.statusReady : AppColors.statusCancelled,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Shared Washer picker used during Walk-In & Phone booking intake (Cashier and Manager):
/// tick one or more washers responsible for the booking (its tip is shared equally among
/// them), and in the same list mark who is absent today, or mark all present.
class StaffWasherPickerCard extends StatelessWidget {
  final dynamic state;
  final List<StaffMember> washers;
  final Set<String> selectedWasherIds;
  final ValueChanged<List<StaffMember>> onChanged;

  const StaffWasherPickerCard({
    super.key,
    required this.state,
    required this.washers,
    required this.selectedWasherIds,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(PhosphorIconsRegular.broom, size: 16, color: AppColors.liquidCyanNeon),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  state.tr('assignWasherDuringBooking'),
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
              ),
              TextButton.icon(
                key: const ValueKey('washer-mark-all-present'),
                onPressed: () => state.markAllWashersPresent(),
                icon: const Icon(PhosphorIconsRegular.checks, size: 14, color: AppColors.statusCompleted),
                label: Text(
                  state.tr('markAllPresent'),
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.statusCompleted),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            state.tr('washerPickerAttendanceHint'),
            style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary, height: 1.3),
          ),
          const SizedBox(height: 8),
          if (selectedWasherIds.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                state.tr('noWasherAssignedOption'),
                style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
              ),
            ),
          WasherTickList(
            state: state,
            washers: washers,
            selectedIds: selectedWasherIds,
            onChanged: (ids) => onChanged(washers.where((w) => ids.contains(w.id)).toList()),
            editAttendance: true,
          ),
        ],
      ),
    );
  }
}

/// Shared 3-option delivery mode selector showing live flat add-on fee badges.
class StaffDeliveryModeSelector extends StatelessWidget {
  final dynamic state;
  final ServiceType selectedMode;
  final bool isCarpet;
  final ValueChanged<ServiceType> onChanged;

  const StaffDeliveryModeSelector({
    super.key,
    required this.state,
    required this.selectedMode,
    required this.isCarpet,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final modes = [
      (
        ServiceType.walkInStation,
        isCarpet ? state.tr('carpetStationService') : state.tr('walkInStation'),
        PhosphorIconsRegular.storefront,
        isCarpet ? const Color(0xFF4F46E5) : AppColors.bay1Color,
      ),
      (
        ServiceType.valetPickUp,
        isCarpet ? state.tr('carpetValetTitle') : state.tr('serviceValetPickUp'),
        PhosphorIconsRegular.car,
        const Color(0xFF7C3AED),
      ),
      (
        ServiceType.atHomeMobile,
        isCarpet ? state.tr('carpetHomeTitle') : state.tr('atHomeMobile'),
        PhosphorIconsRegular.toolbox,
        const Color(0xFF0D9488),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          state.tr('deliveryModeLabel'),
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        Row(
          children: modes.map((entry) {
            final mode = entry.$1;
            final label = entry.$2 as String;
            final icon = entry.$3;
            final color = entry.$4;
            final isSelected = selectedMode == mode;
            final addon = state.getDeliveryAddonFee(mode, isCarpet: isCarpet) as double;

            return Expanded(
              child: GestureDetector(
                onTap: () => onChanged(mode),
                child: Container(
                  margin: EdgeInsets.only(right: mode != ServiceType.atHomeMobile ? 6 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? color.withValues(alpha: 0.20) : const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? color : AppColors.cardBorder,
                      width: isSelected ? 1.8 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(icon, size: 18, color: isSelected ? color : AppColors.textMuted),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: isSelected ? color : Colors.white,
                        ),
                      ),
                      if (addon > 0) ...[
                        const SizedBox(height: 3),
                        Text(
                          '+${addon.toStringAsFixed(0)} ETB',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: color),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
