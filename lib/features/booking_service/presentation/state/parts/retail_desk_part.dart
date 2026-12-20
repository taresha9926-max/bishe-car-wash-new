part of '../app_state_notifier.dart';

// Retail desk stock cards (moved out of app_state_notifier.dart, unchanged):
// the Storekeeper hands shop items to a desk, the desk signs and sells only from its
// card, and confirms the list at closing with the Storekeeper's code.
int _deskLineStep(RetailDeskLine l) =>
    (l.status == RetailDeskLine.confirmed ? 3 : (l.isSigned ? 2 : 1)) * 100000 + l.qtySold * 10 +
    (l.returnApplied ? 1 : 0) + ((l.confirmOtp ?? '').isNotEmpty ? 2 : 0); // a code (with the count) is a step too

mixin _RetailDeskPart on _StateCore {
  // --- Retail desk stock cards: the Storekeeper hands retail items to a desk, the desk signs
  // for them and sells only from its card; at closing the list is confirmed with the
  // Storekeeper's code. Unsold items go back to the store; a difference is a shortage. ---
  List<RetailDeskLine> _retailDeskLines = [];
  List<RetailDeskLine> get retailDeskLines => List.unmodifiable(_retailDeskLines);

  Future<void> loadRetailDesk() async {
    try {
      final loaded = await _repository.getRetailDeskLines(DateTime.now().subtract(const Duration(days: 35)));
      // Keep a line saved on this device that the server has not returned yet.
      final known = loaded.map((l) => l.id).toSet();
      final local = {for (final l in _retailDeskLines) l.id: l};
      // A line changed on this device after the server copy was read wins (a sync that
      // started earlier must not undo a signature, a sale or a confirmation).
      _retailDeskLines = [
        for (final l in loaded) _newerDeskLine(local[l.id], l),
        ..._retailDeskLines.where((l) => !known.contains(l.id) && !l.isConfirmed),
      ];
      notifyListeners();
    } catch (e) {
      debugPrint('Retail desk cards load failed: $e');
    }
  }


  RetailDeskLine _newerDeskLine(RetailDeskLine? local, RetailDeskLine server) {
    if (local == null) return server;
    final win = _deskLineStep(local) > _deskLineStep(server) ? local : server;
    final other = identical(win, local) ? server : local;
    // A sale made on this phone must not drop the Storekeeper's closing code (and count)
    // that reached the server meanwhile, and the other way round.
    if (!win.isConfirmed && (win.confirmOtp ?? '').isEmpty && (other.confirmOtp ?? '').isNotEmpty) {
      return win.copyWith(confirmOtp: other.confirmOtp, qtyReturned: other.qtyReturned, qtyKept: other.qtyKept);
    }
    return win;
  }

  String get _myRetailDesk => _currentRole == UserRole.manager ? 'manager' : 'cashier';

  /// Items a desk kept overnight are put on a new line when it confirms; that line belongs
  /// to the next day's count, not to today's.
  bool _carriedToday(RetailDeskLine l) => l.isCarried && StationTime.isToday(l.issuedAt);

  /// The signed lines of a desk that the Storekeeper counts (and the desk confirms) now.
  List<RetailDeskLine> retailLinesToCount(String desk) =>
      _retailDeskLines.where((l) => l.desk == desk && l.isSigned && !_carriedToday(l)).toList();

  /// Items of [itemId] on the desk's card that can be sold now.
  int retailOnDesk(String desk, String itemId) =>
      _retailDeskLines.where((l) => l.desk == desk && l.itemId == itemId).fold<int>(0, (s, l) => s + l.onHand);

  /// What the signed-in desk may still sell of [itemId].
  int retailAvailableForMe(String itemId) => retailOnDesk(_myRetailDesk, itemId);

  /// Returned items not yet added back to the store stock count as store stock.
  int _pendingReturnsOf(String itemId) => _retailDeskLines
      .where((l) => l.itemId == itemId && l.isConfirmed && !l.returnApplied)
      .fold<int>(0, (s, l) => s + l.qtyReturned);

  /// Items of the shop in the store (what the Storekeeper can still hand out).
  int retailStoreStock(String itemId) {
    final it = _retailItems.where((r) => r.id == itemId).firstOrNull;
    return it == null ? 0 : it.currentStock + _pendingReturnsOf(itemId);
  }

  bool retailStoreLow(RetailItem it) => retailStoreStock(it.id) <= it.minThreshold;

  /// Lines of one desk that are waiting for its signature / on its card / confirmed.
  List<RetailDeskLine> retailDeskLinesOf(String desk, {String? status}) =>
      _retailDeskLines.where((l) => l.desk == desk && (status == null || l.status == status)).toList();

  /// Shortages recorded at closings (Storekeeper, Admin, Accountant).
  List<RetailDeskLine> get retailShortages =>
      _retailDeskLines.where((l) => l.isConfirmed && l.shortage > 0).toList();

  /// Folds the returns already confirmed by the desks into the store stock (only the
  /// Storekeeper / Admin writes the shop stock, so desks never overwrite it).
  Future<void> _applyPendingRetailReturns({bool reload = true}) async {
    // Read the cards first, so a return another phone already put back is not added twice.
    if (reload) await loadRetailDesk();
    for (var i = 0; i < _retailDeskLines.length; i++) {
      final l = _retailDeskLines[i];
      if (!l.isConfirmed || l.returnApplied) continue;
      // Claim the line on the server first: if another phone already put these items back,
      // this phone must not add them a second time.
      final won = await _repository.claimRetailReturn(l.id);
      if (!won) continue; // already applied elsewhere, or offline (the next sync retries)
      final idx = _retailItems.indexWhere((r) => r.id == l.itemId);
      if (idx != -1 && l.qtyReturned > 0) {
        _retailItems[idx] = _retailItems[idx].copyWith(currentStock: _retailItems[idx].currentStock + l.qtyReturned);
        await _saveRetailStock(l.itemId, l.qtyReturned);
      }
      _retailDeskLines[i] = l.copyWith(returnApplied: true);
    }
  }

  /// The Storekeeper hands [qty] of a shop item to a desk ('cashier' or 'manager').
  /// The stock leaves the store now; the desk signs for it before it can sell it.
  Future<RetailDeskLine?> issueRetailToDesk({required String desk, required String itemId, required int qty}) async {
    if (_currentRole != UserRole.storekeeper && _currentRole != UserRole.admin) return null;
    if (qty < 1 || !const ['cashier', 'manager'].contains(desk)) return null;
    await _applyPendingRetailReturns();
    final idx = _retailItems.indexWhere((r) => r.id == itemId);
    if (idx == -1 || _retailItems[idx].currentStock < qty) return null;
    final item = _retailItems[idx];
    _retailItems[idx] = item.copyWith(currentStock: item.currentStock - qty);
    final by = activeStaffFullName ?? 'Storekeeper';
    final line = RetailDeskLine(
      id: _uid('RDC'),
      desk: desk,
      itemId: item.id,
      itemName: item.name,
      qtyTaken: qty,
      unitCost: item.unitCostEtb,
      issuedAt: DateTime.now(),
      issuedBy: by,
    );
    _retailDeskLines = [line, ..._retailDeskLines];
    notifyListeners();
    await _repository.upsertRetailDeskLine(line);
    await _saveRetailStock(item.id, -qty);
    logStaffAction(
      staffName: by,
      role: currentRole,
      category: StaffActionCategory.inventoryAction,
      title: 'Retail items handed to the ${desk == 'manager' ? 'Manager' : 'Cashier'} • ${item.name} x$qty',
      stepTrail: ['Item: ${item.name}', 'Quantity: $qty', 'Desk: $desk', 'Waiting for the desk signature'],
      relatedEntityId: line.id,
    );
    return line;
  }

  /// The desk signs for the items it received (they can be sold from now on).
  Future<bool> signRetailLine(String lineId) =>
      _onlyOnce('signRetail:$lineId', false, () => _signRetailLine(lineId));

  Future<bool> _signRetailLine(String lineId) async {
    final i = _retailDeskLines.indexWhere((l) => l.id == lineId);
    if (i == -1 || _retailDeskLines[i].status != RetailDeskLine.issued) return false;
    if (_retailDeskLines[i].desk != _myRetailDesk) return false;
    final by = activeStaffFullName ?? (_currentRole == UserRole.manager ? 'Operational Manager' : 'Cashier');
    final done = _retailDeskLines[i].copyWith(status: RetailDeskLine.signed, signedBy: by, signedAt: DateTime.now());
    _retailDeskLines[i] = done;
    notifyListeners();
    await _repository.updateRetailDeskLine(done);
    logStaffAction(
      staffName: by,
      role: currentRole,
      category: StaffActionCategory.inventoryAction,
      title: 'Retail items signed for • ${done.itemName} x${done.qtyTaken}',
      stepTrail: ['Item: ${done.itemName}', 'Quantity: ${done.qtyTaken}', 'Signed by: $by'],
      relatedEntityId: done.id,
    );
    return true;
  }

  /// A sale takes the items off the desk's card (oldest line first).
  Future<void> _takeFromDeskCard(String desk, String itemId, int qty) async {
    var left = qty;
    final lines = _retailDeskLines.where((l) => l.desk == desk && l.itemId == itemId && l.onHand > 0).toList()
      ..sort((a, b) => a.issuedAt.compareTo(b.issuedAt));
    for (final l in lines) {
      if (left <= 0) break;
      final take = l.onHand < left ? l.onHand : left;
      final done = l.copyWith(qtySold: l.qtySold + take);
      final i = _retailDeskLines.indexWhere((x) => x.id == l.id);
      _retailDeskLines[i] = done;
      left -= take;
      await _repository.updateRetailDeskLine(done);
    }
  }

  /// Puts [qty] sold items back on the desk's open card; returns what could not be placed.
  Future<int> _giveBackToDeskCard(String desk, String itemId, int qty) async {
    var left = qty;
    final lines = _retailDeskLines.where((l) => l.desk == desk && l.itemId == itemId && l.isSigned && l.qtySold > 0).toList()
      ..sort((a, b) => b.issuedAt.compareTo(a.issuedAt));
    for (final l in lines) {
      if (left <= 0) break;
      final give = l.qtySold < left ? l.qtySold : left;
      final done = l.copyWith(qtySold: l.qtySold - give);
      _retailDeskLines[_retailDeskLines.indexWhere((x) => x.id == l.id)] = done;
      left -= give;
      await _repository.updateRetailDeskLine(done);
    }
    return left;
  }

  /// The Storekeeper makes the closing code for a desk; the desk enters it to confirm its list.
  /// The Storekeeper counts the unsold items the desk gives back ([received]: line id ->
  /// count; a line left out = all its unsold items) and makes the desk's closing code.
  /// The count is hers: the desk only confirms it with the code.
  /// [kept]: line id -> unsold items the desk keeps for the next day (not a shortage; they
  /// stay on its card and are counted again at the next closing).
  Future<String?> generateRetailCardOtp(String desk, {Map<String, int>? received, Map<String, int>? kept}) async {
    if (_currentRole != UserRole.storekeeper && _currentRole != UserRole.admin) return null;
    final open = retailLinesToCount(desk);
    if (open.isEmpty) return null;
    final code = (1000 + math.Random.secure().nextInt(9000)).toString();
    for (final l in open) {
      final left = l.qtyTaken - l.qtySold;
      final keep = (kept?[l.id] ?? 0).clamp(0, left);
      final back = (received?[l.id] ?? (left - keep)).clamp(0, left - keep);
      final done = l.copyWith(confirmOtp: code, qtyReturned: back, qtyKept: keep);
      _retailDeskLines[_retailDeskLines.indexWhere((x) => x.id == l.id)] = done;
      await _repository.updateRetailDeskLine(done);
    }
    notifyListeners();
    return code;
  }

  /// The code the Storekeeper made for a desk's closing (null when none was made).
  String? retailCardOtpOf(String desk) =>
      retailLinesToCount(desk).where((l) => (l.confirmOtp ?? '').isNotEmpty).firstOrNull?.confirmOtp;

  /// The signed-in desk confirms its list at closing with the Storekeeper's code: taken,
  /// sold, and the items she counted back. What is neither sold nor given back is recorded
  /// as a shortage against the desk.
  Future<bool> confirmRetailCard({required String enteredOtp}) =>
      _onlyOnce('confirmRetail', false, () => _confirmRetailCard(enteredOtp: enteredOtp));

  Future<bool> _confirmRetailCard({required String enteredOtp}) async {
    final desk = _myRetailDesk;
    final open = retailLinesToCount(desk);
    if (open.isEmpty) return true;
    if (!_verifyHandoverOtp(open.first.confirmOtp, enteredOtp)) return false;
    final by = activeStaffFullName ?? (_currentRole == UserRole.manager ? 'Operational Manager' : 'Cashier');
    final now = DateTime.now();
    for (final l in open) {
      final left = l.qtyTaken - l.qtySold;
      final back = l.qtyReturned.clamp(0, left); // counted by the Storekeeper with the code
      final keep = l.qtyKept.clamp(0, left - back); // stays with the desk for the next day
      final done = l.copyWith(
        qtyReturned: back,
        qtyKept: keep,
        status: RetailDeskLine.confirmed,
        confirmedAt: now,
        confirmedBy: by,
        shortage: left - back - keep,
        clearOtp: true,
      );
      _retailDeskLines[_retailDeskLines.indexWhere((x) => x.id == l.id)] = done;
      await _repository.updateRetailDeskLine(done);
      if (keep > 0) {
        // The kept items go on a new line of the same desk's card: still the desk's
        // responsibility, sold or given back at the next closing.
        final carry = RetailDeskLine(
          id: _uid('RDC'),
          desk: desk,
          itemId: l.itemId,
          itemName: l.itemName,
          unit: l.unit,
          qtyTaken: keep,
          unitCost: l.unitCost,
          issuedAt: now,
          issuedBy: 'Kept overnight',
          signedBy: by,
          signedAt: now,
          status: RetailDeskLine.signed,
          carriedFrom: l.id,
        );
        _retailDeskLines = [carry, ..._retailDeskLines];
        await _repository.upsertRetailDeskLine(carry);
      }
      logStaffAction(
        staffName: by,
        role: currentRole,
        category: StaffActionCategory.shiftHandover,
        title: 'Retail card confirmed • ${l.itemName}: taken ${l.qtyTaken}, sold ${l.qtySold}, returned $back'
            '${keep > 0 ? ', kept $keep for tomorrow' : ''}${done.shortage > 0 ? ', SHORT ${done.shortage}' : ''}',
        stepTrail: ['Item: ${l.itemName}', 'Taken: ${l.qtyTaken}', 'Sold: ${l.qtySold}', 'Returned: $back',
          if (keep > 0) 'Kept by the desk for the next day: $keep',
          if (done.shortage > 0) 'Shortage: ${done.shortage} (${done.shortageCost.toStringAsFixed(0)} ETB)'],
        anomalyWarning: done.shortage > 0 ? 'Retail shortage ${done.shortage} x ${l.itemName}' : null,
        isPotentialMistake: done.shortage > 0,
        relatedEntityId: l.id,
      );
    }
    // The counted returns go back into the store stock now (one +n step on the server; the
    // store screens used to stay short until the Storekeeper's next hand-out).
    await _applyPendingRetailReturns(reload: false);
    notifyListeners();
    return true;
  }

  /// True while the desk still has items on its card that must be confirmed before closing.
  /// The Cashier confirms her card at her closing (the Storekeeper is there by day). The
  /// Manager's card stays open through the night and is counted with her the next morning.
  bool get retailCardNeedsConfirm => _myRetailDesk == 'cashier' && retailLinesToCount('cashier').isNotEmpty;

  /// Items a desk kept overnight today (the new lines made at its confirmation).
  int retailKeptTonight(String desk) =>
      _retailDeskLines.where((l) => l.desk == desk && _carriedToday(l)).fold<int>(0, (s, l) => s + l.onHand);
}
