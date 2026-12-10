import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../booking_service/domain/models/payment_info.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import '../../domain/models/desk_money_row.dart';
import '../../domain/models/digital_payment_entry.dart';

/// Table of a desk's money for today, opened from the "Cash collected" or
/// "Digital money transfer" tile on the Money & Closing tab (Cashier and Manager).
/// Cash: Time · Plate · Service · Amount. Digital: grouped by method with a
/// subtotal each, plus Paid to and Status columns. A grand total closes the table.
class DeskMoneyTable extends StatelessWidget {
  final List<DeskMoneyRow> rows;
  final bool digital;

  const DeskMoneyTable({super.key, required this.rows, required this.digital});

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final lang = state.currentLang as String;
    final list = rows.where((r) => r.isCash != digital).toList();
    final total = list.fold<double>(0, (s, r) => s + r.amount);

    if (list.isEmpty) {
      return Padding(
        key: Key(digital ? 'desk_digital_table_empty' : 'desk_cash_table_empty'),
        padding: const EdgeInsets.all(10),
        child: Text(
          state.tr('moneyTableEmpty'),
          style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
        ),
      );
    }

    final headers = <String>[
      state.tr('moneyColTime'),
      state.tr('moneyColPlate'),
      state.tr('moneyColService'),
      state.tr('moneyColAmount'),
      if (digital) state.tr('moneyColMethod'),
      if (digital) state.tr('moneyColPaidTo'),
      if (digital) state.tr('moneyColStatus'),
    ];

    final tableRows = <TableRow>[_headerRow(headers)];
    if (digital) {
      final methods = <PaymentMethod>[];
      for (final r in list) {
        if (!methods.contains(r.method)) methods.add(r.method);
      }
      for (final m in methods) {
        final group = list.where((r) => r.method == m).toList();
        for (final r in group) {
          tableRows.add(_dataRow(state, lang, r, headers.length));
        }
        final sub = group.fold<double>(0, (s, r) => s + r.amount);
        tableRows.add(_totalRow(
          '${state.tr('moneySubtotal')} ${m.localizedName(lang)} (${group.length})',
          sub,
          headers.length,
          strong: false,
        ));
      }
    } else {
      for (final r in list) {
        tableRows.add(_dataRow(state, lang, r, headers.length));
      }
    }
    tableRows.add(_totalRow('${state.tr('moneyGrandTotal')} (${list.length})', total, headers.length, strong: true));

    return Container(
      key: Key(digital ? 'desk_digital_table' : 'desk_cash_table'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      padding: const EdgeInsets.all(8),
      // Fits the card width: long plates / service names wrap instead of pushing the
      // other columns off screen. Only on a very narrow phone does it scroll sideways.
      child: LayoutBuilder(
        builder: (context, constraints) {
          final minWidth = digital ? 680.0 : 420.0;
          final width = constraints.maxWidth > minWidth ? constraints.maxWidth : minWidth;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: width,
              child: Table(
                columnWidths: digital
                    ? const {
                        0: IntrinsicColumnWidth(),
                        1: FlexColumnWidth(1.3),
                        2: FlexColumnWidth(2.2),
                        3: IntrinsicColumnWidth(),
                        4: FlexColumnWidth(1.3),
                        5: FlexColumnWidth(1),
                        6: IntrinsicColumnWidth(),
                      }
                    : const {
                        0: IntrinsicColumnWidth(),
                        1: FlexColumnWidth(1.3),
                        2: FlexColumnWidth(2.2),
                        3: IntrinsicColumnWidth(),
                      },
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: tableRows,
              ),
            ),
          );
        },
      ),
    );
  }

  static const _cellPad = EdgeInsets.symmetric(horizontal: 8, vertical: 5);

  Widget _cell(String text, {Color color = AppColors.textPrimary, FontWeight weight = FontWeight.w600, bool alignEnd = false}) {
    return Padding(
      padding: _cellPad,
      child: Text(
        text,
        textAlign: alignEnd ? TextAlign.right : TextAlign.left,
        style: TextStyle(fontSize: 11.5, color: color, fontWeight: weight),
      ),
    );
  }

  TableRow _headerRow(List<String> headers) {
    return TableRow(
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.cardBorder))),
      children: [
        for (var i = 0; i < headers.length; i++)
          _cell(headers[i], color: AppColors.textSecondary, weight: FontWeight.w800, alignEnd: i == 3),
      ],
    );
  }

  TableRow _dataRow(dynamic state, String lang, DeskMoneyRow r, int columns) {
    final title = r.isSplit ? '${r.title} (${state.tr('dpSplit')})' : r.title;
    return TableRow(
      decoration: r.isHandover ? BoxDecoration(color: Colors.indigo.withValues(alpha: 0.15)) : null,
      children: [
        _cell(DateFormatter.formatTime(r.at), color: AppColors.textSecondary),
        _cell(title, weight: FontWeight.w800, color: r.isHandover ? const Color(0xFFA5B4FC) : AppColors.textPrimary),
        _cell(r.service.isEmpty ? '—' : r.service, color: AppColors.textSecondary),
        _cell(CurrencyFormatter.format(r.amount), weight: FontWeight.w800, alignEnd: true),
        if (columns > 4) _cell(r.method.localizedName(lang)),
        if (columns > 4) _cell(_accountLabel(state, r.paidToPhone)),
        if (columns > 4) _statusCell(state, r.confirmStatus),
      ],
    );
  }

  TableRow _totalRow(String label, double amount, int columns, {required bool strong}) {
    final color = strong ? AppColors.cashGreen : AppColors.textSecondary;
    return TableRow(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: strong ? AppColors.cashGreen.withValues(alpha: 0.5) : AppColors.cardBorder)),
      ),
      children: [
        _cell(''),
        _cell(label, color: color, weight: FontWeight.w900),
        _cell(''),
        _cell(CurrencyFormatter.format(amount), color: color, weight: FontWeight.w900, alignEnd: true),
        for (var i = 4; i < columns; i++) _cell(''),
      ],
    );
  }

  String _accountLabel(dynamic state, String? id) {
    if (id == null || id == DigitalPaymentEntry.noAccount) return state.tr('payGuardNoAccountTicked') as String;
    final phone = state.payGuardPhoneById(id);
    if (phone != null) return phone.displayName as String;
    return id.isEmpty ? id : '${id[0].toUpperCase()}${id.substring(1)}';
  }

  Widget _statusCell(dynamic state, String? status) {
    final s = PaymentConfirmStatus.parse(status);
    final (key, color) = switch (s) {
      PaymentConfirmStatus.confirmed => ('dpStatusConfirmed', AppColors.cashGreen),
      PaymentConfirmStatus.notReceived => ('dpStatusNotReceived', const Color(0xFFF87171)),
      PaymentConfirmStatus.pending => ('dpStatusPending', const Color(0xFFFBBF24)),
    };
    return _cell(state.tr(key) as String, color: color, weight: FontWeight.w800);
  }
}
