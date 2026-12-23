import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';
import 'package:bishe_car_wash/core/widgets/super_admin_delete_dialog.dart';
import 'package:bishe_car_wash/features/admin/domain/models/deleted_record.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/retail_sale_record.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_record.dart';

bool _isManagerRole(String? role) {
  final r = (role ?? '').toLowerCase();
  return r == 'manager' || r == 'operationalmanager';
}

Widget _collapsibleShell({
  required Key key,
  required Key toggleKey,
  required IconData icon,
  required Color color,
  required String title,
  required String subtitle,
  required bool open,
  required VoidCallback onToggle,
  required Widget body,
}) {
  return Container(
    key: key,
    width: double.infinity,
    decoration: BoxDecoration(
      color: const Color(0xFF111827),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: color.withValues(alpha: 0.45), width: 1.2),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          key: toggleKey,
          borderRadius: BorderRadius.circular(16),
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white)),
                      const SizedBox(height: 2),
                      Text(subtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Icon(open ? PhosphorIconsRegular.caretUp : PhosphorIconsRegular.caretDown, color: color),
              ],
            ),
          ),
        ),
        if (open) Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 12), child: body),
      ],
    ),
  );
}

/// Admin: every shower entry and retail sale of the period, with who recorded it.
/// The Super Admin can delete one recorded by mistake (stock returned, note kept).
/// Which entries the history card lists: both (default), shop sales only or showers only.
enum ShowerRetailKind { both, retail, shower }

class ShowerRetailHistoryCard extends StatefulWidget {
  final bool Function(DateTime moment) inPeriod;
  final bool initiallyExpanded;
  final ShowerRetailKind kind;
  const ShowerRetailHistoryCard({
    super.key,
    required this.inPeriod,
    this.initiallyExpanded = false,
    this.kind = ShowerRetailKind.both,
  });

  @override
  State<ShowerRetailHistoryCard> createState() => _ShowerRetailHistoryCardState();
}

class _ShowerRetailHistoryCardState extends State<ShowerRetailHistoryCard> {
  late bool _open = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final lang = state.currentLang;
    final canDelete = state.isSuperAdmin == true;
    final kind = widget.kind;
    final retail = kind == ShowerRetailKind.shower
        ? <RetailSaleRecord>[]
        : (state.retailSales as List).cast<RetailSaleRecord>().where((r) => widget.inPeriod(r.recordedAt)).toList();
    final showers = kind == ShowerRetailKind.retail
        ? <ShowerRecord>[]
        : (state.showerRecords as List).cast<ShowerRecord>().where((r) => widget.inPeriod(r.recordedAt)).toList();
    final rows = <({String id, bool isRetail, DateTime at, String label, double amount, String method, String by, bool manager})>[
      for (final r in retail)
        (id: r.id, isRetail: true, at: r.recordedAt, label: r.quantity > 1 ? '${r.itemName} ×${r.quantity}' : r.itemName,
         amount: r.totalAmount, method: r.paymentMethod.localizedName(lang), by: r.recordedBy, manager: _isManagerRole(r.recordedByRole)),
      for (final s in showers)
        (id: s.id, isRetail: false, at: s.recordedAt, label: '${state.tr('moneyKindShower')} ×${s.userCount}',
         amount: s.totalAmount, method: s.paymentMethod.localizedName(lang), by: s.recordedBy, manager: _isManagerRole(s.recordedByRole)),
    ]..sort((a, b) => b.at.compareTo(a.at));
    final total = rows.fold<double>(0, (s, r) => s + r.amount);
    final String titleText = state.tr(switch (kind) {
      ShowerRetailKind.retail => 'shopHistoryTitle',
      ShowerRetailKind.shower => 'showerHistoryTitle',
      ShowerRetailKind.both => 'showerRetailHistoryTitle',
    });
    final retailCount = '${retail.length} ${state.tr('moneyKindRetail')}';
    final showerCount = '${showers.length} ${state.tr('moneyKindShower')}';
    final countsText = switch (kind) {
      ShowerRetailKind.retail => retailCount,
      ShowerRetailKind.shower => showerCount,
      ShowerRetailKind.both => '$retailCount • $showerCount',
    };

    return _collapsibleShell(
      key: const Key('shower_retail_history_card'),
      toggleKey: const Key('shower_retail_history_toggle'),
      icon: PhosphorIconsRegular.receipt,
      color: const Color(0xFFF59E0B),
      title: '$titleText (${rows.length})',
      subtitle: '$countsText • ${state.tr('moneyGrandTotal')}: ${CurrencyFormatter.format(total)}',
      open: _open,
      onToggle: () => setState(() => _open = !_open),
      body: rows.isEmpty
          ? Text(state.tr('moneyTableEmpty'), style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary))
          : Column(
              children: [
                for (final r in rows)
                  Container(
                    key: ValueKey('sr_row_${r.id}'),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.cardBorder))),
                    child: Row(
                      children: [
                        Icon(r.isRetail ? PhosphorIconsRegular.shoppingBag : PhosphorIconsRegular.shower,
                            size: 18, color: r.isRetail ? const Color(0xFFF59E0B) : const Color(0xFF38BDF8)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${r.label} • ${CurrencyFormatter.format(r.amount)}',
                                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white)),
                              Text('${DateFormatter.formatDateTime(r.at)} • ${r.method} • ${r.by} '
                                  '(${state.tr(r.manager ? 'byDeskManager' : 'byDeskCashier')})',
                                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        if (canDelete)
                          IconButton(
                            key: ValueKey('sr_delete_${r.id}'),
                            tooltip: state.tr('deleteRecord'),
                            icon: const Icon(PhosphorIconsRegular.trash, size: 18, color: Color(0xFFF87171)),
                            onPressed: () async {
                              final done = await SuperAdminDeleteDialog.show(
                                context,
                                title: state.tr(r.isRetail ? 'deleteRetailTitle' : 'deleteShowerTitle'),
                                lines: [
                                  '${r.label} • ${CurrencyFormatter.format(r.amount)} • ${r.method}',
                                  '${DateFormatter.formatDateTime(r.at)} • ${r.by}',
                                  if (r.isRetail) state.tr('deleteRetailStockNote'),
                                ],
                                onDelete: (reason) async => r.isRetail
                                    ? await state.superAdminDeleteRetailSale(r.id, reason: reason)
                                    : await state.superAdminDeleteShower(r.id, reason: reason),
                              );
                              if (done && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(state.tr('deleteDoneToast')), backgroundColor: AppColors.statusCompleted),
                                );
                              }
                            },
                          ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Admin and Accountant: notes of records the Super Admin deleted (who, when, what, why,
/// what was undone). Notes cannot be edited or deleted.
class DeletedRecordsCard extends StatefulWidget {
  final bool Function(DateTime moment) inPeriod;
  final bool initiallyExpanded;
  const DeletedRecordsCard({super.key, required this.inPeriod, this.initiallyExpanded = false});

  @override
  State<DeletedRecordsCard> createState() => _DeletedRecordsCardState();
}

class _DeletedRecordsCardState extends State<DeletedRecordsCard> {
  late bool _open = widget.initiallyExpanded;

  String _kindLabel(dynamic state, String kind) => state.tr(switch (kind) {
        'carpet' => 'deletedKindCarpet',
        'retail' => 'moneyKindRetail',
        'shower' => 'moneyKindShower',
        _ => 'deletedKindCar',
      }) as String;

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final notes = (state.deletedRecords as List).cast<DeletedRecord>().where((r) => widget.inPeriod(r.deletedAt)).toList();
    final total = notes.fold<double>(0, (s, r) => s + r.amount);
    return _collapsibleShell(
      key: const Key('deleted_records_card'),
      toggleKey: const Key('deleted_records_toggle'),
      icon: PhosphorIconsRegular.trash,
      color: const Color(0xFFF87171),
      title: '${state.tr('deletedRecordsTitle')} (${notes.length})',
      subtitle: '${state.tr('moneyGrandTotal')}: ${CurrencyFormatter.format(total)} • ${state.tr('deletedRecordsSub')}',
      open: _open,
      onToggle: () => setState(() => _open = !_open),
      body: notes.isEmpty
          ? Text(state.tr('deletedRecordsNone'), style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary))
          : Column(
              children: [
                for (final n in notes)
                  Container(
                    key: ValueKey('deleted_note_${n.id}'),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.cardBorder))),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${_kindLabel(state, n.kind)}: ${n.label} • ${CurrencyFormatter.format(n.amount)}'
                            '${n.paymentMethod != null ? ' • ${n.paymentMethod}' : ''}',
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white)),
                        Text('${state.tr('deletedOn')} ${DateFormatter.formatDateTime(n.deletedAt)} ${state.tr('acctBy')} ${n.deletedBy}'
                            '${n.recordAt != null ? ' • ${state.tr('deletedRecordedOn')} ${DateFormatter.formatDateTime(n.recordAt!)}' : ''}',
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('${state.tr('deleteReasonLabel')}: ${n.reason}',
                            style: const TextStyle(fontSize: 11.5, color: Color(0xFFFBBF24), fontWeight: FontWeight.w700)),
                        if (n.undone.isNotEmpty)
                          Text('${state.tr('deletedUndone')}: ${n.undone}',
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
