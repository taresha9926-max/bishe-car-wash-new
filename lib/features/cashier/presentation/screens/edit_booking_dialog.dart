import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/utils/auto_care_assets.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/core/widgets/custom_button.dart';
import 'package:bishe_car_wash/core/widgets/custom_text_field.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_action_event.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_booking.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_package.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/customer/presentation/widgets/car_type_selector.dart';
import 'package:bishe_car_wash/features/cashier/presentation/widgets/staff_intake_helpers.dart';

class EditBookingDialog extends StatefulWidget {
  final WashBooking booking;

  const EditBookingDialog({super.key, required this.booking});

  static Future<void> show(BuildContext context, WashBooking booking) {
    return Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => EditBookingDialog(booking: booking),
      ),
    );
  }

  @override
  State<EditBookingDialog> createState() => _EditBookingDialogState();
}

class _EditBookingDialogState extends State<EditBookingDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _plateController;
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _priceController;
  late final TextEditingController _notesController;
  late final TextEditingController _dimensionsController;
  late final TextEditingController _areaController;

  late CarType _carType;
  late WashPackage _package;
  late String _carpetType;
  bool _isSaving = false;

  /// Washers assigned to the car (editable until payment is collected).
  final Set<String> _washerIds = {};

  /// Washing started or paid: only the Admin may change the price.
  bool _priceLocked = false;

  /// Washing and not yet paid: the desk may add or remove services (order change).
  bool _changeOrderMode = false;
  bool _isChecklistBooking = false;
  final Set<String> _checkedServices = {};
  final _changeAmountController = TextEditingController();
  bool _changeAmountEdited = false;

  @override
  void initState() {
    super.initState();
    final b = widget.booking;
    final st = AppStateProvider.read(context);
    _priceLocked = st.isPriceLocked(b);
    _changeOrderMode = st.canChangeOrderDuringWash(b);
    _isChecklistBooking = b.selectedServices != null && b.selectedServices!.isNotEmpty;
    _checkedServices.addAll(_isChecklistBooking ? b.selectedServices! : (b.addOnServices ?? const <String>[]));
    _plateController = TextEditingController(text: b.licensePlate);
    _nameController = TextEditingController(text: b.customerName);
    _phoneController = TextEditingController(text: b.customerPhone);
    final initialPrice = b.payment.amount > 0 ? b.payment.amount : b.totalPrice;
    _priceController = TextEditingController(text: initialPrice.toStringAsFixed(0));
    _notesController = TextEditingController(text: b.deliveryLocation ?? '');
    _dimensionsController = TextEditingController(text: b.carpetDimensions ?? '');
    _areaController = TextEditingController(
      text: b.carpetAreaSqMeters != null ? b.carpetAreaSqMeters!.toStringAsFixed(1) : '',
    );
    _carType = b.carType;
    _package = b.package;
    _washerIds.addAll(b.assignedWasherIdList);
    _carpetType = b.carpetType ?? 'type_a';
  }

  @override
  void dispose() {
    _plateController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    _dimensionsController.dispose();
    _areaController.dispose();
    _changeAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final isCarpet = widget.booking.isCarpet;
    final b = widget.booking;
    final bayName = b.assignedBay != null ? 'Bay ${b.assignedBay!.name.toUpperCase()}' : 'Queue';

    return Scaffold(
      backgroundColor: const Color(0xFF0B1120),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 1.5,
        leading: IconButton(
          icon: const Icon(PhosphorIconsRegular.arrowLeft, color: Colors.white),
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              state.tr('editBooking'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
            ),
            Text(
              '${b.licensePlate} • ${isCarpet ? state.tr("carpetService") : b.status.localizedName(state.currentLang)} • $bayName',
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(PhosphorIconsRegular.trashSimple, color: Colors.redAccent),
            tooltip: state.tr('cancelBookingCustomerLeft'),
            onPressed: _isSaving ? null : () => _handleDelete(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Status Card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: (isCarpet ? const Color(0xFF7C3AED) : const Color(0xFF0284C7)).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isCarpet ? PhosphorIconsRegular.rug : PhosphorIconsRegular.carProfile,
                          color: isCarpet ? const Color(0xFFA78BFA) : const Color(0xFF38BDF8),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${b.customerName} • ${b.licensePlate}',
                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Status: ${b.status.localizedName(state.currentLang)} • $bayName • ${b.payment.isPaid ? "PAID" : "UNPAID"}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: b.payment.isPaid ? AppColors.cashGreen : Colors.orangeAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Vehicle Identifier / Tracking Tag
                CustomTextField(
                  controller: _plateController,
                  label: isCarpet ? state.tr('carpetTrackingTag') : state.tr('licensePlate'),
                  hint: isCarpet ? 'e.g. CPT-8941' : 'e.g. ET-3-B98124',
                  prefixIcon: isCarpet ? PhosphorIconsRegular.hash : PhosphorIconsRegular.identificationBadge,
                  validator: (val) => val == null || val.trim().isEmpty
                      ? (isCarpet ? 'Enter tracking code' : state.tr('enterPlate'))
                      : null,
                ),
                const SizedBox(height: 12),

                // Customer Name / Model
                CustomTextField(
                  controller: _nameController,
                  label: state.tr('fullNameOrCarType'),
                  hint: 'e.g. Abebe Kebede / Toyota V8',
                  prefixIcon: PhosphorIconsRegular.user,
                  validator: (val) => val == null || val.trim().isEmpty ? state.tr('enterNameOrCarType') : null,
                ),
                const SizedBox(height: 12),

                // Optional Customer Phone
                CustomTextField(
                  controller: _phoneController,
                  label: '${state.tr('customerPhone')} (${state.tr('optional')})',
                  hint: '+251 91 123 4567',
                  keyboardType: TextInputType.phone,
                  prefixIcon: PhosphorIconsRegular.deviceMobile,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty || val.trim() == '+251 9' || val.trim() == '+251') {
                      return null;
                    }
                    return val.length < 9 ? state.tr('enterValidPhone') : null;
                  },
                ),
                const SizedBox(height: 16),

                if (!isCarpet) ...[
                  // Vehicle Type Selector (Full pills)
                  Text(
                    state.tr('vehicleType'),
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  CarTypeSelector(
                    selectedType: _carType,
                    onSelected: (newType) {
                      if (_changeOrderMode) return; // car type is fixed once washing started
                      setState(() {
                        _carType = newType;
                        if (!_priceLocked) _priceController.text = (_package.getPriceFor(newType) + _deliveryFee(state)).toStringAsFixed(0);
                      });
                    },
                  ),
                  const SizedBox(height: 18),

                  // Service Packages in Full Detail (Matching walk-in registration screen)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        state.tr('servicePackages'),
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                      Text(
                        '${state.packages.length} Available',
                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (!(_changeOrderMode && _isChecklistBooking)) ...state.packages.map((pkg) {
                    final isSelected = pkg.id == _package.id;
                    final pkgPrice = pkg.getPriceFor(_carType);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _package = pkg;
                          if (!_priceLocked) _priceController.text = (pkgPrice + _deliveryFee(state)).toStringAsFixed(0);
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary.withValues(alpha: 0.18) : const Color(0xFF111827),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected ? AppColors.liquidCyanNeon : AppColors.cardBorder,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Radio<String>(
                              value: pkg.id,
                              groupValue: _package.id,
                              activeColor: AppColors.liquidCyanNeon,
                              onChanged: (_) {
                                setState(() {
                                  _package = pkg;
                                  if (!_priceLocked) _priceController.text = (pkgPrice + _deliveryFee(state)).toStringAsFixed(0);
                                });
                              },
                            ),
                            AutoCareAssets.buildPhotoThumbnail(
                              imageUrl: AutoCareAssets.getPackageImage(pkg),
                              width: 48,
                              height: 48,
                              borderRadius: 8,
                              durationBadge: '${pkg.durationMinutes}m',
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pkg.localizedName(state.currentLang),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: isSelected ? AppColors.liquidCyanNeon : Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${pkg.durationMinutes} mins • ${pkg.localizedDescription(state.currentLang)}',
                                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                  ),
                                  if (isSelected && pkg.features.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    ...pkg.localizedFeatures(state.currentLang).map((f) => Padding(
                                      padding: const EdgeInsets.only(bottom: 3),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Icon(PhosphorIconsRegular.checkCircle, size: 13, color: AppColors.primary),
                                          const SizedBox(width: 5),
                                          Expanded(
                                            child: Text(
                                              f,
                                              style: const TextStyle(fontSize: 11, color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              CurrencyFormatter.format(pkgPrice),
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ] else ...[
                  // Carpet Treatment Type
                  Text(
                    state.tr('carpetTypeSelection'),
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _carpetType = 'type_a'),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _carpetType == 'type_a' ? const Color(0xFF7C3AED).withValues(alpha: 0.25) : const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: _carpetType == 'type_a' ? const Color(0xFFA78BFA) : AppColors.cardBorder,
                                width: _carpetType == 'type_a' ? 2 : 1,
                              ),
                            ),
                            child: Text(
                              state.tr('carpetTypeA'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _carpetType == 'type_a' ? Colors.white : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _carpetType = 'type_b'),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _carpetType == 'type_b' ? const Color(0xFF7C3AED).withValues(alpha: 0.25) : const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: _carpetType == 'type_b' ? const Color(0xFFA78BFA) : AppColors.cardBorder,
                                width: _carpetType == 'type_b' ? 2 : 1,
                              ),
                            ),
                            child: Text(
                              state.tr('carpetTypeB'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _carpetType == 'type_b' ? Colors.white : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _dimensionsController,
                          label: 'Dimensions',
                          hint: 'e.g. 3m x 2m',
                          prefixIcon: PhosphorIconsRegular.ruler,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomTextField(
                          controller: _areaController,
                          label: 'Area (m²)',
                          hint: 'e.g. 6.0',
                          keyboardType: TextInputType.number,
                          prefixIcon: PhosphorIconsRegular.frameCorners,
                        ),
                      ),
                    ],
                  ),
                ],
                if (_changeOrderMode) ...[
                  const SizedBox(height: 8),
                  _buildChangeOrderSection(state),
                ],
                const SizedBox(height: 16),

                // Negotiable / Custom Price (ETB)
                CustomTextField(
                  key: const ValueKey('edit_booking_price_field'),
                  controller: _priceController,
                  readOnly: _priceLocked,
                  label: _priceLocked
                      ? '${state.tr('price')} (ETB) • ${state.tr('priceLockedAfterWashStart')}'
                      : '${state.tr('price')} (ETB)',
                  hint: 'e.g. 350',
                  keyboardType: TextInputType.number,
                  prefixIcon: PhosphorIconsRegular.money,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Enter price';
                    final parsed = double.tryParse(val.trim());
                    if (parsed == null || parsed < 0) return 'Invalid price';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Notes / Special Instructions
                CustomTextField(
                  controller: _notesController,
                  label: state.tr('notesOrSpecialInstructions'),
                  hint: 'Optional notes, service adjustments...',
                  prefixIcon: PhosphorIconsRegular.notepad,
                ),
                // Assigned washers: can be changed until the payment is collected.
                if (!widget.booking.payment.isPaid) ...[
                  const SizedBox(height: 12),
                  StaffWasherPickerCard(
                    key: const ValueKey('edit_booking_washers'),
                    state: state,
                    washers: state.availableWashers,
                    selectedWasherIds: _washerIds,
                    onChanged: (list) => setState(() {
                      _washerIds
                        ..clear()
                        ..addAll(list.map((w) => w.id));
                    }),
                  ),
                ],
                const SizedBox(height: 24),

                // Customer Left / Cancellation Danger Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.red.shade900.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.redAccent.withValues(alpha: 0.4), width: 1.2),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(PhosphorIconsRegular.carProfile, color: Colors.redAccent, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.tr('cancelBookingCustomerLeft'),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              state.tr('cancelBookingConfirmDesc'),
                              style: const TextStyle(fontSize: 10.5, color: Colors.white60),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                        icon: const Icon(PhosphorIconsRegular.trashSimple, size: 16),
                        label: Text(
                          state.tr('cancelBooking'),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                        ),
                        onPressed: _isSaving ? null : () => _handleDelete(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: Color(0xFF1E293B),
          border: Border(top: BorderSide(color: AppColors.cardBorder)),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: AppColors.cardBorder),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(state.tr('cancel'), style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: CustomButton(
                text: state.tr('saveChanges'),
                icon: PhosphorIconsFill.checkCircle,
                backgroundColor: const Color(0xFF0284C7),
                isLoading: _isSaving,
                onPressed: _isSaving ? null : () => _handleSave(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Valet / at-home bookings carry the delivery fee on top of the package price.
  double _deliveryFee(dynamic state) =>
      (state.getDeliveryAddonFee(widget.booking.serviceType, isCarpet: false) as num).toDouble();

  Future<void> _handleDelete(BuildContext context) async {
    final state = AppStateProvider.read(context);
    // A paid car holds money: only the Super Admin removes it (with a reason and a record).
    if (widget.booking.payment.isPaid) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(state.tr('paidCarDeleteSuperAdminOnly')),
        backgroundColor: Colors.redAccent,
      ));
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.redAccent, width: 1.2),
        ),
        title: Row(
          children: [
            const Icon(PhosphorIconsRegular.warning, color: Colors.redAccent, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                state.tr('cancelBookingConfirmTitle'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
              ),
            ),
          ],
        ),
        content: Text(
          state.tr('cancelBookingConfirmDesc'),
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dlgCtx, false),
            child: Text(state.tr('cancel'), style: const TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(dlgCtx, true),
            child: Text(state.tr('cancelBookingCustomerLeft')),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      setState(() => _isSaving = true);
      try {
        final bookingId = widget.booking.id;
        final plate = widget.booking.licensePlate;
        final staffName = state.activeStaffFullName ??
            (state.currentRole == UserRole.manager ? 'Operational Manager' : 'Cashier');

        await state.deleteBooking(bookingId);

        state.logStaffAction(
          staffName: staffName,
          role: state.currentRole,
          category: StaffActionCategory.vehicleBooking,
          title: 'Booking Cancelled (Customer Left): $plate',
          stepTrail: [
            'Vehicle: $plate',
            'Reason: Customer left without washing',
            'Bay released automatically',
            'Cancelled by: $staffName (${state.currentRole.name})',
          ],
          relatedEntityId: bookingId,
        );

        if (context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.tr('bookingCancelledToast')),
              backgroundColor: Colors.redAccent,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${AppStateProvider.read(context).tr('bookingDeleteError')}: ${e is StateError ? e.message : e}'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } finally {
        if (context.mounted) {
          setState(() => _isSaving = false);
        }
      }
    }
  }

  /// Order change while washing: tick the services the customer has now (checklist booking) or
  /// the extra services on top of the package. Shows what changed and the price for the change,
  /// which the desk may negotiate.
  Widget _buildChangeOrderSection(dynamic state) {
    final b = widget.booking;
    final quote = state.quoteOrderChange(b, package: _package, services: _checkedServices);
    if (!_changeAmountEdited) {
      final std = (quote.standardDelta as double).toStringAsFixed(0);
      if (_changeAmountController.text != std) _changeAmountController.text = std;
    }
    final change = double.tryParse(_changeAmountController.text.trim()) ?? (quote.standardDelta as double);
    final current = b.totalPrice;
    final newTotal = (current + change) < 0 ? 0.0 : current + change;

    Widget line(String label, double v, {Color color = AppColors.textSecondary, bool bold = false}) => Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: TextStyle(fontSize: 11.5, color: color, fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
              ),
              Text(
                '${v >= 0 ? '+' : ''}${CurrencyFormatter.format(v)}',
                style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        );

    return Container(
      key: const ValueKey('edit_change_order_section'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.liquidCyanNeon.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            state.tr('changeOrderTitle'),
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white),
          ),
          const SizedBox(height: 2),
          Text(
            state.tr(_isChecklistBooking ? 'changeOrderHintChecklist' : 'changeOrderHintPackage'),
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.3),
          ),
          const SizedBox(height: 8),
          for (final item in state.activeServiceItems)
            Material(
              type: MaterialType.transparency,
              child: CheckboxListTile(
              key: ValueKey('edit_service_${item.id}'),
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppColors.liquidCyanNeon,
              checkColor: Colors.black,
              value: _checkedServices.contains(item.name),
              onChanged: (v) => setState(() {
                if (v == true) {
                  _checkedServices.add(item.name as String);
                } else {
                  _checkedServices.remove(item.name);
                }
              }),
              title: Text(
                item.localizedName(state.currentLang) as String,
                style: const TextStyle(fontSize: 12.5, color: Colors.white, fontWeight: FontWeight.w700),
              ),
              secondary: Text(
                CurrencyFormatter.format(item.getPriceFor(b.carType) as double),
                style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
              ),
              ),
            ),
          if (quote.hasChange as bool) ...[
            const Divider(height: 16),
            if (quote.toPackage != null)
              line(
                '${quote.fromPackage.localizedName(state.currentLang)} → ${quote.toPackage.localizedName(state.currentLang)}',
                (quote.toPackage.getPriceFor(b.carType) as double) - (quote.fromPackage.getPriceFor(b.carType) as double),
                color: Colors.white,
              ),
            for (final n in quote.added)
              line('${state.tr('orderAdded')}: ${n as String}', quote.addedPrices[n] as double, color: AppColors.cashGreen),
            for (final n in quote.removed)
              line('${state.tr('orderRemoved')}: ${n as String}', -(quote.removedPrices[n] as double), color: Colors.redAccent),
            line(state.tr('orderStandardDifference'), quote.standardDelta as double, bold: true, color: Colors.white),
            const SizedBox(height: 8),
            CustomTextField(
              key: const ValueKey('edit_change_amount_field'),
              controller: _changeAmountController,
              label: state.tr('orderChangePriceLabel'),
              hint: 'e.g. 150 or -100',
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              prefixIcon: PhosphorIconsRegular.money,
              onChanged: (_) => setState(() => _changeAmountEdited = true),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${state.tr('orderNewTotal')}: ${CurrencyFormatter.format(current)} → ',
                    style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  CurrencyFormatter.format(newTotal),
                  key: const ValueKey('edit_change_new_total'),
                  style: const TextStyle(fontSize: 15, color: AppColors.liquidCyanNeon, fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _handleSave(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final state = AppStateProvider.read(context);
    final isCarpet = widget.booking.isCarpet;
    final parsedPrice = double.tryParse(_priceController.text.trim());
    final phoneText = _phoneController.text.trim();
    final cleanPhone = (phoneText.isEmpty || phoneText == '+251 9' || phoneText == '+251') ? '' : phoneText;
    final areaVal = double.tryParse(_areaController.text.trim());

    // Paid cars from a closed shift: only the admin, with a reason (saved to the audit log).
    String? adminReason;
    if (state.isBookingInClosedShift(widget.booking)) {
      if (state.currentRole != UserRole.admin) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.tr('closedShiftEditLocked')), backgroundColor: Colors.redAccent),
        );
        setState(() => _isSaving = false);
        return;
      }
      adminReason = await _askReason(context, state.tr('editReasonRequired'));
      if (adminReason == null || adminReason.trim().isEmpty) {
        if (context.mounted) setState(() => _isSaving = false);
        return;
      }
    }
    if (!context.mounted) return;

    try {
      // Order changed during the wash: apply the service change and its agreed price first.
      var orderChanged = false;
      if (_changeOrderMode) {
        final quote = state.quoteOrderChange(widget.booking, package: _package, services: _checkedServices);
        if (quote.hasChange) {
          final change = double.tryParse(_changeAmountController.text.trim()) ?? quote.standardDelta;
          await state.changeOrderDuringWash(
            bookingId: widget.booking.id,
            package: _package,
            services: Set<String>.from(_checkedServices),
            changeAmount: change,
          );
          orderChanged = true;
        }
      }
      await state.updateBookingDetails(
        bookingId: widget.booking.id,
        licensePlate: _plateController.text.trim().toUpperCase(),
        customerName: _nameController.text.trim(),
        customerPhone: cleanPhone,
        carType: isCarpet ? CarType.automobile : (_changeOrderMode ? widget.booking.carType : _carType),
        package: (_changeOrderMode || orderChanged) ? null : _package,
        customTotalPrice: (_changeOrderMode || orderChanged) ? null : parsedPrice,
        carpetType: isCarpet ? _carpetType : null,
        carpetAreaSqMeters: areaVal,
        carpetDimensions: _dimensionsController.text.trim().isNotEmpty ? _dimensionsController.text.trim() : null,
        notes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
        adminReason: adminReason,
      );
      // Washers changed (before payment): save the new assignment.
      final before = widget.booking.assignedWasherIdList.toSet();
      if (!widget.booking.payment.isPaid && _washerIds.isNotEmpty &&
          (before.length != _washerIds.length || !before.containsAll(_washerIds))) {
        await state.updateAssignedWashers(widget.booking.id, _washerIds.toList());
      }

      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.tr('bookingUpdatedToast')),
            backgroundColor: AppColors.cashGreen,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStateProvider.read(context).tr('bookingUpdateError')}: ${e is StateError ? e.message : e}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (context.mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<String?> _askReason(BuildContext context, String title) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: const TextStyle(fontSize: 15)),
        content: TextField(controller: controller, autofocus: true, maxLines: 3),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStateProvider.read(context).tr('cancel'))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
