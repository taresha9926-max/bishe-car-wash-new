/// One washer's part of a digital tip (amount paid above the price into a Manager or
/// Brighten account). The desk that took the payment pays it in cash from its drawer;
/// the owner of the account that received the tip owes that cash back to the drawer.
/// Listed beside petty cash, but it is not a station expense.
class TipPayoutLine {
  final String bookingId;
  final String plate;
  final DateTime at;
  final String washerId;
  final String washerName;
  final double amount;

  /// 'cashier' or 'manager': the desk that pays it from its cash.
  final String desk;

  /// Account that received the tip: 'manager', 'brighten', 'owner' or 'station'.
  final String receivedIn;
  final bool paid;

  /// The signed tips payroll sheet that paid it (null until uploaded).
  final String? sheetId;

  const TipPayoutLine({
    required this.bookingId,
    required this.plate,
    required this.at,
    required this.washerId,
    required this.washerName,
    required this.amount,
    required this.desk,
    required this.receivedIn,
    required this.paid,
    this.sheetId,
  });
}
