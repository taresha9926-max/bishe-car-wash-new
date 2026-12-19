part of '../app_state_notifier.dart';

/// What the head washer holds from the store: each item's float (it stays the same, as every
/// empty he brings back is swapped for a full one), its float and exchange history, when a
/// check is due, and the Storekeeper's spot checks (counted against the float; a difference
/// is reported to the Admin). Read from the store movements; no table of its own.
class WasherHolding {
  final String itemId;
  final String itemName;
  final String unit;
  final double unitCost;
  /// The float he holds (all floats given for this item).
  final double holding;
  final List<StockTransaction> floats;
  /// Empty-for-full exchanges (last 90 days), newest first.
  final List<StockTransaction> exchanges;
  final StockTransaction? lastSpotCheck;
  /// Usual days between exchanges (null: fewer than two exchanges).
  final double? usualDays;
  final int daysSinceLast;
  /// null, 'slow' (much longer than usual without an exchange) or 'fast' (much sooner).
  final String? checkReason;

  const WasherHolding({
    required this.itemId,
    required this.itemName,
    required this.unit,
    required this.unitCost,
    required this.holding,
    required this.floats,
    required this.exchanges,
    required this.lastSpotCheck,
    required this.usualDays,
    required this.daysSinceLast,
    required this.checkReason,
  });

  StockTransaction? get lastExchange => exchanges.isEmpty ? null : exchanges.first;
  StockTransaction get lastFloat => floats.first;
}

mixin _WasherHoldingsPart on _StateCore {
  /// Days without a spot check before the weekly reminder shows.
  static const int spotCheckEveryDays = 7;

  List<WasherHolding> washerHoldingsAt(DateTime now) {
    final byItem = <String, List<StockTransaction>>{};
    for (final t in _stockTransactions) {
      if (t.type == 'initialFloatIssue' || t.type == 'emptyExchangeConsumption' || t.type == 'washerSpotCheck') {
        byItem.putIfAbsent(t.itemId, () => []).add(t);
      }
    }
    final out = <WasherHolding>[];
    byItem.forEach((itemId, list) {
      list.sort((a, b) => b.date.compareTo(a.date));
      final floats = list.where((t) => t.type == 'initialFloatIssue').toList();
      if (floats.isEmpty) return; // nothing given to the head washer
      final exchanges = list.where((t) => t.type == 'emptyExchangeConsumption').toList();
      final checks = list.where((t) => t.type == 'washerSpotCheck').toList();
      final item = _consumables.where((c) => c.id == itemId).firstOrNull;

      // Usual days between exchanges: the average of the last (up to) five gaps.
      final gaps = <double>[];
      for (var i = 0; i + 1 < exchanges.length && gaps.length < 5; i++) {
        gaps.add(exchanges[i].date.difference(exchanges[i + 1].date).inMinutes / 1440.0);
      }
      final usual = gaps.length < 2 ? null : gaps.reduce((a, b) => a + b) / gaps.length;
      final since = exchanges.isNotEmpty ? exchanges.first.date : floats.first.date;
      final daysSince = now.difference(since).inDays;

      String? reason;
      if (usual != null && daysSince > math.max(7.0, usual * 2)) {
        reason = 'slow';
      } else if (usual == null && daysSince > 14) {
        reason = 'slow';
      } else if (usual != null && gaps.length >= 3 && gaps.first < usual / 2) {
        reason = 'fast';
      }

      out.add(WasherHolding(
        itemId: itemId,
        itemName: item?.name ?? floats.first.itemName,
        unit: item?.unit ?? floats.first.unit,
        unitCost: item?.unitCostEtb ?? floats.first.unitCostEtb,
        holding: floats.fold<double>(0, (s, t) => s + t.quantity),
        floats: floats,
        exchanges: exchanges,
        lastSpotCheck: checks.isEmpty ? null : checks.first,
        usualDays: usual,
        daysSinceLast: daysSince,
        checkReason: reason,
      ));
    });
    out.sort((a, b) {
      final ca = a.checkReason == null ? 1 : 0;
      final cb = b.checkReason == null ? 1 : 0;
      return ca != cb ? ca.compareTo(cb) : a.itemName.compareTo(b.itemName);
    });
    return out;
  }

  List<WasherHolding> get washerHoldings => washerHoldingsAt(DateTime.now());

  /// Items that look unusual (too long or too fast between exchanges).
  List<WasherHolding> get washerHoldingsToCheck => washerHoldings.where((h) => h.checkReason != null).toList();

  /// True when the head washer holds something and no spot check was made in the last week.
  bool get washerSpotCheckDue {
    final holdings = washerHoldings;
    if (holdings.isEmpty) return false;
    final last = _stockTransactions.where((t) => t.type == 'washerSpotCheck').map((t) => t.date).fold<DateTime?>(
        null, (a, b) => a == null || b.isAfter(a) ? b : a);
    if (last == null) {
      // First week after the first float: no reminder yet.
      final firstFloat = holdings.map((h) => h.floats.last.date).reduce((a, b) => a.isBefore(b) ? a : b);
      return DateTime.now().difference(firstFloat).inDays >= spotCheckEveryDays;
    }
    return DateTime.now().difference(last).inDays >= spotCheckEveryDays;
  }

  /// The Storekeeper counts what the head washer holds of an item (full, partly used and empty
  /// containers). A difference from the float needs a reason and is reported to the Admin.
  Future<double> recordWasherSpotCheck({
    required String itemId,
    required double counted,
    required String headWasherName,
    String? reason,
  }) async {
    if (_currentRole != UserRole.storekeeper && _currentRole != UserRole.admin) {
      throw StateError(tr('spotCheckStoreOnly'));
    }
    if (counted < 0) throw StateError(tr('showerBatchQtyInvalid'));
    final h = washerHoldings.where((x) => x.itemId == itemId).firstOrNull;
    if (h == null) throw StateError(tr('spotCheckNoFloat'));
    final diff = counted - h.holding;
    final note = (reason ?? '').trim();
    if (diff.abs() > 0.0001 && note.isEmpty) throw StateError(tr('showerBatchReasonNeeded'));
    final who = activeStaffFullName ?? currentRole.displayName;
    final tx = StockTransaction(
      id: _uid('CHK'),
      date: DateTime.now(),
      itemId: itemId,
      itemName: h.itemName,
      type: 'washerSpotCheck',
      quantity: counted,
      unit: h.unit,
      unitCostEtb: h.unitCost,
      // Value of what is missing (negative) or extra; nothing leaves the store stock.
      totalCostEtb: diff * h.unitCost,
      supplier: headWasherName.trim().isEmpty ? 'Head washer' : headWasherName.trim(),
      recordedBy: who,
      notes: 'Float ${_qty(h.holding)} ${h.unit}, counted ${_qty(counted)}${note.isEmpty ? '' : ' — $note'}',
    );
    _stockTransactions.insert(0, tx);
    notifyListeners();
    await _repository.recordStockTransaction(tx);
    logStaffAction(
      staffName: who,
      role: currentRole,
      category: StaffActionCategory.inventoryAction,
      title: 'Head washer spot check • ${h.itemName}',
      stepTrail: [
        'Float: ${_qty(h.holding)} ${h.unit}',
        'Counted: ${_qty(counted)} ${h.unit}',
        'Difference: ${_qty(diff)} ${h.unit}',
        if (note.isNotEmpty) 'Reason: $note',
      ],
      relatedEntityId: tx.id,
      anomalyWarning: diff.abs() > 0.0001 ? 'Head washer holds ${_qty(diff)} ${h.unit} ${h.itemName} different from the float' : null,
      isPotentialMistake: diff.abs() > 0.0001,
    );
    return diff;
  }
}
