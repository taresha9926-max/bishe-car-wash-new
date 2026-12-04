import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/core/widgets/desk_ui.dart';
import 'package:bishe_car_wash/features/admin/presentation/widgets/admin_glance_widgets.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/supply_recipe.dart';

const Color _kOk = Color(0xFF34D399);
const Color _kMore = Color(0xFFFBBF24);
const Color _kLess = Color(0xFF60A5FA);
const Color _kGrey = Color(0xFF64748B);

/// Quantity with sensible decimals (0.045, 1.25, 12.5).
String supplyQty(double v) {
  if (v.abs() >= 10) return v.toStringAsFixed(1);
  if (v.abs() >= 1) return v.toStringAsFixed(2);
  var s = v.toStringAsFixed(3);
  while (s.contains('.') && (s.endsWith('0') || s.endsWith('.'))) {
    s = s.substring(0, s.length - 1);
  }
  return s.isEmpty ? '0' : s;
}

/// Display name of a work group ('pkg_gold', 'custom', 'carpet', 'shower').
String supplyGroupName(dynamic state, String key) {
  switch (key) {
    case 'custom':
      return state.tr('supCustomGroup') as String;
    case 'carpet':
      return state.tr('supCarpetGroup') as String;
    case 'shower':
      return state.tr('supShower') as String;
  }
  final name = state.tr('${key}_name') as String;
  return name == '${key}_name' ? key : name;
}

String _groupCount(dynamic state, SupplyWorkGroup g) {
  if (g.key == 'carpet') return '${supplyQty(g.count)} m²';
  return g.count.round().toString();
}

/// Storekeeper: expected supplies (recipes × finished work) against supplies
/// really used (empties returned for full ones).
class SupplyCheckPanel extends StatelessWidget {
  final dynamic state;
  final bool Function(DateTime) inPeriod;
  final String periodLabel;
  final bool isMobile;

  const SupplyCheckPanel({
    super.key,
    required this.state,
    required this.inPeriod,
    required this.periodLabel,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    final SupplyEstimate est = state.supplyEstimateFor(inPeriod) as SupplyEstimate;
    final Map<String, double> used = state.suppliesUsedFor(inPeriod) as Map<String, double>;
    final SupplyEstimator estimator = state.supplyEstimator as SupplyEstimator;

    final ids = <String>{...est.expectedUse.keys, ...used.keys};
    var expectedValue = 0.0;
    var usedValue = 0.0;
    var moreCount = 0;
    final rows = <_CheckRow>[];
    for (final id in ids) {
      final info = estimator.info(id);
      final e = est.expectedUse[id] ?? 0;
      final u = used[id] ?? 0;
      if (!info.inStock) {
        rows.add(_CheckRow(info, e, null, null, -1));
        continue;
      }
      expectedValue += e * info.unitCostEtb;
      usedValue += u * info.unitCostEtb;
      final double? diff = e > 0 ? (u - e) / e : null;
      if (diff != null && diff > 0.1) moreCount++;
      rows.add(_CheckRow(info, e, u, diff, (u - e).abs() * info.unitCostEtb));
    }
    rows.sort((a, b) => b.sortValue.compareTo(a.sortValue));
    final gap = usedValue - expectedValue;
    final groups = est.groups.values.toList()..sort((a, b) => b.estimatedCost.compareTo(a.estimatedCost));

    final tiles = [
      GlanceStatTile(
        icon: PhosphorIconsRegular.car,
        color: const Color(0xFF00E5FF),
        label: '${state.tr('supWorkDone')} · $periodLabel',
        textValue: '${est.cars} ${state.tr('supCarsWord')}',
        sub: '${supplyQty(est.carpetSqMeters)} m² · ${est.showerUsers} ${state.tr('supShowersWord')}',
      ),
      GlanceStatTile(
        icon: PhosphorIconsRegular.package,
        color: const Color(0xFFA5B4FC),
        label: state.tr('supExpected'),
        value: expectedValue,
        format: CurrencyFormatter.format,
        sub: state.tr('supExpectedSub'),
      ),
      GlanceStatTile(
        icon: PhosphorIconsRegular.arrowsClockwise,
        color: _kOk,
        label: state.tr('supUsed'),
        value: usedValue,
        format: CurrencyFormatter.format,
        sub: state.tr('supUsedSub'),
      ),
      GlanceStatTile(
        icon: PhosphorIconsRegular.chartBar,
        color: _kMore,
        label: state.tr('supDifference'),
        textValue: '${gap >= 0 ? '+' : '−'}${CurrencyFormatter.format(gap.abs())}',
        sub: '$moreCount ${state.tr('supItemsUsedMore')}',
      ),
    ];

    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 900;
      final medium = c.maxWidth >= 600;
      final table = DeskCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DeskSectionHeading(
              icon: PhosphorIconsRegular.listChecks,
              color: const Color(0xFF00E5FF),
              title: state.tr('supPerItem'),
              subtitle: state.tr('supLumpyNote'),
            ),
            const SizedBox(height: 12),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text(state.tr('supNoWork'), style: const TextStyle(color: kDeskMuted, fontSize: 14))),
              )
            else
              ...rows.map((r) => _CheckRowView(state: state, row: r, compact: !medium)),
          ],
        ),
      );
      final sources = DeskCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DeskSectionHeading(
              icon: PhosphorIconsRegular.info,
              color: const Color(0xFFA5B4FC),
              title: state.tr('supWhereFrom'),
              subtitle: state.tr('supWhereFromHint'),
            ),
            const SizedBox(height: 10),
            if (groups.isEmpty)
              Text(state.tr('supNoWork'), style: const TextStyle(color: kDeskMuted, fontSize: 13.5)),
            ...groups.map((g) => Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(color: kDeskInner, borderRadius: BorderRadius.circular(12)),
                  child: Row(children: [
                    Container(
                      constraints: const BoxConstraints(minWidth: 40),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00E5FF).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(_groupCount(state, g),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFF7FF2FF), fontWeight: FontWeight.w800, fontSize: 13)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(supplyGroupName(state, g.key),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13.5)),
                    ),
                    Text(CurrencyFormatter.format(g.estimatedCost),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5)),
                  ]),
                )),
            if (est.unmatchedServices > 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('${est.unmatchedServices} ${state.tr('supUnmatched')}',
                    style: const TextStyle(color: _kMore, fontSize: 12.5)),
              ),
            const SizedBox(height: 8),
            DeskInfoBoxNote(text: state.tr('supEstimateNote')),
          ],
        ),
      );
      return SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 12 : 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlanceGrid(columns: medium ? 4 : 2, children: tiles),
                const SizedBox(height: 16),
                if (wide)
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(flex: 7, child: table),
                    const SizedBox(width: 14),
                    Expanded(flex: 4, child: sources),
                  ])
                else ...[table, sources],
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _CheckRow {
  final SupplyItemInfo info;
  final double expected;
  final double? used;
  final double? diff;
  final double sortValue;
  _CheckRow(this.info, this.expected, this.used, this.diff, this.sortValue);
}

class _CheckRowView extends StatelessWidget {
  final dynamic state;
  final _CheckRow row;
  final bool compact;
  const _CheckRowView({required this.state, required this.row, required this.compact});

  @override
  Widget build(BuildContext context) {
    final info = row.info;
    final Color color;
    final String status;
    if (row.used == null) {
      color = _kGrey;
      status = state.tr('supNotInStock');
    } else if (row.diff == null) {
      color = _kMore;
      status = state.tr('supNotInRecipe');
    } else if (row.diff! > 0.1) {
      color = _kMore;
      status = state.tr('supMore');
    } else if (row.diff! < -0.1) {
      color = _kLess;
      status = state.tr('supLess');
    } else {
      color = _kOk;
      status = state.tr('supOnTrack');
    }
    final pct = row.diff == null ? '' : '${row.diff! > 0 ? '+' : ''}${(row.diff! * 100).round()}%';
    final unit = info.unit;
    final bar = SizedBox(
      height: 10,
      child: LayoutBuilder(builder: (context, c) {
        final half = c.maxWidth / 2;
        final double d = (row.diff ?? 0.0).clamp(-0.5, 0.5).toDouble();
        final w = half * (d.abs() / 0.5);
        return Stack(children: [
          Container(decoration: BoxDecoration(color: kDeskInner, borderRadius: BorderRadius.circular(99))),
          Positioned(left: half - 1, top: 0, bottom: 0, child: Container(width: 2, color: const Color(0xFF475569))),
          Positioned(
            left: d >= 0 ? half : half - w,
            top: 0,
            bottom: 0,
            child: Container(width: w, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99))),
          ),
        ]);
      }),
    );
    final chip = DeskStatusChip(label: status, color: color);
    final figures = Text(
      '${state.tr('supColExpected')}: ${supplyQty(row.expected)} $unit   ·   ${state.tr('supColUsed')}: ${row.used == null ? '—' : '${supplyQty(row.used!)} $unit'}',
      style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x1494A3B8)))),
      child: compact
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(info.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                ),
                chip,
              ]),
              const SizedBox(height: 4),
              figures,
              if (row.diff != null) ...[
                const SizedBox(height: 6),
                Row(children: [
                  Expanded(child: bar),
                  const SizedBox(width: 8),
                  Text(pct, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13)),
                ]),
              ],
            ])
          : Row(children: [
              Expanded(
                flex: 5,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(info.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 2),
                  figures,
                ]),
              ),
              const SizedBox(width: 12),
              Expanded(flex: 3, child: row.diff == null ? const SizedBox.shrink() : bar),
              SizedBox(
                width: 56,
                child: Text(pct,
                    textAlign: TextAlign.right,
                    style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13.5)),
              ),
              const SizedBox(width: 12),
              SizedBox(width: 170, child: Align(alignment: Alignment.centerLeft, child: chip)),
            ]),
    );
  }
}

/// Amber note box for estimate disclaimers.
class DeskInfoBoxNote extends StatelessWidget {
  final String text;
  const DeskInfoBoxNote({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _kMore.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kMore.withValues(alpha: 0.3)),
      ),
      child: Text(text, style: const TextStyle(color: _kMore, fontSize: 12.5, height: 1.35)),
    );
  }
}

/// Accountant: estimated supplies cost of the work in a period, per package.
class SupplyCostPanel extends StatelessWidget {
  final dynamic state;
  final bool Function(DateTime) inPeriod;
  final String periodLabel;
  final bool isMobile;

  const SupplyCostPanel({
    super.key,
    required this.state,
    required this.inPeriod,
    required this.periodLabel,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    final SupplyEstimate est = state.supplyEstimateFor(inPeriod) as SupplyEstimate;
    final Map<String, double> used = state.suppliesUsedFor(inPeriod) as Map<String, double>;
    final SupplyEstimator estimator = state.supplyEstimator as SupplyEstimator;
    var usedValue = 0.0;
    used.forEach((id, q) => usedValue += q * estimator.info(id).unitCostEtb);

    final rev = est.revenue;
    final cost = est.estimatedCost;
    final share = rev > 0 ? cost / rev : 0.0;
    final groups = est.groups.values.toList()..sort((a, b) => b.estimatedCost.compareTo(a.estimatedCost));

    final tiles = [
      GlanceStatTile(
        icon: PhosphorIconsRegular.money,
        color: const Color(0xFF00E5FF),
        label: '${state.tr('supRevenue')} · $periodLabel',
        value: rev,
        format: CurrencyFormatter.format,
        sub: state.tr('supRevenueSub'),
      ),
      GlanceStatTile(
        icon: PhosphorIconsRegular.package,
        color: const Color(0xFFA5B4FC),
        label: state.tr('supExpected'),
        value: cost,
        format: CurrencyFormatter.format,
        sub: state.tr('supFromRecipes'),
      ),
      GlanceStatTile(
        icon: PhosphorIconsRegular.percent,
        color: _kMore,
        label: state.tr('supShare'),
        textValue: '${(share * 100).toStringAsFixed(1)}%',
        sub: state.tr('supShareSub'),
      ),
      GlanceStatTile(
        icon: PhosphorIconsRegular.wallet,
        color: _kOk,
        label: state.tr('supAfter'),
        value: rev - cost,
        format: CurrencyFormatter.format,
        sub: state.tr('supAfterSub'),
      ),
    ];

    return LayoutBuilder(builder: (context, c) {
      final medium = c.maxWidth >= 600;
      return SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 12 : 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlanceGrid(columns: medium ? 4 : 2, children: tiles),
                const SizedBox(height: 16),
                DeskCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DeskSectionHeading(
                        icon: PhosphorIconsRegular.chartBar,
                        color: const Color(0xFF34D399),
                        title: state.tr('supPerGroup'),
                        subtitle: state.tr('supShareBarHint'),
                      ),
                      const SizedBox(height: 12),
                      if (groups.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: Text(state.tr('supNoWork'), style: const TextStyle(color: kDeskMuted))),
                        ),
                      ...groups.map((g) => _CostRowView(state: state, group: g, compact: !medium)),
                    ],
                  ),
                ),
                DeskCard(
                  child: Row(children: [
                    const DeskIconBox(icon: PhosphorIconsRegular.arrowsClockwise, color: _kOk, size: 36),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${state.tr('supUsedLine')}: ${CurrencyFormatter.format(usedValue)}',
                        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ]),
                ),
                DeskInfoBoxNote(text: state.tr('supEstimateNote')),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _CostRowView extends StatelessWidget {
  final dynamic state;
  final SupplyWorkGroup group;
  final bool compact;
  const _CostRowView({required this.state, required this.group, required this.compact});

  @override
  Widget build(BuildContext context) {
    final g = group;
    final share = g.revenue > 0 ? g.estimatedCost / g.revenue : 0.0;
    final color = share > 0.15 ? _kMore : (share > 0.08 ? const Color(0xFFA5B4FC) : _kOk);
    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: LinearProgressIndicator(
        value: (share * 3).clamp(0.0, 1.0).toDouble(),
        minHeight: 10,
        backgroundColor: kDeskInner,
        valueColor: AlwaysStoppedAnimation(color),
      ),
    );
    final name = Text(supplyGroupName(state, g.key),
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14));
    final figures = Text(
      '${state.tr('supColDone')}: ${_groupCount(state, g)}   ·   ${state.tr('supRevenue')}: ${CurrencyFormatter.format(g.revenue)}   ·   ${state.tr('supColEstCost')}: ${CurrencyFormatter.format(g.estimatedCost)}',
      style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
    );
    final pct = Text('${(share * 100).round()}%', style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13.5));
    final after = Text(CurrencyFormatter.format(g.revenue - g.estimatedCost),
        style: const TextStyle(color: Color(0xFF6EE7B7), fontWeight: FontWeight.w800, fontSize: 14));
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x1494A3B8)))),
      child: compact
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              name,
              const SizedBox(height: 4),
              figures,
              const SizedBox(height: 6),
              Row(children: [Expanded(child: bar), const SizedBox(width: 8), pct]),
              const SizedBox(height: 4),
              Row(children: [
                Text('${state.tr('supAfter')}: ', style: const TextStyle(color: kDeskMuted, fontSize: 13)),
                after,
              ]),
            ])
          : Row(children: [
              Expanded(flex: 5, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [name, const SizedBox(height: 2), figures])),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: bar),
              const SizedBox(width: 8),
              SizedBox(width: 44, child: pct),
              SizedBox(width: 120, child: Align(alignment: Alignment.centerRight, child: after)),
            ]),
    );
  }
}
