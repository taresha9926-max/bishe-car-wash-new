import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/core/utils/image_picker_helper.dart';
import 'package:bishe_car_wash/core/utils/print_export_helper.dart';
import 'package:bishe_car_wash/core/utils/receipt_image_helper.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';

/// Tips payroll on paper: the desk prints it, pays each washer in cash, the washers sign,
/// and the desk uploads a photo of the signed sheet. Shared by the Cashier and Manager.
class TipSheetHelpers {

  /// Prints the desk's unpaid tips: washer, amount, and an empty signature column.
  static void printTipsPayroll(dynamic state, String desk) {
    final tips = (state.unpaidTipsByWasher(desk) as Map).cast<String, double>();
    final today = (state.unpaidTipsByWasher(desk, onlyToday: true) as Map).cast<String, double>();
    final now = DateTime.now();
    final total = tips.values.fold<double>(0, (a, b) => a + b);
    final todayTotal = today.values.fold<double>(0, (a, b) => a + b);
    final hasEarlier = total - todayTotal > 0.5;
    PrintExportHelper.printTableReport(
      title: state.tr('tipSheetPrintTitle') as String,
      subtitle: 'BISHE Auto Care • ${state.tr(desk == 'manager' ? 'byDeskManager' : 'byDeskCashier')} • '
          '${DateFormatter.formatDate(now)}',
      headers: [
        state.tr('poolColWasher') as String,
        if (hasEarlier) state.tr('closingTipsThisShift') as String,
        if (hasEarlier) state.tr('closingTipsEarlierUnpaid') as String,
        state.tr('poolColTip') as String,
        state.tr('tipSheetSignature') as String,
      ],
      rows: [
        for (final e in tips.entries)
          [
            state.washerNamesFor([e.key]) as String,
            if (hasEarlier) CurrencyFormatter.format(today[e.key] ?? 0.0),
            if (hasEarlier) CurrencyFormatter.format(e.value - (today[e.key] ?? 0.0)),
            CurrencyFormatter.format(e.value),
            '______________________',
          ],
        [
          state.tr('moneyGrandTotal') as String,
          if (hasEarlier) CurrencyFormatter.format(todayTotal),
          if (hasEarlier) CurrencyFormatter.format(total - todayTotal),
          CurrencyFormatter.format(total),
          '',
        ],
      ],
    );
  }

  /// "Mark tips paid": shows the tips per washer, Print, and the required photo upload.
  static Future<void> showMarkTipsPaidDialog(BuildContext context, dynamic state, String desk) async {
    String? image;
    String? imageName;
    var saving = false;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          final tips = (state.unpaidTipsByWasher(desk) as Map).cast<String, double>();
          final total = tips.values.fold<double>(0, (a, b) => a + b);
          return AlertDialog(
            backgroundColor: const Color(0xFF1E293B),
            title: Text(state.tr('tipSheetMarkPaidTitle') as String,
                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(state.tr('tipSheetMarkPaidSub') as String,
                        style: const TextStyle(fontSize: 11.5, color: Colors.white70)),
                    const SizedBox(height: 10),
                    for (final e in tips.entries)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(state.washerNamesFor([e.key]) as String,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5)),
                            ),
                            Text(CurrencyFormatter.format(e.value),
                                style: const TextStyle(color: Color(0xFFFCD34D), fontWeight: FontWeight.w800, fontSize: 12.5)),
                          ],
                        ),
                      ),
                    const Divider(color: AppColors.cardBorder),
                    Row(
                      children: [
                        Expanded(
                          child: Text(state.tr('moneyGrandTotal') as String,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                        ),
                        Text(CurrencyFormatter.format(total),
                            style: const TextStyle(color: Color(0xFFFCD34D), fontWeight: FontWeight.w900)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      key: const Key('tip_sheet_print'),
                      onPressed: () => printTipsPayroll(state, desk),
                      icon: const Icon(PhosphorIconsRegular.printer, size: 16, color: Colors.white),
                      label: Text(state.tr('tipSheetPrint') as String, style: const TextStyle(color: Colors.white)),
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.cardBorder)),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      key: const Key('tip_sheet_upload'),
                      onTap: () => ImagePickerHelper.pickImage(onPicked: (img) {
                        setLocal(() {
                          image = img.base64Data;
                          imageName = img.name;
                        });
                      }),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: image != null ? AppColors.cashGreen.withValues(alpha: 0.12) : Colors.red.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: image != null ? AppColors.cashGreen : Colors.redAccent),
                        ),
                        child: Row(
                          children: [
                            Icon(image != null ? PhosphorIconsRegular.checkCircle : PhosphorIconsRegular.camera,
                                color: image != null ? AppColors.cashGreen : Colors.redAccent, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(imageName ?? (state.tr('tipSheetUploadRequired') as String),
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: image != null ? AppColors.cashGreen : Colors.redAccent)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(state.tr('cancel') as String, style: const TextStyle(color: Colors.white70)),
              ),
              FilledButton(
                key: const Key('tip_sheet_confirm'),
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFCD34D), foregroundColor: Colors.black),
                onPressed: (saving || image == null || tips.isEmpty)
                    ? null
                    : () async {
                        setLocal(() => saving = true);
                        final sheet = await state.markTipsPaidWithSheet(desk: desk, sheetImage: image!);
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(state.tr(sheet != null ? 'tipSheetSaved' : 'tipSheetNothing') as String),
                            backgroundColor: sheet != null ? AppColors.cashGreen : Colors.orange,
                          ));
                        }
                      },
                child: Text(state.tr('tipSheetConfirm') as String, style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Opens the photo of a signed sheet (loaded only now).
  static Future<void> showSheetPhoto(BuildContext context, dynamic state, String sheetId) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF1E293B),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 640),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(state.tr('tipSheetPhoto') as String,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                  ),
                  IconButton(
                    icon: const Icon(PhosphorIconsRegular.x, color: Colors.white70, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Flexible(
                child: FutureBuilder<String?>(
                  future: state.tipSheetImage(sheetId) as Future<String?>,
                  builder: (c, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return const Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator());
                    }
                    return ReceiptImageHelper.buildImage(
                      snap.data,
                      fit: BoxFit.contain,
                      fallback: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(state.tr('noReceiptImageAvailable') as String, style: const TextStyle(color: Colors.white70)),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
