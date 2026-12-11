import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/models/deleted_record.dart';
import '../../domain/models/petty_cash_expense.dart';
import 'admin_glance_widgets.dart';

/// "Lists & records" tiles for the Admin and Accountant home screens, laid out like
/// the "Open details" tiles: each tile opens its list as a section.
/// Section ids: 'petty', 'showerRetail', 'deleted', and 'payrollAll' (when [includePayroll]).
List<Widget> recordsSectionTiles({
  required dynamic state,
  required bool Function(DateTime moment) inPeriod,
  required void Function(String id) onOpen,
  required String keyPrefix,
  bool includePayroll = true,
}) {
  String money(double v) => CurrencyFormatter.format(v);
  final petty = (state.pettyCashExpenses as List).cast<PettyCashExpense>().where((e) => inPeriod(e.loggedAt)).toList();
  final pettyTotal = petty.fold<double>(0, (s, e) => s + e.amount);
  final showers = (state.showerRecords as List).where((r) => inPeriod(r.recordedAt as DateTime)).length;
  final retail = (state.retailSales as List).where((r) => inPeriod(r.recordedAt as DateTime)).length;
  final deleted = (state.deletedRecords as List).cast<DeletedRecord>().where((r) => inPeriod(r.deletedAt)).toList();
  final deletedTotal = deleted.fold<double>(0, (s, r) => s + r.amount);

  return [
    if (includePayroll)
      GlanceSectionTile(
        key: ValueKey('${keyPrefix}_section_payroll_all'),
        icon: PhosphorIconsRegular.wallet,
        color: const Color(0xFFFCD34D),
        label: state.tr('payrollAllStaffTitle'),
        fact1: '${state.tr('glanceStaff')}: ${(state.staff as List).length}',
        fact2: '${state.tr('payrollSalariesPerMonth')}: ${money(state.monthlyTotalBaseSalary as double)}',
        onTap: () => onOpen('payrollAll'),
      ),
    GlanceSectionTile(
      key: ValueKey('${keyPrefix}_section_petty'),
      icon: PhosphorIconsRegular.receipt,
      color: const Color(0xFFF87171),
      label: state.tr('pettyListTitle'),
      fact1: '${state.tr('glanceEntries')}: ${petty.length}',
      fact2: '${state.tr('glanceTotalWord')}: ${money(pettyTotal)}',
      onTap: () => onOpen('petty'),
    ),
    GlanceSectionTile(
      key: ValueKey('${keyPrefix}_section_shower_retail'),
      icon: PhosphorIconsDuotone.shoppingBag,
      color: const Color(0xFF34D399),
      label: state.tr('showerRetailHistoryTitle'),
      fact1: '${state.tr('moneyKindShower')}: $showers',
      fact2: '${state.tr('moneyKindRetail')}: $retail',
      onTap: () => onOpen('showerRetail'),
    ),
    GlanceSectionTile(
      key: ValueKey('${keyPrefix}_section_deleted'),
      icon: PhosphorIconsRegular.trashSimple,
      color: const Color(0xFF94A3B8),
      label: state.tr('deletedRecordsTitle'),
      fact1: '${state.tr('glanceEntries')}: ${deleted.length}',
      fact2: '${state.tr('glanceTotalWord')}: ${money(deletedTotal)}',
      onTap: () => onOpen('deleted'),
    ),
  ];
}
