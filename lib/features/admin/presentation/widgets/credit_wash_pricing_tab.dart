import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../booking_service/domain/models/car_type.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import '../../domain/models/credit_customer.dart';
import 'credit_accounts_widgets.dart';

/// "Credit car wash detailing" in Pricing & master inventory (Admin): the institutions that
/// wash on credit (name, contact, TIN, terms, plates, coupon books) and each one's own price
/// per car wash detailing service and car type (below or above the normal price).
class CreditWashPricingTab extends StatefulWidget {
  final String searchQuery;

  const CreditWashPricingTab({super.key, this.searchQuery = ''});

  @override
  State<CreditWashPricingTab> createState() => _CreditWashPricingTabState();
}

class _CreditWashPricingTabState extends State<CreditWashPricingTab> {
  String? _selectedId;
  bool _showPackages = false;

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final customers = state.creditCustomers;
    final selected = customers.where((c) => c.id == _selectedId).firstOrNull ?? customers.firstOrNull;
    final q = widget.searchQuery;
    final services = state.serviceItems
        .where((i) => q.isEmpty || i.name.toLowerCase().contains(q) || i.category.toLowerCase().contains(q))
        .toList();
    final packages = state.packages.where((p) => q.isEmpty || p.name.toLowerCase().contains(q)).toList();

    return Column(
      key: const ValueKey('credit_pricing_tab'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(state.tr('creditCarWashDetailing'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                  Text('${customers.length} ${state.tr('creditInstitutions')}',
                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                ],
              ),
            ),
            ElevatedButton.icon(
              key: const ValueKey('credit_add_institution'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F766E),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(PhosphorIconsRegular.plus, size: 16),
              label: Text(state.tr('creditAddInstitution'), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800)),
              onPressed: () async {
                final id = await _editInstitution(context, null);
                if (id != null) setState(() => _selectedId = id);
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (customers.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Text(state.tr('creditNoInstitutionsAdmin'),
                textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
          )
        else ...[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final c in customers)
                ChoiceChip(
                  key: ValueKey('credit_admin_inst_${c.id}'),
                  avatar: Icon(PhosphorIconsRegular.buildings, size: 15, color: c.isActive ? null : AppColors.textMuted),
                  label: Text(c.isActive ? c.name : '${c.name} (${state.tr('creditInactive')})'),
                  selected: selected?.id == c.id,
                  onSelected: (_) => setState(() => _selectedId = c.id),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (selected != null) ...[
            _institutionCard(context, state, selected),
            const SizedBox(height: 12),
            Text(state.tr('creditPricesTitle'),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
            Text(state.tr('creditPricesHelp'), style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
            const SizedBox(height: 8),
            // Same two lists as Car wash detailing: single services, or preset packages.
            Wrap(
              spacing: 6,
              children: [
                ChoiceChip(
                  key: const ValueKey('credit_prices_services'),
                  avatar: const Icon(PhosphorIconsRegular.listChecks, size: 15),
                  label: Text('${state.tr('customDetailingTab')} (${services.length})'),
                  selected: !_showPackages,
                  onSelected: (_) => setState(() => _showPackages = false),
                ),
                ChoiceChip(
                  key: const ValueKey('credit_prices_packages'),
                  avatar: const Icon(PhosphorIconsRegular.package, size: 15),
                  label: Text('${state.tr('presetPackagesTab')} (${packages.length})'),
                  selected: _showPackages,
                  onSelected: (_) => setState(() => _showPackages = true),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_showPackages)
              for (final pkg in packages)
                _priceCard(
                  context,
                  state,
                  selected,
                  key: CreditCustomer.packageKey(pkg.id),
                  title: pkg.localizedName(state.currentLang),
                  subtitle: state.tr('creditPackageLabel'),
                  normalPrice: pkg.getPriceFor,
                )
            else
              for (final item in services)
                _priceCard(
                  context,
                  state,
                  selected,
                  key: item.id,
                  title: item.localizedName(state.currentLang),
                  subtitle: item.localizedCategory(state.currentLang).toUpperCase(),
                  normalPrice: item.getPriceFor,
                ),
          ],
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _institutionCard(BuildContext context, dynamic state, CreditCustomer c) {
    final CreditBalance bal = state.creditBalanceOf(c.id);
    Widget info(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Expanded(child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 12.5))),
            ],
          ),
        );
    return Container(
      key: ValueKey('credit_inst_card_${c.id}'),
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF14B8A6), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(PhosphorIconsRegular.buildings, color: Color(0xFF5EEAD4)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(c.name, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900)),
              ),
              Switch(
                value: c.isActive,
                activeThumbColor: const Color(0xFF14B8A6),
                onChanged: (v) => _save(context, c.copyWith(isActive: v)),
              ),
            ],
          ),
          if (c.contactPerson.isNotEmpty || c.phone.isNotEmpty)
            info(PhosphorIconsRegular.user, [c.contactPerson, c.phone].where((x) => x.isNotEmpty).join(' • ')),
          if (c.tin.isNotEmpty) info(PhosphorIconsRegular.identificationBadge, 'TIN ${c.tin}'),
          if (c.terms.isNotEmpty) info(PhosphorIconsRegular.calendar, c.terms),
          info(PhosphorIconsRegular.carProfile,
              c.plates.isEmpty ? state.tr('creditAnyPlate') as String : '${state.tr('creditPlates')}: ${c.plates.join(', ')}'),
          info(PhosphorIconsRegular.ticket,
              c.couponRanges.isEmpty ? state.tr('creditNoCoupons') as String : '${state.tr('creditCouponBooks')}: ${c.couponRanges.join(', ')}'),
          const Divider(height: 18, color: AppColors.cardBorder),
          Text(
            '${state.tr('creditWashedTotal')}: ${CurrencyFormatter.format(bal.washed)} (${bal.cars}) • '
            '${state.tr('creditPaidTotal')}: ${CurrencyFormatter.format(bal.paid)} • '
            '${state.tr('creditBalanceOwed')}: ${CurrencyFormatter.format(bal.balance)}',
            style: const TextStyle(color: Color(0xFF99F6E4), fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              TextButton.icon(
                key: ValueKey('credit_edit_inst_${c.id}'),
                onPressed: () => _editInstitution(context, c),
                icon: const Icon(PhosphorIconsRegular.pencilSimple, size: 14),
                label: Text(state.tr('creditEditDetails')),
              ),
              TextButton.icon(
                onPressed: () => showRecordCreditPaymentDialog(context, c),
                icon: const Icon(PhosphorIconsRegular.money, size: 14),
                label: Text(state.tr('creditRecordPayment')),
              ),
              TextButton.icon(
                onPressed: () => showCreditStatementDialog(context, c),
                icon: const Icon(PhosphorIconsRegular.fileText, size: 14),
                label: Text(state.tr('creditStatement')),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// One service or package: the institution's credit price per car type ("—" = not
  /// offered on credit) with the normal price below it. Tap to set the prices.
  Widget _priceCard(
    BuildContext context,
    dynamic state,
    CreditCustomer c, {
    required String key,
    required String title,
    required String subtitle,
    required double Function(CarType) normalPrice,
  }) {
    final offered = CarType.values.any((t) => c.priceFor(key, t) != null);
    void edit() => _editPrices(context, c, key: key, title: title, normalPrice: normalPrice);
    return Container(
      key: ValueKey('credit_price_card_$key'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: offered ? const Color(0xFF14B8A6).withValues(alpha: 0.6) : AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: offered ? AppColors.textPrimary : AppColors.textMuted,
                    )),
              ),
              Text(subtitle, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
            ],
          ),
          const Divider(height: 16),
          Row(
            children: [
              for (final t in CarType.values)
                Expanded(
                  child: InkWell(
                    onTap: edit,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      margin: EdgeInsets.only(right: t != CarType.values.last ? 6 : 0),
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          Text(t.localizedName(state.currentLang).split(' ').first,
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                          const SizedBox(height: 2),
                          Text(
                            c.priceFor(key, t) == null ? '—' : CurrencyFormatter.format(c.priceFor(key, t)!),
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: Color(0xFF5EEAD4)),
                          ),
                          Text('${state.tr('creditNormalShort')} ${CurrencyFormatter.formatShort(normalPrice(t))}',
                              style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: ValueKey('credit_edit_price_$key'),
              onPressed: edit,
              icon: const Icon(PhosphorIconsRegular.pencilSimple, size: 14, color: Color(0xFF5EEAD4)),
              label: Text(state.tr('creditSetPrice'),
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF5EEAD4))),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save(BuildContext context, CreditCustomer c) async {
    final state = AppStateProvider.read(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await state.saveCreditCustomer(c);
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        backgroundColor: Colors.redAccent,
        content: Text(e is StateError ? e.message : '$e'),
      ));
    }
  }

  /// Credit price of one service for the three car types (empty = not offered on credit).
  Future<void> _editPrices(
    BuildContext context,
    CreditCustomer c, {
    required String key,
    required String title,
    required double Function(CarType) normalPrice,
  }) async {
    final state = AppStateProvider.read(context);
    final ctrls = {
      for (final t in CarType.values)
        t: TextEditingController(text: c.priceFor(key, t)?.toStringAsFixed(0) ?? ''),
    };
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          key: const Key('credit_price_dialog'),
          title: Text('$title • ${c.name}'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(state.tr('creditPriceDialogHelp'), style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                const SizedBox(height: 10),
                for (final t in CarType.values) ...[
                  TextField(
                    key: ValueKey('credit_price_${t.name}'),
                    controller: ctrls[t],
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: '${t.localizedName(state.currentLang)} (ETB)',
                      helperText: '${state.tr('creditNormalPrice')}: ${CurrencyFormatter.format(normalPrice(t))}',
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                TextButton(
                  onPressed: () => setD(() {
                    for (final t in CarType.values) {
                      ctrls[t]!.text = normalPrice(t).toStringAsFixed(0);
                    }
                  }),
                  child: Text(state.tr('creditCopyNormalPrices')),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(state.tr('cancel'))),
            ElevatedButton(
              key: const Key('credit_price_save'),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(state.tr('save')),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    final prices = Map<String, Map<CarType, double>>.from(c.prices);
    final m = <CarType, double>{};
    for (final t in CarType.values) {
      final v = double.tryParse(ctrls[t]!.text.trim());
      if (v != null && v > 0) m[t] = v;
    }
    if (m.isEmpty) {
      prices.remove(key);
    } else {
      prices[key] = m;
    }
    await _save(context, c.copyWith(prices: prices));
  }

  /// Add or change an institution. Returns its id when saved.
  Future<String?> _editInstitution(BuildContext context, CreditCustomer? c) async {
    final state = AppStateProvider.read(context);
    final name = TextEditingController(text: c?.name ?? '');
    final contact = TextEditingController(text: c?.contactPerson ?? '');
    final phone = TextEditingController(text: c?.phone ?? '');
    final tin = TextEditingController(text: c?.tin ?? '');
    final terms = TextEditingController(text: c?.terms ?? '');
    final plates = TextEditingController(text: c?.plates.join('\n') ?? '');
    final coupons = TextEditingController(text: c?.couponRanges.map((r) => '${r.from}-${r.to}').join('\n') ?? '');
    String? error;

    final saved = await showDialog<CreditCustomer>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) {
          Widget field(TextEditingController ctl, String label, {String? hint, int lines = 1, Key? key}) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextField(
                  key: key,
                  controller: ctl,
                  maxLines: lines,
                  decoration: InputDecoration(isDense: true, labelText: label, hintText: hint),
                ),
              );
          return AlertDialog(
            key: const Key('credit_institution_dialog'),
            title: Text(c == null ? state.tr('creditAddInstitution') : state.tr('creditEditDetails')),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    field(name, state.tr('creditInstitutionName'), key: const Key('credit_inst_name')),
                    field(contact, state.tr('creditContactPerson')),
                    field(phone, state.tr('customerPhone')),
                    field(tin, 'TIN'),
                    field(terms, state.tr('creditTerms'), hint: state.tr('creditTermsHint')),
                    field(plates, '${state.tr('creditPlates')} (${state.tr('optional')})',
                        hint: state.tr('creditPlatesHint'), lines: 3, key: const Key('credit_inst_plates')),
                    field(coupons, state.tr('creditCouponBooks'),
                        hint: state.tr('creditCouponBooksHint'), lines: 2, key: const Key('credit_inst_coupons')),
                    if (error != null)
                      Text(error!, style: const TextStyle(color: Color(0xFFF87171), fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('cancel'))),
              ElevatedButton(
                key: const Key('credit_inst_save'),
                onPressed: () {
                  if (name.text.trim().isEmpty) {
                    setD(() => error = state.tr('creditNeedsName'));
                    return;
                  }
                  final ranges = <CreditCouponRange>[];
                  for (final line in coupons.text.split(RegExp(r'[\n,;]'))) {
                    final t = line.trim();
                    if (t.isEmpty) continue;
                    final parts = t.split(RegExp(r'\s*[-–]\s*'));
                    final a = int.tryParse(parts.first.trim());
                    final b = int.tryParse(parts.last.trim());
                    if (a == null || b == null || a <= 0 || b < a) {
                      setD(() => error = '${state.tr('creditCouponRangeInvalid')}: $t');
                      return;
                    }
                    ranges.add(CreditCouponRange(a, b));
                  }
                  final plateList = [
                    for (final p in plates.text.split(RegExp(r'[\n,;]')))
                      if (p.trim().isNotEmpty) p.trim().toUpperCase(),
                  ];
                  final result = (c ??
                          CreditCustomer(id: state.newCreditCustomerId(), name: name.text.trim(), createdAt: DateTime.now()))
                      .copyWith(
                    name: name.text.trim(),
                    contactPerson: contact.text.trim(),
                    phone: phone.text.trim(),
                    tin: tin.text.trim(),
                    terms: terms.text.trim(),
                    plates: plateList,
                    couponRanges: ranges,
                  );
                  Navigator.pop(ctx, result);
                },
                child: Text(state.tr('save')),
              ),
            ],
          );
        },
      ),
    );
    if (saved == null || !context.mounted) return null;
    await _save(context, saved);
    return saved.id;
  }
}
