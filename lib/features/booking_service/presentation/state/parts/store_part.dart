part of '../app_state_notifier.dart';

// The store (moved out of app_state_notifier.dart, unchanged): purchases the
// Storekeeper signs for, write-offs the Super Admin decides, and her daily closing.
int _idSeq = 0;

/// A unique id: time + a running number (the clock can repeat within one tick).
String _uid(String prefix) => '$prefix-${DateTime.now().microsecondsSinceEpoch}-${++_idSeq}';

String _qty(double q) => q == q.roundToDouble() ? q.toStringAsFixed(0) : q.toStringAsFixed(2);

mixin _StorePart on _StateCore, _RetailDeskPart {
  // ---------------------------------------------------------------------------
  // Purchases and write-offs. The Admin records a purchase; the store stock goes up only
  // when the Storekeeper counts the delivery and signs for it (then it is hers). She cannot
  // add stock or items on her own; a write-off or "out of use" needs the Super Admin.
  // ---------------------------------------------------------------------------

  List<StockPurchase> _purchases = [];
  List<StockWriteOff> _writeOffs = [];
  bool _receivingPurchase = false; // stock may rise only inside receivePurchase
  bool _applyingWriteOff = false; // decommission only inside an approved write-off

  List<StockPurchase> get stockPurchases => List.unmodifiable(_purchases);
  List<StockPurchase> get pendingPurchases => _purchases.where((p) => p.isPending).toList();
  List<StockWriteOff> get stockWriteOffs => List.unmodifiable(_writeOffs);
  List<StockWriteOff> get pendingWriteOffs => _writeOffs.where((w) => w.isPending).toList();
  bool writeOffPendingFor(String itemId) => _writeOffs.any((w) => w.isPending && w.itemId == itemId);

  bool get _isStoreRole =>
      _currentRole == UserRole.storekeeper || _currentRole == UserRole.admin || _currentRole == UserRole.accountant;

  Future<void> loadStockPurchases() async {
    if (!_isStoreRole) return;
    final since = DateTime.now().subtract(const Duration(days: 60));
    try {
      final p = await _repository.getStockPurchases(since);
      final known = p.map((x) => x.id).toSet();
      _purchases = [...p, ..._purchases.where((x) => !known.contains(x.id))]
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final w = await _repository.getStockWriteOffs(since);
      final knownW = w.map((x) => x.id).toSet();
      _writeOffs = [...w, ..._writeOffs.where((x) => !knownW.contains(x.id))]
        ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
      await _loadStorekeeperClosings();
      notifyListeners();
    } catch (e) {
      debugPrint('Purchases / write-offs load failed: $e');
    }
  }

  Future<String?> stockPurchaseInvoice(String id) => _repository.getStockPurchaseInvoice(id);

  /// The Admin records what was bought. Nothing changes in the store until the
  /// Storekeeper signs for the delivery.
  Future<StockPurchase?> recordStockPurchase({
    required String supplier,
    required List<StockPurchaseLine> lines,
    String note = '',
    String? invoicePhoto,
  }) async {
    if (_currentRole != UserRole.admin) return null;
    final clean = lines.where((l) => l.qtyOrdered > 0 && l.itemId.isNotEmpty).toList();
    if (clean.isEmpty) return null;
    final p = StockPurchase(
      id: _uid('PUR'),
      createdAt: DateTime.now(),
      createdBy: _activeStaffFullName ?? 'Admin',
      supplier: supplier.trim(),
      note: note.trim(),
      lines: clean,
      hasInvoice: invoicePhoto != null && invoicePhoto.isNotEmpty,
    );
    _purchases.insert(0, p);
    notifyListeners();
    logStaffAction(
      staffName: _activeStaffFullName ?? 'Admin',
      role: currentRole,
      category: StaffActionCategory.inventoryAction,
      title: 'Purchase recorded • ${p.supplier.isEmpty ? '-' : p.supplier} (${clean.length} items)',
      stepTrail: [
        for (final l in clean) '${l.itemName}: ${_qty(l.qtyOrdered)} ${l.unit} x ${l.unitCost.toStringAsFixed(0)} ETB',
        'Total: ${p.totalCost.toStringAsFixed(0)} ETB',
        'Waiting for the Storekeeper to count and sign',
      ],
      relatedEntityId: p.id,
    );
    try {
      await _repository.insertStockPurchase(p, invoicePhoto: p.hasInvoice ? invoicePhoto : null);
    } catch (e) {
      debugPrint('Purchase save failed: $e');
    }
    return p;
  }


  /// The Storekeeper counts the delivery and signs. [counted] maps line index -> quantity
  /// received (missing = as ordered). The store stock rises by what she counted; any
  /// difference from the purchase is reported to the Admin.
  Future<bool> receivePurchase({
    required String purchaseId,
    required String signedBy,
    Map<int, double>? counted,
    String note = '',
  }) async {
    if (_currentRole != UserRole.storekeeper && _currentRole != UserRole.admin) return false;
    if (signedBy.trim().isEmpty) return false;
    final idx = _purchases.indexWhere((p) => p.id == purchaseId);
    if (idx == -1 || !_purchases[idx].isPending) return false;
    final p = _purchases[idx];
    final lines = <StockPurchaseLine>[];
    for (var i = 0; i < p.lines.length; i++) {
      final q = (counted?[i] ?? p.lines[i].qtyOrdered);
      lines.add(p.lines[i].withReceived(q < 0 ? 0 : q));
    }
    final done = p.copyWith(
      lines: lines,
      status: StockPurchase.received,
      receivedAt: DateTime.now(),
      receivedBy: signedBy.trim(),
      receiveNote: note.trim(),
    );
    _purchases[idx] = done;

    _receivingPurchase = true;
    try {
      for (final l in lines) {
        final q = l.qtyReceived ?? 0;
        if (q <= 0) continue;
        if (l.isRetail) {
          await restockRetailItem(
            itemId: l.itemId,
            addedQuantity: q.round(),
            unitCostEtb: l.unitCost > 0 ? l.unitCost : null,
            supplier: p.supplier,
            recordedBy: signedBy.trim(),
            notes: 'Purchase ${p.id}',
          );
        } else {
          await receiveStock(
            itemId: l.itemId,
            quantity: q,
            unitCostEtb: l.unitCost,
            supplier: p.supplier,
            notes: 'Purchase ${p.id} • signed by ${signedBy.trim()}',
          );
        }
      }
    } finally {
      _receivingPurchase = false;
    }

    final diffs = lines.where((l) => l.difference.abs() > 0.0001).toList();
    logStaffAction(
      staffName: signedBy.trim(),
      role: currentRole,
      category: StaffActionCategory.inventoryAction,
      title: diffs.isEmpty
          ? 'Delivery signed • ${p.supplier}'
          : 'Delivery signed with a DIFFERENCE • ${p.supplier}',
      stepTrail: [
        for (final l in lines)
          '${l.itemName}: bought ${_qty(l.qtyOrdered)}, counted ${_qty(l.qtyReceived ?? 0)} ${l.unit}',
        if (done.receiveNote?.isNotEmpty == true) 'Note: ${done.receiveNote}',
      ],
      relatedEntityId: p.id,
      anomalyWarning: diffs.isEmpty
          ? null
          : 'Delivery count differs from the purchase: ${diffs.map((l) => '${l.itemName} ${l.difference > 0 ? '+' : ''}${_qty(l.difference)}').join(', ')}',
      isPotentialMistake: diffs.isNotEmpty,
    );
    notifyListeners();
    try {
      await _repository.updateStockPurchase(done);
    } catch (e) {
      debugPrint('Purchase receive save failed: $e');
    }
    return true;
  }

  /// The Storekeeper (or a Secondary Admin) asks to write off [qty] of an item and/or
  /// take it out of use. The stock is unchanged until the Super Admin approves.
  /// The Super Admin's own write-off is applied at once.
  Future<StockWriteOff?> requestWriteOff({
    required String itemId,
    required double qty,
    required String reason,
    bool takeOutOfUse = false,
  }) async {
    final c = _consumables.where((x) => x.id == itemId).firstOrNull;
    if (c == null || reason.trim().isEmpty) return null;
    final q = qty.clamp(0.0, c.currentStock).toDouble();
    if (q <= 0 && !takeOutOfUse) return null;
    final w = StockWriteOff(
      id: _uid('WO'),
      itemId: c.id,
      itemName: c.name,
      unit: c.unit,
      qty: q,
      unitCost: c.unitCostEtb,
      takeOutOfUse: takeOutOfUse,
      reason: reason.trim(),
      requestedAt: DateTime.now(),
      requestedBy: _activeStaffFullName ?? _currentRole.name,
    );
    _writeOffs.insert(0, w);
    notifyListeners();
    logStaffAction(
      staffName: w.requestedBy,
      role: currentRole,
      category: StaffActionCategory.inventoryAction,
      title: 'Write-off requested • ${c.name}',
      stepTrail: [
        if (q > 0) 'Quantity: ${_qty(q)} ${c.unit} (${w.cost.toStringAsFixed(0)} ETB)',
        if (takeOutOfUse) 'Take the item out of use',
        'Reason: ${w.reason}',
        'Waiting for the Super Admin',
      ],
      relatedEntityId: w.id,
    );
    try {
      await _repository.insertStockWriteOff(w);
    } catch (e) {
      debugPrint('Write-off request save failed: $e');
    }
    if (_isSuperAdmin) await decideWriteOff(w.id, approve: true);
    return w;
  }

  /// Super Admin only: approve (the stock goes down / the item goes out of use) or reject.
  Future<bool> decideWriteOff(String id, {required bool approve}) async {
    if (!_isSuperAdmin) return false;
    final idx = _writeOffs.indexWhere((w) => w.id == id);
    if (idx == -1 || !_writeOffs[idx].isPending) return false;
    final w = _writeOffs[idx].decide(approve, _activeStaffFullName ?? 'Super Admin');
    _writeOffs[idx] = w;
    if (approve) {
      final ci = _consumables.indexWhere((c) => c.id == w.itemId);
      if (ci != -1 && w.qty > 0) {
        final item = _consumables[ci];
        final used = w.qty.clamp(0.0, item.currentStock).toDouble();
        final updated = item.copyWith(currentStock: item.currentStock - used);
        _consumables[ci] = updated;
        final tx = StockTransaction(
          id: _uid('WOF'),
          date: DateTime.now(),
          itemId: item.id,
          itemName: item.name,
          type: 'writeOff',
          quantity: used,
          unit: item.unit,
          unitCostEtb: item.unitCostEtb,
          totalCostEtb: used * item.unitCostEtb,
          recordedBy: w.decidedBy ?? 'Super Admin',
          notes: 'Write-off approved: ${w.reason} (asked by ${w.requestedBy})',
        );
        _stockTransactions.insert(0, tx);
        try {
          await _repository.saveConsumable(updated);
          await _repository.recordStockTransaction(tx);
        } catch (e) {
          debugPrint('Write-off stock save failed: $e');
        }
      }
      if (w.takeOutOfUse) {
        _applyingWriteOff = true;
        try {
          await decommissionConsumable(w.itemId, w.reason);
        } finally {
          _applyingWriteOff = false;
        }
      }
    }
    logStaffAction(
      staffName: w.decidedBy ?? 'Super Admin',
      role: currentRole,
      category: StaffActionCategory.inventoryAction,
      title: '${approve ? 'Write-off approved' : 'Write-off rejected'} • ${w.itemName}',
      stepTrail: [
        if (w.qty > 0) 'Quantity: ${_qty(w.qty)} ${w.unit}',
        if (w.takeOutOfUse) 'Out of use',
        'Reason: ${w.reason}',
        'Asked by: ${w.requestedBy}',
      ],
      relatedEntityId: w.id,
    );
    notifyListeners();
    try {
      await _repository.updateStockWriteOff(w);
    } catch (e) {
      debugPrint('Write-off decision save failed: $e');
    }
    return true;
  }

  // ---------------------------------------------------------------------------
  // Storekeeper daily closing: one per station day. She gives the Cashier the code for
  // the desk card, prints the head washer's stock card (he signs it on paper, she uploads
  // the photo) and closes. Nothing blocks her: what is missing is recorded and the Admin
  // is warned. The Manager's card stays open and is confirmed in the morning.
  // ---------------------------------------------------------------------------
  List<StorekeeperClosing> _skClosings = [];
  List<StorekeeperClosing> get storekeeperClosings => List.unmodifiable(_skClosings);

  String get _todayKey => StorekeeperClosing.dayKey(StationTime.dayOf(DateTime.now()));

  StorekeeperClosing? get storekeeperClosingToday => _skClosings.where((c) => c.day == _todayKey).firstOrNull;

  /// True once she closed today and has not reopened the closing since.
  bool get storekeeperDayClosed {
    final c = storekeeperClosingToday;
    return c != null && !c.isReopened;
  }

  /// She reopens her closing with her PIN (to hand out items, exchange with the head washer
  /// or sign a delivery after closing). She closes again with the same button; the closing
  /// is then replaced and keeps a note that it was reopened. Returns null when done, or
  /// 'wrongPin' / 'notClosed'.
  Future<String?> reopenStorekeeperDay(String pin) async {
    if (_currentRole != UserRole.storekeeper && _currentRole != UserRole.admin) return 'notClosed';
    final c = storekeeperClosingToday;
    if (c == null || c.isReopened) return 'notClosed';
    if (!await verifyPinWithoutSignIn(_currentRole, pin.trim())) return 'wrongPin';
    final now = DateTime.now();
    final reopened = c.reopen(now);
    final i = _skClosings.indexWhere((x) => x.id == c.id);
    if (i != -1) _skClosings[i] = reopened;
    notifyListeners();
    logStaffAction(
      staffName: _activeStaffFullName ?? 'Storekeeper',
      role: currentRole,
      category: StaffActionCategory.shiftHandover,
      title: 'Storekeeper closing reopened',
      stepTrail: ['Closed first at: ${c.closedAt}', 'Reopened at: $now', 'Times reopened: ${reopened.reopenCount}'],
      relatedEntityId: c.id,
    );
    try {
      await _repository.updateStorekeeperClosing(reopened);
    } catch (e) {
      debugPrint('Storekeeper closing reopen save failed: $e');
    }
    return null;
  }

  Future<void> _loadStorekeeperClosings() async {
    try {
      final list = await _repository.getStorekeeperClosings(DateTime.now().subtract(const Duration(days: 60)));
      final known = list.map((c) => c.id).toSet();
      _skClosings = [...list, ..._skClosings.where((c) => !known.contains(c.id))]
        ..sort((a, b) => b.closedAt.compareTo(a.closedAt));
    } catch (e) {
      debugPrint('Storekeeper closings load failed: $e');
    }
  }

  Future<String?> storekeeperClosingSheet(String id) => _repository.getStorekeeperClosingSheet(id);

  /// What the head washer took from the store today (exchanges and floats), per item.
  List<({String name, double qty, String unit, String receivers})> get washerTakenToday {
    final map = <String, ({String name, double qty, String unit, Set<String> who})>{};
    for (final t in _stockTransactions) {
      if (!StationTime.isToday(t.date)) continue;
      if (t.type != 'emptyExchangeConsumption' && t.type != 'initialFloatIssue' && t.type != 'dailyConsumption') continue;
      final cur = map[t.itemId];
      map[t.itemId] = (
        name: t.itemName,
        qty: (cur?.qty ?? 0) + t.quantity,
        unit: t.unit,
        who: {...?cur?.who, if (t.supplier.trim().isNotEmpty) t.supplier.trim()},
      );
    }
    return [
      for (final v in map.values) (name: v.name, qty: v.qty, unit: v.unit, receivers: v.who.join(', ')),
    ]..sort((a, b) => a.name.compareTo(b.name));
  }

  /// Shower soap bars used today (one per person; a changed or removed shower puts bars back).
  double get showerSoapUsedToday {
    var used = 0.0;
    for (final t in _stockTransactions) {
      if (t.type != 'showerSoap' || !StationTime.isToday(t.date)) continue;
      used += t.notes.contains('put back') ? -t.quantity : t.quantity;
    }
    return used < 0 ? 0 : used;
  }

  double get showerSoapLeft =>
      _consumables.where((c) => c.id == 'CS-018' || c.name.toLowerCase().startsWith('soap for shower')).firstOrNull?.currentStock ?? 0;

  /// Lines of the Cashier's card signed but not yet confirmed with the code.
  int get cashierCardOpenLines => retailLinesToCount('cashier').length;
  bool get cashierCardConfirmedToday => _retailDeskLines
      .any((l) => l.desk == 'cashier' && l.isConfirmed && l.confirmedAt != null && StationTime.isToday(l.confirmedAt!));
  int get managerCardOpenLines => _retailDeskLines.where((l) => l.desk == 'manager' && !l.isConfirmed).length;

  List<StockPurchase> get purchasesSignedToday =>
      _purchases.where((p) => p.isReceived && p.receivedAt != null && StationTime.isToday(p.receivedAt!)).toList();
  List<StockWriteOff> get writeOffsToday => _writeOffs.where((w) => StationTime.isToday(w.requestedAt)).toList();
  List<ConsumableItem> get lowStoreItems => _consumables.where((c) => !c.isDecommissioned && c.isLowStock).toList();

  /// What would be recorded as open if she closed now.
  List<String> storekeeperClosingIssues({required bool hasSheet}) => [
        if (cashierCardOpenLines > 0) StorekeeperClosing.issueCashierOpen,
        if (washerTakenToday.isNotEmpty && !hasSheet) StorekeeperClosing.issueNoSheet,
        if (purchasesSignedToday.any((p) => p.hasDifference)) StorekeeperClosing.issueDeliveryDiff,
        if (pendingPurchases.isNotEmpty) StorekeeperClosing.issueDeliveryWaiting,
      ];

  /// Closes the Storekeeper's day (once per station day). Never blocked.
  Future<StorekeeperClosing?> closeStorekeeperDay({
    required String headWasher,
    String? sheetPhoto,
    String note = '',
  }) async {
    if (_currentRole != UserRole.storekeeper && _currentRole != UserRole.admin) return null;
    final previous = storekeeperClosingToday;
    if (previous != null && !previous.isReopened) return null; // closed already (reopen first)
    final newSheet = sheetPhoto != null && sheetPhoto.isNotEmpty;
    // A reopened closing keeps the stock card photo it already had.
    final hasSheet = newSheet || (previous?.hasSheet ?? false);
    final washer = washerTakenToday;
    final issues = storekeeperClosingIssues(hasSheet: hasSheet);
    final cashierShort = retailShortages
        .where((l) => l.desk == 'cashier' && l.confirmedAt != null && StationTime.isToday(l.confirmedAt!))
        .fold<int>(0, (s, l) => s + l.shortage);
    final signed = purchasesSignedToday;
    final wo = writeOffsToday;
    final c = StorekeeperClosing(
      id: previous?.id ?? _uid('SKC'),
      day: _todayKey,
      closedAt: DateTime.now(),
      closedBy: _activeStaffFullName ?? 'Storekeeper',
      headWasher: headWasher.trim(),
      summary: {
        'washer_items': [for (final w in washer) {'name': w.name, 'qty': w.qty, 'unit': w.unit}],
        'cashier_status': cashierCardOpenLines > 0 ? 'open' : (cashierCardConfirmedToday ? 'confirmed' : 'none'),
        'cashier_shortages': cashierShort,
        'manager_open': managerCardOpenLines,
        'soap_used': showerSoapUsedToday,
        'soap_left': showerSoapLeft,
        'deliveries_signed': signed.length,
        'delivery_differences': signed.where((p) => p.hasDifference).length,
        'deliveries_waiting': pendingPurchases.length,
        'write_offs_sent': wo.length,
        'write_offs_waiting': wo.where((w) => w.isPending).length,
        'low_items': [for (final i in lowStoreItems) i.name],
        // Unsold items the desks keep for the next day (not a shortage).
        'cashier_kept': retailKeptTonight('cashier'),
        'manager_kept': retailKeptTonight('manager'),
        // Reopened closings keep when it was first closed and how often it was reopened.
        if (previous != null) ...previous.reopenHistory,
      },
      issues: issues,
      hasSheet: hasSheet,
      note: note.trim(),
    );
    _skClosings.removeWhere((x) => x.id == c.id);
    _skClosings.insert(0, c);
    logStaffAction(
      staffName: c.closedBy,
      role: currentRole,
      category: StaffActionCategory.shiftHandover,
      title: issues.isEmpty ? 'Storekeeper day closed' : 'Storekeeper day closed with OPEN ITEMS',
      stepTrail: [
        'Head washer: ${c.headWasher.isEmpty ? '-' : c.headWasher}',
        for (final w in washer) 'Taken: ${w.name} ${_qty(w.qty)} ${w.unit}',
        'Signed stock card photo: ${hasSheet ? 'yes' : 'NO'}',
        'Cashier card: ${c.summary['cashier_status']}${cashierShort > 0 ? ' • shortage $cashierShort' : ''}',
        'Manager card: ${managerCardOpenLines > 0 ? 'open, confirm in the morning' : 'nothing open'}',
        'Shower soap: ${_qty(showerSoapUsedToday)} used, ${_qty(showerSoapLeft)} left',
        'Deliveries signed: ${signed.length}${signed.any((p) => p.hasDifference) ? ' (with a difference)' : ''}',
        'Write-offs sent: ${wo.length}',
        'Low or empty items: ${lowStoreItems.length}',
        if (c.note.isNotEmpty) 'Note: ${c.note}',
      ],
      relatedEntityId: c.id,
      anomalyWarning: issues.isEmpty ? null : 'Storekeeper closing left open: ${issues.join(', ')}',
      isPotentialMistake: issues.isNotEmpty,
    );
    notifyListeners();
    try {
      if (previous == null) {
        await _repository.insertStorekeeperClosing(c, sheetPhoto: newSheet ? sheetPhoto : null);
      } else {
        // Closed again after a reopen: the same row is replaced.
        await _repository.updateStorekeeperClosing(c, sheetPhoto: newSheet ? sheetPhoto : null);
      }
    } catch (e) {
      debugPrint('Storekeeper closing save failed: $e');
    }
    return c;
  }

  /// Adds the photo of the signed stock card to a closing (e.g. after he signed later).
  Future<bool> attachStorekeeperSheet(String closingId, String photo) async {
    if (_currentRole != UserRole.storekeeper && _currentRole != UserRole.admin) return false;
    if (photo.isEmpty) return false;
    final i = _skClosings.indexWhere((c) => c.id == closingId);
    if (i == -1) return false;
    final c = _skClosings[i].withSheet();
    _skClosings[i] = c;
    notifyListeners();
    try {
      await _repository.attachStorekeeperClosingSheet(c, photo);
    } catch (e) {
      debugPrint('Storekeeper sheet save failed: $e');
    }
    return true;
  }
}
