/// Loyalty programme for regular cars (per plate number). Rules confirmed by the owner (24 Dec 2026):
/// - A car reaches Silver / Gold / Platinum at a number of paid washes OR an amount of money paid,
///   whichever comes first. The Super Admin sets the numbers and the discount of each level.
/// - The car drops one level for every full 3 weeks (21 days, adjustable) without a wash; the
///   return visit is charged at the lower level.
/// - After a drop the car starts again from the level it dropped to: its counters go back to that
///   level's threshold (below Silver: zero), so it has to earn the higher levels again.
/// - Only paid, finished car washes count (no carpets, no credit cars, no refunded washes).
/// - The discount is taken off the price the car pays, negotiated price included.
library;

enum LoyaltyLevel { none, silver, gold, platinum }

extension LoyaltyLevelX on LoyaltyLevel {
  /// Translation key of the level's name.
  String get trKey => switch (this) {
        LoyaltyLevel.none => 'loyaltyLevelNone',
        LoyaltyLevel.silver => 'loyaltyLevelSilver',
        LoyaltyLevel.gold => 'loyaltyLevelGold',
        LoyaltyLevel.platinum => 'loyaltyLevelPlatinum',
      };

  /// The level written in capitals in SMS ("SILVER"), the same in every language.
  String get smsName => name.toUpperCase();
}

class LoyaltyRules {
  final bool enabled;

  /// Paid washes needed for Silver, Gold and Platinum.
  final List<int> washes;

  /// Money paid (ETB) needed for Silver, Gold and Platinum.
  final List<double> money;

  /// Discount (percent, e.g. 10 = 10%) of Silver, Gold and Platinum.
  final List<double> percent;

  /// Days without a wash after which the car drops one level.
  final int keepDays;

  const LoyaltyRules({
    this.enabled = false,
    this.washes = const [10, 20, 21],
    this.money = const [5000, 7500, 10000],
    this.percent = const [10, 15, 20],
    this.keepDays = 21,
  });

  static const LoyaltyRules defaults = LoyaltyRules();

  factory LoyaltyRules.fromJson(dynamic json) {
    if (json is! Map) return defaults;
    List<T> three<T>(dynamic raw, List<T> fallback, T Function(num) conv) {
      if (raw is List && raw.length == 3 && raw.every((e) => e is num)) {
        return raw.map((e) => conv(e as num)).toList();
      }
      return fallback;
    }

    return LoyaltyRules(
      enabled: json['enabled'] == true,
      washes: three<int>(json['washes'], defaults.washes, (n) => n.toInt()),
      money: three<double>(json['money'], defaults.money, (n) => n.toDouble()),
      percent: three<double>(json['percent'], defaults.percent, (n) => n.toDouble()),
      keepDays: (json['keepDays'] is num && (json['keepDays'] as num) > 0) ? (json['keepDays'] as num).toInt() : 21,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'washes': washes,
        'money': money,
        'percent': percent,
        'keepDays': keepDays,
      };

  /// Problem with the numbers (translation key), or null when they are fine.
  String? get problem {
    for (var i = 0; i < 3; i++) {
      if (washes[i] <= 0 || money[i] <= 0) return 'loyaltyRulePositive';
      if (percent[i] < 0 || percent[i] > 90) return 'loyaltyRulePercent';
      if (i > 0 && (washes[i] < washes[i - 1] || money[i] < money[i - 1] || percent[i] < percent[i - 1])) {
        return 'loyaltyRuleOrder';
      }
    }
    if (keepDays < 1) return 'loyaltyRulePositive';
    return null;
  }

  double percentOf(LoyaltyLevel level) => level == LoyaltyLevel.none ? 0 : percent[level.index - 1];

  LoyaltyRules copyWith({bool? enabled, List<int>? washes, List<double>? money, List<double>? percent, int? keepDays}) =>
      LoyaltyRules(
        enabled: enabled ?? this.enabled,
        washes: washes ?? this.washes,
        money: money ?? this.money,
        percent: percent ?? this.percent,
        keepDays: keepDays ?? this.keepDays,
      );
}

/// One counted visit: when the car was washed and what it paid.
class LoyaltyVisit {
  final DateTime at;
  final double amount;
  const LoyaltyVisit(this.at, this.amount);
}

/// Where a car stands for a visit made at [asOf]: the level that visit is charged at, and the
/// counters it builds on. [afterPaying] tells the level once this visit is paid.
class LoyaltyStatus {
  final LoyaltyRules rules;
  final LoyaltyLevel level;

  /// Washes and money counted towards the next level (after any drop).
  final int washes;
  final double money;

  /// The car's last counted wash (null: first visit).
  final DateTime? lastVisit;

  /// The level before the drop (when this visit comes back late), else the same as [level].
  final LoyaltyLevel levelBeforeDrop;

  const LoyaltyStatus({
    required this.rules,
    required this.level,
    required this.washes,
    required this.money,
    required this.lastVisit,
    required this.levelBeforeDrop,
  });

  bool get dropped => levelBeforeDrop.index > level.index;
  double get percent => rules.enabled ? rules.percentOf(level) : 0;

  /// Next level, or null at Platinum.
  LoyaltyLevel? get nextLevel => level == LoyaltyLevel.platinum ? null : LoyaltyLevel.values[level.index + 1];

  /// Washes still needed for the next level (0 at Platinum).
  int get washesToNext => nextLevel == null ? 0 : (rules.washes[level.index] - washes).clamp(0, 1 << 30);

  /// Money still needed for the next level (0 at Platinum).
  double get moneyToNext {
    if (nextLevel == null) return 0;
    final left = rules.money[level.index] - money;
    return left < 0 ? 0 : left;
  }

  /// Wash before this day to keep the level (null below Silver or before the first wash).
  DateTime? get keepUntil =>
      (lastVisit == null || level == LoyaltyLevel.none) ? null : lastVisit!.add(Duration(days: rules.keepDays));

  /// The amount after the loyalty discount (rounded to whole birr).
  double discounted(double price) {
    if (percent <= 0 || price <= 0) return price;
    return (price * (100 - percent) / 100).roundToDouble();
  }

  /// The level the car has once this visit is paid with [amount].
  LoyaltyLevel afterPaying(double amount) => LoyaltyEngine._climb(rules, level, washes + 1, money + amount);

  /// The status as of a visit at [asOf] (no visits given: a new car).
  static LoyaltyStatus compute(LoyaltyRules rules, List<LoyaltyVisit> visits, {required DateTime asOf}) =>
      LoyaltyEngine.compute(rules, visits, asOf: asOf);
}

class LoyaltyEngine {
  LoyaltyEngine._();

  static LoyaltyLevel _climb(LoyaltyRules r, LoyaltyLevel level, int washes, double money) {
    var l = level;
    while (l != LoyaltyLevel.platinum && (washes >= r.washes[l.index] || money >= r.money[l.index])) {
      l = LoyaltyLevel.values[l.index + 1];
    }
    return l;
  }

  /// Full steps of [keepDays] between two washes.
  static int _steps(LoyaltyRules r, DateTime from, DateTime to) {
    final days = to.difference(from).inHours ~/ 24;
    return days < r.keepDays ? 0 : days ~/ r.keepDays;
  }

  static LoyaltyStatus compute(LoyaltyRules rules, List<LoyaltyVisit> visits, {required DateTime asOf}) {
    final sorted = [...visits]..sort((a, b) => a.at.compareTo(b.at));
    var level = LoyaltyLevel.none;
    var washes = 0;
    var money = 0.0;
    DateTime? last;

    void drop(DateTime at) {
      if (last == null) return;
      final steps = _steps(rules, last, at);
      if (steps == 0) return;
      final to = (level.index - steps).clamp(0, 3);
      level = LoyaltyLevel.values[to];
      // Start again from the level it dropped to.
      washes = level == LoyaltyLevel.none ? 0 : rules.washes[level.index - 1];
      money = level == LoyaltyLevel.none ? 0 : rules.money[level.index - 1];
    }

    for (final v in sorted) {
      if (v.at.isAfter(asOf)) break;
      drop(v.at);
      washes += 1;
      money += v.amount;
      level = _climb(rules, level, washes, money);
      last = v.at;
    }
    final before = level;
    drop(asOf);
    return LoyaltyStatus(
      rules: rules,
      level: level,
      washes: washes,
      money: money,
      lastVisit: last,
      levelBeforeDrop: before,
    );
  }
}

/// A car with a loyalty level now (Admin and Accountant list), with its latest booking's name
/// and phone.
class LoyalCar {
  final String plate;
  final String name;
  final String phone;
  final LoyaltyStatus status;
  const LoyalCar({required this.plate, required this.name, required this.phone, required this.status});
}
