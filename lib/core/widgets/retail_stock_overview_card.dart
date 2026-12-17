import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_desk_line.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_item.dart';

/// Shop stock for everyone who needs to see it (Cashier, Manager, Admin, Accountant): per
/// item what is in the store and what each desk holds on its stock card, and the shortages
/// recorded at closings. Read only; the Storekeeper hands the items out.
class RetailStockOverviewCard extends StatelessWidget {
  final dynamic state;
  final bool initiallyExpanded;
  const RetailStockOverviewCard({super.key, required this.state, this.initiallyExpanded = false});

  @override
  Widget build(BuildContext context) {
    String t(String k) => state.tr(k) as String;
    final items = state.allRetailItems as List<RetailItem>;
    final shortages = state.retailShortages as List<RetailDeskLine>;
    final outCount = items.where((i) => (state.retailStoreStock(i.id) as int) <= 0).length;
    return Container(
      key: const Key('retail_stock_overview'),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          leading: const Icon(PhosphorIconsRegular.shoppingBag, color: Color(0xFFF59E0B), size: 22),
          title: Text('${t('rdOverviewTitle')} (${items.length})',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5)),
          subtitle: Text(
            outCount > 0 ? '$outCount ${t('outOfStock')}' : t('healthyStock'),
            style: TextStyle(color: outCount > 0 ? Colors.redAccent : Colors.green, fontSize: 12, fontWeight: FontWeight.w700),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          children: [
            Row(
              children: [
                Expanded(child: Text(t('rdItemWord'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 11))),
                SizedBox(width: 62, child: Text(t('rdInStore'), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11))),
                SizedBox(width: 62, child: Text(t('rdCashier'), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11))),
                SizedBox(width: 62, child: Text(t('rdManager'), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11))),
              ],
            ),
            const Divider(color: AppColors.cardBorder, height: 10),
            for (final i in items)
              Padding(
                key: Key('retail_overview_${i.id}'),
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(i.localizedName(state.currentLang),
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                    ),
                    _cell(state.retailStoreStock(i.id) as int, warn: true),
                    _cell(state.retailOnDesk('cashier', i.id) as int),
                    _cell(state.retailOnDesk('manager', i.id) as int),
                  ],
                ),
              ),
            if (shortages.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(t('rdShortages'), style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w800, fontSize: 12)),
              for (final l in shortages)
                Text(
                  '${l.desk == 'manager' ? t('rdManager') : t('rdCashier')} • ${l.itemName}: ${l.shortage} ${t('rdShortWord')} (${CurrencyFormatter.format(l.shortageCost)})',
                  style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                ),
            ],
          ],
        ),
      ),
      ),
    );
  }

  Widget _cell(int v, {bool warn = false}) => SizedBox(
        width: 62,
        child: Text('$v',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: (warn && v <= 0) ? Colors.redAccent : Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
            )),
      );
}
