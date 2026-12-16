class WasherDividend {
  final String washerId;
  final String washerName;
  final int skillLevel;
  final bool isPresent;
  final double percentageShare; // Percentage of the 100% pool (e.g. 25.0)
  final double earnedETB; // commission + tips
  final double tipETB; // the tips part of earnedETB (paid in cash at closing from 15 Dec 2026)
  final double shareETB; // new rules: the washer's share of the cars' prices (before expenses and rate)
  final String? customTierName;

  const WasherDividend({
    required this.washerId,
    required this.washerName,
    required this.skillLevel,
    required this.isPresent,
    required this.percentageShare,
    required this.earnedETB,
    this.tipETB = 0.0,
    this.shareETB = 0.0,
    this.customTierName,
  });

  /// Commission only (tips not included).
  double get commissionETB => earnedETB - tipETB;

  String get tierName {
    if (customTierName != null && customTierName!.isNotEmpty) {
      return customTierName!;
    }
    switch (skillLevel) {
      case 4:
        return 'Lead Specialist (Tier 1)';
      case 3:
        return 'Senior Washer (Tier 2)';
      case 1:
        return 'Junior Washer (Tier 4)';
      case 2:
      default:
        return 'Standard Washer (Tier 3)';
    }
  }
}
