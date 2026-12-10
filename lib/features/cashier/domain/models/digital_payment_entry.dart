import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';

/// What was sold with a digital payment.
enum DigitalPaymentKind { car, carpet, retail, shower }

/// The manual check done by the owner of the account the customer paid to.
enum PaymentConfirmStatus {
  pending,
  confirmed,
  notReceived;

  /// Stored value ('pending', 'confirmed', 'notReceived').
  String get key => name;

  static PaymentConfirmStatus parse(String? raw) {
    switch (raw) {
      case 'confirmed':
        return PaymentConfirmStatus.confirmed;
      case 'notReceived':
        return PaymentConfirmStatus.notReceived;
      default:
        return PaymentConfirmStatus.pending;
    }
  }
}

/// One digital payment (Telebirr, CBE...) that the account owner must check by hand:
/// a car or carpet wash, a retail sale or a shower. Built from the records; nothing new is stored
/// here except the check itself, which lives on the record.
class DigitalPaymentEntry {
  final DigitalPaymentKind kind;

  /// Booking id, retail sale id or shower record id.
  final String id;

  /// Plate number, item name or "Shower ×2".
  final String title;

  /// The digital part of the money (for a split payment only the digital part).
  final double amount;
  final PaymentMethod method;
  final bool isSplit;

  /// 'manager', 'brighten' or 'owner'; [noAccount] when the desk did not tick one
  /// (e.g. a missed car approved later). Those are checked by the Owner.
  final String paidToPhone;

  static const String noAccount = 'none';

  /// 'cashier' or 'operationalManager' (as stored on the record).
  final String collectedByRole;
  final String collectedByName;
  final DateTime at;
  final String? receiptScreenshot;
  final String? transactionRef;
  final PaymentConfirmStatus status;
  final String? confirmedBy;
  final DateTime? confirmedAt;

  const DigitalPaymentEntry({
    required this.kind,
    required this.id,
    required this.title,
    required this.amount,
    required this.method,
    required this.paidToPhone,
    required this.collectedByRole,
    required this.collectedByName,
    required this.at,
    this.isSplit = false,
    this.receiptScreenshot,
    this.transactionRef,
    this.status = PaymentConfirmStatus.pending,
    this.confirmedBy,
    this.confirmedAt,
  });

  bool get isPending => status == PaymentConfirmStatus.pending;
  bool get isConfirmed => status == PaymentConfirmStatus.confirmed;
  bool get isNotReceived => status == PaymentConfirmStatus.notReceived;

  bool get collectedByManager {
    final r = collectedByRole.toLowerCase();
    return r == 'operationalmanager' || r == 'manager';
  }

  /// Who checks this payment: the Manager for money sent to his own account,
  /// the Owner (Admin) for money sent to the Brighten or Owner accounts.
  static bool managerConfirms(String? paidToPhone) => paidToPhone == 'manager';

  /// [roleName] is a UserRole name ('manager', 'admin', ...).
  bool canBeConfirmedBy(String roleName) =>
      managerConfirms(paidToPhone) ? roleName == 'manager' : roleName == 'admin';

  /// Shown on the Manager desk: everything paid to his account, and everything he collected himself.
  bool get visibleToManager => paidToPhone == 'manager' || collectedByManager;
}

/// Digital payments of one desk for one day, as checked at shift closing.
class DigitalCheckSummary {
  /// Digital money this desk recorded (same number as the closing totals).
  final double recordedDigital;

  /// Per account ('manager', 'brighten', 'owner'): amount and count.
  final Map<String, double> amountByAccount;
  final Map<String, int> countByAccount;
  final double confirmedAmount;
  final int confirmedCount;
  final double pendingAmount;
  final int pendingCount;
  final double notReceivedAmount;
  final int notReceivedCount;

  const DigitalCheckSummary({
    required this.recordedDigital,
    required this.amountByAccount,
    required this.countByAccount,
    required this.confirmedAmount,
    required this.confirmedCount,
    required this.pendingAmount,
    required this.pendingCount,
    required this.notReceivedAmount,
    required this.notReceivedCount,
  });

  factory DigitalCheckSummary.from(Iterable<DigitalPaymentEntry> entries, {required double recordedDigital}) {
    final amountBy = <String, double>{};
    final countBy = <String, int>{};
    var confirmedAmt = 0.0, pendingAmt = 0.0, notAmt = 0.0;
    var confirmedCnt = 0, pendingCnt = 0, notCnt = 0;
    for (final e in entries) {
      amountBy[e.paidToPhone] = (amountBy[e.paidToPhone] ?? 0) + e.amount;
      countBy[e.paidToPhone] = (countBy[e.paidToPhone] ?? 0) + 1;
      switch (e.status) {
        case PaymentConfirmStatus.confirmed:
          confirmedAmt += e.amount;
          confirmedCnt++;
        case PaymentConfirmStatus.notReceived:
          notAmt += e.amount;
          notCnt++;
        case PaymentConfirmStatus.pending:
          pendingAmt += e.amount;
          pendingCnt++;
      }
    }
    return DigitalCheckSummary(
      recordedDigital: recordedDigital,
      amountByAccount: amountBy,
      countByAccount: countBy,
      confirmedAmount: confirmedAmt,
      confirmedCount: confirmedCnt,
      pendingAmount: pendingAmt,
      pendingCount: pendingCnt,
      notReceivedAmount: notAmt,
      notReceivedCount: notCnt,
    );
  }

  /// Digital money with no account ticked, or recorded before the account tick existed.
  double get withoutAccountAmount {
    final listed = amountByAccount.values.fold<double>(0, (s, v) => s + v);
    final unlisted = recordedDigital - listed;
    final total = (amountByAccount[DigitalPaymentEntry.noAccount] ?? 0) + (unlisted > 0.5 ? unlisted : 0);
    return total > 0.5 ? total : 0;
  }

  /// Everything balances only when every digital payment is confirmed by the account owner.
  bool get hasMismatch => pendingCount > 0 || notReceivedCount > 0 || withoutAccountAmount > 0;

  /// Plain English line kept on the closing for the Admin.
  String describe() {
    final parts = <String>[
      'Digital recorded ${recordedDigital.toStringAsFixed(0)} ETB',
      'confirmed ${confirmedAmount.toStringAsFixed(0)} ETB ($confirmedCount)',
      if (pendingCount > 0) 'not yet confirmed ${pendingAmount.toStringAsFixed(0)} ETB ($pendingCount)',
      if (notReceivedCount > 0) 'marked NOT received ${notReceivedAmount.toStringAsFixed(0)} ETB ($notReceivedCount)',
      if (withoutAccountAmount > 0) 'no account ticked ${withoutAccountAmount.toStringAsFixed(0)} ETB',
    ];
    return parts.join(' • ');
  }
}
