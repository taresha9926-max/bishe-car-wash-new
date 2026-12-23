import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/language_switcher_action.dart';
import '../../../admin/domain/models/credit_customer.dart';
import '../../../admin/domain/models/staff_member.dart';
import '../../../booking_service/domain/models/bay_station.dart';
import '../../../booking_service/domain/models/car_type.dart';
import '../../../booking_service/domain/models/car_wash_service_item.dart';
import '../../../booking_service/domain/models/wash_package.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/customer/presentation/widgets/car_type_selector.dart';
import '../widgets/staff_intake_helpers.dart';
import '../widgets/service_choice_widgets.dart';

/// "New credit car" (Cashier and Manager alike): an institution's car is booked with the
/// institution's own credit price, which the desk can not change. The car then goes
/// through the normal queue; at the end it is settled on account with a signed coupon.
class CreditWashRegistrationScreen extends StatefulWidget {
  const CreditWashRegistrationScreen({super.key});

  @override
  State<CreditWashRegistrationScreen> createState() => _CreditWashRegistrationScreenState();
}

class _CreditWashRegistrationScreenState extends State<CreditWashRegistrationScreen> {
  final _plateController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _customerId;
  String? _pickedPlate;
  CarType _carType = CarType.automobile;
  BayType _bay = BayType.bay1;
  final Set<String> _serviceIds = {};
  /// Preset package instead of single services (null: single services).
  String? _packageId;
  bool _usePackage = false;
  List<StaffMember> _washers = [];
  bool _saving = false;

  @override
  void dispose() {
    _plateController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final customers = state.activeCreditCustomers;
    final c = customers.where((x) => x.id == _customerId).firstOrNull;
    final services = c == null ? const <CarWashServiceItem>[] : state.creditServicesFor(c, _carType);
    _serviceIds.removeWhere((id) => !services.any((s) => s.id == id));
    final pkgs = c == null ? const <WashPackage>[] : state.creditPackagesFor(c, _carType);
    if (_packageId != null && !pkgs.any((p) => p.id == _packageId)) _packageId = null;
    final total = c == null
        ? null
        : (_usePackage
            ? (_packageId == null ? null : c.priceFor(CreditCustomer.packageKey(_packageId!), _carType))
            : c.totalFor(_serviceIds, _carType));
    final plate = (c != null && c.plates.isNotEmpty) ? (_pickedPlate ?? '') : _plateController.text.trim();

    return Scaffold(
      appBar: AppBar(
        title: Text(state.tr('creditNewCar'), key: const ValueKey('credit_new_title')),
        actions: const [LanguageSwitcherAction(isDark: false)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle(state.tr('creditInstitution')),
            if (customers.isEmpty)
              Text(state.tr('creditNoInstitutions'), style: const TextStyle(color: AppColors.textSecondary))
            else
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final x in customers)
                    ChoiceChip(
                      key: ValueKey('credit_inst_${x.id}'),
                      avatar: const Icon(PhosphorIconsRegular.buildings, size: 15),
                      label: Text(x.name),
                      selected: _customerId == x.id,
                      onSelected: _saving
                          ? null
                          : (_) => setState(() {
                                _customerId = x.id;
                                _pickedPlate = null;
                                _packageId = null;
                                _preselect(x);
                              }),
                    ),
                ],
              ),
            if (c != null) ...[
              const SizedBox(height: 16),
              _sectionTitle(state.tr('licensePlate')),
              if (c.plates.isNotEmpty)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final p in c.plates)
                      ChoiceChip(
                        key: ValueKey('credit_plate_$p'),
                        label: Text(p),
                        selected: _pickedPlate == p,
                        onSelected: _saving ? null : (_) => setState(() => _pickedPlate = p),
                      ),
                  ],
                )
              else
                CustomTextField(
                  key: const ValueKey('credit_plate_field'),
                  controller: _plateController,
                  label: state.tr('licensePlate'),
                  hint: 'e.g. ET-3-B98124',
                  prefixIcon: PhosphorIconsRegular.identificationBadge,
                  onChanged: (_) => setState(() {}),
                ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _phoneController,
                label: '${state.tr('creditDriverPhone')} (${state.tr('optional')})',
                hint: '+251 91 123 4567',
                keyboardType: TextInputType.phone,
                prefixIcon: PhosphorIconsRegular.deviceMobile,
              ),
              const SizedBox(height: 16),
              _sectionTitle(state.tr('creditCarType')),
              CarTypeSelector(
                selectedType: _carType,
                onSelected: (t) => setState(() {
                  _carType = t;
                  _packageId = null;
                  _preselect(c);
                }),
              ),
              const SizedBox(height: 16),
              _sectionTitle(state.tr('servicePackages')),
              // Same as the New vehicle booking: single services or a preset package, with the
              // institution's credit price shown in place of the normal price.
              ServiceModeToggle(
                state: state,
                useChecklist: !_usePackage,
                enabled: !_saving,
                onChanged: (checklist) => setState(() {
                  _usePackage = !checklist;
                  if (_usePackage && _packageId == null && pkgs.isNotEmpty) _packageId = pkgs.first.id;
                }),
              ),
              const SizedBox(height: 12),
              if (_usePackage) ...[
                if (pkgs.isEmpty)
                  Text(state.tr('creditNoPackagesForType'), style: const TextStyle(color: AppColors.textSecondary))
                else
                  for (final p in pkgs)
                    PackageChoiceCard(
                      key: ValueKey('credit_package_${p.id}'),
                      state: state,
                      pkg: p,
                      price: c.priceFor(CreditCustomer.packageKey(p.id), _carType) ?? 0,
                      selected: _packageId == p.id,
                      onTap: _saving ? null : () => setState(() => _packageId = p.id),
                    ),
              ] else if (services.isEmpty)
                Text(state.tr('creditNoServicesForType'), style: const TextStyle(color: AppColors.textSecondary))
              else
                for (final s in services)
                  ServiceChecklistTile(
                    key: ValueKey('credit_service_${s.id}'),
                    state: state,
                    item: s,
                    price: c.priceFor(s.id, _carType) ?? 0,
                    checked: _serviceIds.contains(s.id),
                    onChanged: _saving
                        ? null
                        : (v) => setState(() => v ? _serviceIds.add(s.id) : _serviceIds.remove(s.id)),
                  ),
              const SizedBox(height: 10),
              Container(
                key: const ValueKey('credit_total_box'),
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF042F2E),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF14B8A6)),
                ),
                child: Row(
                  children: [
                    const Icon(PhosphorIconsRegular.lock, size: 16, color: Color(0xFF5EEAD4)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(state.tr('creditPriceLocked'),
                          style: const TextStyle(color: Color(0xFF99F6E4), fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                    Text(CurrencyFormatter.format(total ?? 0),
                        style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _sectionTitle(state.tr('assignVehicle')),
              // Credit cars are always washed at the station (no van, no delivery fee).
              StationBayPicker(
                state: state,
                stationOnly: true,
                selected: _bay,
                onChanged: _saving ? null : (b) => setState(() => _bay = b),
              ),
              const SizedBox(height: 18),
              StaffWasherPickerCard(
                state: state,
                washers: state.availableWashers,
                selectedWasherIds: _washers.map((w) => w.id).toSet(),
                onChanged: (w) => setState(() => _washers = w),
              ),
              const SizedBox(height: 16),
              CustomButton(
                key: const ValueKey('credit_register_submit'),
                text: '${state.tr('creditRegisterCar')} • ${CurrencyFormatter.format(total ?? 0)}',
                icon: PhosphorIconsRegular.handshake,
                backgroundColor: const Color(0xFF0F766E),
                isLoading: _saving,
                onPressed: (total == null || plate.isEmpty) ? null : () => _submit(context, c, plate),
              ),
            ],
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  /// As on the New vehicle booking: body wash and tyre cleaning ticked to start with
  /// (when the institution has a credit price for them).
  void _preselect(CreditCustomer c) {
    _serviceIds
      ..clear()
      ..addAll(const ['srv_body_wash', 'srv_tire_clean'].where((id) => c.priceFor(id, _carType) != null));
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
      );

  Future<void> _submit(BuildContext context, CreditCustomer c, String plate) async {
    final state = AppStateProvider.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      final phone = _phoneController.text.trim();
      final b = await state.registerCreditWash(
        customerId: c.id,
        licensePlate: plate,
        carType: _carType,
        serviceIds: _usePackage ? const [] : _serviceIds.toList(),
        packageId: _usePackage ? _packageId : null,
        driverPhone: phone,
        bay: _bay,
        washers: _washers,
      );
      messenger.showSnackBar(SnackBar(
        backgroundColor: AppColors.statusCompleted,
        content: Text('${state.tr('creditCarRegistered')} • ${b.licensePlate} • ${c.name}'),
      ));
      navigator.pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(
        backgroundColor: Colors.redAccent,
        content: Text(e is StateError ? e.message : '${state.tr('bookingFailedPrefix')}: $e'),
      ));
    }
  }
}
