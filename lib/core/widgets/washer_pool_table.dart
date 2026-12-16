import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../constants/app_colors.dart';
import '../utils/currency_formatter.dart';
import '../utils/print_export_helper.dart';
import '../../features/admin/domain/models/staff_member.dart';
import '../../features/admin/domain/models/washer_pool_row.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';

/// Daily washer pool as a table (new pay rules): every paid car's washers with the
/// price, each washer's pre-commission share, tip and total; then every active washer's
/// totals for the day. Shared by the Cashier and Operational Manager desks (their own
/// collections) and the Admin / Accountant (whole day).
class WasherPoolTable extends StatelessWidget {
  final dynamic state;
  final bool deskOnly;

  const WasherPoolTable({super.key, required this.state, this.deskOnly = true});

  static const _wTime = 64.0;
  static const _wName = 140.0;
  static const _wPlate = 90.0;
  static const _wMoney = 96.0;

  String _time(DateTime d) => DateFormatter.formatShortDateTime(d);

  Widget _cell(String text, double width, {bool bold = false, Color color = AppColors.textSecondary, TextAlign align = TextAlign.left}) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        textAlign: align,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 11.5, fontWeight: bold ? FontWeight.w800 : FontWeight.w600, color: color),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = (state.washerPoolRowsToday(deskOnly: deskOnly) as List).cast<WasherPoolRow>();
    final washers = (state.availableWashers as List).cast<StaffMember>();
    final headers = [
      state.tr('poolColTime') as String,
      state.tr('poolColWasher') as String,
      state.tr('poolColPlate') as String,
      state.tr('poolColPrice') as String,
      state.tr('poolColShare') as String,
      state.tr('poolColTip') as String,
      state.tr('poolColTotal') as String,
    ];
    final perWasher = {
      for (final w in washers)
        w.id: (
          name: w.name,
          cars: rows.where((r) => r.washerId == w.id && r.share > 0).length,
          share: rows.where((r) => r.washerId == w.id).fold<double>(0, (s, r) => s + r.share),
          tip: rows.where((r) => r.washerId == w.id).fold<double>(0, (s, r) => s + r.tip),
        ),
    };
    final totalShare = rows.fold<double>(0, (s, r) => s + r.share);
    final totalTip = rows.fold<double>(0, (s, r) => s + r.tip);

    Widget headRow(List<(String, double, TextAlign)> cols) => Row(children: [
          for (final c in cols) _cell(c.$1, c.$2, bold: true, color: AppColors.textMuted, align: c.$3),
        ]);

    return Container(
      key: const ValueKey('washer_pool_table'),
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(PhosphorIconsRegular.usersThree, size: 16, color: AppColors.oromiaGold),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  state.tr('washerPoolTableTitle'),
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
                ),
              ),
              OutlinedButton.icon(
                key: const ValueKey('washer_pool_print'),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  side: const BorderSide(color: AppColors.primary),
                ),
                icon: const Icon(PhosphorIconsRegular.printer, size: 14, color: AppColors.primary),
                label: Text(state.tr('printPayroll'),
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.primary)),
                onPressed: () => PrintExportHelper.printTableReport(
                  title: state.tr('washerPoolTableTitle') as String,
                  subtitle: 'BISHE Auto Care • ${_time(DateTime.now())}',
                  headers: headers,
                  rows: [
                    for (final r in rows)
                      [
                        _time(r.at),
                        r.washerName,
                        r.plate,
                        CurrencyFormatter.format(r.pricePaid),
                        CurrencyFormatter.format(r.share),
                        CurrencyFormatter.format(r.tip),
                        CurrencyFormatter.format(r.total),
                      ],
                    for (final e in perWasher.values)
                      [
                        state.tr('poolTotalsRow') as String,
                        e.name,
                        '${e.cars}',
                        '',
                        CurrencyFormatter.format(e.share),
                        CurrencyFormatter.format(e.tip),
                        CurrencyFormatter.format(e.share + e.tip),
                      ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            state.tr('washerPoolTableSub'),
            style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                headRow([
                  (headers[0], _wTime, TextAlign.left),
                  (headers[1], _wName, TextAlign.left),
                  (headers[2], _wPlate, TextAlign.left),
                  (headers[3], _wMoney, TextAlign.right),
                  (headers[4], _wMoney, TextAlign.right),
                  (headers[5], _wMoney, TextAlign.right),
                  (headers[6], _wMoney, TextAlign.right),
                ]),
                const Divider(height: 10),
                if (rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(state.tr('washerPoolEmpty'),
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                  ),
                for (final r in rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(children: [
                      _cell(_time(r.at), _wTime),
                      _cell(r.washerName, _wName, color: AppColors.textPrimary, bold: true),
                      _cell(r.plate, _wPlate),
                      _cell(CurrencyFormatter.format(r.pricePaid), _wMoney, align: TextAlign.right),
                      _cell(CurrencyFormatter.format(r.share), _wMoney, align: TextAlign.right, color: AppColors.textPrimary),
                      _cell(CurrencyFormatter.format(r.tip), _wMoney, align: TextAlign.right, color: AppColors.oromiaGold),
                      _cell(CurrencyFormatter.format(r.total), _wMoney, align: TextAlign.right, bold: true, color: AppColors.statusCompleted),
                    ]),
                  ),
                const Divider(height: 14),
                // Every active washer's totals for the day.
                headRow([
                  (state.tr('poolColWasher') as String, _wTime + _wName, TextAlign.left),
                  (state.tr('poolColCars') as String, _wPlate, TextAlign.left),
                  ('', _wMoney, TextAlign.right),
                  (headers[4], _wMoney, TextAlign.right),
                  (headers[5], _wMoney, TextAlign.right),
                  (headers[6], _wMoney, TextAlign.right),
                ]),
                const Divider(height: 10),
                for (final e in perWasher.entries)
                  Padding(
                    key: ValueKey('pool_total_${e.key}'),
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(children: [
                      _cell(e.value.name, _wTime + _wName, color: AppColors.textPrimary, bold: true),
                      _cell('${e.value.cars}', _wPlate),
                      _cell('', _wMoney),
                      _cell(CurrencyFormatter.format(e.value.share), _wMoney, align: TextAlign.right, color: AppColors.textPrimary),
                      _cell(CurrencyFormatter.format(e.value.tip), _wMoney, align: TextAlign.right, color: AppColors.oromiaGold),
                      _cell(CurrencyFormatter.format(e.value.share + e.value.tip), _wMoney,
                          align: TextAlign.right, bold: true, color: AppColors.statusCompleted),
                    ]),
                  ),
                const Divider(height: 10),
                Row(children: [
                  _cell(state.tr('payrollTotals') as String, _wTime + _wName, bold: true, color: AppColors.textPrimary),
                  _cell('', _wPlate),
                  _cell('', _wMoney),
                  _cell(CurrencyFormatter.format(totalShare), _wMoney, align: TextAlign.right, bold: true, color: AppColors.textPrimary),
                  _cell(CurrencyFormatter.format(totalTip), _wMoney, align: TextAlign.right, bold: true, color: AppColors.oromiaGold),
                  _cell(CurrencyFormatter.format(totalShare + totalTip), _wMoney,
                      align: TextAlign.right, bold: true, color: AppColors.statusCompleted),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
