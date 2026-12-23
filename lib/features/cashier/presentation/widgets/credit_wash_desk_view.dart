import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/financial_totals_service.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/station_time.dart';
import '../../../booking_service/domain/models/bay_station.dart';
import '../../../booking_service/domain/models/wash_booking.dart';
import '../../../booking_service/domain/models/wash_status.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import '../screens/credit_wash_registration_screen.dart';
import 'station_queue_tab.dart';

/// "Credit car wash" on the Cashier's and the Manager's desk (same widget): book an
/// institution's car, follow it through the queue, settle it on account with the signed
/// coupon, and see today's credit cars of this desk.
class CreditWashDeskView extends StatelessWidget {
  final StationBay bay1;
  final StationBay bay2;
  final StationBay van;
  final bool isMobile;
  final bool isManager;

  const CreditWashDeskView({
    super.key,
    required this.bay1,
    required this.bay2,
    required this.van,
    required this.isMobile,
    this.isManager = false,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final now = DateTime.now();
    final active = state.bookings
        .where((b) => b.payment.isCredit && b.status != WashStatus.cancelled && !b.payment.isPaid)
        .toList();
    final myRole = isManager ? 'operationalmanager' : 'cashier';
    final settledToday = state.bookings
        .where((b) =>
            b.payment.isOnAccount &&
            (b.payment.collectedByRole ?? '').toLowerCase() == myRole &&
            StationTime.isSameDay(FinancialTotalsService.revenueMoment(b), now))
        .toList()
      ..sort((a, b) => FinancialTotalsService.revenueMoment(b).compareTo(FinancialTotalsService.revenueMoment(a)));
    final settledTotal = settledToday.fold<double>(0, (s, b) => s + FinancialTotalsService.bookingAmount(b));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            key: const ValueKey('credit_new_car_button'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CreditWashRegistrationScreen()),
            ),
            icon: Icon(PhosphorIconsRegular.handshake, size: isMobile ? 21 : 23),
            label: Text(
              state.tr('creditNewCar'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: isMobile ? 15 : 16),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 14 : 20, vertical: isMobile ? 15 : 17),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(state.tr('creditDeskHelp'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        const SizedBox(height: 12),
        StationQueueTab(
          key: const ValueKey('credit_queue'),
          divisionQueue: active,
          bay1: bay1,
          bay2: bay2,
          van: van,
          isMobile: isMobile,
          isManager: isManager,
        ),
        const SizedBox(height: 14),
        Container(
          key: const ValueKey('credit_settled_today'),
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF14B8A6).withValues(alpha: 0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(PhosphorIconsRegular.ticket, color: Color(0xFF5EEAD4), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${state.tr('creditOnAccountToday')} (${settledToday.length})',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                  ),
                  Text(CurrencyFormatter.format(settledTotal),
                      style: const TextStyle(color: Color(0xFF5EEAD4), fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 4),
              Text(state.tr('creditNotInDrawer'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5)),
              if (settledToday.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(state.tr('creditNoneToday'), style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                )
              else
                for (final b in settledToday) _settledRow(state, b),
            ],
          ),
        ),
      ],
    );
  }

  Widget _settledRow(dynamic state, WashBooking b) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(DateFormatter.formatTime(FinancialTotalsService.revenueMoment(b)),
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5)),
          ),
          Expanded(
            child: Text(
              '${b.licensePlate} • ${b.payment.creditCustomerName ?? b.customerName} • ${state.tr('creditCouponShort')} ${b.payment.couponNo ?? ''}',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(CurrencyFormatter.format(FinancialTotalsService.bookingAmount(b)),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
        ],
      ),
    );
  }
}
