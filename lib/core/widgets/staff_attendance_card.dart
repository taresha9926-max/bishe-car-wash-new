import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../constants/app_colors.dart';
import '../../features/admin/domain/models/staff_member.dart';

/// Today's attendance for staff who are not washers (cashier, manager, security,
/// cleaner, secretary, ...). Washers keep their own attendance in the washer team list.
/// Shared by the Cashier and Operational Manager desks and the Admin dashboard.
class StaffAttendanceCard extends StatelessWidget {
  final dynamic state;
  final bool canEdit;

  const StaffAttendanceCard({super.key, required this.state, this.canEdit = true});

  @override
  Widget build(BuildContext context) {
    final staff = (state.nonWasherStaff as List).cast<StaffMember>();
    final presentCount = staff.where((s) => state.isStaffPresentToday(s.id) as bool).length;

    return Container(
      key: const ValueKey('staff_attendance_card'),
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(PhosphorIconsRegular.usersThree, color: AppColors.primary, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${state.tr('staffAttendanceTitle')} ($presentCount/${staff.length})',
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            state.tr('staffAttendanceSub'),
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          if (staff.isEmpty)
            Text(state.tr('staffAttendanceNone'), style: const TextStyle(fontSize: 12, color: AppColors.textMuted))
          else
            ...staff.map((s) {
              final present = state.isStaffPresentToday(s.id) as bool;
              return Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: present ? AppColors.statusCompleted.withValues(alpha: 0.35) : Colors.red.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                          ),
                          Text(
                            s.roleLabel(state.currentLang as String),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      state.tr(present ? 'onDutyBadge' : 'absentBadge'),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: present ? AppColors.statusCompleted : Colors.red,
                      ),
                    ),
                    if (canEdit)
                      Switch.adaptive(
                        key: ValueKey('staff_att_${s.id}'),
                        value: present,
                        activeColor: AppColors.statusCompleted,
                        onChanged: (val) => state.setStaffAttendance(s.id, val),
                      ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
