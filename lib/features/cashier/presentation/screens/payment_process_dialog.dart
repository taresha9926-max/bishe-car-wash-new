import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/receipt_ocr_service.dart';
import '../../../../core/utils/auto_care_assets.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/image_picker_helper.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../auth_roles/domain/models/user_role.dart';
import '../../../booking_service/domain/models/payment_info.dart';
import '../../../booking_service/domain/models/wash_booking.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import '../../domain/models/sentinel_config.dart';
import '../widgets/payguard_target_accounts.dart';
import '../widgets/loyalty_badge_card.dart';
import 'credit_settle_dialog.dart';

class PaymentProcessDialog extends StatefulWidget {
  final WashBooking booking;

  const PaymentProcessDialog({
    super.key,
    required this.booking,
  });

  static Future<void> show(BuildContext context, WashBooking booking) {
    // A credit car is settled on account with a signed coupon, never with cash or digital.
    if (booking.payment.isCredit) return CreditSettleDialog.show(context, booking);
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PaymentProcessDialog(booking: booking),
    );
  }

  @override
  State<PaymentProcessDialog> createState() => _PaymentProcessDialogState();
}

class _PaymentProcessDialogState extends State<PaymentProcessDialog> {
  late PaymentMethod _selectedMethod;
  final _refCodeController = TextEditingController();
  final _tipController = TextEditingController();
  /// Amount the customer actually paid; above the negotiated price it is a tip.
  final _receivedController = TextEditingController();
  /// Washers ticked for the tip (shared equally).
  final Set<String> _tipWasherIds = {};
  final _splitCashController = TextEditingController();
  final _splitDigitalController = TextEditingController();

  bool _isProcessing = false;
  bool _isSplitPayment = false;
  /// PayGuard phone ticked as the one the customer paid to ('manager' / 'brighten'); saved with the payment.
  String? _paidToPhone;
  bool _isScanningReceipt = false;
  String? _uploadedScreenshotName;
  String? _screenshotBase64;
  double _tipAmount = 0.0;
  String _overpaymentAction = 'refund_cash'; // 'refund_cash' or 'washer_tip'

  @override
  void initState() {
    super.initState();
    _selectedMethod = widget.booking.payment.method == PaymentMethod.cash
        ? PaymentMethod.cash
        : widget.booking.payment.method;
    _tipAmount = widget.booking.payment.tipAmount;
    if (_tipAmount > 0) {
      _tipController.text = _tipAmount.toStringAsFixed(0);
    }
    _receivedController.text = (widget.booking.totalPrice + _tipAmount).toStringAsFixed(0);
    _tipWasherIds.addAll(widget.booking.tipWasherIds ?? const []);

    // Default split values if split payment is toggled
    final half = (widget.booking.totalPrice / 2).roundToDouble();
    _splitCashController.text = half.toStringAsFixed(0);
    _splitDigitalController.text = (widget.booking.totalPrice - half).toStringAsFixed(0);
  }

  /// The customer pays (part) digitally: only then can they pay more than the price
  /// (the tip). Cash payments have no amount-received box and no tip.
  bool get _receivesDigital {
    if (_isSplitPayment) return (double.tryParse(_splitDigitalController.text.trim()) ?? 0) > 0;
    return _selectedMethod != PaymentMethod.cash;
  }

  Widget _summaryRow(String label, double value, {Key? key, Color color = Colors.white}) {
    return Padding(
      key: key,
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white70)),
          ),
          Text(
            CurrencyFormatter.format(value),
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _refCodeController.dispose();
    _receivedController.dispose();
    _tipController.dispose();
    _splitCashController.dispose();
    _splitDigitalController.dispose();
    super.dispose();
  }

  void _onImageLoaded(PickedReceiptImage img) async {
    setState(() {
      _uploadedScreenshotName = img.name;
      _screenshotBase64 = img.base64Data;
    });

    // Auto-scan reference number if not manually entered
    if (_refCodeController.text.trim().isEmpty && img.base64Data != null && context.mounted) {
      final state = AppStateProvider.read(context);
      setState(() {
        _isScanningReceipt = true;
      });
      try {
        final scannedRef = await ReceiptOcrService.scanReferenceFromBase64(
          base64Image: img.base64Data!,
          askAiServer: state.askAiServer,
        );
        if (context.mounted && scannedRef != null && scannedRef.isNotEmpty) {
          setState(() {
            _refCodeController.text = scannedRef;
          });
          try {
            ScaffoldMessenger.maybeOf(context)?.showSnackBar(
              SnackBar(
                content: Text('${state.tr("autoDetectedRef")}$scannedRef'),
                backgroundColor: AppColors.cashGreen,
                duration: const Duration(seconds: 3),
              ),
            );
          } catch (_) {}
        }
      } finally {
        if (context.mounted) {
          setState(() {
            _isScanningReceipt = false;
          });
        }
      }
    }
  }

  void _pickScreenshot() {
    ImagePickerHelper.pickImage(onPicked: _onImageLoaded);
  }

  void _takePhoto() {
    ImagePickerHelper.takePhoto(onPicked: _onImageLoaded);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final liveBooking = state.bookings.where((b) => b.id == widget.booking.id).firstOrNull ?? widget.booking;
    final isAlreadyPaid = liveBooking.payment.isPaid;
    final needsWasher = !isAlreadyPaid && (state.needsWasherBeforePayment(liveBooking));
    // The price agreed at booking is final here: standard price, or the price the desk negotiated.
    final amountDue = liveBooking.totalPrice;
    final standardPrice = state.standardPriceFor(liveBooking);
    final isNegotiated = state.hasNegotiatedPrice(liveBooking);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(PhosphorIconsRegular.cashRegister, color: AppColors.primary, size: 24),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            state.tr('paymentDialogTitle'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(PhosphorIconsRegular.x),
                    onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
                  ),
                ],
              ),
              const Divider(height: 16),

              if (isAlreadyPaid)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF064E3B).withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF10B981), width: 1.5),
                  ),
                  child: Row(
                    children: [
                      const Icon(PhosphorIconsFill.checkCircle, color: Color(0xFF10B981), size: 24),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.tr('paymentAlreadyCollected'),
                              style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF10B981), fontSize: 13),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${state.tr("doubleCollectionDisabled")} (${liveBooking.payment.method.localizedName(state.currentLang)}: ${CurrencyFormatter.format(liveBooking.payment.amount)})',
                              style: const TextStyle(fontSize: 11, color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // Amount Due Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AutoCareAssets.buildPhotoThumbnail(
                          imageUrl: widget.booking.isCarpet
                              ? (widget.booking.carpetType == 'type_b' ? AutoCareAssets.carpetTypeBUrl : AutoCareAssets.carpetTypeAUrl)
                              : AutoCareAssets.carSedanUrl,
                          width: 36,
                          height: 36,
                          borderRadius: 8,
                          fallbackIcon: widget.booking.isCarpet ? PhosphorIconsRegular.rug : PhosphorIconsRegular.car,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            widget.booking.isCarpet
                                ? '${state.tr("carpetService")}: ${widget.booking.carpetType == "type_b" ? state.tr("carpetTypeB") : state.tr("carpetTypeA")}'
                                : '${state.tr("licensePlate")}: ${widget.booking.licensePlate}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      CurrencyFormatter.format(amountDue + _tipAmount, showDecimals: true),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      widget.booking.isCarpet
                          ? '${widget.booking.carpetAreaSqMeters ?? 0.0} m² (${widget.booking.carpetDimensions ?? ""}) • ${widget.booking.serviceType.localizedName(state.currentLang)}'
                          : '${widget.booking.package.localizedName(state.currentLang)} • ${widget.booking.carType.localizedName(state.currentLang)}',
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Final price (read only): standard price, and the negotiated price if the desk set one.
              Container(
                key: const ValueKey('payment_final_price_box'),
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(PhosphorIconsRegular.lockKey, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            state.tr('finalPriceLocked'),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _priceLine(state.tr('standardPriceLabel'), standardPrice, strike: isNegotiated),
                    if (isNegotiated) ...[
                      const SizedBox(height: 3),
                      _priceLine(
                        '${state.tr('negotiatedPriceLabel')}'
                        '${(liveBooking.priceSetBy ?? '').isNotEmpty ? ' (${liveBooking.priceSetBy})' : ''}',
                        amountDue,
                        highlight: true,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Amount received (digital payments only): above the price it is a tip for the
              // washers ticked here (shared equally), paid to them in cash at closing.
              if (_receivesDigital) ...[
              Container(
                key: const ValueKey('payment_received_box'),
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFCD34D)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            state.tr('priceToPayLabel'),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFFCD34D)),
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(amountDue),
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      state.tr('amountReceivedLabel'),
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Colors.white70),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      key: const ValueKey('payment_amount_received'),
                      controller: _receivedController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: const Color(0xFF0F172A),
                        prefixText: 'ETB  ',
                        prefixStyle: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppColors.cardBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFFCD34D)),
                        ),
                      ),
                      onChanged: (val) {
                        final received = double.tryParse(val.trim()) ?? amountDue;
                        setState(() {
                          _tipAmount = received > amountDue ? (received - amountDue).roundToDouble() : 0.0;
                          _tipController.text = _tipAmount > 0 ? _tipAmount.toStringAsFixed(0) : '';
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(PhosphorIconsRegular.handHeart, size: 16, color: Color(0xFFFCD34D)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            state.tr('washersTip'),
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFFFCD34D)),
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(_tipAmount),
                          key: const ValueKey('payment_tip_amount'),
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.white),
                        ),
                      ],
                    ),
                    if (_tipAmount > 0) ...[
                      const SizedBox(height: 6),
                      Text(
                        state.tr('tipWashersPrompt'),
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white70),
                      ),
                      for (final w in (state.availableWashers as List)
                          .where((w) => liveBooking.assignedWasherIdList.contains(w.id)))
                        CheckboxListTile(
                          key: ValueKey('tip_washer_${w.id}'),
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: const Color(0xFFFCD34D),
                          checkColor: Colors.black,
                          side: const BorderSide(color: Colors.white70),
                          value: _tipWasherIds.contains(w.id),
                          title: Text(
                            w.name as String,
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                          onChanged: (v) => setState(() {
                            if (v == true) {
                              _tipWasherIds.add(w.id as String);
                            } else {
                              _tipWasherIds.remove(w.id);
                            }
                          }),
                        ),
                    ],
                    // Summary: everything the customer paid and what each assigned washer gets.
                    const Divider(height: 18, color: AppColors.cardBorder),
                    _summaryRow(state.tr('priceToPayLabel'), amountDue),
                    _summaryRow(state.tr('paymentCustomerPaid'), amountDue + _tipAmount, key: const ValueKey('payment_customer_paid')),
                    _summaryRow(state.tr('washersTip'), _tipAmount, color: const Color(0xFFFCD34D)),
                    const SizedBox(height: 8),
                    Text(
                      state.tr('paymentWashersShareTitle'),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Builder(builder: (_) {
                      final assigned = (state.availableWashers as List)
                          .where((w) => liveBooking.assignedWasherIdList.contains(w.id))
                          .toList();
                      if (assigned.isEmpty) {
                        return Text(state.tr('paymentNeedsWasher'),
                            style: const TextStyle(fontSize: 11, color: Colors.redAccent));
                      }
                      final share = amountDue / assigned.length;
                      final tipEach = _tipWasherIds.isEmpty ? 0.0 : _tipAmount / _tipWasherIds.length;
                      return Column(
                        children: [
                          for (final w in assigned)
                            Padding(
                              key: ValueKey('payment_share_${w.id}'),
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      w.name as String,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                                    ),
                                  ),
                                  Text(
                                    '${CurrencyFormatter.format(share)} + ${CurrencyFormatter.format(_tipWasherIds.contains(w.id) ? tipEach : 0.0)} = '
                                    '${CurrencyFormatter.format(share + (_tipWasherIds.contains(w.id) ? tipEach : 0.0))}',
                                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF34D399)),
                                  ),
                                ],
                              ),
                            ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              state.tr('paymentShareLegend'),
                              style: const TextStyle(fontSize: 10.5, color: Colors.white60),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
              ],
              const SizedBox(height: 14),

              const SizedBox(height: 14),

              // Mode Toggle: Standard Method vs Split Payment
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _isSplitPayment ? AppColors.primary : AppColors.cardBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            PhosphorIconsRegular.arrowsSplit,
                            size: 18,
                            color: _isSplitPayment ? AppColors.primary : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.tr('splitPayment'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _isSplitPayment ? Colors.white : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isSplitPayment,
                      activeColor: AppColors.primary,
                      onChanged: (val) {
                        setState(() {
                          _isSplitPayment = val;
                          if (val) {
                            final half = (amountDue / 2).roundToDouble();
                            _splitCashController.text = half.toStringAsFixed(0);
                            _splitDigitalController.text = (amountDue - half).toStringAsFixed(0);
                            if (_selectedMethod == PaymentMethod.cash) {
                              _selectedMethod = PaymentMethod.telebirr;
                            }
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),

              if (_isSplitPayment) ...[
                // Split Payment Inputs
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _splitCashController,
                        label: state.tr('cashPortion'),
                        hint: 'e.g. 200',
                        keyboardType: TextInputType.number,
                        prefixIcon: PhosphorIconsRegular.money,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomTextField(
                        controller: _splitDigitalController,
                        label: state.tr('digitalPortion'),
                        hint: 'e.g. 300',
                        keyboardType: TextInputType.number,
                        prefixIcon: PhosphorIconsRegular.deviceMobile,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Digital Channel for Split Payment:',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: _buildOption(PaymentMethod.telebirr, state.tr('payTelebirr')),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildOption(PaymentMethod.cbeBirr, state.tr('payCbeBirr')),
                    ),
                  ],
                ),
              ] else ...[
                Text(
                  state.tr('paymentMethod'),
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),

                // Payment Options
                _buildOption(PaymentMethod.cash, state.tr('payCash')),
                _buildOption(PaymentMethod.telebirr, state.tr('payTelebirr')),
                _buildOption(PaymentMethod.cbeBirr, state.tr('payCbeBirr')),
                _buildOption(PaymentMethod.bankOfAbyssinia, state.tr('payBankOfAbyssinia')),
                _buildOption(PaymentMethod.awashBank, state.tr('payAwashBank')),
                _buildOption(PaymentMethod.dashenBank, state.tr('payDashenBank')),
                _buildOption(PaymentMethod.otherBankTransfer, state.tr('payBank')),
              ],

              // Target Account Notice Banner
              if (_selectedMethod.isDigital || _isSplitPayment) ...[
                const SizedBox(height: 10),
                PayGuardTargetAccounts(
                  state: state,
                  isTelebirr: _selectedMethod == PaymentMethod.telebirr,
                  selectedId: _paidToPhone,
                  onSelected: (id) => setState(() => _paidToPhone = id),
                ),
              ],

              // Digital Payment Fields & Sentinel Live Verification
              if (_selectedMethod.isDigital || _isSplitPayment) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E2415),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.warmAmberSunset.withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    children: [
                      const Icon(PhosphorIconsRegular.shield, size: 18, color: AppColors.warmAmberSunset),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.tr('proofMandatoryNotice'),
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.amber.shade200),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: _refCodeController,
                  label: state.tr('transactionRef'),
                  hint: 'e.g. DKK0G3C37O or FT263237JRB8',
                  prefixIcon: PhosphorIconsRegular.ticket,
                  onChanged: (_) => setState(() {}),
                ),

                // Intelligent 1-Tap Auto-Suggest from Sentinel
                Builder(
                  builder: (ctx) {
                    final digitalDue = _isSplitPayment
                        ? (double.tryParse(_splitDigitalController.text.trim()) ?? 0.0)
                        : amountDue;
                    final targetProvider = _selectedMethod.name.toLowerCase();
                    final matchingIncoming = state.bankIncomingTransactions.where((tx) =>
                      tx.isUnmatched &&
                      tx.provider.toLowerCase() == targetProvider &&
                      (tx.amount - digitalDue).abs() < 1.0
                    ).firstOrNull;

                    // PayGuard on hold: no SMS suggestions; the account owner confirms by hand.
                    if (!SentinelConfig.payGuardOnHold &&
                        matchingIncoming != null &&
                        _refCodeController.text.trim().isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _refCodeController.text = matchingIncoming.refNo;
                            });
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF064E3B),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.6)),
                            ),
                            child: Row(
                              children: [
                                const Icon(PhosphorIconsRegular.starFour, color: Colors.greenAccent, size: 16),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${state.tr("detectedRecentBankSms")}: ${matchingIncoming.refNo} (ETB ${matchingIncoming.amount.toStringAsFixed(0)})',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.greenAccent),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.shade900.withValues(alpha: 0.5),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    state.tr('tapToUseRef'),
                                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.amberAccent),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                // OCR Scanning Progress indicator
                if (_isScanningReceipt) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.tr('scanningReceipt'),
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white70),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Live Bank Cross-Reference Status Banner
                Builder(
                  builder: (ctx) {
                    final cleanRef = _refCodeController.text.trim().toLowerCase();
                    if (cleanRef.isEmpty) return const SizedBox.shrink();

                    // Check duplicate receipt usage across station bookings
                    final duplicateBooking = state.bookings.where((b) =>
                      b.id != widget.booking.id &&
                      b.payment.transactionRef != null &&
                      b.payment.transactionRef!.trim().toLowerCase() == cleanRef
                    ).firstOrNull;

                    if (duplicateBooking != null) {
                      return Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF450A0A),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.redAccent, width: 1.5),
                        ),
                        child: Row(
                          children: [
                            const Icon(PhosphorIconsRegular.prohibit, color: Colors.redAccent, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '🚨 DUPLICATE RECEIPT: Already used for ${duplicateBooking.licensePlate} (${duplicateBooking.customerName})!',
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: Colors.redAccent),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // PayGuard on hold: no "verified by SMS" or "waiting for SMS" badges.
                    if (SentinelConfig.payGuardOnHold) return const SizedBox.shrink();

                    final matchedTx = state.bankIncomingTransactions
                        .where((tx) => tx.refNo.trim().toLowerCase() == cleanRef)
                        .firstOrNull;

                    if (matchedTx != null) {
                      return Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF064E3B),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.statusCompleted),
                        ),
                        child: Row(
                          children: [
                            const Icon(PhosphorIconsRegular.sealCheck, color: Colors.greenAccent, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${state.tr("bankVerifiedBadge")}: ETB ${CurrencyFormatter.format(matchedTx.amount)} (${matchedTx.payerName ?? "Customer"})',
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.greenAccent),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // No match yet
                    if (state.sentinelConfig?.enforceStrict == true) {
                      return Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.red.shade900.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.red.shade400),
                        ),
                        child: Row(
                          children: [
                            const Icon(PhosphorIconsRegular.shieldWarning, color: Colors.redAccent, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                state.tr('policyStrictMode'),
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.redAccent),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade900.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.amber.shade400),
                      ),
                      child: Row(
                        children: [
                          const Icon(PhosphorIconsRegular.hourglass, color: Colors.amberAccent, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.tr('bankPendingSmsBadge'),
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.amberAccent),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),

                // Digital Receipt Proof: Take Photo (Camera) or Upload File
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _takePhoto,
                        icon: const Icon(PhosphorIconsRegular.camera, size: 18),
                        label: Text(
                          state.tr('takePhoto'),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF0284C7),
                          side: const BorderSide(color: Color(0xFF0284C7), width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickScreenshot,
                        icon: const Icon(PhosphorIconsRegular.fileArrowUp, size: 18),
                        label: Text(
                          state.tr('uploadPhoto'),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF7C3AED),
                          side: const BorderSide(color: Color(0xFF7C3AED), width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_uploadedScreenshotName != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.cashGreen.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.cashGreen, width: 1.2),
                    ),
                    child: Row(
                      children: [
                        const Icon(PhosphorIconsFill.checkCircle, color: AppColors.cashGreen, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Attached: $_uploadedScreenshotName',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.cashGreen),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(PhosphorIconsRegular.x, size: 16, color: Colors.red),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => setState(() {
                            _uploadedScreenshotName = null;
                            _screenshotBase64 = null;
                          }),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 6),
                  Text(
                    '${state.tr("proofMandatoryNotice")} *',
                    style: TextStyle(fontSize: 10.5, color: Colors.red.shade400, fontWeight: FontWeight.w600),
                  ),
                ],
                if (_isScanningReceipt)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
                        const SizedBox(width: 8),
                        Text(state.tr('aiScanningReceipt'), style: const TextStyle(fontSize: 11, color: Colors.white70)),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 20),

              // Action Buttons
              if (isAlreadyPaid)
                CustomButton(
                  text: '${state.tr("settledPaidBadge")} (${state.tr("close")})',
                  icon: PhosphorIconsFill.checkCircle,
                  backgroundColor: const Color(0xFF064E3B),
                  onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
                )
              else ...[
                // New pay rules: no payment before at least one washer is assigned
                // (the commission and tip go only to the assigned washers).
                if (needsWasher) ...[
                  Container(
                    key: const ValueKey('payment_needs_washer'),
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.redAccent.withValues(alpha: 0.6)),
                    ),
                    child: Row(
                      children: [
                        const Icon(PhosphorIconsRegular.warning, color: Colors.redAccent, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.tr('paymentNeedsWasher'),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.redAccent),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                CustomButton(
                  text: state.tr('confirmAndPay'),
                  icon: PhosphorIconsRegular.checkCircle,
                  backgroundColor: AppColors.cashGreen,
                  isLoading: _isProcessing,
                  onPressed: (_isProcessing || isAlreadyPaid || needsWasher) ? null : () => _handlePaymentConfirm(context, amountDue),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _priceLine(String label, double value, {bool strike = false, bool highlight = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 11.5, color: highlight ? AppColors.accent : AppColors.textSecondary, fontWeight: FontWeight.w700),
          ),
        ),
        Text(
          CurrencyFormatter.format(value),
          style: TextStyle(
            fontSize: highlight ? 14 : 12.5,
            fontWeight: FontWeight.w900,
            color: highlight ? AppColors.accent : AppColors.textPrimary,
            decoration: strike ? TextDecoration.lineThrough : null,
          ),
        ),
      ],
    );
  }

  Widget _buildOption(PaymentMethod method, String label) {
    final isSelected = method == _selectedMethod;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMethod = method;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? method.color.withValues(alpha: 0.18) : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? method.color : AppColors.cardBorder,
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(method.icon, color: method.color, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? method.color : Colors.white,
                ),
              ),
            ),
            if (isSelected)
              Icon(PhosphorIconsFill.checkCircle, color: method.color, size: 18),
          ],
        ),
      ),
    );
  }

  // True from the first tap until the confirm step ends: a second tap while the reference is
  // being looked up must not start a second payment.
  bool _confirmBusy = false;

  Future<void> _handlePaymentConfirm(BuildContext context, double amount) async {
    if (_isProcessing || _confirmBusy) return;
    _confirmBusy = true;
    try {
      await _handlePaymentConfirmSteps(context, amount);
    } finally {
      _confirmBusy = false;
    }
  }

  Future<void> _handlePaymentConfirmSteps(BuildContext context, double amount) async {
    if (_isProcessing) return;

    final state = AppStateProvider.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);

    final liveBooking = state.bookings.where((b) => b.id == widget.booking.id).firstOrNull ?? widget.booking;
    if (liveBooking.payment.isPaid) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('🚨 ${state.tr("paymentAlreadyCollected")}! ${state.tr("doubleCollectionDisabled")}'),
          backgroundColor: Colors.orange.shade900,
        ),
      );
      if (context.mounted && navigator.canPop()) {
        navigator.pop();
      }
      return;
    }

    double splitCash = 0.0;
    double splitDigital = 0.0;

    if (_isSplitPayment) {
      splitCash = double.tryParse(_splitCashController.text.trim()) ?? 0.0;
      splitDigital = double.tryParse(_splitDigitalController.text.trim()) ?? 0.0;

      if ((splitCash + splitDigital - amount).abs() > 0.5) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.tr('splitTotalMismatch')),
            backgroundColor: Colors.red.shade700,
          ),
        );
        return;
      }
    }

    final isDigitalOrSplitDigital = (!_isSplitPayment && _selectedMethod.isDigital) ||
        (_isSplitPayment && splitDigital > 0);

    // The customer's photo is optional; the account the customer paid to must be ticked,
    // so that account's owner can confirm the money by hand.
    if (isDigitalOrSplitDigital && _paidToPhone == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.tr('payGuardTickAccountRequired')),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    String? refCode = isDigitalOrSplitDigital && _refCodeController.text.trim().isNotEmpty
        ? _refCodeController.text.trim()
        : null;

    // If reference was omitted, check if Sentinel already captured an exact matching bank SMS
    if (refCode == null && isDigitalOrSplitDigital && !SentinelConfig.payGuardOnHold) {
      final digitalAmount = _isSplitPayment ? splitDigital : amount;
      final autoMatch = state.bankIncomingTransactions.where((tx) =>
        tx.isUnmatched &&
        tx.provider.toLowerCase() == _selectedMethod.name.toLowerCase() &&
        (tx.amount - digitalAmount).abs() < 1.0
      ).firstOrNull;
      if (autoMatch != null) {
        refCode = autoMatch.refNo;
      }
    }

    // Check against live incoming bank transactions (an older SMS is looked up on the server).
    if ((refCode ?? '').trim().isNotEmpty) await state.lookupBankSms(refCode!.trim());
    if (!context.mounted) return;
    final cleanRef = (refCode ?? '').trim().toLowerCase();

    // Strict Double Receipt Reference Protection (Bookings, Retail, and Shower)
    if (isDigitalOrSplitDigital && cleanRef.isNotEmpty) {
      final dupOwner = state.findDuplicateReceiptOwner(
        refCode!,
        excludeBookingId: widget.booking.id,
      ) as String?;

      if (dupOwner != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '🚨 ${state.tr("duplicateReceiptNotice")} $dupOwner',
            ),
            backgroundColor: Colors.red.shade900,
            duration: const Duration(seconds: 6),
          ),
        );
        return;
      }
    }

    final matchedTx = cleanRef.isNotEmpty
        ? state.bankIncomingTransactions
            .where((tx) => tx.refNo.trim().toLowerCase() == cleanRef)
            .firstOrNull
        : null;

    // 2. Block if this bank SMS was already claimed by another completed wash
    if (matchedTx != null && matchedTx.isMatched && matchedTx.matchedBookingId != null && matchedTx.matchedBookingId != widget.booking.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '🚨 REUSED BANK SMS BLOCKED: Bank reference "$refCode" was already claimed by booking #${matchedTx.matchedBookingId}!',
          ),
          backgroundColor: Colors.red.shade900,
          duration: const Duration(seconds: 6),
        ),
      );
      return;
    }

    // Enforce Policy 2 (Strict Lockdown)
    if (isDigitalOrSplitDigital && state.sentinelConfig.enforceStrict && matchedTx == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${state.tr("policyStrictMode")}: Bank credit SMS must be received by Sentinel before vehicle release.'),
          backgroundColor: Colors.red.shade800,
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }

    final verificationStatus = matchedTx != null
        ? 'verified'
        : (isDigitalOrSplitDigital ? 'pending_sms' : 'unverified');

    // Cash payment: no amount-received box, so no tip.
    if (!_receivesDigital && _tipAmount > 0) {
      _tipAmount = 0.0;
    }
    // New pay rules: a tip goes to the washers ticked for it (at least one).
    final tipTo = _tipWasherIds
        .where((id) => (state.bookings as List).any((b) => b.id == widget.booking.id && (b.assignedWasherIdList as List).contains(id)))
        .toList();
    if (_tipAmount > 0 && tipTo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.tr('tipNeedsWasher')), backgroundColor: Colors.redAccent),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
    });
    if (_tipAmount > 0) {
      await state.setTipRecipients(widget.booking.id, tipTo);
    }

    final collectorRole = state.currentRole == UserRole.manager ? 'operationalManager' : 'cashier';
    final collectorName = state.activeStaffFullName ?? (state.currentRole == UserRole.manager ? 'Operational Manager' : 'Cashier');

    try {
      await state.processPayment(
        bookingId: widget.booking.id,
        method: _isSplitPayment ? PaymentMethod.cash : _selectedMethod,
        amount: amount,
        tipAmount: _tipAmount,
        transactionRef: refCode,
        receiptScreenshot: _screenshotBase64,
        splitCashAmount: _isSplitPayment ? splitCash : 0.0,
        splitDigitalAmount: _isSplitPayment ? splitDigital : 0.0,
        overpaymentAction: _overpaymentAction,
        verificationStatus: verificationStatus,
        collectedByRole: collectorRole,
        collectedByName: collectorName,
        paidToPhone: isDigitalOrSplitDigital ? _paidToPhone : null,
        splitDigitalMethod: _isSplitPayment && splitDigital > 0 ? _selectedMethod : null,
      );

      if (context.mounted && navigator.canPop()) {
        navigator.pop();
      }

      final totalText = _tipAmount > 0
          ? '${CurrencyFormatter.format(amount + _tipAmount)} (${(state.tr('paymentTipIncluded')).replaceAll('{tip}', 'ETB ${_tipAmount.toStringAsFixed(0)}')})'
          : CurrencyFormatter.format(amount);
      try {
        messenger.showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(PhosphorIconsFill.checkCircle, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Flexible(child: Text((state.tr('paymentRecordedOk')).replaceAll('{amount}', totalText))),
              ],
            ),
            backgroundColor: AppColors.statusCompleted,
          ),
        );
      } catch (_) {}
      // Loyalty: this payment took the car to a new level → offer the congratulations SMS.
      final levelUp = state.loyaltyLevelUp(widget.booking.id);
      if (levelUp != null && navigator.mounted) {
        await offerLoyaltyLevelSms(navigator.context, state, widget.booking.id, levelUp, widget.booking.licensePlate);
      }
    } catch (e) {
      if (context.mounted) {
        setState(() {
          _isProcessing = false;
        });
        try {
          messenger.showSnackBar(
            SnackBar(content: Text('${state.tr('paymentSaveError')}: ${e is StateError ? e.message : e}'), backgroundColor: Colors.red),
          );
        } catch (_) {}
      }
    }
  }
}
