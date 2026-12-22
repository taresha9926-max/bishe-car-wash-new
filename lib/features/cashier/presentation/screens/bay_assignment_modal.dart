import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../admin/domain/models/staff_member.dart';
import '../../../booking_service/domain/models/bay_station.dart';
import '../../../booking_service/domain/models/wash_booking.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import '../widgets/staff_intake_helpers.dart';

class BayAssignmentModal extends StatefulWidget {
  final WashBooking booking;

  const BayAssignmentModal({
    super.key,
    required this.booking,
  });

  static Future<void> show(BuildContext context, WashBooking booking) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BayAssignmentModal(booking: booking),
    );
  }

  @override
  State<BayAssignmentModal> createState() => _BayAssignmentModalState();
}

class _BayAssignmentModalState extends State<BayAssignmentModal> {
  late BayType _selectedBay;
  // One or more washers responsible for this car (tips shared equally among them).
  late Set<String> _selectedWasherIds;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedBay = widget.booking.assignedBay ?? BayType.bay1;
    _selectedWasherIds = widget.booking.assignedWasherIdList.toSet();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final washers = state.availableWashers;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF111827),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        border: Border(
          top: BorderSide(color: AppColors.cardBorder, width: 1.4),
        ),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.tr('assignBayWasher'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '${widget.booking.licensePlate} (${widget.booking.carType.localizedName(state.currentLang)})',
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(PhosphorIconsRegular.x),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(height: 24),

          // 1. Bay Selection (Bay 1, Bay 2, Mobile Van)
          Text(
            state.tr('assignVehicle'),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 10),
          Row(
            children: BayType.values.map((bayType) {
              final isSelected = bayType == _selectedBay;
              final bayData = state.bays.firstWhere(
                (b) => b.type == bayType,
                orElse: () => StationBay(type: bayType),
              );
              final isVacant = bayData.isVacant;

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedBay = bayType;
                    });
                  },
                  child: Container(
                    margin: EdgeInsets.only(right: bayType != BayType.values.last ? 8 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? bayType.color.withValues(alpha: 0.20) : const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? bayType.color : AppColors.cardBorder,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(bayType.icon, color: bayType.color, size: 24),
                        const SizedBox(height: 6),
                        Text(
                          bayType.shortName,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected ? bayType.color : Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isVacant ? state.tr('availableNow') : state.tr('busyWashing'),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isVacant ? AppColors.statusReady : AppColors.statusCancelled,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // 2. Washer Selection
          Text(
            state.tr('activeWashers'),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 10),
          WasherTickList(
            state: state,
            washers: washers,
            selectedIds: _selectedWasherIds,
            onChanged: (ids) => setState(() => _selectedWasherIds = ids),
          ),
          const SizedBox(height: 24),

          // Action Button
          CustomButton(
            text: state.tr('confirm'),
            isLoading: _isSaving,
            onPressed: () => _handleAssign(context),
          ),
        ],
        ),
      ),
    );
  }

  Future<void> _handleAssign(BuildContext context) async {
    setState(() {
      _isSaving = true;
    });

    try {
      final state = AppStateProvider.read(context);

      final picked = (state.availableWashers)
          .where((w) => _selectedWasherIds.contains(w.id))
          .toList();
      await state.assignBayAndWasher(
        bookingId: widget.booking.id,
        bay: _selectedBay,
        washers: picked.isEmpty ? null : picked,
      );

      if (context.mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        setState(() {
          _isSaving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppStateProvider.read(context).tr('bayAssignError')}: ${e is StateError ? e.message : e}'), backgroundColor: Colors.red),
        );
      }
    }
  }
}
