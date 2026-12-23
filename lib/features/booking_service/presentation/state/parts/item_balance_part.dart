part of '../app_state_notifier.dart';

/// Where every unit of a store item is: in the store (full), with the head washer (his
/// float), empties / worn items brought back and kept by the Storekeeper until an audit,
/// and what was used in a chosen period. Read from the store movements; nothing new is
/// counted twice.
class ItemBalance {
  final ConsumableItem item;
  final double inStore;
  /// Full units the head washer holds (his float: an exchange swaps empty for full).
  final double withWasher;
  /// Empties / worn items brought back and still kept by the Storekeeper.
  final double emptiesHeld;
  /// Used in the chosen period: exchanged (empties back), issued (maintenance) or shower soaps.
  final double usedInRange;
  final double usedCostInRange;
  /// Maintenance items: who they were issued to in the period (newest first).
  final List<String> issuedTo;

  const ItemBalance({
    required this.item,
    required this.inStore,
    required this.withWasher,
    required this.emptiesHeld,
    required this.usedInRange,
    required this.usedCostInRange,
    required this.issuedTo,
  });

  /// Everything still at the station: full in store + full with the head washer + empties.
  double get accounted => inStore + withWasher + emptiesHeld;
}

/// One movement of an item with the balances right after it.
class ItemLedgerLine {
  final StockTransaction tx;
  final double store;
  final double washer;
  final double empties;
  const ItemLedgerLine(this.tx, this.store, this.washer, this.empties);
}

mixin _ItemBalancePart on _StateCore, _RetailDeskPart, _StorePart {
  List<StoreRequest> _storeRequests = [];

  /// How a movement changes the store's full stock (+ in, - out).
  double _storeEffect(StockTransaction t) => switch (t.type) {
        'receiveStock' => t.quantity,
        'initialFloatIssue' || 'emptyExchangeConsumption' || 'maintenanceIssue' || 'writeOff' || 'dailyConsumption' =>
          -t.quantity,
        'showerSoap' => t.notes.contains('put back') ? t.quantity : -t.quantity,
        _ => 0,
      };

  double _washerEffect(StockTransaction t) => t.type == 'initialFloatIssue' ? t.quantity : 0;

  double _emptiesEffect(StockTransaction t) => switch (t.type) {
        'emptyExchangeConsumption' => t.quantity,
        'emptiesCleared' => -t.quantity,
        _ => 0,
      };

  List<ItemBalance> itemBalances({DateTime? from, DateTime? to}) {
    final now = DateTime.now();
    final start = from ?? DateTime(now.year, now.month, 1);
    final end = to == null ? now : DateTime(to.year, to.month, to.day, 23, 59, 59);
    final out = <ItemBalance>[];
    for (final c in _consumables.where((c) => !c.isDecommissioned)) {
      final mine = _stockTransactions.where((t) => t.itemId == c.id).toList();
      double washer = 0, empties = 0, used = 0, usedCost = 0;
      final issuedTo = <String>[];
      for (final t in mine) {
        washer += _washerEffect(t);
        empties += _emptiesEffect(t);
        final inRange = !t.date.isBefore(start) && !t.date.isAfter(end);
        final isUse = t.type == 'emptyExchangeConsumption' || t.type == 'maintenanceIssue' ||
            (t.type == 'showerSoap' && !t.notes.contains('put back'));
        if (inRange && isUse) {
          used += t.quantity;
          usedCost += t.totalCostEtb;
          if (t.type == 'maintenanceIssue' && t.supplier.isNotEmpty) issuedTo.add(t.supplier);
        }
      }
      out.add(ItemBalance(
        item: c,
        inStore: c.currentStock,
        withWasher: washer,
        emptiesHeld: empties < 0 ? 0 : empties,
        usedInRange: used,
        usedCostInRange: usedCost,
        issuedTo: issuedTo,
      ));
    }
    out.sort((a, b) {
      final la = a.item.isLowStock ? 0 : 1, lb = b.item.isLowStock ? 0 : 1;
      return la != lb ? la.compareTo(lb) : a.item.name.compareTo(b.item.name);
    });
    return out;
  }

  /// The item's movements (newest first) with the balances after each one. The store
  /// balance is worked back from today's stock, so it is right even without an opening count.
  List<ItemLedgerLine> itemLedger(String itemId) {
    final c = _consumables.where((x) => x.id == itemId).firstOrNull;
    final list = _stockTransactions.where((t) => t.itemId == itemId && t.type != 'undo').toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    double store = c?.currentStock ?? 0;
    double washer = list.fold<double>(0, (s, t) => s + _washerEffect(t));
    double empties = list.fold<double>(0, (s, t) => s + _emptiesEffect(t));
    final out = <ItemLedgerLine>[];
    for (final t in list) {
      out.add(ItemLedgerLine(t, store, washer, empties < 0 ? 0 : empties));
      store -= _storeEffect(t);
      washer -= _washerEffect(t);
      empties -= _emptiesEffect(t);
    }
    return out;
  }

  /// The Storekeeper hands the kept empties / worn items over (after an audit by the
  /// Accountant or Admin, or when she asks for new stock). [auditedBy]: who saw them.
  Future<bool> clearEmpties({required String itemId, required double quantity, required String auditedBy, String? note}) async {
    if (_currentRole != UserRole.storekeeper && _currentRole != UserRole.admin) return false;
    final c = _consumables.where((x) => x.id == itemId).firstOrNull;
    if (c == null || quantity <= 0) return false;
    final held = itemBalances().where((b) => b.item.id == itemId).firstOrNull?.emptiesHeld ?? 0;
    final qty = quantity > held ? held : quantity;
    if (qty <= 0) return false;
    final why = (note ?? '').trim();
    final tx = StockTransaction(
      id: _uid('EMP'),
      date: DateTime.now(),
      itemId: c.id,
      itemName: c.name,
      type: 'emptiesCleared',
      quantity: qty,
      unit: c.unit,
      supplier: auditedBy,
      recordedBy: activeStaffFullName ?? 'Storekeeper',
      notes: 'Empties / worn handed over, seen by $auditedBy${why.isEmpty ? '' : ': $why'}',
    );
    _stockTransactions.insert(0, tx);
    notifyListeners();
    await _repository.recordStockTransaction(tx);
    return true;
  }

  // --- Low stock: the Storekeeper's requests to the Admin ---

  List<StoreRequest> get storeRequests => List.unmodifiable(_storeRequests);
  List<StoreRequest> get openStoreRequests => _storeRequests.where((r) => r.isOpen).toList();

  /// Items already asked for in an open request.
  Set<String> get requestedItemIds => {for (final r in openStoreRequests) ...r.itemIds};

  Future<void> loadStoreRequests() async {
    if (_currentRole != UserRole.storekeeper && _currentRole != UserRole.admin && _currentRole != UserRole.accountant) {
      return;
    }
    try {
      _storeRequests = List.from(await _repository.getStoreRequests());
      notifyListeners();
    } catch (e) {
      debugPrint('Store requests load failed: $e');
    }
  }

  /// The Storekeeper tells the Admin which items to buy (one or several).
  Future<StoreRequest?> sendStoreRequest(List<String> itemIds, {String note = ''}) async {
    if (_currentRole != UserRole.storekeeper && _currentRole != UserRole.admin) return null;
    final items = [
      for (final c in _consumables.where((c) => itemIds.contains(c.id)))
        {'id': c.id, 'name': c.name, 'unit': c.unit, 'stock': c.currentStock, 'min': c.minThreshold},
    ];
    if (items.isEmpty) return null;
    final r = StoreRequest(
      id: _uid('SRQ'),
      requestedAt: DateTime.now(),
      requestedBy: activeStaffFullName ?? 'Storekeeper',
      items: items,
      note: note.trim(),
    );
    _storeRequests.insert(0, r);
    notifyListeners();
    logStaffAction(
      staffName: activeStaffFullName ?? 'Storekeeper',
      role: currentRole,
      category: StaffActionCategory.shiftHandover,
      title: 'Low stock request to the Admin • ${items.length} item(s)',
      stepTrail: [for (final i in items) '${i['name']}: ${i['stock']} ${i['unit']} (min ${i['min']})'],
      relatedEntityId: r.id,
    );
    await _repository.saveStoreRequest(r);
    return r;
  }

  /// The Storekeeper reports an asset that needs repair. Only the Admin changes the asset
  /// list, so this goes to the Admin as a request; he updates the asset when it is handled.
  Future<StoreRequest?> sendAssetRepairRequest(FixedAsset asset, {String note = ''}) async {
    if (_currentRole != UserRole.storekeeper && _currentRole != UserRole.admin) return null;
    if (requestedItemIds.contains(StoreRequest.assetRepairId(asset.id))) return null;
    final r = StoreRequest(
      id: _uid('SRQ'),
      requestedAt: DateTime.now(),
      requestedBy: activeStaffFullName ?? 'Storekeeper',
      items: [
        {'id': StoreRequest.assetRepairId(asset.id), 'name': asset.name, 'kind': StoreRequest.repairKind},
      ],
      note: note.trim(),
    );
    _storeRequests.insert(0, r);
    notifyListeners();
    logStaffAction(
      staffName: activeStaffFullName ?? 'Storekeeper',
      role: currentRole,
      category: StaffActionCategory.shiftHandover,
      title: 'Repair request to the Admin • ${asset.name}',
      stepTrail: [if (note.trim().isNotEmpty) note.trim()],
      relatedEntityId: r.id,
    );
    await _repository.saveStoreRequest(r);
    return r;
  }

  /// The Admin marks a request as handled (bought, or not needed).
  Future<void> closeStoreRequest(String id) async {
    if (_currentRole != UserRole.admin) return;
    final i = _storeRequests.indexWhere((r) => r.id == id);
    if (i == -1) return;
    final done = _storeRequests[i].markDone(activeStaffFullName ?? 'Admin', DateTime.now());
    _storeRequests[i] = done;
    notifyListeners();
    await _repository.saveStoreRequest(done);
  }
}
