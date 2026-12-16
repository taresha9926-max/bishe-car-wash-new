import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/core/widgets/desk_ui.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_wash_service_item.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/supply_recipe.dart';
import 'package:bishe_car_wash/features/inventory/presentation/widgets/supply_estimate_panels.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';

/// Admin: how much of each storeroom item one service uses (per Automobile).
/// Packages add up their services; carpet is per m², shower soap per person.
class SupplyRecipesScreen extends StatefulWidget {
  const SupplyRecipesScreen({super.key});

  @override
  State<SupplyRecipesScreen> createState() => _SupplyRecipesScreenState();
}

class _SupplyRecipesScreenState extends State<SupplyRecipesScreen> {
  String _tab = 'svc'; // 'svc', 'pkg', 'oth'
  String _sel = 'srv_body_wash';
  SupplyRecipeBook? _draft;
  bool _dirty = false;
  bool _saved = false;
  final Map<String, TextEditingController> _ctrls = {};

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _ctrl(String key, double value) {
    final text = supplyQty(value);
    final c = _ctrls.putIfAbsent(key, () => TextEditingController(text: text));
    return c;
  }

  void _resetControllers() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    _ctrls.clear();
  }

  void _pick(String tab, String sel) => setState(() {
        _tab = tab;
        _sel = sel;
        _saved = false;
      });

  void _setAmount(String recipeId, String itemId, String raw) {
    final v = double.tryParse(raw.replaceAll(',', '.'));
    if (v == null || v < 0) return;
    final d = _draft!;
    if (_tab == 'oth') {
      final other = {for (final e in d.other.entries) e.key: Map<String, double>.from(e.value)};
      other[recipeId] = {...?other[recipeId], itemId: v};
      _draft = d.copyWith(other: other, corrected: {...d.corrected, recipeId});
    } else {
      final services = {for (final e in d.services.entries) e.key: Map<String, double>.from(e.value)};
      services[recipeId] = {...?services[recipeId], itemId: v};
      _draft = d.copyWith(services: services, corrected: {...d.corrected, recipeId});
    }
    setState(() {
      _dirty = true;
      _saved = false;
    });
  }

  void _setFactor(bool minibus, String raw) {
    final v = double.tryParse(raw.replaceAll(',', '.'));
    if (v == null || v <= 0) return;
    final d = _draft!;
    _draft = minibus ? d.copyWith(minibusFactor: v) : d.copyWith(truckFactor: v);
    setState(() {
      _dirty = true;
      _saved = false;
    });
  }

  void _backToEstimate(String recipeId) {
    final d = _draft!;
    if (_tab == 'oth') {
      final other = {for (final e in d.other.entries) e.key: Map<String, double>.from(e.value)};
      other[recipeId] = Map<String, double>.from(SupplyRecipeBook.defaultOther[recipeId] ?? const {});
      _draft = d.copyWith(other: other, corrected: {...d.corrected}..remove(recipeId));
    } else {
      final services = {for (final e in d.services.entries) e.key: Map<String, double>.from(e.value)};
      services[recipeId] = Map<String, double>.from(SupplyRecipeBook.defaultServices[recipeId] ?? const {});
      _draft = d.copyWith(services: services, corrected: {...d.corrected}..remove(recipeId));
    }
    _resetControllers();
    setState(() {
      _dirty = true;
      _saved = false;
    });
  }

  Future<void> _save(dynamic state) async {
    await state.saveSupplyRecipes(_draft!);
    if (!mounted) return;
    setState(() {
      _dirty = false;
      _saved = true;
    });
  }

  /// Real use for one recipe row: the Super AI's suggested amount with a "Use real"
  /// button, "collecting" while there is not enough history, or a note.
  Widget _realUseCell(dynamic state, SupplyRealUse? real, String itemId, double amount, String unit, bool editable) {
    const muted = TextStyle(color: kDeskMuted, fontSize: 12.5);
    if (real == null) return Text(state.tr('supRealUsePending'), style: muted);
    final suggested = real.suggestions[_sel]?[itemId];
    final item = real.items[itemId] ??
        real.items[SupplyEstimator(book: _draft!, consumables: state.consumables).resolveId(itemId)];
    if (suggested == null) {
      if (item == null) return Text(state.tr('supRealNoData'), style: muted);
      return Text(
        '${state.tr('supCollecting')}: ${item.exchanges} ${state.tr('supEmpties')} · ${real.days}/${real.minDays} ${state.tr('supDaysWord')}',
        style: muted,
      );
    }
    final diff = amount > 0 ? (suggested - amount) / amount : 0.0;
    final color = diff.abs() > 0.1 ? const Color(0xFFFBBF24) : const Color(0xFF34D399);
    return Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
      Text(
        '${state.tr('supRealValue')}: ${supplyQty(suggested)} $unit (${diff >= 0 ? '+' : ''}${(diff * 100).round()}%)',
        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13),
      ),
      if (item != null) Text('${item.exchanges} ${state.tr('supEmpties')}', style: muted),
      if (editable && (suggested - amount).abs() > 1e-9)
        OutlinedButton(
          key: ValueKey('sup_use_real_${_sel}_$itemId'),
          style: deskOutlinedStyle(const Color(0xFF34D399)),
          onPressed: () {
            _ctrls['$_sel/$itemId']?.text = supplyQty(suggested);
            _setAmount(_sel, itemId, suggested.toString());
          },
          child: Text(state.tr('supUseReal')),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    _draft ??= state.supplyRecipes;
    final book = _draft!;
    final estimator = SupplyEstimator(book: book, consumables: state.consumables);
    final lang = state.currentLang;
    final serviceItems = {for (final s in CarWashServiceItem.getInitialServiceItems()) s.id: s};

    String serviceName(String id) => serviceItems[id]?.localizedName(lang) ?? id;

    // List entries for the current tab: (id, name, sub, cost per Automobile).
    final entries = <(String, String, String, double)>[];
    if (_tab == 'svc') {
      for (final s in CarWashServiceItem.getInitialServiceItems()) {
        final r = book.serviceRecipe(s.id);
        entries.add((s.id, s.localizedName(lang), '${s.localizedCategory(lang)} · ${r.length} ${state.tr('supItems')}', estimator.costOf(r)));
      }
    } else if (_tab == 'pkg') {
      for (final k in SupplyRecipeBook.packageOrder) {
        final r = book.packageRecipe(k);
        entries.add((k, supplyGroupName(state, k), '${SupplyRecipeBook.packageServices[k]!.length} ${state.tr('supServicesWord')} · ${r.length} ${state.tr('supItems')}', estimator.costOf(r)));
      }
    } else {
      entries.add(('carpet_a', state.tr('supCarpetA'), state.tr('supPerM2'), estimator.costOf(book.other['carpet_a'] ?? const {})));
      entries.add(('carpet_b', state.tr('supCarpetB'), state.tr('supPerM2'), estimator.costOf(book.other['carpet_b'] ?? const {})));
      entries.add(('shower', state.tr('supShower'), state.tr('supPerPerson'), estimator.costOf(book.other['shower'] ?? const {})));
    }
    if (!entries.any((e) => e.$1 == _sel)) _sel = entries.first.$1;
    final sel = entries.firstWhere((e) => e.$1 == _sel);

    final isPkg = _tab == 'pkg';
    final isOther = _tab == 'oth';
    final editable = !isPkg && _sel != SupplyRecipeBook.diamondServiceId;
    final recipe = isPkg
        ? book.packageRecipe(_sel)
        : isOther
            ? (book.other[_sel] ?? const <String, double>{})
            : book.serviceRecipe(_sel);

    final list = ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: entries.map((e) {
        final on = e.$1 == _sel;
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Material(
            color: on ? const Color(0x1400E5FF) : kDeskInner,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              key: ValueKey('sup_pick_${e.$1}'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => _pick(_tab, e.$1),
              child: Container(
                constraints: const BoxConstraints(minHeight: 52),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: on ? const Color(0x7300E5FF) : Colors.transparent),
                ),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(e.$2,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                      Text(e.$3, style: const TextStyle(color: kDeskMuted, fontSize: 12.5)),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  Text(CurrencyFormatter.format(e.$4),
                      style: const TextStyle(color: Color(0xFFE2E8F0), fontWeight: FontWeight.w800, fontSize: 13.5)),
                ]),
              ),
            ),
          ),
        );
      }).toList(),
    );

    final tabs = Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: const Color(0xFF0B1220), borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          ('svc', state.tr('supTabServices'), 'srv_body_wash'),
          ('pkg', state.tr('supTabPackages'), 'pkg_silver'),
          ('oth', state.tr('supTabOther'), 'carpet_a'),
        ].map((t) {
          final on = _tab == t.$1;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Material(
                color: on ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  key: ValueKey('sup_tab_${t.$1}'),
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _pick(t.$1, t.$3),
                  child: SizedBox(
                    height: 42,
                    child: Center(
                      child: Text(t.$2,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: on ? Colors.white : kDeskMuted, fontWeight: FontWeight.w700, fontSize: 13.5)),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );

    // Recipe rows.
    final real = state.supplyRealUse;
    final rows = recipe.entries.map((e) {
      final info = estimator.info(e.key);
      final amt = e.value;
      final amountField = editable
          ? SizedBox(
              width: 92,
              height: 40,
              child: TextField(
                key: ValueKey('sup_amt_${_sel}_${e.key}'),
                controller: _ctrl('$_sel/${e.key}', amt),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: const Color(0xFF0B1220),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
                ),
                onChanged: (v) => _setAmount(_sel, e.key, v),
              ),
            )
          : Text(supplyQty(amt), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14));
      final perVehicle = isOther
          ? ''
          : '${state.tr('minibus')}: ${supplyQty(amt * book.minibusFactor)}  ·  ${state.tr('truck')}: ${supplyQty(amt * book.truckFactor)}';
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x1494A3B8)))),
        child: Wrap(
          spacing: 12,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 220, maxWidth: 320),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(info.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                if (!info.inStock)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: DeskStatusChip(
                      label: '${state.tr('supNotInStock')} · ${CurrencyFormatter.format(info.unitCostEtb)} ${state.tr('supPriceGuess')}',
                      color: const Color(0xFFFBBF24),
                    ),
                  ),
              ]),
            ),
            Row(mainAxisSize: MainAxisSize.min, children: [
              amountField,
              const SizedBox(width: 6),
              Text(info.unit, style: const TextStyle(color: kDeskMuted, fontSize: 13)),
            ]),
            if (perVehicle.isNotEmpty) Text(perVehicle, style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13)),
            Text(CurrencyFormatter.format(amt * info.unitCostEtb),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
            _realUseCell(state, real, e.key, amt, info.unit, editable),
          ],
        ),
      );
    }).toList();

    final baseCost = estimator.costOf(recipe);
    final realLine = real == null
        ? state.tr('supRealUsePending')
        : '${state.tr('supRealComputedOn')}: ${real.computedAt == null ? '—' : DateFormatter.formatCompactDate(real.computedAt!)}'
            ' · ${real.days} ${state.tr('supDaysWord')} · ${real.cars} ${state.tr('supCarsWord')}';
    final costBoxes = isOther
        ? [DeskInfoBox(label: sel.$3, value: CurrencyFormatter.format(baseCost))]
        : [
            DeskInfoBox(label: state.tr('automobile'), value: CurrencyFormatter.format(baseCost)),
            DeskInfoBox(label: state.tr('minibus'), value: CurrencyFormatter.format(baseCost * book.minibusFactor)),
            DeskInfoBox(label: state.tr('truck'), value: CurrencyFormatter.format(baseCost * book.truckFactor)),
          ];

    final corrected = !book.isStartingEstimate(_sel);
    final editor = DeskCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isPkg ? state.tr('supKindPackage') : (isOther ? state.tr('supKindOther') : state.tr('supKindService')),
            style: const TextStyle(color: kDeskMuted, fontSize: 12.5, fontWeight: FontWeight.w700, letterSpacing: .5),
          ),
          const SizedBox(height: 4),
          Row(children: [
            Expanded(
              child: Text(sel.$2, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
            ),
            if (!isPkg)
              DeskStatusChip(
                label: corrected ? state.tr('supCorrectedTag') : state.tr('supStartingTag'),
                color: corrected ? const Color(0xFF34D399) : const Color(0xFFFBBF24),
              ),
          ]),
          const SizedBox(height: 12),
          DeskInfoGrid(minItemWidth: 130, children: costBoxes),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(PhosphorIconsRegular.brain, size: 18, color: Color(0xFF34D399)),
            const SizedBox(width: 8),
            Expanded(child: Text(realLine, style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13))),
          ]),
          if (isPkg) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(state.tr('supMadeOf'), style: const TextStyle(color: kDeskMuted, fontSize: 13.5)),
              ...SupplyRecipeBook.packageServices[_sel]!.map((sid) => ActionChip(
                    label: Text(serviceName(sid)),
                    labelStyle: const TextStyle(color: Color(0xFF7FF2FF), fontWeight: FontWeight.w700, fontSize: 12.5),
                    backgroundColor: const Color(0x0F00E5FF),
                    side: const BorderSide(color: Color(0x4D00E5FF)),
                    onPressed: () => _pick('svc', sid),
                  )),
              if (SupplyRecipeBook.packageExtras.containsKey(_sel))
                DeskStatusChip(label: state.tr('supClayExtra'), color: const Color(0xFFFBBF24)),
            ]),
          ],
          const SizedBox(height: 8),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(state.tr('supNoItems'), style: const TextStyle(color: kDeskMuted)),
            ),
          ...rows,
          const SizedBox(height: 10),
          if (isPkg || _sel == SupplyRecipeBook.diamondServiceId)
            Text(state.tr('supPackageNote'), style: const TextStyle(color: kDeskMuted, fontSize: 13)),
          if (isOther) Text(state.tr('supCarpetNote'), style: const TextStyle(color: kDeskMuted, fontSize: 13)),
          if (editable) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                key: const ValueKey('sup_back_to_estimate'),
                style: deskOutlinedStyle(const Color(0xFF94A3B8)),
                onPressed: () => _backToEstimate(_sel),
                icon: const Icon(PhosphorIconsRegular.arrowCounterClockwise, size: 18),
                label: Text(state.tr('supBackToEstimate')),
              ),
            ),
          ],
        ],
      ),
    );

    Widget factorField(bool minibus) => Row(mainAxisSize: MainAxisSize.min, children: [
          Text('${state.tr(minibus ? 'minibus' : 'truck')} ×',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(width: 6),
          SizedBox(
            width: 70,
            height: 40,
            child: TextField(
              key: ValueKey(minibus ? 'sup_factor_minibus' : 'sup_factor_truck'),
              controller: _ctrl(minibus ? 'f_mini' : 'f_truck', minibus ? book.minibusFactor : book.truckFactor),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: const Color(0xFF0B1220),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
              ),
              onChanged: (v) => _setFactor(minibus, v),
            ),
          ),
        ]);

    final factors = DeskCard(
      child: Wrap(spacing: 16, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
        const DeskIconBox(icon: PhosphorIconsRegular.car, color: Color(0xFF00E5FF), size: 36),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(state.tr('supVehicleSize'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
            Text(state.tr('supVehicleHint'), style: const TextStyle(color: kDeskMuted, fontSize: 13)),
          ]),
        ),
        factorField(true),
        factorField(false),
      ]),
    );

    final saveBar = Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Color(0xFF0B1220),
        border: Border(top: BorderSide(color: Color(0x2494A3B8))),
      ),
      child: SafeArea(
        top: false,
        child: Row(children: [
          Expanded(
            child: Text(
              _saved ? state.tr('supSaved') : (_dirty ? state.tr('supChanged') : state.tr('supSaveNote')),
              style: TextStyle(
                color: _saved ? const Color(0xFF34D399) : (_dirty ? const Color(0xFFFBBF24) : kDeskMuted),
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            key: const ValueKey('sup_save'),
            style: deskFilledStyle(AppColors.primary),
            onPressed: _dirty ? () => _save(state) : null,
            icon: const Icon(PhosphorIconsRegular.check, size: 18),
            label: Text(state.tr('supSave')),
          ),
        ]),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: Colors.white,
        title: Text(state.tr('supTitleRecipes'), style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      bottomNavigationBar: saveBar,
      body: LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth >= 900;
        final banner = DeskInfoBoxNote(text: state.tr('supStartingEstimates'));
        final left = DeskCard(child: Column(children: [tabs, const SizedBox(height: 12), list]));
        return SingleChildScrollView(
          padding: EdgeInsets.all(wide ? 24 : 12),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                banner,
                const SizedBox(height: 12),
                factors,
                if (wide)
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SizedBox(width: 400, child: left),
                    const SizedBox(width: 16),
                    Expanded(child: editor),
                  ])
                else ...[left, editor],
              ]),
            ),
          ),
        );
      }),
    );
  }
}
