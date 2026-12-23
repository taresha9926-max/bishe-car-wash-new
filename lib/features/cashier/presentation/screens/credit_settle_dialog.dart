import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/image_picker_helper.dart';
import '../../../../core/utils/receipt_image_helper.dart';
import '../../../booking_service/domain/models/wash_booking.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';

/// Payment step of a credit car (Cashier and Manager alike): "On account – signed coupon"
/// instead of Cash / Telebirr / CBE. Shows the plate, services and total price; asks for the
/// coupon number, the driver's name and a photo of the signed coupon (all required).
class CreditSettleDialog extends StatefulWidget {
  final WashBooking booking;

  const CreditSettleDialog({super.key, required this.booking});

  static Future<void> show(BuildContext context, WashBooking booking) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => CreditSettleDialog(booking: booking),
    );
  }

  @override
  State<CreditSettleDialog> createState() => _CreditSettleDialogState();
}

class _CreditSettleDialogState extends State<CreditSettleDialog> {
  final _coupon = TextEditingController();
  final _driver = TextEditingController();
  String? _photo;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _coupon.dispose();
    _driver.dispose();
    super.dispose();
  }

  void _picked(PickedReceiptImage img) {
    final data = img.base64Data;
    if (data == null || data.isEmpty) return;
    setState(() => _photo = data);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final b = widget.booking;
    final lang = state.currentLang;
    final canSave = !_saving && _coupon.text.trim().isNotEmpty && _driver.text.trim().isNotEmpty && _photo != null;

    Widget row(String label, String value, {bool strong = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 110,
                child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
              ),
              Expanded(
                child: Text(value,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: strong ? 16 : 13,
                      fontWeight: strong ? FontWeight.w900 : FontWeight.w700,
                    )),
              ),
            ],
          ),
        );

    return AlertDialog(
      key: const Key('credit_settle_dialog'),
      backgroundColor: AppColors.surface,
      title: Row(
        children: [
          const Icon(PhosphorIconsRegular.handshake, color: Color(0xFF5EEAD4)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(state.tr('creditOnAccountTitle'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF042F2E),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF14B8A6)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    row(state.tr('creditInstitution'), b.payment.creditCustomerName ?? b.customerName),
                    row(state.tr('licensePlate'), b.licensePlate),
                    row(state.tr('creditServices'), b.localizedServiceDisplayName(lang)),
                    row(state.tr('creditTotalPrice'), CurrencyFormatter.format(b.totalPrice), strong: true),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(state.tr('creditOnAccountHelp'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5)),
              const SizedBox(height: 12),
              TextField(
                key: const Key('credit_coupon_field'),
                controller: _coupon,
                enabled: !_saving,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() => _error = null),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: const Icon(PhosphorIconsRegular.ticket, size: 18),
                  labelText: state.tr('creditCouponNumber'),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('credit_driver_field'),
                controller: _driver,
                enabled: !_saving,
                onChanged: (_) => setState(() => _error = null),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: const Icon(PhosphorIconsRegular.user, size: 18),
                  labelText: state.tr('creditDriverName'),
                ),
              ),
              const SizedBox(height: 12),
              Text('${state.tr('creditCouponPhoto')} *',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
              const SizedBox(height: 6),
              if (_photo != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    height: 140,
                    width: double.infinity,
                    child: ReceiptImageHelper.buildImage(_photo, fit: BoxFit.cover),
                  ),
                ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('credit_take_photo'),
                      onPressed: _saving ? null : () => ImagePickerHelper.takePhoto(onPicked: _picked),
                      icon: const Icon(PhosphorIconsRegular.camera, size: 15),
                      label: Text(state.tr('takePhoto'), overflow: TextOverflow.ellipsis),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('credit_upload_photo'),
                      onPressed: _saving ? null : () => ImagePickerHelper.pickImage(onPicked: _picked),
                      icon: const Icon(PhosphorIconsRegular.fileArrowUp, size: 15),
                      label: Text(state.tr('uploadPhoto'), overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, key: const Key('credit_settle_error'),
                    style: const TextStyle(color: Color(0xFFF87171), fontWeight: FontWeight.w700)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(state.tr('cancel')),
        ),
        ElevatedButton.icon(
          key: const Key('credit_settle_save'),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F766E), foregroundColor: Colors.white),
          onPressed: canSave
              ? () async {
                  setState(() {
                    _saving = true;
                    _error = null;
                  });
                  final messenger = ScaffoldMessenger.of(context);
                  final navigator = Navigator.of(context);
                  try {
                    await state.settleCreditWash(
                      bookingId: b.id,
                      couponText: _coupon.text,
                      driverName: _driver.text,
                      couponPhoto: _photo!,
                    );
                    navigator.pop();
                    messenger.showSnackBar(SnackBar(
                      backgroundColor: AppColors.statusCompleted,
                      content: Text('${state.tr('creditSettledSaved')} • ${b.licensePlate}'),
                    ));
                  } catch (e) {
                    if (!mounted) return;
                    setState(() {
                      _saving = false;
                      _error = e is StateError ? e.message : '$e';
                    });
                  }
                }
              : null,
          icon: const Icon(PhosphorIconsRegular.check, size: 16),
          label: Text(state.tr('creditSettleSave')),
        ),
      ],
    );
  }
}
