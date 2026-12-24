import 'package:flutter/material.dart';
import '../../../../core/widgets/motion.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/auto_care_assets.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/print_export_helper.dart';
import '../../../../core/utils/url_launcher_helper.dart';
import '../../../booking_service/domain/models/bay_station.dart';
import '../../../booking_service/domain/models/service_type.dart';
import '../../../booking_service/domain/models/wash_booking.dart';
import '../../../booking_service/domain/models/wash_dispatcher.dart';
import '../../../booking_service/domain/models/wash_status.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import '../screens/bay_assignment_modal.dart';
import '../screens/edit_booking_dialog.dart';
import '../screens/payment_process_dialog.dart';
import '../screens/walk_in_registration_screen.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';

enum QueueStageFilter { all, onlineBookers, waiting, inProgress, payReady }

/// Shared single-button intake bar ("New Vehicle Booking" / "New Carpet Booking") used by Cashier & Operational Manager.
class PrimaryIntakeActionRow extends StatelessWidget {
  final bool isMobile;

  const PrimaryIntakeActionRow({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final isCarpet = state.isCarpetDivisionActive;
    final bookingColor = isCarpet ? const Color(0xFF7C3AED) : AppColors.primary;

    return PulseGlow(
      color: bookingColor == AppColors.primary ? AppColors.liquidCyanNeon : bookingColor,
      child: PressScale(
      child: SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => WalkInRegistrationScreen(initialCarpetMode: isCarpet),
            ),
          );
        },
        icon: Icon(isCarpet ? PhosphorIconsRegular.rug : PhosphorIconsRegular.plusCircle, size: isMobile ? 21 : 23),
        label: Text(
          isCarpet ? state.tr('carpetIntakeRegister') : state.tr('newWalkIn'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: isMobile ? 15 : 16),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: bookingColor,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 14 : 20, vertical: isMobile ? 15 : 17),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
      ),
      ),
      ),
    );
  }
}

/// Filters active queue orders for the currently active Car vs Carpet division.
List<WashBooking> getActiveDivisionQueue(List<WashBooking> bookings, bool isCarpetDivision) {
  return bookings.where((b) {
    if (b.status == WashStatus.cancelled) return false;
    if (b.isCarpet != isCarpetDivision) return false;
    final done = b.status == WashStatus.completed || b.status == WashStatus.readyForPickup;
    return !(done && b.payment.isPaid);
  }).toList();
}

/// Shared Option 1 Queue Tab used by Cashier and Operational Manager:
/// live bay strip, stage filter chips, search, bay/washer assignment, SMS, maps & stage advancement.
class StationQueueTab extends StatefulWidget {
  final List<WashBooking> divisionQueue;
  final StationBay bay1;
  final StationBay bay2;
  final StationBay van;
  final bool isMobile;
  final bool isManager;

  const StationQueueTab({
    super.key,
    required this.divisionQueue,
    required this.bay1,
    required this.bay2,
    required this.van,
    required this.isMobile,
    this.isManager = false,
  });

  @override
  State<StationQueueTab> createState() => _StationQueueTabState();
}

class _StationQueueTabState extends State<StationQueueTab> {
  QueueStageFilter _stageFilter = QueueStageFilter.all;
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _expandedOrderIds = {};
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _isOnlineWaiting(WashBooking b) =>
      b.isOnlineBooking && b.status == WashStatus.pending;

  bool _isWaiting(WashBooking b) =>
      !_isOnlineWaiting(b) &&
      (b.status == WashStatus.pending || b.status == WashStatus.confirmed || b.status == WashStatus.assignedToBay);

  bool _isInProgress(WashBooking b) =>
      b.status == WashStatus.washing || b.status == WashStatus.drying;

  bool _isPayReady(WashBooking b) =>
      (b.status == WashStatus.completed || b.status == WashStatus.readyForPickup) && !b.payment.isPaid;

  List<WashBooking> _applyFilters() {
    final byStage = widget.divisionQueue.where((b) {
      switch (_stageFilter) {
        case QueueStageFilter.all:
          return true;
        case QueueStageFilter.onlineBookers:
          return _isOnlineWaiting(b);
        case QueueStageFilter.waiting:
          return _isWaiting(b);
        case QueueStageFilter.inProgress:
          return _isInProgress(b);
        case QueueStageFilter.payReady:
          return _isPayReady(b);
      }
    }).toList();

    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return byStage;
    return byStage.where((b) {
      return b.licensePlate.toLowerCase().contains(q) ||
          b.customerName.toLowerCase().contains(q) ||
          b.customerPhone.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final isCarpet = state.isCarpetDivisionActive;
    final onlineCount = widget.divisionQueue.where(_isOnlineWaiting).length;
    final waitingCount = widget.divisionQueue.where(_isWaiting).length;
    final inProgressCount = widget.divisionQueue.where(_isInProgress).length;
    final payReadyCount = widget.divisionQueue.where(_isPayReady).length;
    final filtered = _applyFilters();
    final searchField = TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: state.tr('searchQueueHint'),
        prefixIcon: const Icon(PhosphorIconsRegular.magnifyingGlass, size: 20),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(PhosphorIconsRegular.xCircle, size: 18),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
              )
            : null,
        filled: true,
        fillColor: const Color(0xFF1E293B),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
      ),
      onChanged: (val) => setState(() => _searchQuery = val),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStationCapacityBar(state),
        const SizedBox(height: 12),
        // Leaving: give all my unpaid cars to the other desk at once.
        Builder(builder: (_) {
          final mine = state.myDesk;
          if (mine == null) return const SizedBox.shrink();
          final count = (state.unpaidCarsOfDesk(mine) as List).length;
          if (count == 0) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: OutlinedButton.icon(
              key: const ValueKey('transfer_all_my_cars'),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF8B5CF6))),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: const Color(0xFF1E293B),
                    content: Text(
                      '${state.tr(mine == 'cashier' ? 'transferAllToManagerConfirm' : 'transferAllToCashierConfirm')} ($count)',
                      style: const TextStyle(color: Colors.white),
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(state.tr('cancel'))),
                      FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('✓')),
                    ],
                  ),
                );
                if (ok != true) return;
                final n = await state.transferMyUnpaidCarsToOtherDesk();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('$n • ${state.tr(mine == 'cashier' ? 'carTransferredToManager' : 'carTransferredToCashier')}'),
                  ));
                }
              },
              icon: const Icon(PhosphorIconsRegular.arrowsLeftRight, size: 16, color: Color(0xFF8B5CF6)),
              label: Text(
                '${state.tr(mine == 'cashier' ? 'transferAllToManager' : 'transferAllToCashier')} ($count)',
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
            ),
          );
        }),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildFilterChip(QueueStageFilter.all, '${state.tr("cashierFilterAll")} (${widget.divisionQueue.length})', isCarpet),
            _buildFilterChip(QueueStageFilter.onlineBookers, '${state.tr("cashierFilterOnlineBookers")} ($onlineCount)', isCarpet),
            _buildFilterChip(QueueStageFilter.waiting, '${state.tr("cashierFilterWaiting")} ($waitingCount)', isCarpet),
            _buildFilterChip(QueueStageFilter.inProgress, '${state.tr("cashierFilterInProgress")} ($inProgressCount)', isCarpet),
            _buildFilterChip(QueueStageFilter.payReady, '${state.tr("cashierFilterPayReady")} ($payReadyCount)', isCarpet),
          ],
        ),
        const SizedBox(height: 8),

        // Queue search + Print, Refresh & Export actions (one row on tablet / laptop)
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (!widget.isMobile) ...[
              Expanded(child: searchField),
              const SizedBox(width: 10),
            ],
            Flexible(
              flex: widget.isMobile ? 1 : 0,
              child: Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 4,
          children: [
            TextButton.icon(
              icon: const Icon(PhosphorIconsRegular.arrowsClockwise, size: 17, color: AppColors.liquidCyanNeon),
              label: Text(state.tr('refresh'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.liquidCyanNeon)),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () async {
                await state.pollNewOnlineBookings();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.tr('refresh')),
                      duration: const Duration(seconds: 1),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                }
              },
            ),
            const SizedBox(width: 4),
            TextButton.icon(
              icon: const Icon(PhosphorIconsRegular.printer, size: 17, color: AppColors.liquidCyanNeon),
              label: Text(state.tr('print'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.liquidCyanNeon)),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: filtered.isEmpty
                  ? null
                  : () {
                      PrintExportHelper.printTableReport(
                        title: isCarpet ? 'Carpet Detailing Service Queue' : 'Vehicle Wash Service Queue',
                        subtitle: 'Station Queue • ${filtered.length} Orders Listed',
                        headers: ['Plate / Tag', 'Customer', 'Phone', 'Service', 'Bay', 'Washer', 'Status', 'Price (ETB)'],
                        rows: filtered.map((b) => [
                          b.licensePlate,
                          b.customerName,
                          b.customerPhone,
                          b.isCarpet ? 'Carpet' : b.package.name,
                          b.assignedBay?.displayName ?? '-',
                          b.assignedWasherName ?? '-',
                          b.status.localizedName(state.currentLanguage),
                          b.totalPrice.toStringAsFixed(2),
                        ]).toList(),
                      );
                    },
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              icon: const Icon(PhosphorIconsRegular.downloadSimple, size: 17, color: Color(0xFF38BDF8)),
              label: Text(state.tr('exportCsv'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF38BDF8))),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: filtered.isEmpty
                  ? null
                  : () {
                      PrintExportHelper.exportCsv(
                        fileName: 'bishe_queue_${DateTime.now().toIso8601String().split('T')[0]}.csv',
                        headers: ['Booking ID', 'Plate', 'Customer', 'Phone', 'Service', 'Car Type', 'Bay', 'Washer', 'Status', 'Price (ETB)', 'Paid'],
                        rows: filtered.map((b) => [
                          b.id,
                          b.licensePlate,
                          b.customerName,
                          b.customerPhone,
                          b.isCarpet ? 'Carpet' : b.package.name,
                          b.carType.name,
                          b.assignedBay?.displayName ?? '',
                          b.assignedWasherName ?? '',
                          b.status.name,
                          b.totalPrice,
                          b.payment.isPaid ? 'YES' : 'NO',
                        ]).toList(),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(AppStateProvider.read(context).tr('queueExportedCsv')), duration: Duration(seconds: 2)),
                      );
                    },
            ),
          ],
        ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (widget.isMobile) searchField,
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  isCarpet ? PhosphorIconsRegular.rug : PhosphorIconsRegular.carProfile,
                  size: 36,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: 8),
                Text(
                  isCarpet ? state.tr('noCarpetsInQueue') : state.tr('noVehiclesInQueue'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          )
        else ...[
          if (!widget.isMobile && _stageFilter == QueueStageFilter.all)
            LayoutBuilder(
              builder: (context, box) => box.maxWidth >= 900
                  ? _buildQueueBoard(context, state, filtered)
                  : Column(
                      children: filtered.indexed
                          .map((e) => FadeSlideIn(index: e.$1, child: _buildQueueOrderCard(context, state, e.$2)))
                          .toList(),
                    ),
            )
          else
            ...filtered.indexed.map((e) => FadeSlideIn(index: e.$1, child: _buildQueueOrderCard(context, state, e.$2))),
          if (state.hasMoreOlderBookings)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: state.isLoadingOlderBookings
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isCarpet ? const Color(0xFF7C3AED) : AppColors.primary,
                          side: BorderSide(
                            color: (isCarpet ? const Color(0xFF7C3AED) : AppColors.primary).withValues(alpha: 0.5),
                          ),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                        icon: const Icon(PhosphorIconsRegular.clockCounterClockwise, size: 18),
                        label: Text(
                          state.tr('loadOlderBookings'),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        onPressed: () async {
                          final count = await state.loadOlderBookings();
                          if (context.mounted && count > 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${state.tr("loadedOlderBookingsPrefix")} $count ${state.tr("loadedOlderBookingsSuffix")}'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                      ),
              ),
            ),
        ],
      ],
    );
  }

  /// Laptop / tablet: the whole queue as three columns, left to right —
  /// Waiting (incl. online bookers) → Washing / drying → Ready to pay.
  Widget _buildQueueBoard(BuildContext context, dynamic state, List<WashBooking> orders) {
    final columns = [
      (state.tr('cashierFilterWaiting') as String, const Color(0xFFF59E0B),
          orders.where((b) => _isOnlineWaiting(b) || _isWaiting(b)).toList(), 'queue_board_waiting'),
      (state.tr('cashierFilterInProgress') as String, const Color(0xFF06B6D4),
          orders.where(_isInProgress).toList(), 'queue_board_in_progress'),
      (state.tr('cashierFilterPayReady') as String, AppColors.cashGreen,
          orders.where(_isPayReady).toList(), 'queue_board_pay_ready'),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < columns.length; i++) ...[
          Expanded(
            child: Container(
              key: ValueKey(columns[i].$4),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 2, 4, 10),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(color: columns[i].$2, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            columns[i].$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                          decoration: BoxDecoration(
                            color: columns[i].$2.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${columns[i].$3.length}',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: columns[i].$2),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (columns[i].$3.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: Text(
                        '—',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: AppColors.textMuted.withValues(alpha: 0.8)),
                      ),
                    )
                  else
                    ...columns[i].$3.indexed.map(
                      (e) => FadeSlideIn(index: e.$1 + i, child: _buildQueueOrderCard(context, state, e.$2)),
                    ),
                ],
              ),
            ),
          ),
          if (i < columns.length - 1) const SizedBox(width: 12),
        ],
      ],
    );
  }

  Widget _buildFilterChip(QueueStageFilter filter, String label, bool isCarpet) {
    final isSelected = _stageFilter == filter;
    final activeColor = filter == QueueStageFilter.payReady
        ? AppColors.cashGreen
        : (filter == QueueStageFilter.onlineBookers
            ? const Color(0xFF4F46E5)
            : (isCarpet ? const Color(0xFF7C3AED) : AppColors.primary));

    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w800,
          color: isSelected ? Colors.white : AppColors.textPrimary,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      selected: isSelected,
      selectedColor: activeColor,
      backgroundColor: const Color(0xFF1E293B),
      showCheckmark: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: isSelected ? activeColor : AppColors.cardBorder),
      ),
      onSelected: (_) => setState(() => _stageFilter = filter),
    );
  }

  Widget _buildQueueOrderCard(BuildContext context, dynamic state, WashBooking b) {
    final langCode = state.currentLang as String;
    final bayLabel = b.assignedBay != null ? b.assignedBay!.localizedName(langCode) : state.tr('unassignedBay');
    final washerLabel = b.assignedWasherName != null && b.assignedWasherName!.isNotEmpty ? ' • ${b.assignedWasherName}' : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(widget.isMobile ? 12 : 14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isPayReady(b) ? AppColors.cashGreen.withValues(alpha: 0.65) : AppColors.cardBorder,
          width: _isPayReady(b) ? 1.6 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
          if (_isPayReady(b))
            BoxShadow(
              color: AppColors.cashGreen.withValues(alpha: 0.18),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: widget.isMobile
                ? () {
                    setState(() {
                      if (_expandedOrderIds.contains(b.id)) {
                        _expandedOrderIds.remove(b.id);
                      } else {
                        _expandedOrderIds.add(b.id);
                      }
                    });
                  }
                : null,
            borderRadius: BorderRadius.circular(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AutoCareAssets.buildPhotoThumbnail(
                  imageUrl: b.isCarpet
                      ? (b.carpetType == 'type_b' ? AutoCareAssets.carpetTypeBUrl : AutoCareAssets.carpetTypeAUrl)
                      : AutoCareAssets.getPackageImage(b.package),
                  width: widget.isMobile ? 40 : 46,
                  height: widget.isMobile ? 40 : 46,
                  borderRadius: 10,
                  fallbackIcon: b.isCarpet ? PhosphorIconsRegular.rug : PhosphorIconsRegular.carProfile,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            b.licensePlate,
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: AppColors.textPrimary),
                          ),
                          if (b.isCarpet)
                            _buildMiniPill(
                              b.carpetType == 'type_b' ? state.tr('carpetTypeBadgeB') : state.tr('carpetTypeBadgeA'),
                              const Color(0xFF6366F1),
                              icon: PhosphorIconsRegular.rug,
                            )
                          else
                            _buildMiniPill(b.carType.localizedName(langCode), AppColors.textSecondary, neutral: true),
                          if (b.isOnlineBooking)
                            _buildMiniPill(state.tr('onlineBookingBadge'), const Color(0xFF4F46E5), icon: PhosphorIconsRegular.deviceMobile),
                          if (b.payment.isCredit)
                            _buildMiniPill(
                              '${state.tr('creditBadge')} • ${b.payment.creditCustomerName ?? ''}',
                              const Color(0xFF0F766E),
                              icon: PhosphorIconsRegular.handshake,
                            ),
                          if (b.isPostponed)
                            _buildMiniPill(
                              b.postponedByRole == 'Operational Manager'
                                  ? state.tr('postponedByManagerBadge')
                                  : state.tr('postponedCarryOverBadge'),
                              const Color(0xFFD97706),
                              icon: PhosphorIconsRegular.clockCountdown,
                            ),
                          if (b.payment.isPaid && b.status != WashStatus.completed && b.status != WashStatus.readyForPickup)
                            _buildMiniPill(state.tr('prepaidFinishWashBadge'), const Color(0xFF059669), icon: PhosphorIconsRegular.sealCheck),
                          if (b.payment.isPaid && b.payment.isBankVerified)
                            _buildMiniPill(state.tr('bankVerifiedBadge'), const Color(0xFF059669), icon: PhosphorIconsRegular.shieldCheck),
                          if (b.payment.isPaid && b.payment.isPendingSms)
                            _buildMiniPill(state.tr('bankPendingSmsBadge'), const Color(0xFFD97706), icon: PhosphorIconsRegular.hourglass),
                          if (b.payment.isPaid && b.payment.isSplit)
                            _buildMiniPill(state.tr('splitPayment'), const Color(0xFF6366F1), icon: PhosphorIconsRegular.chartPie),
                          if (b.isPhoneBooking)
                            _buildMiniPill(state.tr('phoneOrderBadge'), AppColors.primary, icon: PhosphorIconsRegular.phoneCall),
                          if (b.serviceType == ServiceType.valetPickUp)
                            _buildMiniPill(state.tr('valetBadge'), const Color(0xFF7C3AED), icon: PhosphorIconsRegular.carProfile),
                          if (b.payment.tipAmount > 0)
                            _buildMiniPill(
                              '+${CurrencyFormatter.formatShort(b.payment.tipAmount)} ${state.tr("tipBadgePrefix")}',
                              Colors.amber.shade900,
                            ),
                          // Which desk collects this car (Cashier's / Manager's).
                          if (state.ownerDeskOf(b) != null)
                            _buildMiniPill(
                              state.tr(state.ownerDeskOf(b) == 'manager' ? 'ownerManagerCar' : 'ownerCashierCar') as String,
                              state.ownerDeskOf(b) == 'manager' ? const Color(0xFF8B5CF6) : const Color(0xFF0EA5E9),
                              icon: PhosphorIconsRegular.user,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        b.isCarpet
                            ? '${b.carpetDimensions ?? "${b.carpetAreaSqMeters ?? 0.0} m²"}${b.customerName.isNotEmpty ? " • ${b.customerName}" : ""} • ${b.customerPhone}'
                            : '${b.localizedServiceDisplayName(langCode)}${b.customerName.isNotEmpty ? " • ${b.customerName}" : ""} • ${b.customerPhone}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13.5, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                      ),
                      if (b.isPostponed && b.postponedReason != null && b.postponedReason!.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          '${b.postponedByRole != null ? "${b.postponedByRole}: " : ""}${b.postponedReason!}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFB45309)),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: widget.isMobile ? 116 : 150),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: b.status.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          b.status.localizedName(langCode),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: b.status.color),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.format(b.totalPrice),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // My unpaid car: hand it to the other desk (it then collects and is credited).
              if (!b.payment.isPaid && state.myDesk != null && state.ownerDeskOf(b) == state.myDesk)
                OutlinedButton.icon(
                  key: ValueKey('transfer_car_${b.id}'),
                  onPressed: () async {
                    final to = state.myDesk == 'cashier' ? 'manager' : 'cashier';
                    await state.transferBookingToDesk(b.id, to);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('${b.licensePlate}: ${state.tr(to == 'manager' ? 'carTransferredToManager' : 'carTransferredToCashier')}'),
                      ));
                    }
                  },
                  icon: const Icon(PhosphorIconsRegular.arrowsLeftRight, size: 14, color: Color(0xFF8B5CF6)),
                  label: Text(
                    state.tr(state.myDesk == 'cashier' ? 'transferToManager' : 'transferToCashier') as String,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                ),
              if (!b.payment.isPaid)
                OutlinedButton.icon(
                  onPressed: () => BayAssignmentModal.show(context, b),
                  icon: Icon(
                    b.assignedBay?.icon ?? PhosphorIconsRegular.mapPin,
                    size: 14,
                    color: b.assignedBay?.color ?? AppColors.textSecondary,
                  ),
                  label: Text(
                    '$bayLabel$washerLabel',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.cardBorder),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  ),
                ),
              if (widget.isManager &&
                  !_isOnlineWaiting(b) &&
                  b.status != WashStatus.completed &&
                  b.status != WashStatus.readyForPickup)
                OutlinedButton.icon(
                  onPressed: () => _showPostponeDialog(context, state, b),
                  icon: const Icon(PhosphorIconsRegular.clockCountdown, size: 14, color: Color(0xFFD97706)),
                  label: Text(
                    state.tr('postponeNextDayAction'),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: Color(0xFFB45309)),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFD97706)),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  ),
                ),
              if (b.payment.isPaid || b.status == WashStatus.completed)
                OutlinedButton.icon(
                  onPressed: () {
                    final safeId = b.id.length >= 8 ? b.id.substring(0, 8).toUpperCase() : b.id.toUpperCase();
                    PrintExportHelper.printReceipt(
                      receiptNo: safeId,
                      customerName: b.customerName,
                      customerPhone: b.customerPhone,
                      licensePlate: b.licensePlate,
                      serviceName: b.isCarpet ? 'Carpet Detailing' : b.localizedServiceDisplayName(langCode),
                      carType: b.carType.localizedName(langCode),
                      servicePrice: b.payment.amount > 0 ? b.payment.amount : b.totalPrice,
                      // New rules: no VAT per car (VAT is monthly, on money into Brighten).
                      vatAmount: (b.isCarpet || FinancialTotalsService.usesPayRulesV2(b)) ? 0.0 : (b.totalPrice * 0.15),
                      tipAmount: b.payment.tipAmount,
                      totalAmount: (b.payment.amount > 0 ? b.payment.amount : b.totalPrice) + b.payment.tipAmount,
                      paymentMethod: b.payment.methodLabelEn,
                      loyaltyDiscount: b.loyaltyDiscount,
                      loyaltyLabel: b.loyaltyLevel == null ? null : '${b.loyaltyLevel!.toUpperCase()} ${b.loyaltyPercent.toStringAsFixed(0)}%',
                      transactionRef: b.payment.transactionRef,
                      cashierName: b.assignedWasherName ?? (widget.isManager ? 'Operational Manager' : 'Station Cashier'),
                      timestamp: b.createdAt,
                    );
                  },
                  icon: const Icon(PhosphorIconsRegular.receipt, size: 14, color: AppColors.primary),
                  label: Text(
                    state.tr('printReceipt'),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: AppColors.primary),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  ),
                ),
              // A paid car is locked for the desk; only the Admin edits it.
              if (!b.payment.isPaid)
              OutlinedButton.icon(
                onPressed: () => EditBookingDialog.show(context, b),
                icon: const Icon(PhosphorIconsRegular.notePencil, size: 14, color: Color(0xFF38BDF8)),
                label: Text(
                  state.tr('editBooking'),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: Color(0xFF38BDF8)),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF38BDF8)),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                ),
              ),
              // Tracking code sent at Start Wash: shown so the desk can read it out, with Resend.
              if (!b.isCarpet &&
                  (b.trackCode ?? '').isNotEmpty &&
                  (b.status == WashStatus.washing || b.status == WashStatus.drying || b.status == WashStatus.readyForPickup))
                OutlinedButton.icon(
                  key: ValueKey('track_code_resend_${b.id}'),
                  onPressed: () async {
                    await state.sendTrackCodeSms(b);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${b.licensePlate}: ${state.tr('trackCodeSmsReady')}')),
                      );
                    }
                  },
                  icon: const Icon(PhosphorIconsRegular.chatText, size: 14, color: Color(0xFFFCD34D)),
                  label: Text(
                    '${state.tr('trackCodeLabel')} ${b.trackCode} • ${state.tr('trackCodeResend')}',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: Color(0xFFFCD34D)),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFFCD34D)),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  ),
                ),
              if (b.status == WashStatus.pending || b.status == WashStatus.confirmed || b.status == WashStatus.assignedToBay)
                OutlinedButton.icon(
                  onPressed: () => _confirmCancelBooking(context, state, b),
                  icon: const Icon(PhosphorIconsRegular.trash, size: 14, color: Colors.redAccent),
                  label: Text(
                    state.tr('cancelBooking'),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: Colors.redAccent),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.redAccent.withValues(alpha: 0.6)),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  ),
                ),
              _buildNextStepButton(context, state, b, langCode),
            ],
          ),
          if (b.serviceType.requiresLocation) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  PhosphorIconsRegular.mapPin,
                  size: 14,
                  color: b.serviceType == ServiceType.valetPickUp ? const Color(0xFF7C3AED) : AppColors.mobileVanColor,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    b.deliveryLocation ?? b.gpsCoordinates ?? (b.serviceType == ServiceType.valetPickUp ? state.tr('valetPickupInBishoftu') : state.tr('bishoftuMobileVan')),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: b.serviceType == ServiceType.valetPickUp ? const Color(0xFF7C3AED) : AppColors.mobileVanColor,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => _openMapLocation(b),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(PhosphorIconsRegular.mapTrifold, size: 12, color: AppColors.primary),
                        const SizedBox(width: 3),
                        Text(
                          state.tr('openInMaps'),
                          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNextStepButton(BuildContext context, dynamic state, WashBooking b, String langCode) {
    if (_isOnlineWaiting(b)) {
      return _actionButton(
        color: const Color(0xFF4F46E5),
        icon: PhosphorIconsRegular.userCheck,
        label: state.tr('approveAndArrivedAction'),
        buttonKey: ValueKey('approve_arrived_${b.id}'),
        // A car opens the New Vehicle Booking screen filled in from the online booking
        // (agree the price, bay, washers); a carpet is approved straight away as before.
        onPressed: b.isCarpet
            ? () => _advanceBookingStatus(context, b, targetStatus: WashStatus.confirmed)
            : () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => WalkInRegistrationScreen(arrivingBooking: b)),
                ),
      );
    }
    if (_isWaiting(b)) {
      return _actionButton(
        color: b.isCarpet ? const Color(0xFF7C3AED) : AppColors.primary,
        icon: PhosphorIconsRegular.play,
        label: b.isCarpet ? state.tr('startWashFloorAction') : state.tr('startWashAction'),
        onPressed: () => _advanceBookingStatus(context, b, targetStatus: WashStatus.washing),
      );
    }
    if (b.status == WashStatus.washing) {
      return _actionButton(
        color: b.isCarpet ? const Color(0xFF6366F1) : AppColors.bay1Color,
        icon: PhosphorIconsRegular.wind,
        label: b.isCarpet ? state.tr('moveToDryingRacksAction') : state.tr('moveToDryingAction'),
        onPressed: () => _advanceBookingStatus(context, b, targetStatus: WashStatus.drying),
      );
    }
    if (b.status == WashStatus.drying) {
      return _actionButton(
        color: b.isCarpet ? const Color(0xFF059669) : AppColors.bay2Color,
        icon: PhosphorIconsRegular.checkCircle,
        label: b.isCarpet ? state.tr('markCarpetReadyAction') : state.tr('markCompletedAction'),
        onPressed: () => _advanceBookingStatus(context, b, targetStatus: WashStatus.completed),
      );
    }
    // Look up live booking from state to guarantee zero-lag freshness and block double payment
    final liveB = (state.bookings as List<WashBooking>).where((x) => x.id == b.id).firstOrNull ?? b;
    if (_isPayReady(liveB)) {
      // A car booked by the other desk is paid there, unless it is transferred.
      if (state.canCollectPayment(liveB) != true) {
        return Container(
          key: ValueKey('pay_blocked_${liveB.id}'),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.orangeAccent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.5)),
          ),
          child: Text(
            state.tr(state.ownerDeskOf(liveB) == 'manager' ? 'payByManagerOnly' : 'payByCashierOnly') as String,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.orangeAccent),
          ),
        );
      }
      return _actionButton(
        color: liveB.payment.isCredit ? const Color(0xFF0F766E) : AppColors.cashGreen,
        icon: liveB.payment.isCredit ? PhosphorIconsRegular.handshake : PhosphorIconsRegular.money,
        label: '${state.tr(liveB.payment.isCredit ? "creditSettleAction" : "collectPaymentAction")} (${CurrencyFormatter.formatShort(liveB.totalPrice)})',
        onPressed: () => PaymentProcessDialog.show(context, liveB),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.statusCompleted.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        liveB.payment.isOnAccount
            ? '${state.tr("settledPaidBadge")} (${state.tr("creditOnAccountShort")} • ${liveB.payment.couponNo ?? ''})'
            : '${state.tr("settledPaidBadge")} (${liveB.payment.method.localizedName(langCode)})',
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.statusCompleted),
      ),
    );
  }

  Widget _actionButton({
    required Color color,
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    Key? buttonKey,
  }) {
    return ElevatedButton.icon(
      key: buttonKey,
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildMiniPill(String text, Color color, {IconData? icon, bool neutral = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: neutral ? AppColors.surfaceVariant : color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: color),
            const SizedBox(width: 3),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStationCapacityBar(dynamic state) {
    final bookings = state.bookings as List<WashBooking>;
    final langCode = state.currentLang as String;

    if (state.isCarpetDivisionActive as bool) {
      final carpetActive = bookings.where((b) => b.isCarpet && b.status != WashStatus.cancelled && !((b.status == WashStatus.completed || b.status == WashStatus.readyForPickup) && b.payment.isPaid)).toList();
      final washing = carpetActive.where((b) => b.status == WashStatus.washing || b.status == WashStatus.assignedToBay || b.status == WashStatus.pending).toList();
      final drying = carpetActive.where((b) => b.status == WashStatus.drying).toList();

      return Container(
        padding: EdgeInsets.symmetric(horizontal: widget.isMobile ? 10 : 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: _buildMiniBayCard(
                title: state.tr('carpetWashFloor'),
                isFree: washing.isEmpty,
                statusText: washing.isEmpty ? state.tr('availableNow') : '${washing.length} ${state.tr("activeLabel")}',
                icon: PhosphorIconsRegular.waves,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMiniBayCard(
                title: state.tr('carpetDryingRacks'),
                isFree: drying.isEmpty,
                statusText: drying.isEmpty ? state.tr('availableNow') : '${drying.length} ${state.tr("activeLabel")}',
                icon: PhosphorIconsRegular.tShirt,
              ),
            ),
          ],
        ),
      );
    }

    WashBooking? active1;
    WashBooking? active2;
    for (final b in bookings) {
      // Drying is outside the wash bays, so only assigned/washing cars hold a bay.
      if (!b.isCarpet && WashDispatcher.occupiesWashBay(b.status)) {
        if (b.assignedBay == BayType.bay1 && active1 == null) {
          active1 = b;
        } else if (b.assignedBay == BayType.bay2 && active2 == null) {
          active2 = b;
        }
      }
    }

    final busyPrefix = state.tr('busyLabel');
    String bayStatusText(bool isFree, String? plate) =>
        isFree ? state.tr('availableNow') : (plate != null && plate.isNotEmpty ? '$busyPrefix ($plate)' : state.tr('busyWashing'));

    final isBay1Free = active1 == null && widget.bay1.isVacant;
    final isBay2Free = active2 == null && widget.bay2.isVacant;

    Color getBayStatusColor(bool isFree, WashBooking? activeBooking) {
      if (isFree || activeBooking == null) return AppColors.statusReady;
      switch (activeBooking.status) {
        case WashStatus.washing:
          return AppColors.statusWashing;
        case WashStatus.drying:
          return AppColors.statusDrying;
        case WashStatus.readyForPickup:
          return const Color(0xFF10B981);
        default:
          return const Color(0xFF0284C7);
      }
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: widget.isMobile ? 10 : 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildMiniBayCard(
              title: BayType.bay1.localizedName(langCode),
              isFree: isBay1Free,
              statusText: bayStatusText(isBay1Free, active1?.licensePlate ?? widget.bay1.activeLicensePlate),
              icon: BayType.bay1.icon,
              statusColor: getBayStatusColor(isBay1Free, active1),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildMiniBayCard(
              title: BayType.bay2.localizedName(langCode),
              isFree: isBay2Free,
              statusText: bayStatusText(isBay2Free, active2?.licensePlate ?? widget.bay2.activeLicensePlate),
              icon: BayType.bay2.icon,
              statusColor: getBayStatusColor(isBay2Free, active2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniBayCard({
    required String title,
    required bool isFree,
    required String statusText,
    required IconData icon,
    Color? statusColor,
  }) {
    final color = statusColor ?? (isFree ? AppColors.statusReady : AppColors.statusWashing);
    return Container(
      padding: EdgeInsets.symmetric(vertical: widget.isMobile ? 7 : 8, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.6),
                      blurRadius: 5,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: widget.isMobile ? 10.5 : 11.5,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Icon(icon, size: 13, color: color),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            statusText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: widget.isMobile ? 9.5 : 10.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _advanceBookingStatus(
    BuildContext context,
    WashBooking booking, {
    WashStatus? targetStatus,
  }) async {
    final state = AppStateProvider.read(context);
    final next = targetStatus ??
        ((booking.status == WashStatus.drying || booking.status == WashStatus.readyForPickup)
            ? WashStatus.completed
            : WashDispatcher.nextStatus(booking.status));
    if (next == null) return;

    final isOnlineArrivalApproval = targetStatus == WashStatus.confirmed && booking.isOnlineBooking;
    final isCarpetArrivalSms = isOnlineArrivalApproval && booking.isCarpet;
    final sendsSms = next == WashStatus.completed || isCarpetArrivalSms;

    if (isOnlineArrivalApproval) {
      await state.approveOnlineBookingArrival(booking.id);
    } else {
      await state.updateWashStatus(booking.id, next);
    }
    if (next == WashStatus.completed) {
      await state.sendCustomerCompletionSms(booking);
    }
    // Start Wash: the customer gets the 4-digit tracking code by SMS.
    final sendsTrackCode = next == WashStatus.washing && !booking.isCarpet;
    if (sendsTrackCode) {
      await state.sendTrackCodeSms(booking);
    }

    if (context.mounted) {
      final nextLabel = next.localizedName(state.currentLang);
      final msg = next == WashStatus.completed && booking.isCarpet
          ? '${booking.licensePlate}: ${state.tr("carpetCompletionSmsSent")}'
          : isCarpetArrivalSms
              ? '${booking.licensePlate}: ${state.tr("carpetIntakeSmsSent")}'
              : sendsTrackCode
                  ? '${booking.licensePlate}: $nextLabel • ${state.tr('trackCodeSmsReady')}'
                  : '${booking.licensePlate}: $nextLabel';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 5),
          backgroundColor: isCarpetArrivalSms
              ? const Color(0xFF7C3AED)
              : (next == WashStatus.completed ? AppColors.cashGreen : next.color),
          action: sendsSms
              ? SnackBarAction(
                  label: state.tr('copySms'),
                  textColor: Colors.amberAccent,
                  onPressed: () {
                    final sms = isCarpetArrivalSms
                        ? state.getCarpetRegistrationSmsText(booking)
                        : state.getCustomerCompletionSmsText(booking);
                    Clipboard.setData(ClipboardData(text: sms));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.tr('smsCopiedClipboard')),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                )
              : null,
          content: Row(
            children: [
              Icon(
                sendsSms ? PhosphorIconsRegular.chatText : PhosphorIconsRegular.checkCircle,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(msg, style: const TextStyle(fontWeight: FontWeight.w700))),
            ],
          ),
        ),
      );
    }
  }

  Future<void> _showPostponeDialog(BuildContext context, dynamic state, WashBooking b) async {
    String reason = '';
    const requireReason = true;
    String? errorMsg;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Row(
            children: [
              const Icon(PhosphorIconsRegular.clockCountdown, color: Color(0xFFD97706)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  state.tr('postponeDialogTitle'),
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${b.licensePlate} • ${state.tr("postponeDialogDesc")}',
                style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.35),
              ),
              if (requireReason) ...[
                const SizedBox(height: 8),
                Text(
                  state.tr('postponeReasonRequiredLabel'),
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFFB45309)),
                ),
              ],
              const SizedBox(height: 10),
              TextFormField(
                initialValue: reason,
                onChanged: (v) {
                  reason = v;
                  if (errorMsg != null) {
                    setDialogState(() => errorMsg = null);
                  }
                },
                decoration: InputDecoration(
                  hintText: state.tr('postponeReasonHint'),
                  errorText: errorMsg,
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(state.tr('cancel'))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD97706), foregroundColor: Colors.white),
              onPressed: () {
                if (requireReason && reason.trim().isEmpty) {
                  setDialogState(() => errorMsg = state.tr('postponeReasonRequiredError'));
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: Text(state.tr('confirm')),
            ),
          ],
        ),
      ),
    );
    final trimmedReason = reason.trim();
    if (confirmed == true) {
      await state.postponeBookingToNextDay(
        bookingId: b.id,
        reason: trimmedReason.isNotEmpty ? trimmedReason : null,
        postponedByRole: widget.isManager ? 'Operational Manager' : 'Cashier',
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${b.licensePlate}: ${state.tr("postponedSuccessMsg")}'), backgroundColor: const Color(0xFFD97706)),
        );
      }
    }
  }

  void _openMapLocation(WashBooking b) {
    final query = b.gpsCoordinates ?? b.deliveryLocation ?? 'Bishoftu, Ethiopia';
    final mapUrl = 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}';
    UrlLauncherHelper.openUrl(mapUrl);
  }

  Future<void> _confirmCancelBooking(BuildContext context, dynamic state, WashBooking b) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(PhosphorIconsRegular.warning, color: Colors.redAccent, size: 24),
            const SizedBox(width: 8),
            Text(
              state.tr('cancelBooking'),
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          '${state.tr("confirmCancelBookingMsg")}\n${b.isCarpet ? state.tr("carpetTrackingTag") : state.tr("licensePlate")}: ${b.licensePlate}',
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(state.tr('cancel'), style: const TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(state.tr('confirm'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await state.cancelBooking(b.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.tr('bookingCancelledToast')),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}
