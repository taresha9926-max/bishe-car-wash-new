import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/auto_care_assets.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/language_switcher_action.dart';
import '../../../admin/domain/models/staff_member.dart';
import '../../../booking_service/domain/models/bay_station.dart';
import '../../../booking_service/domain/models/car_type.dart';
import '../../../booking_service/domain/models/car_wash_service_item.dart';
import '../../../booking_service/domain/models/payment_info.dart';
import '../../../booking_service/domain/models/service_type.dart';
import '../../../booking_service/domain/models/wash_package.dart';
import '../../../booking_service/domain/models/wash_booking.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/customer/presentation/widgets/car_type_selector.dart';
import '../widgets/loyalty_badge_card.dart';
import '../widgets/staff_intake_helpers.dart';
import 'phone_booking_dialog.dart';

class WalkInRegistrationScreen extends StatefulWidget {
  final BayType? preselectedBay;
  final bool? initialCarpetMode;
  /// An online booking whose car has arrived: the screen opens filled in from it (name,
  /// phone, plate, car type, services, booked price) so the desk can agree the price,
  /// pick the bay and washers; saving approves the arrival of that same booking.
  final WashBooking? arrivingBooking;

  const WalkInRegistrationScreen({
    super.key,
    this.preselectedBay,
    this.initialCarpetMode,
    this.arrivingBooking,
  });

  @override
  State<WalkInRegistrationScreen> createState() => _WalkInRegistrationScreenState();
}

class _WalkInRegistrationScreenState extends State<WalkInRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _plateController = TextEditingController();
  final _phoneController = TextEditingController(text: '+251 9');
  final _refCodeController = TextEditingController();

  // Carpet Cleaning Controllers
  final _lengthController = TextEditingController(text: '3.0');
  final _widthController = TextEditingController(text: '2.0');
  bool _isCarpetMode = false;
  String _carpetType = 'type_a'; // 'type_a' or 'type_b'
  ServiceType _carpetDeliveryMethod = ServiceType.walkInStation;

  CarType _carType = CarType.automobile;
  late BayType _bayType;
  WashPackage? _package;

  // Custom Detail Services Checklist & Negotiated Pricing
  bool _useCustomChecklist = true;
  final Set<String> _selectedServiceIds = {'srv_body_wash', 'srv_tire_clean'};
  final _negotiatedPriceController = TextEditingController();
  List<StaffMember> _selectedWashers = [];

  bool _isSubmitting = false;

  bool get _isArrival => widget.arrivingBooking != null;
  bool _arrivalFilled = false;

  @override
  void initState() {
    super.initState();
    _bayType = widget.preselectedBay ?? BayType.bay1;
    if (widget.initialCarpetMode == true) {
      _isCarpetMode = true;
      _plateController.text = 'CPT-${(DateTime.now().millisecondsSinceEpoch % 10000)}';
    }
    final b = widget.arrivingBooking;
    if (b != null) {
      _nameController.text = b.customerName;
      _plateController.text = b.licensePlate;
      if (b.customerPhone.trim().isNotEmpty) _phoneController.text = b.customerPhone;
      _carType = b.carType;
      _bayType = b.assignedBay ?? _bayType;
      _carpetDeliveryMethod = b.serviceType;
      // The price the customer booked online; the desk may agree another one.
      _negotiatedPriceController.text = b.totalPrice.toStringAsFixed(0);
    }
  }

  /// Services and washers need the app state: filled once, on first build.
  void _fillArrivalFromState(dynamic state) {
    final b = widget.arrivingBooking;
    if (b == null || _arrivalFilled) return;
    _arrivalFilled = true;
    final names = b.selectedServices ?? const <String>[];
    final items = (state.activeServiceItems as List).cast<CarWashServiceItem>();
    final ids = items.where((i) => names.contains(i.name)).map((i) => i.id).toSet();
    if (ids.isNotEmpty) {
      _useCustomChecklist = true;
      _selectedServiceIds
        ..clear()
        ..addAll(ids);
    } else {
      _useCustomChecklist = false;
      final packages = (state.packages as List).cast<WashPackage>();
      _package = packages.where((p) => p.id == b.package.id).firstOrNull ?? b.package;
    }
    final washerIds = b.assignedWasherIds ?? (b.assignedWasherId != null ? [b.assignedWasherId!] : const <String>[]);
    _selectedWashers = (state.availableWashers as List).cast<StaffMember>().where((w) => washerIds.contains(w.id)).toList();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _plateController.dispose();
    _phoneController.dispose();
    _refCodeController.dispose();
    _lengthController.dispose();
    _widthController.dispose();
    _negotiatedPriceController.dispose();
    super.dispose();
  }

  double _calculateSuggestedServicesTotal(dynamic state) {
    double total = 0.0;
    for (final item in state.activeServiceItems) {
      if (_selectedServiceIds.contains(item.id)) {
        total += item.getPriceFor(_carType);
      }
    }
    return total;
  }

  double get _carpetArea {
    final l = double.tryParse(_lengthController.text.trim()) ?? 0.0;
    final w = double.tryParse(_widthController.text.trim()) ?? 0.0;
    return (l * w);
  }

  double _calculateCarpetPrice(double ratePerSqM, {double addonFee = 0.0}) {
    return (_carpetArea * ratePerSqM) + addonFee;
  }

  double _baseCarWashSuggested(dynamic state) {
    return _useCustomChecklist
        ? _calculateSuggestedServicesTotal(state)
        : (_package?.getPriceFor(_carType) ?? 0.0);
  }

  void _syncNegotiatedPriceController(dynamic state) {
    final base = _baseCarWashSuggested(state);
    final deliveryAddon = state.getDeliveryAddonFee(_carpetDeliveryMethod, isCarpet: false) as double;
    _negotiatedPriceController.text = (base + deliveryAddon).toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    _fillArrivalFromState(state);
    final packages = state.packages;

    if (_package == null && packages.isNotEmpty) {
      _package = packages.first;
    }

    final baseWashSuggested = _baseCarWashSuggested(state);
    final carDeliveryFee = state.getDeliveryAddonFee(_carpetDeliveryMethod, isCarpet: false);
    final carpetDeliveryFee = state.getDeliveryAddonFee(_carpetDeliveryMethod, isCarpet: true);
    final suggestedServicesTotal = baseWashSuggested + carDeliveryFee;
    final enteredNegotiated = double.tryParse(_negotiatedPriceController.text.trim());
    final effectiveWashPrice = enteredNegotiated ?? suggestedServicesTotal;
    final price = effectiveWashPrice;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isCarpetMode
              ? state.tr('carpetIntakeRegister')
              : state.tr('newWalkIn'),
          key: const ValueKey('walk_in_title'),
        ),
        actions: const [
          LanguageSwitcherAction(isDark: false),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gate Banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primaryDark,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(PhosphorIconsRegular.door, color: Colors.white, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.tr('appName'),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5),
                          ),
                          Text(
                            state.tr('tagline'),
                            style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (_isArrival) _arrivalBanner(state),
              // Relocated Phone Booking Entry inside New Vehicle / Carpet Booking
              if (!_isArrival)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final created = await PhoneBookingDialog.show(
                      context,
                      initialCarpetMode: _isCarpetMode,
                    );
                    if (created == true && context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                  icon: Icon(
                    PhosphorIconsRegular.phoneCall,
                    size: 18,
                    color: _isCarpetMode ? const Color(0xFFA78BFA) : AppColors.liquidCyanNeon,
                  ),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      state.tr('registerPhoneBooking'),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: _isCarpetMode ? const Color(0xFFC4B5FD) : AppColors.liquidCyanNeon,
                      ),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFF111827),
                    side: BorderSide(
                      color: (_isCarpetMode ? const Color(0xFF8B5CF6) : AppColors.liquidCyanNeon)
                          .withValues(alpha: 0.45),
                      width: 1.2,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 1. Customer Name & Phone
              Text(
                state.tr('customerRole'),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: _nameController,
                label: state.tr('fullNameOrCarType'),
                hint: 'e.g. Abebe Kebede / Toyota V8',
                prefixIcon: PhosphorIconsRegular.user,
                validator: (val) => val == null || val.trim().isEmpty ? state.tr('enterNameOrCarType') : null,
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 12),
              CustomTextField(
                controller: _plateController,
                label: _isCarpetMode ? state.tr('carpetTrackingTag') : state.tr('licensePlate'),
                hint: _isCarpetMode ? 'e.g. CPT-8941' : 'e.g. ET-3-B98124 or 3-B98124',
                prefixIcon: _isCarpetMode ? PhosphorIconsRegular.hash : PhosphorIconsRegular.identificationBadge,
                validator: (val) => val == null || val.trim().isEmpty ? (_isCarpetMode ? 'Enter tracking code' : state.tr('enterPlate')) : null,
              ),
              const SizedBox(height: 18),

              if (!_isCarpetMode) ...[
                // 2. Select Car Type
                CarTypeSelector(
                  selectedType: _carType,
                  onSelected: (type) {
                    setState(() {
                      _carType = type;
                      _syncNegotiatedPriceController(state);
                    });
                  },
                ),
                const SizedBox(height: 16),

                // 2b. Car Wash Delivery Mode (At Station / VIP Driver / At Home)
                if (!_isArrival)
                StaffDeliveryModeSelector(
                  state: state,
                  selectedMode: _carpetDeliveryMethod,
                  isCarpet: false,
                  onChanged: (mode) {
                    setState(() {
                      _carpetDeliveryMethod = mode;
                      _syncNegotiatedPriceController(state);
                    });
                  },
                ),
                const SizedBox(height: 18),

                // 3. Service Selection Mode & Checklist
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        state.tr('servicePackages'),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _useCustomChecklist = true;
                            _syncNegotiatedPriceController(state);
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: _useCustomChecklist ? AppColors.primary : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _useCustomChecklist ? AppColors.primary : AppColors.cardBorder,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(PhosphorIconsRegular.listChecks, size: 16, color: _useCustomChecklist ? Colors.white : AppColors.textSecondary),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  state.tr('customDetailingTab'),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: _useCustomChecklist ? Colors.white : AppColors.textSecondary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _useCustomChecklist = false;
                            if (_package == null && packages.isNotEmpty) {
                              _package = packages.first;
                            }
                            _syncNegotiatedPriceController(state);
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: !_useCustomChecklist ? AppColors.primary : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: !_useCustomChecklist ? AppColors.primary : AppColors.cardBorder,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(PhosphorIconsRegular.package, size: 16, color: !_useCustomChecklist ? Colors.white : AppColors.textSecondary),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  state.tr('presetPackagesTab'),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: !_useCustomChecklist ? Colors.white : AppColors.textSecondary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (_useCustomChecklist) ...[
                  ...state.activeServiceItems.map((item) {
                    final isChecked = _selectedServiceIds.contains(item.id);
                    final itemPrice = item.getPriceFor(_carType);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(
                        color: isChecked ? AppColors.primary.withValues(alpha: 0.18) : const Color(0xFF111827),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isChecked ? AppColors.liquidCyanNeon : AppColors.cardBorder,
                          width: isChecked ? 1.5 : 1,
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        clipBehavior: Clip.antiAlias,
                        child: CheckboxListTile(
                          value: isChecked,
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
                                      fontWeight: isChecked ? FontWeight.w800 : FontWeight.w600,
                                      color: isChecked ? AppColors.liquidCyanNeon : Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.localizedCategory(state.currentLang),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: isChecked ? AppColors.primary : AppColors.textMuted,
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
                                CurrencyFormatter.format(itemPrice),
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                        subtitle: item.description != null && item.description!.isNotEmpty
                            ? Text(
                                item.description!,
                                style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                              )
                            : null,
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedServiceIds.add(item.id);
                            } else {
                              _selectedServiceIds.remove(item.id);
                            }
                            _syncNegotiatedPriceController(state);
                          });
                        },
                      ),
                    ),
                  );
                  }),
                ] else ...[
                  ...packages.map((pkg) {
                    final isSelected = pkg.id == _package?.id;
                    final pkgPrice = pkg.getPriceFor(_carType);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _package = pkg;
                          _syncNegotiatedPriceController(state);
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary.withValues(alpha: 0.18) : const Color(0xFF111827),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? AppColors.liquidCyanNeon : AppColors.cardBorder,
                            width: isSelected ? 1.8 : 1,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Radio<String>(
                              value: pkg.id,
                              groupValue: _package?.id,
                              activeColor: AppColors.liquidCyanNeon,
                              onChanged: (_) {
                                setState(() {
                                  _package = pkg;
                                  _syncNegotiatedPriceController(state);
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
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pkg.localizedName(state.currentLang),
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected ? AppColors.liquidCyanNeon : Colors.white,
                                    ),
                                  ),
                                  Text(
                                    '${pkg.durationMinutes} mins • ${pkg.localizedDescription(state.currentLang)}',
                                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                  ),
                                  if (isSelected && pkg.features.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    ...pkg.localizedFeatures(state.currentLang).map((f) => Padding(
                                      padding: const EdgeInsets.only(bottom: 2),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Icon(PhosphorIconsRegular.checkCircle, size: 12, color: AppColors.primary),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              f,
                                              style: const TextStyle(fontSize: 10.5, color: AppColors.textPrimary, fontWeight: FontWeight.w600),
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
                ],
                const SizedBox(height: 12),
                StaffNegotiatedPriceCard(
                  state: state,
                  controller: _negotiatedPriceController,
                  baseSuggestedPrice: baseWashSuggested,
                  deliveryAddonFee: carDeliveryFee,
                  onUseSuggested: () => setState(() => _syncNegotiatedPriceController(state)),
                  onChanged: () => setState(() {}),
                ),
                // Loyalty: the car's level and this wash's discount, as soon as the plate is typed.
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _plateController,
                  builder: (_, plate, __) => LoyaltyBadgeCard(
                    state: state,
                    plate: plate.text,
                    basePrice: price,
                  ),
                ),
              ] else ...[
                // Carpet Specific Configuration
                Text(
                  state.tr('carpetCleaningOptions'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _carpetType = 'type_a'),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _carpetType == 'type_a' ? const Color(0xFF6366F1).withValues(alpha: 0.20) : const Color(0xFF111827),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _carpetType == 'type_a' ? const Color(0xFF818CF8) : AppColors.cardBorder,
                              width: _carpetType == 'type_a' ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  AutoCareAssets.buildPhotoThumbnail(
                                    imageUrl: AutoCareAssets.carpetTypeAUrl,
                                    width: 38,
                                    height: 38,
                                    borderRadius: 8,
                                    fallbackIcon: PhosphorIconsRegular.broom,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      state.tr('carpetTypeA'),
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: _carpetType == 'type_a' ? const Color(0xFF818CF8) : Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${state.getCarpetPricePerSqM("type_a", _carpetDeliveryMethod).toStringAsFixed(0)} ETB / m²',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFFA5B4FC)),
                              ),
                              Text(state.tr('carpetTypeADesc'), style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _carpetType = 'type_b'),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _carpetType == 'type_b' ? const Color(0xFFDC2626).withValues(alpha: 0.20) : const Color(0xFF111827),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _carpetType == 'type_b' ? const Color(0xFFF87171) : AppColors.cardBorder,
                              width: _carpetType == 'type_b' ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  AutoCareAssets.buildPhotoThumbnail(
                                    imageUrl: AutoCareAssets.carpetTypeBUrl,
                                    width: 38,
                                    height: 38,
                                    borderRadius: 8,
                                    fallbackIcon: PhosphorIconsRegular.sparkle,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      state.tr('carpetTypeB'),
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: _carpetType == 'type_b' ? const Color(0xFFF87171) : Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${state.getCarpetPricePerSqM("type_b", _carpetDeliveryMethod).toStringAsFixed(0)} ETB / m²',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFFFCA5A5)),
                              ),
                              Text(state.tr('carpetTypeBDesc'), style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Dimension inputs
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.cardBorder, width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.45),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.tr('carpetDimensionsTitle'),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _lengthController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(
                                labelText: '${state.tr("carpetLength")} (m)',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                isDense: true,
                              ),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text('×', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _widthController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(
                                labelText: '${state.tr("carpetWidth")} (m)',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                isDense: true,
                              ),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6366F1).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${state.tr("carpetTotalArea")}: ${_carpetArea.toStringAsFixed(1)} m²',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFA5B4FC)),
                            ),
                            Text(
                              'ETB ${(_calculateCarpetPrice(_carpetType == "type_b" ? state.carpetTypeBPricePerSqM : state.carpetTypeAPricePerSqM, addonFee: carpetDeliveryFee)).toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Delivery Provision Method (with automatic once-per-order add-on fee)
                StaffDeliveryModeSelector(
                  state: state,
                  selectedMode: _carpetDeliveryMethod,
                  isCarpet: true,
                  onChanged: (mode) => setState(() => _carpetDeliveryMethod = mode),
                ),
              ],
              const SizedBox(height: 18),

              // 4. Station Bay / Van Assignment (Only for vehicles, zero cross-contamination)
              if (!_isCarpetMode) ...[
                Text(
                  state.tr('assignVehicle'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                Row(
                  children: BayType.values.map((bay) {
                    final isSelected = bay == _bayType;
                    final bayData = state.bays.firstWhere(
                      (b) => b.type == bay,
                      orElse: () => StationBay(type: bay),
                    );

                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _bayType = bay),
                        child: Container(
                          margin: EdgeInsets.only(right: bay != BayType.values.last ? 8 : 0),
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? bay.color.withValues(alpha: 0.20) : const Color(0xFF111827),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? bay.color : AppColors.cardBorder,
                              width: isSelected ? 2 : 1,
                            ),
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
                                bayData.isVacant ? state.tr('availableNow') : state.tr('busyWashing'),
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
                ),
                const SizedBox(height: 18),
              ],

              // Assign Washer During Booking (Customer tips go 100% to assigned washer)
              StaffWasherPickerCard(
                state: state,
                washers: state.availableWashers,
                selectedWasherIds: _selectedWashers.map((w) => w.id).toSet(),
                onChanged: (washers) => setState(() => _selectedWashers = washers),
              ),
              const SizedBox(height: 16),

              // Submit Action
              CustomButton(
                key: const ValueKey('walk_in_submit'),
                text: '${_isArrival ? state.tr('approveAndArrivedAction') : 'Book Now'} • ${CurrencyFormatter.format(_isCarpetMode ? _calculateCarpetPrice(_carpetType == "type_b" ? state.carpetTypeBPricePerSqM : state.carpetTypeAPricePerSqM, addonFee: carpetDeliveryFee) : price)}',
                icon: PhosphorIconsRegular.bookmarkSimple,
                isLoading: _isSubmitting,
                onPressed: () => _isArrival ? _handleArrival(context) : _handleSubmitWalkIn(context),
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  Widget _arrivalBanner(dynamic state) {
    final b = widget.arrivingBooking!;
    return Container(
      key: const ValueKey('arrival_banner'),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1B4B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF818CF8)),
      ),
      child: Row(
        children: [
          const Icon(PhosphorIconsRegular.userCheck, color: Color(0xFFA5B4FC), size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${state.tr('arrivalOnlineBooking')} • ${b.licensePlate}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                Text('${state.tr('arrivalBookedPrice')}: ${CurrencyFormatter.format(b.totalPrice)}',
                    style: const TextStyle(color: Color(0xFFC7D2FE), fontSize: 12, fontWeight: FontWeight.w700)),
                Text(state.tr('arrivalHint') as String, style: const TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Saves the details agreed at the station on the online booking and approves its arrival.
  Future<void> _handleArrival(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;
    final state = AppStateProvider.read(context);
    final b = widget.arrivingBooking!;
    if (_useCustomChecklist && _selectedServiceIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.orange.shade800, content: Text(state.tr('selectAtLeastOneService'))),
      );
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      final presetTotal = _baseCarWashSuggested(state) +
          (state.getDeliveryAddonFee(_carpetDeliveryMethod, isCarpet: false));
      final price = double.tryParse(_negotiatedPriceController.text.trim()) ?? presetTotal;
      final services = _useCustomChecklist
          ? (state.activeServiceItems as List)
              .cast<CarWashServiceItem>()
              .where((s) => _selectedServiceIds.contains(s.id))
              .map((s) => s.name)
              .toList()
          : null;
      final phoneText = _phoneController.text.trim();
      final cleanPhone = (phoneText.isEmpty || phoneText == '+251 9' || phoneText == '+251') ? '' : phoneText;
      await state.approveArrivalWithDetails(
        bookingId: b.id,
        customerName: _nameController.text.trim(),
        customerPhone: cleanPhone,
        licensePlate: _plateController.text.trim().toUpperCase(),
        carType: _carType,
        package: _package ?? b.package,
        selectedServices: services,
        standardPrice: presetTotal,
        price: price,
        bay: _bayType,
        washers: _selectedWashers,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.statusCompleted,
            content: Text(state.tr('gateEntryRegistered')
                .replaceAll('{plate}', _plateController.text.trim().toUpperCase())
                .replaceAll('{bay}', state.tr(_bayType.name))),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (context.mounted) {
        final msg = e is StateError ? e.message : '${state.tr('bookingFailedPrefix')}: $e';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: Colors.redAccent, duration: const Duration(seconds: 8), content: Text(msg)),
        );
      }
    } finally {
      if (context.mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _handleSubmitWalkIn(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;
    final state = AppStateProvider.read(context);
    if (!_isCarpetMode && _package == null && state.packages.isEmpty) return;

    setState(() => _isSubmitting = true);

    try {
      final effectivePackage = _package ?? (state.packages.isNotEmpty ? state.packages.first : null);
      if (effectivePackage == null) return;
      final carpetAddon = state.getDeliveryAddonFee(_carpetDeliveryMethod, isCarpet: true);
      final calculatedCarpetPrice = _calculateCarpetPrice(
        _carpetType == 'type_b' ? state.carpetTypeBPricePerSqM : state.carpetTypeAPricePerSqM,
        addonFee: carpetAddon,
      );

      if (!_isCarpetMode && _useCustomChecklist && _selectedServiceIds.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.orange.shade800,
            content: Text(state.tr('selectAtLeastOneService')),
          ),
        );
        return;
      }

      final baseSuggested = _baseCarWashSuggested(state);
      final carAddon = state.getDeliveryAddonFee(_carpetDeliveryMethod, isCarpet: false);
      final suggestedServicesTotal = baseSuggested + carAddon;
      final negotiatedPrice = double.tryParse(_negotiatedPriceController.text.trim()) ?? suggestedServicesTotal;
      final selectedServiceNames = _useCustomChecklist
          ? state.activeServiceItems
              .where((s) => _selectedServiceIds.contains(s.id))
              .map((s) => s.name)
              .toList()
          : null;

      final phoneText = _phoneController.text.trim();
      final cleanPhone = (phoneText.isEmpty || phoneText == '+251 9' || phoneText == '+251') ? '' : phoneText;

      final booking = await state.registerWalkIn(
        customerName: _nameController.text.trim(),
        licensePlate: _plateController.text.trim().toUpperCase(),
        customerPhone: cleanPhone,
        carType: _isCarpetMode ? CarType.automobile : _carType,
        package: effectivePackage,
        assignedBay: _isCarpetMode ? null : _bayType,
        assignedWasherId: _selectedWashers.isEmpty ? null : _selectedWashers.first.id,
        assignedWasherName: _selectedWashers.isEmpty ? null : _selectedWashers.map((w) => w.name).join(', '),
        assignedWasherIds: _selectedWashers.isEmpty ? null : _selectedWashers.map((w) => w.id).toList(),
        paymentMethod: PaymentMethod.cash,
        markPaid: false,
        transactionRef: null,
        isCarpet: _isCarpetMode,
        carpetType: _isCarpetMode ? _carpetType : null,
        carpetAreaSqMeters: _isCarpetMode ? _carpetArea : null,
        carpetDimensions: _isCarpetMode ? '${_lengthController.text.trim()}m x ${_widthController.text.trim()}m' : null,
        customTotalPrice: _isCarpetMode ? calculatedCarpetPrice : negotiatedPrice,
        standardPrice: _isCarpetMode ? calculatedCarpetPrice : suggestedServicesTotal,
        selectedServices: selectedServiceNames,
        serviceType: _carpetDeliveryMethod,
      );

      if (_isCarpetMode) {
        await state.sendCarpetRegistrationSms(booking);
      }

      if (context.mounted) {
        final label = _isCarpetMode
            ? state.tr('carpetOrderRegistered').replaceAll('{tag}', booking.licensePlate)
            : state.tr('gateEntryRegistered')
                .replaceAll('{plate}', booking.licensePlate)
                .replaceAll('{bay}', state.tr(_bayType.name));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.statusCompleted,
            content: Text(label),
            action: _isCarpetMode
                ? SnackBarAction(
                    label: state.tr('copySms'),
                    textColor: Colors.amberAccent,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: state.getCarpetRegistrationSmsText(booking)));
                    },
                  )
                : null,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        // A refused booking is reported clearly (trilingual), never silently kept.
        final msg = (e is StateError && e.message == 'bookingNotSavedServer')
            ? state.tr('bookingNotSavedServer')
            : '${state.tr('bookingFailedPrefix')}: $e';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: Colors.redAccent, duration: const Duration(seconds: 8), content: Text(msg)),
        );
      }
    } finally {
      if (context.mounted) setState(() => _isSubmitting = false);
    }
  }
}
