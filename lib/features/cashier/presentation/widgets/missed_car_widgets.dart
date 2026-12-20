import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/auto_care_assets.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../admin/domain/models/missed_car_request.dart';
import '../../../booking_service/domain/models/car_type.dart';
import '../../../booking_service/domain/models/payment_info.dart';
import '../../../booking_service/domain/models/service_type.dart';
import '../../../booking_service/domain/models/wash_package.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/customer/presentation/widgets/car_type_selector.dart';
import 'staff_intake_helpers.dart';
import 'payguard_target_accounts.dart';
import 'package:bishe_car_wash/core/widgets/app_date_picker.dart';

String _two(int v) => v.toString().padLeft(2, '0');
String _when(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)} ${_two(d.hour)}:${_two(d.minute)}';

Widget _statusChip(dynamic state, MissedCarRequest r) {
  final color = r.isPending
      ? AppColors.oromiaGold
      : (r.status == MissedCarRequest.approved ? AppColors.statusReady : AppColors.statusCancelled);
  final label = r.isPending
      ? state.tr('missedCarPending')
      : (r.status == MissedCarRequest.approved ? state.tr('missedCarStatusApproved') : state.tr('missedCarStatusRejected'));
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withOpacity(0.14),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: color.withOpacity(0.6)),
    ),
    child: Text(label as String, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: color)),
  );
}

/// What was done: carpet type and size, the ticked services, or the preset package.
String _serviceSummary(dynamic state, MissedCarRequest r) {
  if (r.isCarpet) {
    final type = r.carpetType == null ? '' : state.tr(r.carpetType == 'type_b' ? 'carpetTypeB' : 'carpetTypeA') as String;
    final size = r.carpetDimensions ?? (r.carpetAreaSqMeters == null ? '' : '${r.carpetAreaSqMeters!.toStringAsFixed(1)} m²');
    return [type, size].where((x) => x.isNotEmpty).join(' ');
  }
  final services = r.selectedServices;
  if (services != null && services.isNotEmpty) return services.join(', ');
  return r.packageName;
}

Widget _requestTile(dynamic state, MissedCarRequest r, {List<Widget> actions = const []}) {
  final names = state.washerNamesFor(r.washerIds) as String;
  final received = r.receivedBy == MissedCarRequest.toAdminBank
      ? state.tr('receivedAdminBank')
      : (r.receivedBy == MissedCarRequest.toManager ? state.tr('receivedManager') : state.tr('receivedCashier'));
  return Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFF1E293B),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.cardBorder),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${r.plate}${r.isCarpet ? ' (${state.tr('missedCarIsCarpet')})' : ''} • ${CurrencyFormatter.format(r.price)}'
                '${r.tip > 0 ? ' + tip ${CurrencyFormatter.format(r.tip)}' : ''}',
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
            ),
            _statusChip(state, r),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '${state.tr('missedCarWashedAt')}: ${_when(r.washedAt)} • ${_serviceSummary(state, r)} • ${r.paymentMethod} → $received'
          '${r.transactionRef == null ? '' : ' • ${r.transactionRef}'}',
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        Text(
          '${state.tr('missedCarWashers')}: ${names.isEmpty ? '—' : names}',
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        Text(
          '${r.requestedBy} (${r.requestedRole}): ${r.reason}',
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
        ),
        if (r.decidedBy != null)
          Text(
            '${r.decidedBy}${r.decidedAt == null ? '' : ' • ${_when(r.decidedAt!)}'}'
            '${(r.decisionNote ?? '').isEmpty ? '' : ' — ${r.decisionNote}'}',
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 6, children: actions),
        ],
      ],
    ),
  );
}

/// Form to record a car or carpet that was washed and paid but never registered.
/// Mirrors the booking screen: car type, delivery mode, custom detailing services or
/// preset packages with their prices, and for carpets the type, size and price.
/// Desks: today only, sent to the Admin for approval. Admin: any date, approved at once.
class MissedCarDialog extends StatefulWidget {
  const MissedCarDialog({super.key});

  static Future<void> show(BuildContext context) {
    final state = AppStateProvider.read(context);
    return showDialog(
      context: context,
      builder: (_) => AppStateProvider(notifier: state, child: const MissedCarDialog()),
    );
  }

  @override
  State<MissedCarDialog> createState() => _MissedCarDialogState();
}

class _MissedCarDialogState extends State<MissedCarDialog> {
  final _plate = TextEditingController();
  final _price = TextEditingController(); // car: price paid (negotiated total)
  final _tip = TextEditingController();
  final _ref = TextEditingController();
  final _reason = TextEditingController();
  final _length = TextEditingController(text: '3.0');
  final _width = TextEditingController(text: '2.0');

  bool _isCarpet = false;
  CarType _carType = CarType.automobile;
  ServiceType _deliveryMode = ServiceType.walkInStation;
  bool _useCustomChecklist = true;
  final Set<String> _selectedServiceIds = {'srv_body_wash', 'srv_tire_clean'};
  WashPackage? _package;
  String _carpetType = 'type_a';

  PaymentMethod _method = PaymentMethod.cash;
  String? _paidToPhone;
  String? _receivedBy;
  DateTime _washedAt = DateTime.now();
  Set<String> _washerIds = {};
  bool _saving = false;
  bool _priceInitialised = false;
  String? _error;

  @override
  void dispose() {
    _plate.dispose();
    _price.dispose();
    _tip.dispose();
    _ref.dispose();
    _reason.dispose();
    _length.dispose();
    _width.dispose();
    super.dispose();
  }

  // ---- pricing, same rules as the booking screen ----
  double _servicesTotal(dynamic state) {
    double total = 0.0;
    for (final item in state.activeServiceItems) {
      if (_selectedServiceIds.contains(item.id)) total += item.getPriceFor(_carType) as double;
    }
    return total;
  }

  double _baseCarSuggested(dynamic state) =>
      _useCustomChecklist ? _servicesTotal(state) : (_package?.getPriceFor(_carType) ?? 0.0);

  void _syncCarPrice(dynamic state) {
    final addon = state.getDeliveryAddonFee(_deliveryMode, isCarpet: false) as double;
    _price.text = (_baseCarSuggested(state) + addon).toStringAsFixed(0);
  }

  double get _carpetArea =>
      (double.tryParse(_length.text.trim()) ?? 0.0) * (double.tryParse(_width.text.trim()) ?? 0.0);

  double _carpetPrice(dynamic state) {
    final rate = (_carpetType == 'type_b' ? state.carpetTypeBPricePerSqM : state.carpetTypeAPricePerSqM) as double;
    final addon = state.getDeliveryAddonFee(_deliveryMode, isCarpet: true) as double;
    return _carpetArea * rate + addon;
  }

  /// Any past date and time (desks and Admin alike); never in the future.
  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final picked = await AppDatePicker.pickDate(
      context,
      initialDate: DateTime(_washedAt.year, _washedAt.month, _washedAt.day),
      firstDate: DateTime(now.year - 2),
      lastDate: now,
    );
    if (picked == null) return;
    final day = picked;
    if (!mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_washedAt));
    if (time == null) return;
    var chosen = DateTime(day.year, day.month, day.day, time.hour, time.minute);
    if (chosen.isAfter(now)) chosen = now;
    setState(() => _washedAt = chosen);
  }

  Future<void> _submit(dynamic state, bool isAdmin) async {
    final packages = (state.packages as List).cast<WashPackage>();
    final package = _package ?? (packages.isEmpty ? null : packages.first);
    final double? price = _isCarpet ? _carpetPrice(state) : double.tryParse(_price.text.trim());
    if (_plate.text.trim().isEmpty || price == null || price <= 0 || _reason.text.trim().isEmpty || package == null) {
      setState(() => _error = state.tr('missedCarFillAll') as String);
      return;
    }
    if (!_isCarpet && _useCustomChecklist && _selectedServiceIds.isEmpty) {
      setState(() => _error = state.tr('selectAtLeastOneService') as String);
      return;
    }
    // The commission is split among the washers who did it, so at least one is needed.
    if (_washerIds.isEmpty) {
      setState(() => _error = state.tr('missedCarPickWasher') as String);
      return;
    }
    // Digital money: tick the phone it went to (same rule as the payment dialog).
    if (_method != PaymentMethod.cash && _paidToPhone == null) {
      setState(() => _error = state.tr('payGuardTickAccountRequired') as String);
      return;
    }
    final List<String>? services = (!_isCarpet && _useCustomChecklist)
        ? (state.activeServiceItems as List)
            .where((s) => _selectedServiceIds.contains(s.id))
            .map((s) => s.name as String)
            .toList()
        : null;
    setState(() {
      _saving = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.maybeOf(context);
    final navigator = Navigator.of(context);
    try {
      await state.reportMissedCar(
        plate: _plate.text,
        isCarpet: _isCarpet,
        package: package,
        carType: _isCarpet ? CarType.automobile : _carType,
        price: price,
        tip: double.tryParse(_tip.text.trim()) ?? 0.0,
        washedAt: _washedAt,
        method: _method,
        receivedBy: _receivedBy!,
        transactionRef: _ref.text,
        paidToPhone: _method == PaymentMethod.cash ? null : _paidToPhone,
        washerIds: _washerIds.toList(),
        reason: _reason.text,
        serviceType: _deliveryMode,
        selectedServices: services,
        carpetType: _isCarpet ? _carpetType : null,
        carpetAreaSqMeters: _isCarpet ? _carpetArea : null,
        carpetDimensions: _isCarpet ? '${_length.text.trim()}m x ${_width.text.trim()}m' : null,
      );
      navigator.pop();
      messenger?.showSnackBar(SnackBar(
        content: Text(state.tr(isAdmin ? 'missedCarApproved' : 'missedCarSent') as String),
        backgroundColor: AppColors.statusReady,
      ));
    } on StateError catch (e) {
      setState(() {
        _saving = false;
        _error = state.tr(e.message) as String;
      });
    } catch (e) {
      setState(() {
        _saving = false;
        _error = e.toString();
      });
    }
  }

  // ---- UI pieces, mirroring the booking screen ----
  Widget _kindChip(dynamic state, {required bool carpet, required String label, required IconData icon, required Color color}) {
    final selected = _isCarpet == carpet;
    return Expanded(
      child: GestureDetector(
        key: ValueKey(carpet ? 'missed-kind-carpet' : 'missed-kind-car'),
        onTap: () => setState(() {
          _isCarpet = carpet;
          _deliveryMode = ServiceType.walkInStation;
          if (!carpet) _syncCarPrice(state);
        }),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.20) : const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? color : AppColors.cardBorder, width: selected ? 1.8 : 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: selected ? color : AppColors.textMuted),
              const SizedBox(width: 6),
              Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: selected ? color : Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modeTab(dynamic state, {required bool custom, required String label, required IconData icon}) {
    final selected = _useCustomChecklist == custom;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _useCustomChecklist = custom;
          _syncCarPrice(state);
        }),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? AppColors.primary : AppColors.cardBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: selected ? Colors.white : AppColors.textSecondary),
              const SizedBox(width: 6),
              Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: selected ? Colors.white : AppColors.textSecondary)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _serviceTile(dynamic state, dynamic item) {
    final isChecked = _selectedServiceIds.contains(item.id);
    final double itemPrice = item.getPriceFor(_carType) as double;
    final String? desc = item.description as String?;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isChecked ? AppColors.primary.withOpacity(0.18) : const Color(0xFF111827),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isChecked ? AppColors.liquidCyanNeon : AppColors.cardBorder, width: isChecked ? 1.5 : 1),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: CheckboxListTile(
          value: isChecked,
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          activeColor: AppColors.primary,
          title: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.localizedName(state.currentLang) as String,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isChecked ? FontWeight.w800 : FontWeight.w600,
                          color: isChecked ? AppColors.liquidCyanNeon : Colors.white,
                        )),
                    const SizedBox(height: 2),
                    Text(item.localizedCategory(state.currentLang) as String,
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: isChecked ? AppColors.primary : AppColors.textMuted)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(6)),
                child: Text(CurrencyFormatter.format(itemPrice),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
            ],
          ),
          subtitle: desc != null && desc.isNotEmpty
              ? Text(desc, style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted))
              : null,
          onChanged: (val) => setState(() {
            if (val == true) {
              _selectedServiceIds.add(item.id as String);
            } else {
              _selectedServiceIds.remove(item.id);
            }
            _syncCarPrice(state);
          }),
        ),
      ),
    );
  }

  Widget _packageTile(dynamic state, WashPackage pkg) {
    final isSelected = pkg.id == _package?.id;
    final pkgPrice = pkg.getPriceFor(_carType);
    void select() => setState(() {
          _package = pkg;
          _syncCarPrice(state);
        });
    return GestureDetector(
      onTap: select,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.18) : const Color(0xFF111827),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? AppColors.liquidCyanNeon : AppColors.cardBorder, width: isSelected ? 1.8 : 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Radio<String>(
              value: pkg.id,
              groupValue: _package?.id,
              activeColor: AppColors.liquidCyanNeon,
              onChanged: (_) => select(),
            ),
            AutoCareAssets.buildPhotoThumbnail(
              imageUrl: AutoCareAssets.getPackageImage(pkg),
              width: 44,
              height: 44,
              borderRadius: 8,
              durationBadge: '${pkg.durationMinutes}m',
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(pkg.localizedName(state.currentLang),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? AppColors.liquidCyanNeon : Colors.white,
                      )),
                  Text('${pkg.durationMinutes} mins • ${pkg.localizedDescription(state.currentLang)}',
                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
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
                                child: Text(f,
                                    style: const TextStyle(fontSize: 10.5, color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                        )),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text(CurrencyFormatter.format(pkgPrice),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _carpetTypeCard(dynamic state, String type) {
    final isA = type == 'type_a';
    final selected = _carpetType == type;
    final accent = isA ? const Color(0xFF818CF8) : const Color(0xFFF87171);
    final fill = isA ? const Color(0xFF6366F1) : const Color(0xFFDC2626);
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _carpetType = type),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: selected ? fill.withOpacity(0.20) : const Color(0xFF111827),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? accent : AppColors.cardBorder, width: selected ? 2 : 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AutoCareAssets.buildPhotoThumbnail(
                    imageUrl: isA ? AutoCareAssets.carpetTypeAUrl : AutoCareAssets.carpetTypeBUrl,
                    width: 34,
                    height: 34,
                    borderRadius: 8,
                    fallbackIcon: isA ? PhosphorIconsRegular.broom : PhosphorIconsRegular.sparkle,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(state.tr(isA ? 'carpetTypeA' : 'carpetTypeB') as String,
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: selected ? accent : Colors.white)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text('${(state.getCarpetPricePerSqM(type, _deliveryMode) as double).toStringAsFixed(0)} ETB / m²',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: accent)),
              Text(state.tr(isA ? 'carpetTypeADesc' : 'carpetTypeBDesc') as String,
                  style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _carSection(dynamic state, List<WashPackage> packages) {
    final carAddon = state.getDeliveryAddonFee(_deliveryMode, isCarpet: false) as double;
    return [
      CarTypeSelector(
        selectedType: _carType,
        onSelected: (t) => setState(() {
          _carType = t;
          _syncCarPrice(state);
        }),
      ),
      const SizedBox(height: 14),
      StaffDeliveryModeSelector(
        state: state,
        selectedMode: _deliveryMode,
        isCarpet: false,
        onChanged: (m) => setState(() {
          _deliveryMode = m;
          _syncCarPrice(state);
        }),
      ),
      const SizedBox(height: 16),
      Text(state.tr('servicePackages') as String,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
      const SizedBox(height: 8),
      Row(
        children: [
          _modeTab(state, custom: true, label: state.tr('customDetailingTab') as String, icon: PhosphorIconsRegular.listChecks),
          const SizedBox(width: 8),
          _modeTab(state, custom: false, label: state.tr('presetPackagesTab') as String, icon: PhosphorIconsRegular.package),
        ],
      ),
      const SizedBox(height: 12),
      if (_useCustomChecklist)
        ...(state.activeServiceItems as List).map((item) => _serviceTile(state, item))
      else
        ...packages.map((p) => _packageTile(state, p)),
      const SizedBox(height: 12),
      StaffNegotiatedPriceCard(
        key: const ValueKey('missed-price'),
        state: state,
        controller: _price,
        baseSuggestedPrice: _baseCarSuggested(state),
        deliveryAddonFee: carAddon,
        onUseSuggested: () => setState(() => _syncCarPrice(state)),
        onChanged: () => setState(() {}),
      ),
    ];
  }

  List<Widget> _carpetSection(dynamic state) {
    InputDecoration dim(String label) => InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          isDense: true,
        );
    return [
      Text(state.tr('carpetCleaningOptions') as String,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
      const SizedBox(height: 8),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _carpetTypeCard(state, 'type_a'),
          const SizedBox(width: 8),
          _carpetTypeCard(state, 'type_b'),
        ],
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(state.tr('carpetDimensionsTitle') as String,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('missed-carpet-length'),
                    controller: _length,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: dim('${state.tr("carpetLength")} (m)'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('×', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: TextField(
                    key: const ValueKey('missed-carpet-width'),
                    controller: _width,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: dim('${state.tr("carpetWidth")} (m)'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                children: [
                  Text('${state.tr("carpetTotalArea")}: ${_carpetArea.toStringAsFixed(1)} m²',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF818CF8))),
                  Text('ETB ${_carpetPrice(state).toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      StaffDeliveryModeSelector(
        state: state,
        selectedMode: _deliveryMode,
        isCarpet: true,
        onChanged: (m) => setState(() => _deliveryMode = m),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final bool isAdmin = state.isAdminRole as bool;
    final packages = (state.packages as List).cast<WashPackage>();
    _package ??= packages.isEmpty ? null : packages.first;
    _receivedBy ??= isAdmin
        ? MissedCarRequest.toAdminBank
        : (state.currentCommissionDesk == 'manager' ? MissedCarRequest.toManager : MissedCarRequest.toCashier);
    if (!_priceInitialised) {
      _priceInitialised = true;
      _selectedServiceIds.retainWhere((id) => (state.activeServiceItems as List).any((s) => s.id == id));
      _syncCarPrice(state);
    }
    const label = TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary);
    InputDecoration deco(String hint) => InputDecoration(
          isDense: true,
          hintText: hint,
          filled: true,
          fillColor: const Color(0xFF1E293B),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        );

    return Dialog.fullscreen(
      backgroundColor: const Color(0xFF0B1120),
      child: Scaffold(
        backgroundColor: const Color(0xFF0B1120),
        appBar: AppBar(
          backgroundColor: const Color(0xFF111827),
          leading: IconButton(
            icon: const Icon(PhosphorIconsRegular.x),
            onPressed: _saving ? null : () => Navigator.pop(context),
          ),
          title: Text(state.tr('missedCarRecord') as String,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                children: [
                  Text(state.tr(isAdmin ? 'missedCarAdminHint' : 'missedCarDesc') as String,
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _kindChip(state,
                          carpet: false,
                          label: state.tr('missedCarKindCar') as String,
                          icon: PhosphorIconsRegular.car,
                          color: AppColors.liquidCyanNeon),
                      const SizedBox(width: 8),
                      _kindChip(state,
                          carpet: true,
                          label: state.tr('carpetCleaning') as String,
                          icon: PhosphorIconsRegular.stack,
                          color: const Color(0xFFA78BFA)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('missed-plate'),
                    controller: _plate,
                    textCapitalization: TextCapitalization.characters,
                    decoration: deco(state.tr(_isCarpet ? 'carpetTrackingTag' : 'licensePlate') as String),
                  ),
                  const SizedBox(height: 14),
                  if (_isCarpet) ..._carpetSection(state) else ..._carSection(state, packages),
                  const SizedBox(height: 14),
                  TextField(
                    key: const ValueKey('missed-tip'),
                    controller: _tip,
                    keyboardType: TextInputType.number,
                    decoration: deco(state.tr('missedCarTip') as String),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      Text('${state.tr('missedCarWashedAt')}: ${_when(_washedAt)}', style: label),
                      TextButton.icon(
                        key: const ValueKey('missed-pick-date'),
                        onPressed: () => _pickDateTime(),
                        icon: const Icon(PhosphorIconsRegular.clock, size: 16),
                        label: Text(state.tr('missedCarDate') as String),
                      ),
                    ],
                  ),
                  Text(state.tr('missedCarPaidHow') as String, style: label),
                  DropdownButton<PaymentMethod>(
                    isExpanded: true,
                    value: _method,
                    items: PaymentMethod.values
                        .map((m) => DropdownMenuItem(value: m, child: Text(m.localizedName(state.currentLang as String))))
                        .toList(),
                    onChanged: (m) => setState(() => _method = m ?? PaymentMethod.cash),
                  ),
                  Text(state.tr('missedCarReceivedBy') as String, style: label),
                  DropdownButton<String>(
                    isExpanded: true,
                    value: _receivedBy,
                    items: [
                      DropdownMenuItem(value: MissedCarRequest.toCashier, child: Text(state.tr('receivedCashier') as String)),
                      DropdownMenuItem(value: MissedCarRequest.toManager, child: Text(state.tr('receivedManager') as String)),
                      DropdownMenuItem(value: MissedCarRequest.toAdminBank, child: Text(state.tr('receivedAdminBank') as String)),
                    ],
                    onChanged: (v) => setState(() => _receivedBy = v),
                  ),
                  if (_method != PaymentMethod.cash) ...[
                    // Same phone picker as the payment dialog, so VAT and the bank check see where it went.
                    PayGuardTargetAccounts(
                      state: state,
                      isTelebirr: _method == PaymentMethod.telebirr,
                      selectedId: _paidToPhone,
                      onSelected: (id) => setState(() => _paidToPhone = id),
                    ),
                    TextField(controller: _ref, decoration: deco(state.tr('missedCarRef') as String)),
                  ],
                  const SizedBox(height: 10),
                  Text(state.tr('missedCarWashers') as String, style: label),
                  const SizedBox(height: 4),
                  WasherTickList(
                    state: state,
                    washers: state.availableWashers,
                    selectedIds: _washerIds,
                    onChanged: (ids) => setState(() => _washerIds = ids),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    key: const ValueKey('missed-reason'),
                    controller: _reason,
                    maxLines: 2,
                    decoration: deco(state.tr('missedCarReason') as String),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!,
                        style: const TextStyle(fontSize: 11.5, color: AppColors.statusCancelled, fontWeight: FontWeight.w700)),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      key: const ValueKey('missed-submit'),
                      onPressed: _saving ? null : () => _submit(state, isAdmin),
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                      child: Text(
                        '${state.tr(isAdmin ? 'missedCarSaveAdmin' : 'missedCarSubmit')} • '
                        '${CurrencyFormatter.format(_isCarpet ? _carpetPrice(state) : (double.tryParse(_price.text.trim()) ?? 0))}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Money tab card (Cashier and Operational Manager): report a missed car and see the
/// Admin's decision on this desk's recent reports.
class MissedCarsDeskCard extends StatelessWidget {
  const MissedCarsDeskCard({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    // Waiting reports stay until the Admin decides; decided ones show until the end of today.
    final mine = (state.myDeskMissedCarRequests as List).cast<MissedCarRequest>();
    return Container(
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
              const Icon(PhosphorIconsRegular.carProfile, color: AppColors.oromiaGold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(state.tr('missedCarTitle') as String,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(state.tr('missedCarDesc') as String, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              key: const ValueKey('missed-open'),
              onPressed: () => MissedCarDialog.show(context),
              icon: const Icon(PhosphorIconsRegular.plus, size: 16),
              label: Text(state.tr('missedCarRecord') as String, overflow: TextOverflow.ellipsis),
            ),
          ),
          const SizedBox(height: 10),
          ...mine.map((r) => _requestTile(state, r)),
        ],
      ),
    );
  }
}

/// Admin panel: approve or reject reported missed cars (check CCTV first) and record
/// one for any date.
class MissedCarsAdminPanel extends StatelessWidget {
  const MissedCarsAdminPanel({super.key});

  Future<void> _decide(BuildContext context, dynamic state, MissedCarRequest r, bool approve) async {
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(state.tr(approve ? 'missedCarApprove' : 'missedCarReject') as String),
        content: TextField(controller: note, decoration: InputDecoration(hintText: state.tr('missedCarNote') as String)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(state.tr('cancel') as String)),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: Text(state.tr('confirm') as String)),
        ],
      ),
    );
    final text = note.text;
    note.dispose();
    if (ok != true) return;
    if (approve) {
      await state.approveMissedCar(r.id, note: text);
    } else {
      await state.rejectMissedCar(r.id, note: text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final all = (state.missedCarRequests as List).cast<MissedCarRequest>();
    final pending = all.where((r) => r.isPending).toList();
    final decided = all.where((r) => !r.isPending).take(10).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(state.tr('missedCarAdminHint') as String, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: () => MissedCarDialog.show(context),
          icon: const Icon(PhosphorIconsRegular.plus, size: 16),
          label: Text(state.tr('missedCarRecord') as String),
        ),
        const SizedBox(height: 12),
        if (pending.isEmpty && decided.isEmpty)
          Text(state.tr('missedCarNone') as String, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
        ...pending.map((r) => _requestTile(state, r, actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.statusReady),
                onPressed: () => _decide(context, state, r, true),
                child: Text(state.tr('missedCarApprove') as String),
              ),
              OutlinedButton(
                onPressed: () => _decide(context, state, r, false),
                child: Text(state.tr('missedCarReject') as String),
              ),
            ])),
        ...decided.map((r) => _requestTile(state, r)),
      ],
    );
  }
}
