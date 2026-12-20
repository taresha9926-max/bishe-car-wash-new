import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/retail_sale_record.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_record.dart';

/// Wash history: one counter per service for the picked period (cars, carpets, showers,
/// shop) and the total, from the same money numbers as every screen. On a desk, "My desk
/// only" keeps just what that desk collected. Showers and shop open their entries.
class HistoryServiceCounters extends StatelessWidget {
  final dynamic state;
  final bool Function(DateTime) inPeriod;
  final bool myDeskOnly;
  final ValueChanged<bool> onMyDeskOnly;
  final VoidCallback? onCars;
  final VoidCallback? onCarpets;

  const HistoryServiceCounters({
    super.key,
    required this.state,
    required this.inPeriod,
    required this.myDeskOnly,
    required this.onMyDeskOnly,
    this.onCars,
    this.onCarpets,
  });

  @override
  Widget build(BuildContext context) {
    final String? desk = state.myDesk as String?;
    final deskOnly = desk != null && myDeskOnly;
    final scope = !deskOnly ? MoneyScope.station : (desk == 'manager' ? MoneyScope.manager : MoneyScope.cashier);
    final FinancialTotals t = state.totalsFor(inPeriod: inPeriod, scope: scope) as FinancialTotals;
    final showers = (state.showerRecordsIn(inPeriod, deskRole: deskOnly ? desk : null) as List).cast<ShowerRecord>();
    final shop = (state.retailSalesIn(inPeriod, deskRole: deskOnly ? desk : null) as List).cast<RetailSaleRecord>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (desk != null)
          Row(
            children: [
              Expanded(
                child: Text(state.tr('histMyDeskOnly') as String,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
              ),
              Switch(
                key: const ValueKey('history_my_desk_only'),
                value: myDeskOnly,
                onChanged: onMyDeskOnly,
              ),
            ],
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _tile(
              key: 'cars',
              icon: PhosphorIconsRegular.car,
              color: AppColors.primary,
              label: state.tr('histCars') as String,
              count: '${t.carsWashed}',
              money: t.carWashRevenue,
              onTap: onCars,
            ),
            _tile(
              key: 'carpets',
              icon: PhosphorIconsRegular.squaresFour,
              color: const Color(0xFF7C3AED),
              label: state.tr('histCarpets') as String,
              count: '${t.carpetsCleaned}',
              money: t.carpetRevenue,
              onTap: onCarpets,
            ),
            _tile(
              key: 'showers',
              icon: PhosphorIconsRegular.shower,
              color: const Color(0xFF0284C7),
              label: state.tr('histShowers') as String,
              count: '${t.showerUsers}',
              money: t.showerRevenue,
              onTap: () => _showList(context, state.tr('histShowerList') as String, [
                for (final r in showers)
                  _Row(
                    DateFormatter.formatDateTime(r.recordedAt),
                    '×${r.userCount} • ${r.paymentMethod.name.toUpperCase()} • ${r.recordedBy}',
                    r.totalAmount,
                  ),
              ]),
            ),
            _tile(
              key: 'shop',
              icon: PhosphorIconsRegular.shoppingBag,
              color: const Color(0xFFF59E0B),
              label: state.tr('histShop') as String,
              count: '${t.retailItems}',
              money: t.retailRevenue,
              onTap: () => _showList(context, state.tr('histShopList') as String, [
                for (final r in shop)
                  _Row(
                    DateFormatter.formatDateTime(r.recordedAt),
                    '${r.itemName} ×${r.quantity} • ${r.paymentMethod.name.toUpperCase()} • ${r.recordedBy}',
                    r.totalAmount,
                  ),
              ]),
            ),
            _tile(
              key: 'total',
              icon: PhosphorIconsRegular.coins,
              color: AppColors.statusCompleted,
              label: state.tr('histTotal') as String,
              count: '',
              money: t.grossRevenue - t.tips, // sales, as every revenue figure (tips are the washers')
            ),
          ],
        ),
      ],
    );
  }

  Widget _tile({
    required String key,
    required IconData icon,
    required Color color,
    required String label,
    required String count,
    required double money,
    VoidCallback? onTap,
  }) {
    return InkWell(
      key: ValueKey('history_count_$key'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 148,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                ),
                if (count.isNotEmpty)
                  Text(count,
                      key: ValueKey('history_count_${key}_n'),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
              ],
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(CurrencyFormatter.format(money),
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: color)),
            ),
          ],
        ),
      ),
    );
  }

  void _showList(BuildContext context, String title, List<_Row> rows) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15)),
        content: SizedBox(
          width: 420,
          child: rows.isEmpty
              ? Text(state.tr('histNothing') as String, style: const TextStyle(color: AppColors.textSecondary))
              : ListView(
                  shrinkWrap: true,
                  children: [
                    for (final r in rows)
                      ListTile(
                        dense: true,
                        title: Text(r.detail, style: const TextStyle(color: Colors.white, fontSize: 12.5)),
                        subtitle: Text(r.when, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                        trailing: Text(CurrencyFormatter.format(r.amount),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                      ),
                  ],
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('close') as String)),
        ],
      ),
    );
  }
}

class _Row {
  final String when;
  final String detail;
  final double amount;
  const _Row(this.when, this.detail, this.amount);
}
