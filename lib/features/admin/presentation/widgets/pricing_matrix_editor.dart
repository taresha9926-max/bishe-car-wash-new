import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../booking_service/domain/models/car_type.dart';
import '../../../booking_service/domain/models/car_wash_service_item.dart';
import '../../../booking_service/domain/models/wash_package.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';

class PricingMatrixEditor extends StatefulWidget {
  final List<WashPackage> packages;

  const PricingMatrixEditor({
    super.key,
    required this.packages,
  });

  @override
  State<PricingMatrixEditor> createState() => _PricingMatrixEditorState();
}

class _PricingMatrixEditorState extends State<PricingMatrixEditor> {
  String? _selectedPackageId;

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final packages = widget.packages;
    final isMobile = MediaQuery.sizeOf(context).width < 650;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(16),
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
          // Table Header (Desktop Only)
          if (!isMobile)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      state.tr('pricingMatrix').toUpperCase(),
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textSecondary),
                    ),
                  ),
                  ...CarType.values.map((carType) {
                    return Expanded(
                      flex: 2,
                      child: Text(
                        carType.localizedName(state.currentLang).split(' ').first.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textSecondary),
                      ),
                    );
                  }),
                ],
              ),
            ),

          // Dropdown package selector
          if (packages.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              color: AppColors.background,
              child: Row(
                children: [
                  const Icon(PhosphorIconsRegular.handTap, size: 16, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: packages.any((p) => p.id == _selectedPackageId) ? _selectedPackageId : null,
                        hint: const Text(
                          'Select package to inspect detail services...',
                          style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w600),
                        ),
                        icon: const Icon(PhosphorIconsRegular.caretDown, color: AppColors.primary),
                        items: packages.map((pkg) {
                          return DropdownMenuItem<String>(
                            value: pkg.id,
                            child: Text(
                              pkg.localizedName(state.currentLang),
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() => _selectedPackageId = val);
                        },
                      ),
                    ),
                  ),
                  if (_selectedPackageId != null)
                    IconButton(
                      icon: const Icon(PhosphorIconsRegular.x, size: 16, color: AppColors.textMuted),
                      tooltip: 'Collapse',
                      onPressed: () => setState(() => _selectedPackageId = null),
                    ),
                ],
              ),
            ),

          // Table Rows
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: packages.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final pkg = packages[index];
              final isSelected = pkg.id == _selectedPackageId;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  isMobile
                      ? Container(
                          color: isSelected ? AppColors.primary.withValues(alpha: 0.05) : Colors.transparent,
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InkWell(
                                onTap: () {
                                  setState(() {
                                    _selectedPackageId = isSelected ? null : pkg.id;
                                  });
                                },
                                child: Row(
                                  children: [
                                    Icon(
                                      isSelected ? PhosphorIconsRegular.caretUp : PhosphorIconsRegular.caretDown,
                                      size: 18,
                                      color: isSelected ? AppColors.primary : AppColors.textMuted,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        pkg.localizedName(state.currentLang),
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: isSelected ? AppColors.primary : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceVariant,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '${pkg.durationMinutes} min',
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: CarType.values.map((carType) {
                                  final price = pkg.getPriceFor(carType);
                                  final carTypeName = carType.localizedName(state.currentLang);
                                  return SizedBox(
                                    width: (MediaQuery.sizeOf(context).width - 60) / 2,
                                    child: InkWell(
                                      onTap: () => _showEditPriceDialog(context, pkg, carType, price),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 8),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceVariant.withValues(alpha: 0.6),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: AppColors.cardBorder.withValues(alpha: 0.6)),
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                carTypeName,
                                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              CurrencyFormatter.formatShort(price),
                                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.white),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        )
                      : InkWell(
                          onTap: () {
                            setState(() {
                              _selectedPackageId = isSelected ? null : pkg.id;
                            });
                          },
                          child: Container(
                            color: isSelected ? AppColors.primary.withValues(alpha: 0.05) : Colors.transparent,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            isSelected ? PhosphorIconsRegular.caretUp : PhosphorIconsRegular.caretDown,
                                            size: 16,
                                            color: isSelected ? AppColors.primary : AppColors.textMuted,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              pkg.localizedName(state.currentLang),
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: isSelected ? AppColors.primary : AppColors.textPrimary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(left: 20),
                                        child: Text(
                                          '${pkg.durationMinutes} min wash',
                                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ...CarType.values.map((carType) {
                                  final price = pkg.getPriceFor(carType);

                                  return Expanded(
                                    flex: 2,
                                    child: InkWell(
                                      onTap: () => _showEditPriceDialog(context, pkg, carType, price),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceVariant.withValues(alpha: 0.5),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: AppColors.cardBorder.withValues(alpha: 0.5)),
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              CurrencyFormatter.formatShort(price),
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w800,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const Text(
                                              'edit',
                                              style: TextStyle(fontSize: 9, color: AppColors.textMuted),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),

                  // Detail services expanded view
                  if (isSelected)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pkg.localizedDescription(state.currentLang),
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.3),
                          ),
                          if (pkg.features.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              state.tr('includedServices'),
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 4),
                            ...pkg.localizedFeatures(state.currentLang).map((feature) => Padding(
                              padding: const EdgeInsets.only(bottom: 2),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(PhosphorIconsFill.checkCircle, size: 13, color: AppColors.statusCompleted),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      feature,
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
                ],
              );
            },
          ),
        ],
      ),
    ),
    const SizedBox(height: 18),

        // 2. Detailing Services Manager (Atomic Dynamic Services)
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(16),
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
              // Header with Add Button
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: const BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      state.tr('manageDetailServices').toUpperCase(),
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textSecondary),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      icon: const Icon(PhosphorIconsRegular.plus, size: 14),
                      label: Text(state.tr('addNewDetailService'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                      onPressed: () => _showAddServiceDialog(context),
                    ),
                  ],
                ),
              ),

              // Service items list
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: state.serviceItems.length,
                separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.cardBorder),
                itemBuilder: (ctx, index) {
                  final item = state.serviceItems[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        Switch(
                          value: item.isActive,
                          activeColor: AppColors.primary,
                          onChanged: (_) => state.toggleServiceItemActive(item.id),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.localizedName(state.currentLang),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: item.isActive ? AppColors.textPrimary : AppColors.textMuted,
                                ),
                              ),
                              if (item.description != null && item.description!.isNotEmpty)
                                Text(
                                  item.description!,
                                  style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                        ),
                        ...CarType.values.map((cType) {
                          final tariff = item.getPriceFor(cType);
                          return Expanded(
                            flex: 2,
                            child: InkWell(
                              onTap: () => _showEditItemPriceDialog(context, item, cType, tariff),
                              borderRadius: BorderRadius.circular(6),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Column(
                                  children: [
                                    Text(
                                      CurrencyFormatter.format(tariff),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: item.isActive ? AppColors.primaryDark : AppColors.textMuted,
                                      ),
                                    ),
                                    const Text('edit', style: TextStyle(fontSize: 9, color: AppColors.textMuted)),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showEditPriceDialog(
    BuildContext context,
    WashPackage pkg,
    CarType carType,
    double currentPrice,
  ) {
    final state = AppStateProvider.read(context);
    final priceController = TextEditingController(text: currentPrice.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('${state.tr("pricingMatrix")}: ${pkg.localizedName(state.currentLang)}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${carType.localizedName(state.currentLang)} Tariff',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: priceController,
              label: 'Price in ETB',
              hint: 'e.g. 350',
              keyboardType: TextInputType.number,
              prefixIcon: PhosphorIconsRegular.money,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(state.tr('cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              final newPrice = double.tryParse(priceController.text.trim());
              if (newPrice != null && newPrice > 0) {
                Navigator.pop(dialogCtx);
                await state.updatePackagePrice(
                  packageId: pkg.id,
                  carType: carType,
                  newPrice: newPrice,
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Updated ${pkg.localizedName(state.currentLang)} for ${carType.localizedName(state.currentLang)} to $newPrice ETB'),
                      backgroundColor: AppColors.statusCompleted,
                    ),
                  );
                }
              }
            },
            child: Text(state.tr('save')),
          ),
        ],
      ),
    );
  }

  void _showEditItemPriceDialog(
    BuildContext context,
    CarWashServiceItem item,
    CarType carType,
    double currentPrice,
  ) {
    final state = AppStateProvider.read(context);
    final priceController = TextEditingController(text: currentPrice.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('${item.localizedName(state.currentLang)} (${carType.localizedName(state.currentLang)})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${carType.localizedName(state.currentLang)} Tariff',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: priceController,
              label: 'Price in ETB',
              hint: 'e.g. 500',
              keyboardType: TextInputType.number,
              prefixIcon: PhosphorIconsRegular.money,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(state.tr('cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              final newPrice = double.tryParse(priceController.text.trim());
              if (newPrice != null && newPrice > 0) {
                Navigator.pop(dialogCtx);
                final updatedPricing = Map<CarType, double>.from(item.pricingByCarType);
                updatedPricing[carType] = newPrice;
                final updatedItem = item.copyWith(pricingByCarType: updatedPricing);
                await state.updateCustomServiceItem(updatedItem);
              }
            },
            child: Text(state.tr('save')),
          ),
        ],
      ),
    );
  }

  void _showAddServiceDialog(BuildContext context) {
    final state = AppStateProvider.read(context);
    final nameController = TextEditingController();
    final nameAmharicController = TextEditingController();
    final nameOromoController = TextEditingController();
    final descController = TextEditingController();
    final autoPriceController = TextEditingController(text: '500');
    final minibusPriceController = TextEditingController(text: '700');
    final truckPriceController = TextEditingController(text: '1200');
    String selectedCategory = 'exterior';

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(state.tr('addNewDetailService')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextField(
                  controller: nameController,
                  label: 'Service Name (EN)',
                  hint: 'e.g. Headlight Restoration',
                  prefixIcon: PhosphorIconsRegular.broom,
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: nameAmharicController,
                  label: 'የአገልግሎት ስም (AM)',
                  hint: 'ለምሳሌ፡ የግንባር መብራት መስታወት ማደስ',
                  prefixIcon: PhosphorIconsRegular.translate,
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: nameOromoController,
                  label: 'Maqaa Tajaajilaa (OM)',
                  hint: 'fakkeenya: Daawwitii ifaa fuulduraa haaromsuu',
                  prefixIcon: PhosphorIconsRegular.globe,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: InputDecoration(
                    labelText: state.tr('serviceCategory'),
                    filled: true,
                    fillColor: AppColors.surfaceVariant,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  items: [
                    DropdownMenuItem(value: 'exterior', child: Text(AppStrings.translateCategoryName('exterior', state.currentLang))),
                    DropdownMenuItem(value: 'polish', child: Text(AppStrings.translateCategoryName('polish', state.currentLang))),
                    DropdownMenuItem(value: 'interior', child: Text(AppStrings.translateCategoryName('interior', state.currentLang))),
                    DropdownMenuItem(value: 'engine', child: Text(AppStrings.translateCategoryName('engine', state.currentLang))),
                    DropdownMenuItem(value: 'specialty', child: Text(AppStrings.translateCategoryName('specialty', state.currentLang))),
                  ],
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedCategory = val);
                  },
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: descController,
                  label: 'Description (Optional)',
                  hint: 'e.g. Chemical stain removal',
                  prefixIcon: PhosphorIconsRegular.fileText,
                ),
                const SizedBox(height: 12),
                const Text('Tariffs by Vehicle Type:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: autoPriceController,
                        label: 'Auto (ETB)',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: CustomTextField(
                        controller: minibusPriceController,
                        label: 'Minibus (ETB)',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: CustomTextField(
                        controller: truckPriceController,
                        label: 'Truck (ETB)',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(state.tr('cancel')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                final name = nameController.text.trim();
                if (name.isEmpty) return;
                final autoPrice = double.tryParse(autoPriceController.text.trim()) ?? 500.0;
                final minibusPrice = double.tryParse(minibusPriceController.text.trim()) ?? 700.0;
                final truckPrice = double.tryParse(truckPriceController.text.trim()) ?? 1200.0;

                final newItem = CarWashServiceItem(
                  id: 'srv_${DateTime.now().millisecondsSinceEpoch}',
                  name: name,
                  nameAmharic: nameAmharicController.text.trim().isNotEmpty ? nameAmharicController.text.trim() : null,
                  nameOromo: nameOromoController.text.trim().isNotEmpty ? nameOromoController.text.trim() : null,
                  category: selectedCategory,
                  description: descController.text.trim().isNotEmpty ? descController.text.trim() : null,
                  pricingByCarType: {
                    CarType.automobile: autoPrice,
                    CarType.minibus: minibusPrice,
                    CarType.truck: truckPrice,
                  },
                  isActive: true,
                );

                Navigator.pop(dialogCtx);
                await state.addCustomServiceItem(newItem);
              },
              child: Text(state.tr('save')),
            ),
          ],
        ),
      ),
    );
  }
}
