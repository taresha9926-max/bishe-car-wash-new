/// One line of the daily washer pool (new pay rules): one washer's part of one paid car.
class WasherPoolRow {
  final DateTime at; // when the car was paid
  final String washerId;
  final String washerName;
  final String plate;
  final double pricePaid; // price the customer paid for the car (tip not included)
  final double share; // the washer's share of the price (before expenses and rate)
  final double tip; // the washer's part of the tip

  const WasherPoolRow({
    required this.at,
    required this.washerId,
    required this.washerName,
    required this.plate,
    required this.pricePaid,
    required this.share,
    required this.tip,
  });

  double get total => share + tip;
}
