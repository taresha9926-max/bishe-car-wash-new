import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/localization/app_strings.dart';

enum PaymentMethod {
  cash,
  telebirr,
  cbeBirr,
  bankOfAbyssinia,
  awashBank,
  dashenBank,
  otherBankTransfer;

  String localizedName(String langCode) {
    final lang = AppLanguage.fromCode(langCode);
    switch (this) {
      case PaymentMethod.cash:
        return AppStrings.get('payCash', lang);
      case PaymentMethod.telebirr:
        return AppStrings.get('payTelebirr', lang);
      case PaymentMethod.cbeBirr:
        return AppStrings.get('payCbeBirr', lang);
      case PaymentMethod.bankOfAbyssinia:
        return AppStrings.get('payBankOfAbyssinia', lang);
      case PaymentMethod.awashBank:
        return AppStrings.get('payAwashBank', lang);
      case PaymentMethod.dashenBank:
        return AppStrings.get('payDashenBank', lang);
      case PaymentMethod.otherBankTransfer:
        return AppStrings.get('payBank', lang);
    }
  }

  String get displayName => localizedName('EN');

  String get shortName {
    switch (this) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.telebirr:
        return 'Telebirr';
      case PaymentMethod.cbeBirr:
        return 'CBE Birr';
      case PaymentMethod.bankOfAbyssinia:
        return 'Bank of Abyssinia';
      case PaymentMethod.awashBank:
        return 'Awash Bank';
      case PaymentMethod.dashenBank:
        return 'Dashen Bank';
      case PaymentMethod.otherBankTransfer:
        return 'Other Bank';
    }
  }

  Color get color {
    switch (this) {
      case PaymentMethod.cash:
        return AppColors.cashGreen;
      case PaymentMethod.telebirr:
        return AppColors.telebirrBlue;
      case PaymentMethod.cbeBirr:
        return AppColors.cbeBirrPurple;
      case PaymentMethod.bankOfAbyssinia:
        return const Color(0xFFF59E0B); // Amber / Gold for BoA
      case PaymentMethod.awashBank:
        return const Color(0xFFEA580C); // Warm Orange for Awash
      case PaymentMethod.dashenBank:
        return const Color(0xFF0284C7); // Deep Blue for Dashen
      case PaymentMethod.otherBankTransfer:
        return Colors.indigo;
    }
  }

  IconData get icon {
    switch (this) {
      case PaymentMethod.cash:
        return PhosphorIconsRegular.money;
      case PaymentMethod.telebirr:
        return PhosphorIconsRegular.deviceMobile;
      case PaymentMethod.cbeBirr:
        return PhosphorIconsRegular.bank;
      case PaymentMethod.bankOfAbyssinia:
        return PhosphorIconsRegular.wallet;
      case PaymentMethod.awashBank:
        return PhosphorIconsRegular.bank;
      case PaymentMethod.dashenBank:
        return PhosphorIconsRegular.creditCard;
      case PaymentMethod.otherBankTransfer:
        return PhosphorIconsRegular.arrowsLeftRight;
    }
  }

  bool get isDigital => this != PaymentMethod.cash;
}

class PaymentInfo {
  final bool isPaid;
  final PaymentMethod method;
  final double amount;
  final double tipAmount; // Gratuity for the washers team (100% pass-through)
  final String? transactionRef;
  final String? receiptScreenshot; // Base64 or receipt URL
  final DateTime? paidAt;
  final double splitCashAmount;
  final double splitDigitalAmount;
  final String overpaymentAction; // 'none', 'refund_cash', 'washer_tip'
  final String verificationStatus; // 'unverified', 'pending_sms', 'verified', 'discrepancy'
  final String? collectedByRole; // 'cashier', 'operationalManager', or 'admin'
  final String? collectedByName;
  /// Which PayGuard phone the customer paid to ('manager' or 'brighten'), as ticked by the desk.
  final String? paidToPhone;
  /// Split payments: which digital channel the digital part used (Telebirr, CBE...).
  final PaymentMethod? splitDigitalMethod;
  /// Manual check by the account owner: 'pending' (or null), 'confirmed', 'notReceived'.
  final String? confirmStatus;
  final String? confirmedBy;
  final DateTime? confirmedAt;
  /// Refund by the Admin (rule: Admin only). The money went back to the customer from a
  /// desk drawer (a 'Refund' cash-out that day) and the car gives no washer commission.
  final DateTime? refundedAt;
  final String? refundedBy;
  final String? refundReason;
  /// Credit car wash: the institution whose car this is (set when the car is booked).
  final String? creditCustomerId;
  final String? creditCustomerName;
  /// Credit car settled "on account" with a signed coupon: no cash, no digital money.
  final bool onAccount;
  final String? couponNo;
  final String? driverName;

  const PaymentInfo({
    this.isPaid = false,
    this.method = PaymentMethod.cash,
    required this.amount,
    this.tipAmount = 0.0,
    this.transactionRef,
    this.receiptScreenshot,
    this.paidAt,
    this.splitCashAmount = 0.0,
    this.splitDigitalAmount = 0.0,
    this.overpaymentAction = 'none',
    this.verificationStatus = 'unverified',
    this.collectedByRole,
    this.collectedByName,
    this.paidToPhone,
    this.splitDigitalMethod,
    this.confirmStatus,
    this.confirmedBy,
    this.confirmedAt,
    this.refundedAt,
    this.refundedBy,
    this.refundReason,
    this.creditCustomerId,
    this.creditCustomerName,
    this.onAccount = false,
    this.couponNo,
    this.driverName,
  });

  /// A credit car (booked for an institution that pays later).
  bool get isCredit => creditCustomerId != null && creditCustomerId!.isNotEmpty;
  /// A credit car already settled on account (counts as a sale, never as cash or digital).
  bool get isOnAccount => isPaid && onAccount;

  bool get isRefunded => refundedAt != null;

  /// How it was paid, for screens: "On account • Coupon 0007" for a credit car settled
  /// with a signed coupon (never "Cash"), otherwise the method's name.
  String localizedMethodName(String langCode) {
    if (isOnAccount) {
      final lang = AppLanguage.fromCode(langCode);
      final coupon = (couponNo != null && couponNo!.isNotEmpty)
          ? ' • ${AppStrings.get('creditCouponShort', lang)} $couponNo'
          : '';
      return '${AppStrings.get('creditOnAccountShort', lang)}$coupon';
    }
    return method.localizedName(langCode);
  }

  /// Same, for receipts, printed lists and exports ("ON ACCOUNT (COUPON 0007)", "CASH"...).
  String get methodLabelEn =>
      isOnAccount ? 'ON ACCOUNT${couponNo != null ? ' (COUPON $couponNo)' : ''}' : method.name.toUpperCase();

  double get totalPaid => amount + tipAmount;
  bool get isSplit => splitCashAmount > 0 && splitDigitalAmount > 0;
  bool get isBankVerified => verificationStatus == 'verified';
  bool get isPendingSms => verificationStatus == 'pending_sms';

  PaymentInfo copyWith({
    bool? isPaid,
    PaymentMethod? method,
    double? amount,
    double? tipAmount,
    String? transactionRef,
    String? receiptScreenshot,
    bool clearReceiptScreenshot = false,
    DateTime? paidAt,
    double? splitCashAmount,
    double? splitDigitalAmount,
    String? overpaymentAction,
    String? verificationStatus,
    String? collectedByRole,
    String? collectedByName,
    String? paidToPhone,
    PaymentMethod? splitDigitalMethod,
    String? confirmStatus,
    String? confirmedBy,
    DateTime? confirmedAt,
    DateTime? refundedAt,
    String? refundedBy,
    String? refundReason,
    String? creditCustomerId,
    String? creditCustomerName,
    bool? onAccount,
    String? couponNo,
    String? driverName,
  }) {
    return PaymentInfo(
      isPaid: isPaid ?? this.isPaid,
      method: method ?? this.method,
      amount: amount ?? this.amount,
      tipAmount: tipAmount ?? this.tipAmount,
      transactionRef: transactionRef ?? this.transactionRef,
      receiptScreenshot: clearReceiptScreenshot ? null : (receiptScreenshot ?? this.receiptScreenshot),
      paidAt: paidAt ?? this.paidAt,
      splitCashAmount: splitCashAmount ?? this.splitCashAmount,
      splitDigitalAmount: splitDigitalAmount ?? this.splitDigitalAmount,
      overpaymentAction: overpaymentAction ?? this.overpaymentAction,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      collectedByRole: collectedByRole ?? this.collectedByRole,
      collectedByName: collectedByName ?? this.collectedByName,
      paidToPhone: paidToPhone ?? this.paidToPhone,
      splitDigitalMethod: splitDigitalMethod ?? this.splitDigitalMethod,
      confirmStatus: confirmStatus ?? this.confirmStatus,
      confirmedBy: confirmedBy ?? this.confirmedBy,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      refundedAt: refundedAt ?? this.refundedAt,
      refundedBy: refundedBy ?? this.refundedBy,
      refundReason: refundReason ?? this.refundReason,
      creditCustomerId: creditCustomerId ?? this.creditCustomerId,
      creditCustomerName: creditCustomerName ?? this.creditCustomerName,
      onAccount: onAccount ?? this.onAccount,
      couponNo: couponNo ?? this.couponNo,
      driverName: driverName ?? this.driverName,
    );
  }
}
