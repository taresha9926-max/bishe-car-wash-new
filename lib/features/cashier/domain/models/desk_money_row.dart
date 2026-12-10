import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';

/// One line of a desk's money list on the Money & Closing tab (today only):
/// a car, carpet, retail sale or shower this desk collected, or, for the
/// Manager, the cash the day cashier handed over with the OTP.
/// A split payment gives two lines: its cash part and its digital part.
class DeskMoneyRow {
  final DateTime at;

  /// Plate number, item name, "Shower ×2" or the handover label.
  final String title;

  /// Service / package name ('' when there is none).
  final String service;
  final double amount;
  final PaymentMethod method;

  /// 'manager', 'brighten', 'owner' or 'none' (digital lines only).
  final String? paidToPhone;

  /// 'pending', 'confirmed' or 'notReceived' (digital lines only).
  final String? confirmStatus;

  /// Cash handed over by the day cashier and accepted with the OTP.
  final bool isHandover;
  final bool isSplit;

  const DeskMoneyRow({
    required this.at,
    required this.title,
    required this.service,
    required this.amount,
    required this.method,
    this.paidToPhone,
    this.confirmStatus,
    this.isHandover = false,
    this.isSplit = false,
  });

  bool get isCash => method == PaymentMethod.cash;
}
