import 'package:bishe_car_wash/features/booking_service/domain/models/loyalty.dart';
import 'package:bishe_car_wash/features/cashier/presentation/widgets/loyalty_badge_card.dart';
import 'package:bishe_car_wash/core/widgets/super_admin_delete_dialog.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/financial_totals_service.dart';
import '../../../../core/utils/auto_care_assets.dart';
import '../../../../core/utils/station_time.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/print_export_helper.dart';
import '../../../../core/widgets/language_switcher_action.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../domain/models/wash_booking.dart';
import '../../domain/models/wash_status.dart';
import '../state/app_state_provider.dart';
import '../widgets/history_service_counters.dart';
import '../../../auth_roles/domain/models/user_role.dart';
import '../../../cashier/presentation/screens/edit_booking_dialog.dart';
import 'package:bishe_car_wash/core/widgets/app_date_picker.dart';

enum HistoryDateFilter {
  today,
  all,
  customRange;

  String localizedLabel(dynamic state) {
    switch (this) {
      case HistoryDateFilter.today:
        return state.tr('filterToday');
      case HistoryDateFilter.all:
        return state.tr('filterAll');
      case HistoryDateFilter.customRange:
        return state.tr('filterCustomRange');
    }
  }
}

class VehicleHistoryScreen extends StatefulWidget {
  final bool isEmbedded;
  final bool? isCarpetFilter;
  final bool allowClearAll;

  const VehicleHistoryScreen({
    super.key,
    this.isEmbedded = false,
    this.isCarpetFilter,
    this.allowClearAll = true,
  });

  @override
  State<VehicleHistoryScreen> createState() => _VehicleHistoryScreenState();
}

class _VehicleHistoryScreenState extends State<VehicleHistoryScreen> {
  HistoryDateFilter _dateFilter = HistoryDateFilter.today;
  DateTimeRange? _customDateRange;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  bool _viewCarpetMode = false;
  /// Desks: only the money this desk collected (off: everything the station did).
  bool _myDeskOnly = false;

  @override
  void initState() {
    super.initState();
    _viewCarpetMode = widget.isCarpetFilter ?? false;
  }

  @override
  void didUpdateWidget(covariant VehicleHistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCarpetFilter != null && widget.isCarpetFilter != oldWidget.isCarpetFilter) {
      _viewCarpetMode = widget.isCarpetFilter!;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// The signed-in desk ('cashier' / 'manager'), set on each build; null for Admin/Accountant.
  String? _myDesk;

  static String _deskOfRole(String? role) {
    final r = (role ?? '').toLowerCase();
    return (r == 'manager' || r == 'operationalmanager') ? 'manager' : 'cashier';
  }

  bool _inPeriod(DateTime moment) {
    switch (_dateFilter) {
      case HistoryDateFilter.today:
        return StationTime.isToday(moment);
      case HistoryDateFilter.all:
        return true;
      case HistoryDateFilter.customRange:
        if (_customDateRange == null) return true;
        return StationTime.isWithinDays(moment, _customDateRange!.start, _customDateRange!.end);
    }
  }

  List<WashBooking> _filterBookings(List<WashBooking> allBookings) {
    // History contains bookings that are paid and/or completed, strictly segmented by service division
    final paidBookings = allBookings
        .where((b) => (b.payment.isPaid || b.status == WashStatus.completed) && (b.isCarpet == _viewCarpetMode))
        .toList();
    // Same day rule as all money screens: the station day the car was paid.
    final filteredByDate = paidBookings
        .where((b) => _inPeriod(FinancialTotalsService.revenueMoment(b)))
        .where((b) => _myDesk == null || !_myDeskOnly || (b.payment.isPaid && _deskOfRole(b.payment.collectedByRole) == _myDesk))
        .toList();

    if (_searchQuery.trim().isEmpty) return filteredByDate;

    final q = _searchQuery.trim().toLowerCase();
    return filteredByDate.where((b) {
      return b.licensePlate.toLowerCase().contains(q) ||
          b.customerPhone.toLowerCase().contains(q) ||
          b.customerName.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    // If no explicit filter was passed into constructor, align with app division state unless user toggled locally
    if (widget.isCarpetFilter != null) {
      _viewCarpetMode = widget.isCarpetFilter!;
    }

    _myDesk = state.myDesk;
    final historyList = _filterBookings(state.bookings);

    final totalCount = historyList.length;
    // Paid money only (unpaid completed cars are listed but not counted as revenue).
    final paidInList = historyList.where((b) => b.payment.isPaid);
    final totalRevenue = paidInList.fold<double>(0.0, (sum, b) => sum + FinancialTotalsService.bookingAmount(b) + b.payment.tipAmount);
    final cashTotal = paidInList.fold<double>(0.0, (sum, b) => sum + FinancialTotalsService.cashPart(b));
    final digitalTotal = totalRevenue - cashTotal;

    // Carpet area calculation if carpet mode
    double totalCarpetAreaSqM = 0.0;
    if (_viewCarpetMode) {
      // The saved area first; else read the numbers out of "3.0m x 2.0m".
      final number = RegExp(r'[0-9]+(?:[.,][0-9]+)?');
      for (final b in historyList) {
        final area = b.carpetAreaSqMeters ?? 0.0;
        if (area > 0) {
          totalCarpetAreaSqM += area;
          continue;
        }
        final dims = b.carpetDimensions;
        if (dims != null && dims.contains('x')) {
          final parts = dims.split('x');
          double n(String t) => double.tryParse((number.firstMatch(t)?.group(0) ?? '').replaceAll(',', '.')) ?? 0.0;
          totalCarpetAreaSqM += n(parts[0]) * n(parts[1]);
        }
      }
    }

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Dual Service Division Switcher (shown when filter not strictly fixed by parent card)
        if (widget.isCarpetFilter == null) ...[
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _viewCarpetMode = false),
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                      decoration: BoxDecoration(
                        color: !_viewCarpetMode ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        boxShadow: !_viewCarpetMode ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 4)] : null,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(PhosphorIconsRegular.car, size: 16, color: !_viewCarpetMode ? Colors.white : AppColors.textSecondary),
                            const SizedBox(width: 6),
                            Text(
                              state.tr('carWashHistoryTitle'),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: !_viewCarpetMode ? Colors.white : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _viewCarpetMode = true),
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                      decoration: BoxDecoration(
                        color: _viewCarpetMode ? const Color(0xFF7C3AED) : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        boxShadow: _viewCarpetMode ? [BoxShadow(color: const Color(0xFF7C3AED).withValues(alpha: 0.3), blurRadius: 4)] : null,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(PhosphorIconsRegular.rug, size: 16, color: _viewCarpetMode ? Colors.white : AppColors.textSecondary),
                            const SizedBox(width: 6),
                            Text(
                              state.tr('carpetWashHistoryTitle'),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: _viewCarpetMode ? Colors.white : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Date Filter Bar
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: HistoryDateFilter.values.map((filter) {
            final isSelected = filter == _dateFilter;
            String chipLabel = filter.localizedLabel(state);
            if (filter == HistoryDateFilter.customRange && _customDateRange != null) {
              final s = _customDateRange!.start;
              final e = _customDateRange!.end;
              chipLabel = DateFormatter.formatRange(s, e);
            }

            return ChoiceChip(
              avatar: filter == HistoryDateFilter.customRange
                  ? Icon(PhosphorIconsRegular.calendar, size: 15, color: isSelected ? Colors.white : AppColors.primary)
                  : null,
              label: Text(
                chipLabel,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
              selected: isSelected,
              selectedColor: _viewCarpetMode ? const Color(0xFF7C3AED) : AppColors.primary,
              backgroundColor: const Color(0xFF1E293B),
              showCheckmark: false,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: isSelected ? (_viewCarpetMode ? const Color(0xFF7C3AED) : AppColors.primary) : AppColors.cardBorder),
              ),
              onSelected: (_) async {
                if (filter == HistoryDateFilter.customRange) {
                  final picked = await AppDatePicker.pickDateRange(
                    context,
                    firstDate: DateTime(2022),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    initialDateRange: _customDateRange ??
                        DateTimeRange(
                          start: DateTime.now().subtract(const Duration(days: 7)),
                          end: DateTime.now(),
                        ),
                  );
                  if (picked != null) {
                    setState(() {
                      _customDateRange = picked;
                      _dateFilter = HistoryDateFilter.customRange;
                    });
                    final rangeStart = DateTime(picked.start.year, picked.start.month, picked.start.day);
                    final rangeEnd = DateTime(picked.end.year, picked.end.month, picked.end.day, 23, 59, 59);
                    // Cars, carpets, showers and shop sales of the period (read once).
                    await state.fetchHistoryRange(rangeStart, rangeEnd);
                  }
                } else {
                  setState(() => _dateFilter = filter);
                }
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        HistoryServiceCounters(
          state: state,
          inPeriod: _inPeriod,
          myDeskOnly: _myDeskOnly,
          onMyDeskOnly: (v) => setState(() => _myDeskOnly = v),
          onCars: widget.isCarpetFilter == null ? () => setState(() => _viewCarpetMode = false) : null,
          onCarpets: widget.isCarpetFilter == null ? () => setState(() => _viewCarpetMode = true) : null,
        ),
        const SizedBox(height: 12),

        // KPI Summary Box
        Container(
          padding: const EdgeInsets.all(14),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _viewCarpetMode ? state.tr('carpetsCleanedSqM') : state.tr('carsWashed'),
                      style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _viewCarpetMode ? '${totalCarpetAreaSqM.toStringAsFixed(1)} m² ($totalCount)' : '$totalCount',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        color: _viewCarpetMode ? const Color(0xFF7C3AED) : AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 32, color: AppColors.cardBorder),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(state.tr('totalRevenue'), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.textMuted)),
                    const SizedBox(height: 2),
                    Text(
                      CurrencyFormatter.formatShort(totalRevenue),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.statusCompleted),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 32, color: AppColors.cardBorder),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(state.tr('cashVsDigital'), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.textMuted)),
                    const SizedBox(height: 2),
                    Text(
                      '${CurrencyFormatter.formatShort(cashTotal)} / ${CurrencyFormatter.formatShort(digitalTotal)}',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Search Bar
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: _viewCarpetMode ? '${state.tr("search")} (Tag #, Phone, Name)' : state.tr('searchPlateOrPhone'),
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
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            filled: true,
            fillColor: const Color(0xFF1E293B),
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
        ),
        const SizedBox(height: 10),

        if (state.bookings.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${historyList.length} ${_viewCarpetMode ? "Carpet Orders" : "Vehicle Washes"} Recorded',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(PhosphorIconsRegular.printer, size: 16, color: AppColors.primary),
                    tooltip: state.tr('print'),
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(5),
                    onPressed: historyList.isEmpty
                        ? null
                        : () {
                            PrintExportHelper.printTableReport(
                              title: _viewCarpetMode ? 'Carpet Detailing Service History' : 'Vehicle Wash Service History',
                              subtitle: 'BISHE Car Wash Station • Bishoftu',
                              headers: ['Plate / Tag', 'Customer', 'Phone', 'Service', 'Method', 'Amount (ETB)', 'Date'],
                              rows: historyList.map((b) => [
                                b.licensePlate,
                                b.customerName,
                                b.customerPhone,
                                b.isCarpet ? 'Carpet Detailing' : b.localizedServiceDisplayName(state.currentLanguage),
                                b.payment.methodLabelEn,
                                b.totalPrice.toStringAsFixed(2),
                                DateFormatter.formatDate(b.createdAt),
                              ]).toList(),
                              summaryTotals: {
                                'Amount (ETB)': CurrencyFormatter.format(totalRevenue),
                              },
                            );
                          },
                  ),
                  IconButton(
                    icon: const Icon(PhosphorIconsRegular.downloadSimple, size: 16, color: Color(0xFF38BDF8)),
                    tooltip: state.tr('exportCsv'),
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(5),
                    onPressed: historyList.isEmpty
                        ? null
                        : () {
                            PrintExportHelper.exportCsv(
                              fileName: 'bishe_${_viewCarpetMode ? "carpet" : "car"}_history_${DateTime.now().toIso8601String().split('T')[0]}.csv',
                              headers: ['Booking ID', 'Plate / Tag', 'Customer Name', 'Phone', 'Service', 'Car Type', 'Payment Method', 'Amount (ETB)', 'Ref No', 'Date'],
                              rows: historyList.map((b) => [
                                b.id,
                                b.licensePlate,
                                b.customerName,
                                b.customerPhone,
                                b.isCarpet ? 'Carpet' : b.localizedServiceDisplayName(state.currentLanguage),
                                b.carType.name,
                                b.payment.isOnAccount ? 'onAccount' : b.payment.method.name,
                                b.totalPrice,
                                b.payment.transactionRef ?? '',
                                b.createdAt.toIso8601String(),
                              ]).toList(),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('History exported to CSV'), duration: Duration(seconds: 2)),
                            );
                          },
                  ),
                ],
              ),
              if (widget.allowClearAll)
                TextButton.icon(
                  icon: const Icon(PhosphorIconsRegular.broom, size: 16, color: Colors.red),
                  label: Text(
                    state.tr('clearAllBookings'),
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Colors.red),
                  ),
                  onPressed: () => _confirmClearAllBookings(context, state),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.statusReady.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(PhosphorIconsRegular.shield, size: 13, color: AppColors.statusReady),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          state.tr('safeCashierModeNotice'),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.statusReady),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],

        // History Records List
        if (historyList.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder, width: 1.2),
            ),
            child: Center(
              child: Text(
                _viewCarpetMode ? state.tr('noCarpetsFound') : state.tr('noVehiclesFound'),
                style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: historyList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final b = historyList[index];
              return _buildHistoryCard(context, b, state);
            },
          ),
        if (state.hasMoreOlderBookings) ...[
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E293B),
                foregroundColor: AppColors.liquidCyanNeon,
                side: const BorderSide(color: AppColors.cardBorder),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: state.isLoadingOlderBookings
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.liquidCyanNeon),
                    )
                  : const Icon(PhosphorIconsRegular.cloudArrowDown, size: 18),
              label: Text(
                state.isLoadingOlderBookings
                    ? state.tr('loading')
                    : '${state.tr("loadOlderBookings")} (+50)',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              onPressed: state.isLoadingOlderBookings
                  ? null
                  : () async {
                      final added = await state.loadOlderBookings();
                      if (context.mounted && added > 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${state.tr("loadedOlderBookingsPrefix")} $added ${state.tr("loadedOlderBookingsSuffix")}'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
            ),
          ),
        ],
      ],
    );

    if (widget.isEmbedded) {
      return content;
    }

    final isMobile = ResponsiveLayout.isMobile(context);
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(PhosphorIconsRegular.arrowLeft, color: Colors.white),
          tooltip: state.tr('back'),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              state.goToWelcome();
            }
          },
        ),
        title: Text(
          _viewCarpetMode ? state.tr('carpetWashHistoryTitle') : state.tr('carWashHistoryTitle'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColors.midnightCanvas,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: const [
          LanguageSwitcherAction(isDark: true),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 24 : (isMobile ? 12 : 18),
              vertical: 16,
            ),
            child: content,
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, WashBooking b, dynamic state) {
    final method = b.payment.method;
    final isDigital = method.isDigital;
    final isCarpet = b.isCarpet;

    return Container(
      padding: const EdgeInsets.all(14),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    AutoCareAssets.buildPhotoThumbnail(
                      imageUrl: isCarpet
                          ? (b.carpetType == 'type_b' ? AutoCareAssets.carpetTypeBUrl : AutoCareAssets.carpetTypeAUrl)
                          : AutoCareAssets.getCarTypeImage(b.carType),
                      width: 38,
                      height: 38,
                      borderRadius: 8,
                      fallbackIcon: isCarpet ? PhosphorIconsRegular.rug : PhosphorIconsRegular.car,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        b.licensePlate,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.textPrimary),
                      ),
                    ),
                    // Loyalty badge (Silver / Gold / Platinum) of the car at this visit.
                    if (state.loyaltyLevelOf(b) case final LoyaltyLevel lvl when lvl != LoyaltyLevel.none) ...[
                      const SizedBox(width: 6),
                      LoyaltyLevelChip(state: state, level: lvl),
                    ],
                    const SizedBox(width: 6),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isCarpet ? const Color(0xFF7C3AED).withValues(alpha: 0.12) : AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isCarpet
                              ? (b.carpetType == 'type_b' ? state.tr('carpetTypeB') : state.tr('carpetTypeA'))
                              : b.carType.localizedName(state.currentLanguage),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isCarpet ? const Color(0xFF7C3AED) : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                CurrencyFormatter.format(b.totalPrice),
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.primary),
              ),
            ],
          ),
          // Admin / Accountant: standard price next to the price the desk negotiated, and who set it.
          if ((state.currentRole == UserRole.admin || state.currentRole == UserRole.accountant) &&
              (state.hasNegotiatedPrice(b) as bool)) ...[
            const SizedBox(height: 4),
            Text(
              '${state.tr('standardPriceLabel')}: ${CurrencyFormatter.format(state.standardPriceFor(b) as double)}  →  '
              '${state.tr('negotiatedPriceLabel')}: ${CurrencyFormatter.format(b.totalPrice)}'
              '${(b.priceSetBy ?? '').isNotEmpty ? ' (${b.priceSetBy})' : ''}',
              key: ValueKey('history_negotiated_${b.id}'),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFFCD34D)),
            ),
          ],
          // Admin / Accountant: what the desk added or removed while the car was washing.
          if ((state.currentRole == UserRole.admin || state.currentRole == UserRole.accountant) &&
              b.orderChanges != null &&
              b.orderChanges!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              '${state.tr('orderChangesTitle')}:',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.liquidCyanNeon),
            ),
            for (final c in b.orderChanges!)
              Text(
                '• $c',
                style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary, height: 1.3),
              ),
          ],
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  isCarpet
                      ? '${b.carpetDimensions != null && b.carpetDimensions!.isNotEmpty ? '${b.carpetDimensions} m² • ' : ''}${b.serviceType.localizedName(state.currentLanguage)}'
                      : b.localizedServiceDisplayName(state.currentLanguage),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
              ),
              const SizedBox(width: 8),
              Wrap(
                spacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: b.payment.isOnAccount
                          ? const Color(0xFF14B8A6).withValues(alpha: 0.12)
                          : (isDigital ? AppColors.telebirrBlue.withValues(alpha: 0.1) : Colors.green.withValues(alpha: 0.1)),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      b.payment.isSplit
                          ? '${state.tr('splitPayment').toUpperCase()} • ${method.localizedName(state.currentLanguage).toUpperCase()}'
                          : b.payment.isOnAccount
                              // Credit car: on account with the signed coupon, never cash.
                              ? '${state.tr('creditBadge').toUpperCase()} • ${b.payment.localizedMethodName(state.currentLanguage).toUpperCase()}'
                              : '${state.tr('statusPaid').toUpperCase()} • ${method.localizedName(state.currentLanguage).toUpperCase()}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: b.payment.isOnAccount
                            ? const Color(0xFF0F766E)
                            : (isDigital ? AppColors.telebirrBlue : Colors.green.shade800),
                      ),
                    ),
                  ),
                  if (b.payment.isBankVerified)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF059669).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        state.tr('bankVerifiedBadge'),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF059669),
                        ),
                      ),
                    )
                  else if (b.payment.isPendingSms)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD97706).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        state.tr('bankPendingSmsBadge'),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFD97706),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${b.customerName} (${b.customerPhone})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                DateFormatter.formatDate(b.createdAt),
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
          if (b.assignedWasherName != null) ...[
            const SizedBox(height: 4),
            Text(
              isCarpet
                  ? 'Washer: ${b.assignedWasherName} • ${state.tr("carpetWashFloor")}'
                  : 'Washer: ${b.assignedWasherName} • Bay: ${b.assignedBay?.displayName ?? "Station"}',
              style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
            ),
          ],
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              // Only the Admin edits a booking from history (desks change orders from the queue before payment).
              if (state.currentRole == UserRole.admin)
              TextButton.icon(
                icon: const Icon(PhosphorIconsRegular.notePencil, size: 14, color: Color(0xFF38BDF8)),
                label: Text(
                  state.tr('editBooking'),
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF38BDF8)),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => EditBookingDialog.show(context, b),
              ),
              // Super Admin only: delete a car / carpet recorded by mistake (all totals undone, note kept).
              if (state.currentRole == UserRole.admin && state.isSuperAdmin == true)
                TextButton.icon(
                  key: ValueKey('history_delete_${b.id}'),
                  icon: const Icon(PhosphorIconsRegular.trash, size: 14, color: Color(0xFFF87171)),
                  label: Text(
                    state.tr('deleteRecord'),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFF87171)),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () async {
                    final done = await SuperAdminDeleteDialog.show(
                      context,
                      title: state.tr(b.isCarpet ? 'deleteCarpetTitle' : 'deleteCarTitle'),
                      lines: [
                        '${b.licensePlate} • ${b.localizedServiceDisplayName(state.currentLang)}',
                        '${CurrencyFormatter.format(b.payment.isPaid ? b.payment.amount + b.payment.tipAmount : b.totalPrice)}'
                            ' • ${b.payment.isPaid ? b.payment.localizedMethodName(state.currentLang) : state.tr('dpStatusPending')}',
                        if (b.payment.collectedByName != null) '${state.tr('dpCollectedBy')}: ${b.payment.collectedByName}',
                      ],
                      onDelete: (reason) async => await state.superAdminDeleteBooking(b.id, reason: reason) as String?,
                    );
                    if (done && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.tr('deleteDoneToast')), backgroundColor: AppColors.statusCompleted),
                      );
                    }
                  },
                ),
              TextButton.icon(
                icon: const Icon(PhosphorIconsRegular.receipt, size: 14, color: AppColors.primary),
                label: Text(
                  state.tr('printReceipt'),
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () {
                final safeId = b.id.length >= 8 ? b.id.substring(0, 8).toUpperCase() : b.id.toUpperCase();
                PrintExportHelper.printReceipt(
                  receiptNo: safeId,
                  customerName: b.customerName,
                  customerPhone: b.customerPhone,
                  licensePlate: b.licensePlate,
                  serviceName: isCarpet ? 'Carpet Detailing' : b.localizedServiceDisplayName(state.currentLanguage),
                  carType: b.carType.localizedName(state.currentLanguage),
                  servicePrice: b.payment.amount > 0 ? b.payment.amount : b.totalPrice,
                  // New rules: no VAT per car (VAT is monthly, on money into Brighten).
                  vatAmount: (isCarpet || FinancialTotalsService.usesPayRulesV2(b)) ? 0.0 : (b.totalPrice * 0.15),
                  tipAmount: b.payment.tipAmount,
                  totalAmount: (b.payment.amount > 0 ? b.payment.amount : b.totalPrice) + b.payment.tipAmount,
                  paymentMethod: b.payment.methodLabelEn,
                  loyaltyDiscount: b.loyaltyDiscount,
                  loyaltyLabel: b.loyaltyLevel == null ? null : '${b.loyaltyLevel!.toUpperCase()} ${b.loyaltyPercent.toStringAsFixed(0)}%',
                  transactionRef: b.payment.transactionRef,
                  cashierName: b.assignedWasherName ?? 'Bishe Station Desk',
                  timestamp: b.createdAt,
                );
              },
            ),
          ],
        ),
      ],
      ),
    );
  }

  void _confirmClearAllBookings(BuildContext context, dynamic state) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(PhosphorIconsRegular.warning, color: Colors.red.shade700, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                state.tr('clearAllBookingsConfirm'),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ),
          ],
        ),
        content: Text(
          state.tr('clearAllBookingsDesc'),
          style: const TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(state.tr('cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await state.clearAllBookings();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.tr('clearAllBookingsSuccess')),
                    backgroundColor: Colors.green.shade700,
                  ),
                );
              }
            },
            child: Text(state.tr('clearAllBookings')),
          ),
        ],
      ),
    );
  }
}
