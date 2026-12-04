import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_wash_service_item.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_booking.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/consumable_item.dart';

/// A storeroom item a recipe needs but the storeroom does not stock yet.
/// Its price is a starting guess. Once the Storekeeper adds an item whose
/// name contains [matchWord], that real item (its id, unit and price) is used.
class SupplyPlaceholderItem {
  final String id;
  final String name;
  final String unit;
  final double unitCostEtb;
  final String matchWord;

  const SupplyPlaceholderItem({
    required this.id,
    required this.name,
    required this.unit,
    required this.unitCostEtb,
    required this.matchWord,
  });
}

/// Supplies used per service, written for one Automobile (Type A).
/// Minibus and Truck use the same items times [minibusFactor] / [truckFactor].
/// All default amounts are clearly marked starting estimates; the Admin
/// corrects them on the "Supplies used per service" screen.
class SupplyRecipeBook {
  /// Service id (CarWashServiceItem id, e.g. 'srv_body_wash') → item id → amount per Automobile.
  final Map<String, Map<String, double>> services;

  /// 'carpet_a' / 'carpet_b' (per m²) and 'shower' (per person) → item id → amount.
  final Map<String, Map<String, double>> other;
  final double minibusFactor;
  final double truckFactor;

  /// Ids of recipes the Admin has saved at least once (the rest are starting estimates).
  final Set<String> corrected;

  const SupplyRecipeBook({
    required this.services,
    required this.other,
    this.minibusFactor = 1.6,
    this.truckFactor = 2.2,
    this.corrected = const {},
  });

  static const String diamondServiceId = 'srv_diamond_detailing';

  static const List<SupplyPlaceholderItem> placeholders = [
    SupplyPlaceholderItem(id: 'NEW-GLASS', name: 'Glass Cleaner', unit: 'Liters', unitCostEtb: 300, matchWord: 'glass cleaner'),
    SupplyPlaceholderItem(id: 'NEW-TRIM', name: 'Plastic Trim Restorer', unit: 'Bottles', unitCostEtb: 900, matchWord: 'trim restorer'),
    SupplyPlaceholderItem(id: 'NEW-CLAY', name: 'Clay Bar (100 g)', unit: 'Bars', unitCostEtb: 1200, matchWord: 'clay bar'),
    SupplyPlaceholderItem(id: 'NEW-CARPET', name: 'Carpet Shampoo (concentrate)', unit: 'Liters', unitCostEtb: 350, matchWord: 'carpet shampoo'),
  ];

  static const Map<String, Map<String, double>> defaultServices = {
    'srv_body_wash': {'CS-009': 0.05, 'CS-013': 0.06, 'CS-016': 0.005},
    'srv_tire_clean': {'CS-004': 0.045, 'CS-012': 0.003},
    'srv_window_polish': {'NEW-GLASS': 0.03, 'CS-013': 0.02},
    'srv_machine_polish': {'CS-001': 0.10, 'CS-002': 0.15, 'CS-007': 0.03},
    'srv_scratch_removal': {'CS-011': 0.03, 'CS-002': 0.05, 'CS-007': 0.02},
    'srv_water_spot': {'CS-005': 0.10, 'CS-013': 0.02},
    'srv_int_vacuum': {'CS-013': 0.02},
    'srv_seats_out': {'CS-010B': 0.5, 'CS-013': 0.04},
    'srv_roof_cleaning': {'CS-010B': 0.2, 'CS-013': 0.02},
    'srv_dashboard_detailing': {'CS-003': 0.04, 'CS-010A': 0.08, 'CS-006': 0.05},
    'srv_door_panel': {'CS-010B': 0.1, 'CS-010A': 0.03},
    'srv_engine_shampoo': {'CS-009': 0.03, 'CS-012': 0.003},
    'srv_engine_chemical': {'CS-010C': 0.15, 'CS-003': 0.02, 'CS-012': 0.003},
    'srv_headlight_restoration': {'CS-008': 0.2},
    'srv_plastic_trim': {'NEW-TRIM': 0.05, 'CS-013': 0.01},
  };

  static const Map<String, Map<String, double>> defaultOther = {
    'carpet_a': {'NEW-CARPET': 0.015, 'CS-012': 0.002},
    'carpet_b': {'NEW-CARPET': 0.03, 'CS-012': 0.004, 'CS-010B': 0.02},
    'shower': {'CS-018': 1.0},
  };

  /// The Diamond 1-day checklist service = every other service once.
  static const List<String> diamondUses = [
    'srv_body_wash', 'srv_tire_clean', 'srv_window_polish', 'srv_machine_polish', 'srv_scratch_removal',
    'srv_water_spot', 'srv_int_vacuum', 'srv_seats_out', 'srv_roof_cleaning', 'srv_dashboard_detailing',
    'srv_door_panel', 'srv_engine_shampoo', 'srv_engine_chemical', 'srv_headlight_restoration', 'srv_plastic_trim',
  ];

  static const List<String> _interior = [
    'srv_int_vacuum', 'srv_seats_out', 'srv_roof_cleaning', 'srv_dashboard_detailing', 'srv_door_panel',
  ];

  /// Package key (WashPackage.packageKey) → the services it is made of.
  static const Map<String, List<String>> packageServices = {
    'pkg_silver': ['srv_body_wash', 'srv_tire_clean'],
    'pkg_gold': ['srv_body_wash', 'srv_tire_clean', 'srv_machine_polish', 'srv_window_polish'],
    'pkg_engine_chem': ['srv_body_wash', 'srv_tire_clean', 'srv_engine_chemical'],
    'pkg_plat_interior': _interior,
    'pkg_plat_ext_a': ['srv_body_wash', 'srv_tire_clean', 'srv_machine_polish', 'srv_water_spot'],
    'pkg_plat_ext_b': ['srv_body_wash', 'srv_tire_clean', 'srv_machine_polish', 'srv_water_spot', 'srv_plastic_trim'],
    'pkg_plat_ext_c': [
      'srv_body_wash', 'srv_tire_clean', 'srv_machine_polish', 'srv_water_spot', 'srv_plastic_trim',
      'srv_headlight_restoration', 'srv_window_polish',
    ],
    'pkg_diamond_a': [..._interior, 'srv_body_wash', 'srv_tire_clean', 'srv_machine_polish', 'srv_water_spot'],
    'pkg_diamond_b': [
      ..._interior, 'srv_body_wash', 'srv_tire_clean', 'srv_machine_polish', 'srv_water_spot', 'srv_plastic_trim',
    ],
    'pkg_diamond_full': [
      ..._interior, 'srv_body_wash', 'srv_tire_clean', 'srv_machine_polish', 'srv_water_spot', 'srv_plastic_trim',
      'srv_headlight_restoration', 'srv_window_polish',
    ],
  };

  /// Package extras that are not a checklist service (clay bar decontamination).
  static const Map<String, Map<String, double>> packageExtras = {
    'pkg_plat_ext_a': {'NEW-CLAY': 0.25},
    'pkg_plat_ext_b': {'NEW-CLAY': 0.25},
    'pkg_plat_ext_c': {'NEW-CLAY': 0.25},
    'pkg_diamond_a': {'NEW-CLAY': 0.25},
    'pkg_diamond_b': {'NEW-CLAY': 0.25},
    'pkg_diamond_full': {'NEW-CLAY': 0.25},
  };

  static const List<String> packageOrder = [
    'pkg_silver', 'pkg_gold', 'pkg_engine_chem', 'pkg_plat_interior', 'pkg_plat_ext_a', 'pkg_plat_ext_b',
    'pkg_plat_ext_c', 'pkg_diamond_a', 'pkg_diamond_b', 'pkg_diamond_full',
  ];

  factory SupplyRecipeBook.defaults() => SupplyRecipeBook(
        services: {for (final e in defaultServices.entries) e.key: Map<String, double>.from(e.value)},
        other: {for (final e in defaultOther.entries) e.key: Map<String, double>.from(e.value)},
      );

  bool isStartingEstimate(String recipeId) => !corrected.contains(recipeId);

  /// Recipe of one checklist service, per Automobile.
  Map<String, double> serviceRecipe(String serviceId) {
    if (serviceId == diamondServiceId) return addAll(diamondUses.map(serviceRecipe));
    return services[serviceId] ?? const {};
  }

  /// Recipe of one package, per Automobile.
  Map<String, double> packageRecipe(String packageKey) {
    final uses = packageServices[packageKey] ?? const <String>[];
    final extra = packageExtras[packageKey];
    return addAll([...uses.map(serviceRecipe), if (extra != null) extra]);
  }

  double factorFor(CarType carType) => switch (carType) {
        CarType.automobile => 1.0,
        CarType.minibus => minibusFactor,
        CarType.truck => truckFactor,
      };

  static Map<String, double> addAll(Iterable<Map<String, double>> recipes, {double times = 1.0}) {
    final out = <String, double>{};
    for (final r in recipes) {
      r.forEach((k, v) => out[k] = (out[k] ?? 0) + v * times);
    }
    return out;
  }

  SupplyRecipeBook copyWith({
    Map<String, Map<String, double>>? services,
    Map<String, Map<String, double>>? other,
    double? minibusFactor,
    double? truckFactor,
    Set<String>? corrected,
  }) =>
      SupplyRecipeBook(
        services: services ?? this.services,
        other: other ?? this.other,
        minibusFactor: minibusFactor ?? this.minibusFactor,
        truckFactor: truckFactor ?? this.truckFactor,
        corrected: corrected ?? this.corrected,
      );

  Map<String, dynamic> toJson() => {
        'v': 1,
        'services': services,
        'other': other,
        'minibusFactor': minibusFactor,
        'truckFactor': truckFactor,
        'corrected': corrected.toList(),
      };

  /// Saved recipes over the defaults: a service missing from the saved copy
  /// keeps its starting estimate.
  factory SupplyRecipeBook.fromJson(Map<String, dynamic> json) {
    Map<String, Map<String, double>> readMap(dynamic raw, Map<String, Map<String, double>> defaults) {
      final out = {for (final e in defaults.entries) e.key: Map<String, double>.from(e.value)};
      if (raw is Map) {
        raw.forEach((k, v) {
          if (v is Map) {
            out[k.toString()] = {
              for (final e in v.entries)
                if (e.value is num) e.key.toString(): (e.value as num).toDouble(),
            };
          }
        });
      }
      return out;
    }

    double readFactor(dynamic v, double fallback) => v is num && v > 0 ? v.toDouble() : fallback;
    return SupplyRecipeBook(
      services: readMap(json['services'], defaultServices),
      other: readMap(json['other'], defaultOther),
      minibusFactor: readFactor(json['minibusFactor'], 1.6),
      truckFactor: readFactor(json['truckFactor'], 2.2),
      corrected: {
        if (json['corrected'] is List) ...(json['corrected'] as List).map((e) => e.toString()),
      },
    );
  }
}

/// Name, unit and price of an item a recipe uses: the storeroom item when it
/// exists, otherwise the placeholder (marked [inStock] false).
class SupplyItemInfo {
  final String id;
  final String name;
  final String unit;
  final double unitCostEtb;
  final bool inStock;

  const SupplyItemInfo({
    required this.id,
    required this.name,
    required this.unit,
    required this.unitCostEtb,
    required this.inStock,
  });
}

/// One group of work in a period (a package, custom detailing, carpet or shower).
class SupplyWorkGroup {
  final String key; // package key, 'custom', 'carpet', 'shower'
  double count = 0; // cars, m² of carpet, or shower users
  int jobs = 0;
  double revenue = 0;
  double estimatedCost = 0;

  SupplyWorkGroup(this.key);
}

/// Expected supplies for a set of finished jobs.
class SupplyEstimate {
  final Map<String, double> expectedUse = {};
  final Map<String, SupplyWorkGroup> groups = {};
  int cars = 0;
  double carpetSqMeters = 0;
  int showerUsers = 0;

  /// Custom checklist names that match no known service (left out of the estimate).
  int unmatchedServices = 0;

  double get revenue => groups.values.fold<double>(0.0, (s, g) => s + g.revenue);
  double get estimatedCost => groups.values.fold<double>(0.0, (s, g) => s + g.estimatedCost);
}

/// Works out expected supplies from finished bookings and shower records.
class SupplyEstimator {
  final SupplyRecipeBook book;
  final List<ConsumableItem> consumables;
  final Map<String, String> _serviceIdByName;

  SupplyEstimator({required this.book, required this.consumables})
      : _serviceIdByName = {
          for (final s in CarWashServiceItem.getInitialServiceItems()) _norm(s.name): s.id,
        };

  static String _norm(String s) => s.trim().toLowerCase();

  /// Placeholder ids resolve to a real storeroom item once one with a matching name exists.
  String resolveId(String itemId) {
    for (final p in SupplyRecipeBook.placeholders) {
      if (p.id != itemId) continue;
      for (final c in consumables) {
        if (!c.isDecommissioned && c.name.toLowerCase().contains(p.matchWord)) return c.id;
      }
    }
    return itemId;
  }

  SupplyItemInfo info(String itemId) {
    final id = resolveId(itemId);
    for (final c in consumables) {
      if (c.id == id) {
        return SupplyItemInfo(id: c.id, name: c.name, unit: c.unit, unitCostEtb: c.unitCostEtb, inStock: true);
      }
    }
    for (final p in SupplyRecipeBook.placeholders) {
      if (p.id == id) {
        return SupplyItemInfo(id: p.id, name: p.name, unit: p.unit, unitCostEtb: p.unitCostEtb, inStock: false);
      }
    }
    return SupplyItemInfo(id: id, name: id, unit: '', unitCostEtb: 0, inStock: false);
  }

  double costOf(Map<String, double> recipe, {double times = 1.0}) {
    var total = 0.0;
    recipe.forEach((k, v) => total += v * times * info(k).unitCostEtb);
    return total;
  }

  /// Service id for a name saved on a booking's checklist, or null.
  String? serviceIdForName(String name) => _serviceIdByName[_norm(name)];

  /// Expected use of one finished booking, and the group it belongs to.
  (Map<String, double>, String, double) forBooking(WashBooking b, {String? packageKey}) {
    if (b.isCarpet) {
      final double area = b.carpetAreaSqMeters ?? 0.0;
      final recipe = book.other[b.carpetType == 'type_b' ? 'carpet_b' : 'carpet_a'] ?? const {};
      return (SupplyRecipeBook.addAll([recipe], times: area), 'carpet', area);
    }
    final factor = book.factorFor(b.carType);
    final services = b.selectedServices;
    if (services != null && services.isNotEmpty) {
      final ids = services.map(serviceIdForName).whereType<String>().toList();
      return (SupplyRecipeBook.addAll(ids.map(book.serviceRecipe), times: factor), 'custom', 1.0);
    }
    final key = packageKey ?? '';
    return (SupplyRecipeBook.addAll([book.packageRecipe(key)], times: factor), key.isEmpty ? 'custom' : key, 1.0);
  }

  void _add(SupplyEstimate est, Map<String, double> use, String group, double count, double revenue) {
    var cost = 0.0;
    use.forEach((k, v) {
      final id = resolveId(k);
      est.expectedUse[id] = (est.expectedUse[id] ?? 0) + v;
      cost += v * info(id).unitCostEtb;
    });
    final g = est.groups.putIfAbsent(group, () => SupplyWorkGroup(group));
    g.count += count;
    g.jobs += 1;
    g.revenue += revenue;
    g.estimatedCost += cost;
  }

  /// [bookings] are finished jobs in the period; [packageKeyOf] gives each
  /// booking's package key; [showers] are (users, revenue) pairs.
  SupplyEstimate estimate({
    required Iterable<WashBooking> bookings,
    required String? Function(WashBooking) packageKeyOf,
    required Iterable<(int, double)> showers,
  }) {
    final est = SupplyEstimate();
    for (final b in bookings) {
      final services = b.selectedServices;
      if (!b.isCarpet && services != null) {
        est.unmatchedServices += services.where((n) => serviceIdForName(n) == null).length;
      }
      final (use, group, count) = forBooking(b, packageKey: packageKeyOf(b));
      if (b.isCarpet) {
        est.carpetSqMeters += count;
      } else {
        est.cars += 1;
      }
      _add(est, use, group, count, b.totalPrice);
    }
    for (final (users, revenue) in showers) {
      final use = SupplyRecipeBook.addAll([book.other['shower'] ?? const {}], times: users.toDouble());
      est.showerUsers += users;
      _add(est, use, 'shower', users.toDouble(), revenue);
    }
    return est;
  }
}

/// One item's real use, learned by the laptop Super AI from empties returned.
class SupplyRealItem {
  final double used;
  final double expected;
  final int exchanges;
  final double? ratio;
  final bool ready;

  const SupplyRealItem({
    required this.used,
    required this.expected,
    required this.exchanges,
    required this.ratio,
    required this.ready,
  });
}

/// Real supply use saved by the laptop Super AI (setting 'app_config_supply_real_use').
/// Suggestions are corrected amounts per recipe; the Admin decides whether to use them.
class SupplyRealUse {
  final DateTime? computedAt;
  final int days;
  final int minDays;
  final int cars;
  final Map<String, SupplyRealItem> items;
  final Map<String, Map<String, double>> suggestions;

  const SupplyRealUse({
    required this.computedAt,
    required this.days,
    required this.minDays,
    required this.cars,
    required this.items,
    required this.suggestions,
  });

  factory SupplyRealUse.fromJson(Map<String, dynamic> json) {
    double numOf(dynamic v) => v is num ? v.toDouble() : 0.0;
    final items = <String, SupplyRealItem>{};
    final rawItems = json['items'];
    if (rawItems is Map) {
      rawItems.forEach((k, v) {
        if (v is Map) {
          items[k.toString()] = SupplyRealItem(
            used: numOf(v['used']),
            expected: numOf(v['expected']),
            exchanges: v['exchanges'] is num ? (v['exchanges'] as num).toInt() : 0,
            ratio: v['ratio'] is num ? (v['ratio'] as num).toDouble() : null,
            ready: v['ready'] == true,
          );
        }
      });
    }
    final suggestions = <String, Map<String, double>>{};
    final rawSug = json['suggestions'];
    if (rawSug is Map) {
      rawSug.forEach((k, v) {
        if (v is Map) {
          suggestions[k.toString()] = {
            for (final e in v.entries)
              if (e.value is num) e.key.toString(): (e.value as num).toDouble(),
          };
        }
      });
    }
    return SupplyRealUse(
      computedAt: DateTime.tryParse(json['computedAt']?.toString() ?? '')?.toLocal(),
      days: json['days'] is num ? (json['days'] as num).toInt() : 0,
      minDays: json['minDays'] is num ? (json['minDays'] as num).toInt() : 21,
      cars: json['cars'] is num ? (json['cars'] as num).toInt() : 0,
      items: items,
      suggestions: suggestions,
    );
  }
}
