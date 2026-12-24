import 'dart:async';
import 'dart:math' as math;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/loyalty.dart';
import 'package:bishe_car_wash/core/localization/app_strings.dart';
import 'package:bishe_car_wash/core/constants/app_constants.dart';
import 'package:bishe_car_wash/core/utils/station_time.dart';
import 'package:bishe_car_wash/core/services/financial_totals_service.dart';
import 'package:bishe_car_wash/core/utils/local_storage_helper.dart';
import 'package:bishe_car_wash/features/auth_roles/data/staff_session_store.dart';
import 'package:bishe_car_wash/features/auth_roles/data/pending_write_queue.dart';
import 'package:bishe_car_wash/core/utils/url_launcher_helper.dart';
import 'package:bishe_car_wash/features/admin/domain/models/bank_deposit_record.dart';
import 'package:bishe_car_wash/features/admin/domain/models/commission_log.dart';
import 'package:bishe_car_wash/features/admin/domain/models/commission_disbursement.dart';
import 'package:bishe_car_wash/features/admin/domain/models/washer_shift_attendance.dart';
import 'package:bishe_car_wash/features/admin/domain/models/missed_car_request.dart';
import 'package:bishe_car_wash/features/admin/domain/models/daily_financial_closing.dart';
import 'package:bishe_car_wash/features/admin/domain/models/deleted_record.dart';
import 'package:bishe_car_wash/features/admin/domain/models/salary_payment.dart';
import 'package:bishe_car_wash/features/admin/domain/models/washer_pool_row.dart';
import 'package:bishe_car_wash/features/admin/domain/models/tip_payout_line.dart';
import 'package:bishe_car_wash/features/admin/domain/models/account_transfer.dart';
import 'package:bishe_car_wash/features/admin/domain/models/monthly_expense.dart';
import 'package:bishe_car_wash/features/admin/domain/models/tip_payout_sheet.dart';
import 'package:bishe_car_wash/features/admin/domain/models/held_cash.dart';
import 'package:bishe_car_wash/features/admin/domain/models/pending_approval_request.dart';
import 'package:bishe_car_wash/features/admin/domain/models/petty_cash_expense.dart';
import 'package:bishe_car_wash/features/admin/domain/models/monthly_overhead_expense.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_credential.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_member.dart';
import 'package:bishe_car_wash/features/admin/domain/models/washer_dividend.dart';
import 'package:bishe_car_wash/features/admin/domain/models/washer_daily_attendance.dart';
import 'package:bishe_car_wash/features/admin/domain/models/weekly_commission_report.dart';
import 'package:bishe_car_wash/features/admin/domain/models/monthly_commission_payout.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_action_event.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/staff_authenticator.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/bay_station.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_dispatcher.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/car_wash_service_item.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/payment_info.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/service_type.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_booking.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_package.dart';
import 'package:bishe_car_wash/features/booking_service/domain/models/wash_status.dart';
import 'package:bishe_car_wash/features/booking_service/domain/repositories/i_wash_repository.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_batch.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/bank_incoming_transaction.dart';
import 'package:bishe_car_wash/core/utils/currency_formatter.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';
import 'package:bishe_car_wash/core/utils/ethiopian_calendar.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/digital_payment_entry.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/desk_money_row.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/retail_sale_record.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/payguard_phone.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/sentinel_config.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_desk_line.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_purchase.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_write_off.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/storekeeper_closing.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/store_request.dart';
import 'package:bishe_car_wash/features/admin/domain/models/credit_customer.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_item.dart';
import 'package:bishe_car_wash/features/welcome/domain/models/customer_feedback.dart';
import 'package:bishe_car_wash/features/welcome/domain/models/tiktok_ad_video.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/fixed_asset.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/consumable_item.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/daily_handover.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/stock_transaction.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/supply_recipe.dart';
import 'package:bishe_car_wash/features/cashier/domain/models/shower_record.dart';
import 'package:bishe_car_wash/features/inventory/data/datasources/initial_inventory_seed.dart';

part 'parts/state_core.dart';
part 'parts/retail_desk_part.dart';
part 'parts/washer_holdings_part.dart';
part 'parts/store_part.dart';
part 'parts/item_balance_part.dart';

enum ActiveServiceDivision {
  carWash,
  carpetWash,
}

enum StationDeskDivision {
  carWash,
  carpetWash,
  shower,
  retail,
  /// Credit car wash: institutions' cars, settled on account with a signed coupon.
  creditWash,
}

/// A sale was refused: the desk's stock card has fewer of the item than the sale needs.
class RetailStockException implements Exception {
  final String itemName;
  final int available;
  RetailStockException(this.itemName, this.available);
  @override
  String toString() => 'Not enough $itemName on the desk card (available: $available)';
}

class AppStateNotifier extends _StateCore with _RetailDeskPart, _StorePart, _WasherHoldingsPart, _ItemBalancePart {
  final IWashRepository _repository;

  AppStateNotifier({required IWashRepository repository}) : _repository = repository {
    loadData();
  }

  // Active Role & Welcome Portal State
  UserRole _currentRole = UserRole.customer;
  UserRole get currentRole => _currentRole;
  bool get isAdminRole => _currentRole == UserRole.admin;

  bool _isWelcomeActive = true;
  bool get isWelcomeActive => _isWelcomeActive;

  bool _hasSeenEntranceSplash = false;
  bool get hasSeenEntranceSplash => _hasSeenEntranceSplash;

  void completeEntranceSplash() {
    _hasSeenEntranceSplash = true;
    _currentRole = UserRole.customer;
    _isWelcomeActive = false;
    notifyListeners();
  }

  void resetEntranceSplash() {
    _hasSeenEntranceSplash = false;
    notifyListeners();
  }

  // Dual Service Division: Car Wash vs Carpet Cleaning
  ActiveServiceDivision _activeServiceDivision = ActiveServiceDivision.carWash;
  ActiveServiceDivision get activeServiceDivision => _activeServiceDivision;

  // Four-Service Station Desk View: Car Wash, Carpet Wash, Shower, Retail Sales
  StationDeskDivision _stationDeskDivision = StationDeskDivision.carWash;
  StationDeskDivision get stationDeskDivision => _stationDeskDivision;

  void setActiveServiceDivision(ActiveServiceDivision division) {
    final deskDiv = division == ActiveServiceDivision.carpetWash
        ? StationDeskDivision.carpetWash
        : StationDeskDivision.carWash;
    if (_activeServiceDivision != division || _stationDeskDivision != deskDiv) {
      _activeServiceDivision = division;
      _stationDeskDivision = deskDiv;
      notifyListeners();
    }
  }

  void selectStationDeskDivision(StationDeskDivision division) {
    bool changed = false;
    if (_stationDeskDivision != division) {
      _stationDeskDivision = division;
      changed = true;
    }
    if ((division == StationDeskDivision.carWash || division == StationDeskDivision.creditWash) &&
        _activeServiceDivision != ActiveServiceDivision.carWash) {
      _activeServiceDivision = ActiveServiceDivision.carWash;
      changed = true;
    } else if (division == StationDeskDivision.carpetWash &&
        _activeServiceDivision != ActiveServiceDivision.carpetWash) {
      _activeServiceDivision = ActiveServiceDivision.carpetWash;
      changed = true;
    }
    if (changed) notifyListeners();
  }

  bool get isCarWashDivisionActive => _activeServiceDivision == ActiveServiceDivision.carWash;
  bool get isCarpetDivisionActive => _activeServiceDivision == ActiveServiceDivision.carpetWash;

  // Super Admin vs Secondary Admin Role Tracking
  bool _isSuperAdmin = false;
  bool get isSuperAdmin => _isSuperAdmin;

  void setSuperAdminStatus(bool value) {
    _isSuperAdmin = value;
    notifyListeners();
  }

  // Pending Approvals Queue (Secondary Admin -> Super Admin confirmation)
  final List<PendingApprovalRequest> _pendingApprovals = [];
  List<PendingApprovalRequest> get pendingApprovals => List.unmodifiable(_pendingApprovals);

  /// A Secondary Admin (Admin login that is not the Super Admin): every change waits
  /// for the Super Admin.
  bool get _needsSuperApproval => _currentRole == UserRole.admin && !_isSuperAdmin;

  void submitPendingApproval({
    required ApprovalActionType actionType,
    required String title,
    required String description,
    required Map<String, dynamic> payload,
  }) {
    final req = PendingApprovalRequest(
      id: _uid('REQ'),
      actionType: actionType,
      title: title,
      description: description,
      payload: payload,
      requestedAt: DateTime.now(),
      requestedBy: _activeStaffFullName ?? 'Secondary Admin',
    );
    _pendingApprovals.insert(0, req);
    notifyListeners();
    // Saved for the Super Admin on any device (login / PIN requests stay on this device).
    if (req.isShared) {
      _repository.addPendingApproval(req).catchError((Object e) {
        debugPrint('Approval request not saved: $e');
      });
    }
  }

  /// Saves a Secondary Admin's change as a request. [action] names the change and
  /// [args] holds plain values; the Super Admin's approval runs the same change.
  /// Returns true when the change was turned into a request (caller must stop).
  bool _deferToSuperAdmin(String action, String title, Map<String, dynamic> args, {String description = ''}) {
    if (!_needsSuperApproval) return false;
    submitPendingApproval(
      actionType: ApprovalActionType.otherChange,
      title: title,
      description: description,
      payload: {'action': action, 'args': args},
    );
    return true;
  }

  /// Requests saved by a Secondary Admin on any device (Admin only).
  Future<void> _loadPendingApprovals() async {
    if (_currentRole != UserRole.admin) return;
    try {
      final loaded = await _repository.getPendingApprovals();
      final localOnly = _pendingApprovals.where((r) => !r.isShared).toList();
      _pendingApprovals
        ..clear()
        ..addAll([...localOnly, ...loaded])
        ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
    } catch (e) {
      debugPrint('Failed to load approval requests: $e');
    }
  }

  /// Reloads the requests (e.g. when the Super Admin opens the dashboard).
  Future<void> refreshPendingApprovals() async {
    await _loadPendingApprovals();
    notifyListeners();
  }

  static double _num(dynamic v) => v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0.0;

  Future<void> approveRequest(String requestId) =>
      _onlyOnce<void>('approve:$requestId', null, () => _approveRequest(requestId));

  Future<void> _approveRequest(String requestId) async {
    if (!_isSuperAdmin) return;
    final index = _pendingApprovals.indexWhere((r) => r.id == requestId);
    if (index == -1) return;
    final req = _pendingApprovals[index];
    if (req.isShared) {
      var stillWaiting = false;
      try {
        stillWaiting = await _repository.decidePendingApproval(
          req.id,
          approved: true,
          decidedBy: _activeStaffFullName ?? 'Super Admin',
        );
      } catch (e) {
        debugPrint('Approval could not be saved: $e');
        return; // keep it in the list; try again
      }
      _pendingApprovals.removeWhere((r) => r.id == requestId);
      if (!stillWaiting) {
        notifyListeners(); // already decided on another device
        return;
      }
    } else {
      _pendingApprovals.removeAt(index);
    }

    final p = req.payload;
    try {
      switch (req.actionType) {
        case ApprovalActionType.changePin:
          if (p['action'] == 'delete') {
            await _repository.deleteStaffCredential(p['id']);
          } else if (p['cred'] is StaffCredential) {
            await _repository.addStaffCredential(p['cred'] as StaffCredential);
          } else if (p['pin'] != null) {
            await _repository.updateStaffCredential(p['id'], p['pin'], p['fullName']);
          }
          await _refreshCredentials();
          break;
        case ApprovalActionType.addStaff:
          final m = Map<String, dynamic>.from(p['staff'] as Map);
          final roleText = m['role']?.toString() ?? 'washer';
          await _repository.addStaffMember(StaffMember(
            id: m['id']?.toString() ?? 'stf-${DateTime.now().millisecondsSinceEpoch}',
            name: m['name']?.toString() ?? 'Staff',
            phone: m['phone']?.toString() ?? '',
            role: StaffRole.fromDb(roleText),
            baseSalaryMonthlyETB: _num(m['baseSalary']),
            commissionRate: _num(m['commissionRate']),
            skillSeniorityLevel: (m['seniority'] as num?)?.toInt() ?? 2,
            customTitle: StaffRole.customTitleFromDb(roleText),
          ));
          await _refreshStaff();
          break;
        case ApprovalActionType.deleteStaff:
          await _repository.deleteStaffMember(p['staffId'].toString());
          await _refreshStaff();
          break;
        case ApprovalActionType.updateSalary:
          await _repository.updateStaffSalary(
              p['staffId'].toString(), _num(p['baseSalary']), _rateForStaff(p['staffId'].toString(), _num(p['commissionRate'])));
          await _refreshStaff();
          break;
        case ApprovalActionType.updatePrice:
          final carType = CarType.values.where((c) => c.name == p['carType']?.toString()).firstOrNull;
          if (carType != null) {
            await _repository.updatePackagePrice(p['packageId'].toString(), carType, _num(p['newPrice']));
            await _refreshPricing();
          }
          break;
        case ApprovalActionType.updateSeniorityShare:
          final raw = Map<String, dynamic>.from(p['shares'] as Map);
          _seniorityTierPercentages = {
            for (final e in raw.entries) int.parse(e.key.toString()): _num(e.value),
          };
          break;
        case ApprovalActionType.otherChange:
          await _applyOtherChange(p['action']?.toString() ?? '', Map<String, dynamic>.from((p['args'] as Map?) ?? {}));
          break;
      }
    } catch (e) {
      debugPrint('Approval could not be applied: $e');
    }
    notifyListeners();
  }

  /// Runs a change a Secondary Admin asked for (the Super Admin approved it).
  Future<void> _applyOtherChange(String action, Map<String, dynamic> a) async {
    Map<String, dynamic> obj(String k) => Map<String, dynamic>.from(a[k] as Map);
    switch (action) {
      case 'teamCommissionRate':
        await setTeamCommissionRate(_num(a['rate']));
      case 'showerPrice':
        updateShowerPrice(_num(a['price']));
      case 'retailItemSave':
        await addOrUpdateRetailItem(RetailItem.fromJson(obj('item')));
      case 'retailItemDelete':
        await deleteRetailItem(a['id'].toString());
      case 'serviceItemAdd':
        await addCustomServiceItem(CarWashServiceItem.fromMap(obj('item')));
      case 'serviceItemUpdate':
        await updateCustomServiceItem(CarWashServiceItem.fromMap(obj('item')));
      case 'serviceItemDelete':
        await deleteCustomServiceItem(a['id'].toString());
      case 'serviceItemToggle':
        await toggleServiceItemActive(a['id'].toString());
      case 'carpetAddonAdd':
        addCarpetAddonService(obj('item'));
      case 'carpetAddonUpdate':
        updateCarpetAddonService(obj('item'));
      case 'carpetAddonDelete':
        deleteCarpetAddonService(a['id'].toString());
      case 'missedCarApprove':
        await approveMissedCar(a['id'].toString(), note: a['note']?.toString());
      case 'missedCarReject':
        await rejectMissedCar(a['id'].toString(), note: a['note']?.toString());
      case 'supplyRecipes':
        await saveSupplyRecipes(SupplyRecipeBook.fromJson(obj('book')));
      case 'feedbackDelete':
        await deleteCustomerFeedback(a['id'].toString());
      case 'bankSmsDelete':
        await deleteBankIncomingTransaction(a['id'].toString());
      case 'receiptDelete':
        await deleteStationReceipt(a['id'].toString());
      case 'receiptsClearAll':
        await clearAllStationReceipts();
      case 'sentinelMode':
        await setSentinelSecurityMode(a['mode'].toString());
      case 'cashierSmsPhone':
        setCashierSmsPhone(a['phone'].toString());
      case 'bookingPhone':
        await setCustomerPhoneBookingNumber(a['phone'].toString());
      case 'monthlyExpense':
        await _repository.upsertMonthlyExpense(MonthlyExpense(
          month: MonthlyExpense.monthStart(DateTime.tryParse(a['month']?.toString() ?? '') ?? DateTime.now()),
          category: a['category'].toString(),
          amount: _num(a['amount']),
          note: a['note']?.toString(),
          updatedBy: activeStaffFullName ?? 'Admin',
          updatedAt: DateTime.now(),
        ));
        _washerMonthKey = null;
        await loadMonthMoney();
      default:
        debugPrint('Unknown approved change: $action');
    }
  }

  /// What a request changes, in detail (now -> requested), for the Super Admin.
  /// Worked out when shown, so "now" is the value at the moment of deciding.
  List<ApprovalDetailLine> approvalDetails(PendingApprovalRequest req) {
    final lang = _currentLang;
    String money(dynamic v) => CurrencyFormatter.format(_num(v));
    String pct(dynamic v) => '${(_num(v) * 100).toStringAsFixed(1)}%';
    String yesNo(bool v) => tr(v ? 'apprYes' : 'apprNo');
    final out = <ApprovalDetailLine>[];
    void line(String key, {String? before, String? after}) => out.add(ApprovalDetailLine(tr(key), before: before, after: after));
    final p = req.payload;
    StaffMember? staffById(dynamic id) => _staff.where((s) => s.id == id?.toString()).firstOrNull;

    switch (req.actionType) {
      case ApprovalActionType.changePin:
        // The PIN itself is never shown.
        line('apprLogin', after: (p['fullName'] ?? (p['cred'] is StaffCredential ? (p['cred'] as StaffCredential).fullName : null) ?? p['id'])?.toString());
        line('apprWhat', after: p['action'] == 'delete' ? tr('apprLoginOff') : tr('apprPinChange'));
      case ApprovalActionType.addStaff:
        final m = Map<String, dynamic>.from((p['staff'] as Map?) ?? {});
        final role = StaffRole.fromDb(m['role']?.toString());
        final title = StaffRole.customTitleFromDb(m['role']?.toString());
        line('apprName', after: m['name']?.toString());
        line('apprRole', after: role == StaffRole.custom && title != null ? title : role.localizedName(lang));
        line('apprPhone', after: m['phone']?.toString());
        line('apprSalary', after: money(m['baseSalary']));
        if (role == StaffRole.washer) line('apprCommissionShare', after: pct(m['commissionRate']));
      case ApprovalActionType.deleteStaff:
        final st = staffById(p['staffId']);
        line('apprName', before: st?.name ?? p['staffId']?.toString());
        if (st != null) {
          line('apprRole', before: st.roleLabel(lang));
          line('apprSalary', before: money(st.baseSalaryMonthlyETB));
        }
      case ApprovalActionType.updateSalary:
        final st = staffById(p['staffId']);
        line('apprName', after: st?.name ?? p['staffId']?.toString());
        line('apprSalary', before: st == null ? null : money(st.baseSalaryMonthlyETB), after: money(p['baseSalary']));
        if (st == null || st.isWasher) {
          line('apprCommissionShare', before: st == null ? null : pct(st.commissionRate), after: pct(p['commissionRate']));
        }
      case ApprovalActionType.updatePrice:
        final pkg = _packages.where((x) => x.id == p['packageId']?.toString()).firstOrNull;
        final car = CarType.values.where((c) => c.name == p['carType']?.toString()).firstOrNull;
        line('apprPackage', after: pkg?.localizedName(lang) ?? p['packageId']?.toString());
        if (car != null) line('apprCarType', after: car.localizedName(lang));
        line('apprPrice', before: (pkg != null && car != null) ? money(pkg.getPriceFor(car)) : null, after: money(p['newPrice']));
      case ApprovalActionType.updateSeniorityShare:
        final raw = Map<String, dynamic>.from((p['shares'] as Map?) ?? {});
        for (final tier in [4, 3, 2, 1]) {
          out.add(ApprovalDetailLine('${tr('apprTier')} $tier',
              before: '${(_seniorityTierPercentages[tier] ?? 0).toStringAsFixed(1)}%',
              after: '${_num(raw['$tier']).toStringAsFixed(1)}%'));
        }
      case ApprovalActionType.otherChange:
        _otherChangeDetails(p['action']?.toString() ?? '', Map<String, dynamic>.from((p['args'] as Map?) ?? {}), out, money, pct, yesNo);
    }
    return out;
  }

  void _otherChangeDetails(
    String action,
    Map<String, dynamic> a,
    List<ApprovalDetailLine> out,
    String Function(dynamic) money,
    String Function(dynamic) pct,
    String Function(bool) yesNo,
  ) {
    final lang = _currentLang;
    void line(String key, {String? before, String? after}) => out.add(ApprovalDetailLine(tr(key), before: before, after: after));
    Map<String, dynamic> obj(String k) => Map<String, dynamic>.from((a[k] as Map?) ?? {});
    switch (action) {
      case 'teamCommissionRate':
        line('apprTeamRate', before: pct(_teamCommissionRate), after: pct(a['rate']));
      case 'showerPrice':
        line('apprShowerPrice', before: money(_showerPricePerPerson), after: money(a['price']));
      case 'retailItemSave':
        final n = RetailItem.fromJson(obj('item'));
        final o = _retailItems.where((r) => r.id == n.id).firstOrNull;
        line('apprName', before: o?.localizedName(lang), after: n.localizedName(lang));
        if (o == null) line('apprWhat', after: tr('apprNewItem'));
        line('apprPrice', before: o == null ? null : money(o.sellingPriceEtb), after: money(n.sellingPriceEtb));
        line('apprCost', before: o == null ? null : money(o.unitCostEtb), after: money(n.unitCostEtb));
        line('apprStock', before: o?.currentStock.toString(), after: n.currentStock.toString());
        line('apprMinStock', before: o?.minThreshold.toString(), after: n.minThreshold.toString());
        line('apprActive', before: o == null ? null : yesNo(o.isActive), after: yesNo(n.isActive));
      case 'retailItemDelete':
        final o = _retailItems.where((r) => r.id == a['id']?.toString()).firstOrNull;
        line('apprName', before: o?.localizedName(lang) ?? a['id']?.toString());
        if (o != null) {
          line('apprPrice', before: money(o.sellingPriceEtb));
          line('apprStock', before: o.currentStock.toString());
        }
      case 'serviceItemAdd':
      case 'serviceItemUpdate':
        final n = CarWashServiceItem.fromMap(obj('item'));
        final o = _serviceItems.where((i) => i.id == n.id).firstOrNull;
        line('apprName', before: o?.localizedName(lang), after: n.localizedName(lang));
        if (o == null) line('apprWhat', after: tr('apprNewItem'));
        for (final car in CarType.values) {
          final after = n.pricingByCarType[car];
          if (after == null) continue;
          final before = o?.pricingByCarType[car];
          line('apprPrice', before: before == null ? null : money(before), after: '${money(after)} (${car.localizedName(lang)})');
        }
        line('apprActive', before: o == null ? null : yesNo(o.isActive), after: yesNo(n.isActive));
      case 'serviceItemDelete':
      case 'serviceItemToggle':
        final o = _serviceItems.where((i) => i.id == a['id']?.toString()).firstOrNull;
        line('apprName', before: o?.localizedName(lang) ?? a['id']?.toString());
        if (o != null) {
          if (action == 'serviceItemToggle') {
            line('apprActive', before: yesNo(o.isActive), after: yesNo(!o.isActive));
          } else {
            line('apprWhat', after: tr('apprRemoved'));
          }
        }
      case 'carpetAddonAdd':
      case 'carpetAddonUpdate':
        final n = obj('item');
        final o = _carpetAddonServices.where((c) => c['id']?.toString() == n['id']?.toString()).firstOrNull;
        line('apprName', before: o?['name']?.toString(), after: n['name']?.toString());
        line('apprPrice', before: o == null ? null : money(o['price']), after: money(n['price']));
        if ((n['description'] ?? '').toString().isNotEmpty) {
          line('apprDescription', before: o?['description']?.toString(), after: n['description']?.toString());
        }
      case 'carpetAddonDelete':
        final o = _carpetAddonServices.where((c) => c['id']?.toString() == a['id']?.toString()).firstOrNull;
        line('apprName', before: o?['name']?.toString() ?? a['id']?.toString());
        if (o != null) line('apprPrice', before: money(o['price']));
      case 'missedCarApprove':
      case 'missedCarReject':
        final r = _missedCars.where((m) => m.id == a['id']?.toString()).firstOrNull;
        line('apprWhat', after: tr(action == 'missedCarApprove' ? 'apprMissedApprove' : 'apprMissedReject'));
        if (r != null) {
          line('apprPlate', after: r.plate);
          line('apprPackage', after: r.packageName);
          line('apprPrice', after: money(r.price + r.tip));
          line('apprPayment', after: r.paymentMethod);
          line('apprWashedAt', after: DateFormatter.formatDateTime(r.washedAt));
          line('apprReportedBy', after: r.requestedBy);
          if (r.reason.isNotEmpty) line('apprReason', after: r.reason);
        }
        final note = a['note']?.toString() ?? '';
        if (note.isNotEmpty) line('apprNote', after: note);
      case 'supplyRecipes':
        final n = SupplyRecipeBook.fromJson(obj('book'));
        final o = _supplyRecipes;
        var changes = 0;
        void diff(Map<String, Map<String, double>> before, Map<String, Map<String, double>> after) {
          final keys = {...before.keys, ...after.keys};
          for (final k in keys) {
            final b = before[k] ?? const <String, double>{};
            final f = after[k] ?? const <String, double>{};
            for (final s in {...b.keys, ...f.keys}) {
              if (b[s] == f[s]) continue;
              changes++;
              if (changes <= 12) {
                out.add(ApprovalDetailLine('$k • $s', before: b[s]?.toString(), after: f[s]?.toString()));
              }
            }
          }
        }
        diff(o.services, n.services);
        diff(o.other, n.other);
        if (o.minibusFactor != n.minibusFactor) {
          line('apprMinibusFactor', before: o.minibusFactor.toString(), after: n.minibusFactor.toString());
        }
        if (o.truckFactor != n.truckFactor) {
          line('apprTruckFactor', before: o.truckFactor.toString(), after: n.truckFactor.toString());
        }
        if (changes > 12) line('apprMoreChanges', after: '+${changes - 12}');
        if (changes == 0 && o.minibusFactor == n.minibusFactor && o.truckFactor == n.truckFactor) {
          line('apprWhat', after: tr('apprNoChange'));
        }
      case 'feedbackDelete':
        final f = _customerFeedback.where((x) => x.id == a['id']?.toString()).firstOrNull;
        line('apprName', before: f?.customerName ?? a['id']?.toString());
        if (f != null) {
          line('apprStars', before: '${f.stars}★');
          if (f.comment.isNotEmpty) line('apprComment', before: f.comment);
        }
      case 'bankSmsDelete':
        final t = _bankIncomingTransactions.where((x) => x.id == a['id']?.toString() || x.refNo == a['id']?.toString()).firstOrNull;
        line('apprRef', before: t?.refNo ?? a['id']?.toString());
        if (t != null) {
          line('apprPrice', before: money(t.amount));
          line('apprPayer', before: t.payerName ?? t.payerPhone ?? '-');
          line('apprWhen', before: DateFormatter.formatDateTime(t.receivedAt));
        }
      case 'receiptDelete':
        final b = _bookings.where((x) => x.id == a['id']?.toString()).firstOrNull;
        line('apprPlate', before: b?.licensePlate ?? a['id']?.toString());
        if (b != null) line('apprPrice', before: money(b.totalPrice));
      case 'receiptsClearAll':
        line('apprWhat', after: tr('apprReceiptsClear'));
      case 'sentinelMode':
        line('apprSentinelMode', before: _sentinelConfig.securityMode, after: a['mode']?.toString());
      case 'cashierSmsPhone':
        line('apprCashierSmsPhone', before: _cashierSmsPhone, after: a['phone']?.toString().trim());
      case 'bookingPhone':
        line('apprBookingPhone', before: _customerPhoneBookingNumber, after: a['phone']?.toString().trim());
      case 'monthlyExpense':
        line('apprMonthlyExpense',
            after: '${a['month']} • ${tr('expense_${a['category']}')}: ${money(_num(a['amount']))}');
      default:
        line('apprWhat', after: action);
    }
  }

  void rejectRequest(String requestId) {
    if (!_isSuperAdmin) return;
    final req = _pendingApprovals.where((r) => r.id == requestId).firstOrNull;
    _pendingApprovals.removeWhere((r) => r.id == requestId);
    notifyListeners();
    if (req != null && req.isShared) {
      _repository
          .decidePendingApproval(req.id, approved: false, decidedBy: _activeStaffFullName ?? 'Super Admin')
          .catchError((Object e) {
        debugPrint('Rejection not saved: $e');
        return false;
      });
    }
  }

  void goToWelcome() {
    _isWelcomeActive = true;
    _hasSeenEntranceSplash = true;
    notifyListeners();
  }

  void logout() {
    clearActiveStaff();
    setSuperAdminStatus(false);
    _currentRole = UserRole.customer;
    if (_repository.currentStaffSession != null) {
      _credentials = []; // live staff list is only for signed-in admins
    }
    // ignore: unawaited_futures
    _repository.signOutStaff();
    goToWelcome();
  }

  String _currentLang = 'EN';
  String get currentLang => _currentLang;
  String get currentLanguage => _currentLang;

  String tr(String key) => AppStrings.get(key, AppLanguage.fromCode(_currentLang));

  /// Repository errors carry a translation key; anything else is shown as-is.
  String _trError(String message) {
    final translated = tr(message);
    return translated.isEmpty || translated == message ? message : translated;
  }
  void setLanguage(String lang) {
    _currentLang = lang;
    DateFormatter.lang = lang;
    notifyListeners();
  }

  /// The whole app shows and picks dates in the Ethiopian calendar by default; one click
  /// switches to the Gregorian calendar (and back). Stored dates never change.
  bool get useEthiopianCalendar => DateFormatter.useEthiopian;
  void toggleCalendar() {
    DateFormatter.useEthiopian = !DateFormatter.useEthiopian;
    notifyListeners();
  }

  void switchRole(UserRole role) {
    _currentRole = role;
    _isWelcomeActive = false;
    _hasSeenEntranceSplash = true;
    notifyListeners();
    if (!_isTestEnvironment()) {
      syncStationState(force: true);
    }
  }

  // Cashier SMS Dispatch Gateway Configuration
  String _cashierSmsPhone = AppConstants.stationPhoneNumber;
  String get cashierSmsPhone => _cashierSmsPhone;
  void setCashierSmsPhone(String phone) {
    if (_deferToSuperAdmin('cashierSmsPhone', '${tr('apprCashierSmsPhone')}: ${phone.trim()}', {'phone': phone})) return;
    _cashierSmsPhone = phone.trim();
    notifyListeners();
  }

  // Customer Phone Call Booking Configuration (Hotline)
  String _customerPhoneBookingNumber = '0910046553';
  String get customerPhoneBookingNumber => _customerPhoneBookingNumber;
  Future<void> setCustomerPhoneBookingNumber(String phone) async {
    if (_deferToSuperAdmin('bookingPhone', '${tr('apprBookingPhone')}: ${phone.trim()}', {'phone': phone})) return;
    _customerPhoneBookingNumber = phone.trim();
    notifyListeners();
    try {
      await _repository.saveCustomerPhoneBookingNumber(_customerPhoneBookingNumber);
    } catch (e) {
      debugPrint('Failed to save customer phone booking number to repository: $e');
    }
  }

  // Welcome Advertising Video Reel & TikTok Showcase
  String _adVideoUrl = 'assets/videos/ad_video.mp4';
  String get adVideoUrl => _adVideoUrl;
  void setAdVideoUrl(String url) {
    _adVideoUrl = url.trim();
    notifyListeners();
  }

  String _tiktokUrl = 'https://www.tiktok.com/@bishecarwash';
  String get tiktokUrl => _tiktokUrl;
  void setTikTokUrl(String url) {
    _tiktokUrl = url.trim();
    notifyListeners();
  }

  String _tiktokThumbnailUrl = '';
  String get tiktokThumbnailUrl => _tiktokThumbnailUrl;
  void setTikTokThumbnailUrl(String url) {
    _tiktokThumbnailUrl = url.trim();
    notifyListeners();
  }

  // Super Admin Configured TikTok Rolling Reels (Official @bishecarwash Videos 1 to 7)
  List<TikTokAdVideo> _tiktokReels = [
    const TikTokAdVideo(
      id: 'reel-1',
      title: 'Active Snow Foam Cannon & Pre-Wash',
      subtitle: 'Triple-action foaming & streak-free dirt lift • Watch Reel',
      tiktokUrl: 'https://www.tiktok.com/@bishecarwash/video/7703232736168791303',
      thumbnailUrl: 'assets/images/reel_1.jpg',
    ),
    const TikTokAdVideo(
      id: 'reel-2',
      title: 'High-Pressure Chassis Steam Bay',
      subtitle: 'Deep wheel-well & engine chassis steam care • Watch Reel',
      tiktokUrl: 'https://www.tiktok.com/@bishecarwash/video/7703201662713728274',
      thumbnailUrl: 'assets/images/reel_2.jpg',
    ),
    const TikTokAdVideo(
      id: 'reel-3',
      title: 'Ceramic Shield & Paint Polish',
      subtitle: 'Hydrophobic ceramic shield & ultimate gloss • Watch Reel',
      tiktokUrl: 'https://www.tiktok.com/@bishecarwash/video/7701736769619905799',
      thumbnailUrl: 'assets/images/reel_3.jpg',
    ),
    const TikTokAdVideo(
      id: 'reel-4',
      title: 'Deep Interior & Leather Care',
      subtitle: 'Anti-bacterial steam & luxury cabin detailing • Watch Reel',
      tiktokUrl: 'https://www.tiktok.com/@bishecarwash/video/7700597195816357127',
      thumbnailUrl: 'assets/images/reel_4.jpg',
    ),
    const TikTokAdVideo(
      id: 'reel-5',
      title: 'Wheel-Well & Tire Gloss Treatment',
      subtitle: 'Brake-dust dissolve & deep satin tire dressing • Watch Reel',
      tiktokUrl: 'https://www.tiktok.com/@bishecarwash/video/7699125432259464455',
      thumbnailUrl: 'assets/images/reel_5.jpg',
    ),
    const TikTokAdVideo(
      id: 'reel-6',
      title: 'Engine Bay Detailing & Degrease',
      subtitle: 'Precision dry-steam grease wipe & harness coat • Watch Reel',
      tiktokUrl: 'https://www.tiktok.com/@bishecarwash/video/7698005404336573703',
      thumbnailUrl: 'assets/images/reel_6.jpg',
    ),
    const TikTokAdVideo(
      id: 'reel-7',
      title: 'Water-Beading Hydrophobic Rinse',
      subtitle: 'Extreme water repelling & fast crystal dry coat • Watch Reel',
      tiktokUrl: 'https://www.tiktok.com/@bishecarwash/video/7696533703924682002',
      thumbnailUrl: 'assets/images/reel_7.jpg',
    ),
  ];
  List<TikTokAdVideo> get tiktokReels => List.unmodifiable(_tiktokReels);

  // Inventory: Fixed Assets & Consumables
  List<FixedAsset> _fixedAssets = List.from(InitialInventorySeed.getFixedAssets());
  List<FixedAsset> get fixedAssets => _fixedAssets;

  List<ConsumableItem> _consumables = List.from(InitialInventorySeed.getConsumables());
  List<ConsumableItem> get consumables => _consumables;

  List<DailyHandover> _dailyHandovers = [];
  List<DailyHandover> get dailyHandovers => _dailyHandovers;

  List<StockTransaction> _stockTransactions = [];
  List<StockTransaction> get stockTransactions => _stockTransactions;

  // Supplies used per service (Admin recipes). Starting estimates until the Admin saves corrections.
  SupplyRecipeBook _supplyRecipes = SupplyRecipeBook.defaults();
  SupplyRecipeBook get supplyRecipes => _supplyRecipes;

  // Real use learned by the laptop Super AI (null until it has saved a result).
  SupplyRealUse? _supplyRealUse;
  SupplyRealUse? get supplyRealUse => _supplyRealUse;
  SupplyEstimator get supplyEstimator => SupplyEstimator(book: _supplyRecipes, consumables: _consumables);

  /// Expected supplies for the finished jobs (cars, carpets, showers) in a period.
  SupplyEstimate supplyEstimateFor(bool Function(DateTime moment) inPeriod) {
    final finished = _bookings.where(
      (b) => b.status == WashStatus.completed && inPeriod(FinancialTotalsService.revenueMoment(b)),
    );
    final showers = _showerRecords
        .where((s) => inPeriod(s.recordedAt))
        .map((s) => (s.userCount, s.totalAmount));
    return supplyEstimator.estimate(
      bookings: finished,
      packageKeyOf: (b) => b.package.packageKey,
      showers: showers,
    );
  }

  /// Supplies really used in a period: empties returned for full ones, plus
  /// daily consumption records (item id → quantity).
  Map<String, double> suppliesUsedFor(bool Function(DateTime moment) inPeriod) {
    final out = <String, double>{};
    for (final t in _stockTransactions) {
      if ((t.type == 'emptyExchangeConsumption' || t.type == 'dailyConsumption') && inPeriod(t.date)) {
        out[t.itemId] = (out[t.itemId] ?? 0) + t.quantity;
      }
    }
    return out;
  }

  Future<void> saveSupplyRecipes(SupplyRecipeBook book) async {
    if (_deferToSuperAdmin('supplyRecipes', tr('apprRecipes'), {'book': book.toJson()})) return;
    _supplyRecipes = book;
    notifyListeners();
    await _repository.saveSupplyRecipesJson(jsonEncode(book.toJson()));
  }

  Future<void> _loadSupplyRecipes() async {
    try {
      final raw = await _repository.getSupplyRecipesJson();
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) _supplyRecipes = SupplyRecipeBook.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (e) {
      debugPrint('Supply recipes load failed: $e');
    }
    try {
      final raw = await _repository.getSupplyRealUseJson();
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) _supplyRealUse = SupplyRealUse.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (e) {
      debugPrint('Supply real use load failed: $e');
    }
  }

  // Monthly overheads now come from the Admin's real monthly expenses (see monthlyOverheads).
  /// The month's real expenses as entered by the Admin (rent, chemicals, government tax,
  /// misc) for the loaded pay month; VAT is separate (from Brighten's accounts). They
  /// replace the old fixed estimates. Empty until the Admin enters them.
  List<MonthlyOverheadExpense> get monthlyOverheads => [
        for (final c in MonthlyExpense.categories)
          if (monthExpenseAmount(c) > 0)
            MonthlyOverheadExpense(
              id: c == MonthlyExpense.rent ? 'overhead_rent' : 'expense_$c',
              name: tr('expense_$c'),
              nameAmharic: tr('expense_$c'),
              nameOromo: tr('expense_$c'),
              monthlyAmountEtb: monthExpenseAmount(c) / payrollMonthsInRange,
              category: c == MonthlyExpense.rent ? 'Rent' : (c == MonthlyExpense.govTax ? 'Taxes' : 'Operational'),
            ),
      ];

  double get totalMonthlyOverheads => monthlyOverheads.fold<double>(0.0, (sum, o) => sum + o.monthlyAmountEtb);
  double get totalDailyOverheadAccrual => totalMonthlyOverheads / 30.0;

  double get dailyMachineryDepreciation {
    final activeAssets = _fixedAssets.where((a) => a.condition != AssetCondition.decommissioned);
    final totalVal = activeAssets.fold<double>(0.0, (sum, a) => sum + (a.assetValueEtb * a.quantity));
    // Standard 3-year straight line amortization (1095 days)
    return totalVal > 0 ? totalVal / (3.0 * 365.0) : 0.0;
  }

  /// Changes one of the month's expenses (kept for older callers such as the AI
  /// assistant): 'overhead_rent' / 'expense_<category>' -> the Admin's monthly expense.
  Future<void> updateOverheadExpense(String id, double newMonthlyAmount) async {
    final category = id == 'overhead_rent' ? MonthlyExpense.rent : id.replaceFirst('expense_', '');
    if (!MonthlyExpense.categories.contains(category)) return;
    await saveMonthlyExpense(category, newMonthlyAmount);
  }

  // BISHE AI Executive Engine. Gemini runs on the Supabase server function
  // `ai-executive`; the Gemini key is a server secret and never reaches a browser.
  /// True when deep chat can use the AI server (a staff member is signed in).
  bool get aiCloudAvailable => _repository.currentStaffSession != null;

  /// Sends one Gemini request through the AI server (null: not available here).
  Future<Map<String, dynamic>?> askAiServer(Map<String, dynamic> request) => _repository.askAiServer(request);

  DailyHandover? get activeHandover => _dailyHandovers.cast<DailyHandover?>().firstWhere(
    (h) => h?.status == HandoverStatus.active,
    orElse: () => null,
  );

  Future<void> setTikTokReels(List<TikTokAdVideo> reels) async {
    _tiktokReels = List.from(reels);
    notifyListeners();
    try {
      await _repository.saveTikTokReels(_tiktokReels);
    } catch (e) {
      debugPrint('Failed to save TikTok reels to repository: $e');
    }
  }

  Future<void> addTikTokReel(TikTokAdVideo reel) async {
    _tiktokReels.add(reel);
    notifyListeners();
    try {
      await _repository.saveTikTokReels(_tiktokReels);
    } catch (e) {
      debugPrint('Failed to save TikTok reels to repository: $e');
    }
  }

  Future<void> updateTikTokReel(int index, TikTokAdVideo reel) async {
    if (index >= 0 && index < _tiktokReels.length) {
      _tiktokReels[index] = reel;
      notifyListeners();
      try {
        await _repository.saveTikTokReels(_tiktokReels);
      } catch (e) {
        debugPrint('Failed to save TikTok reels to repository: $e');
      }
    }
  }

  Future<void> removeTikTokReel(int index) async {
    if (index >= 0 && index < _tiktokReels.length && _tiktokReels.length > 1) {
      _tiktokReels.removeAt(index);
      notifyListeners();
      try {
        await _repository.saveTikTokReels(_tiktokReels);
      } catch (e) {
        debugPrint('Failed to save TikTok reels to repository: $e');
      }
    }
  }

  // Customer Satisfaction & Feedback Moderation State
  List<CustomerFeedback> _customerFeedback = [];
  DateTime? _lastFeedbackSubmitAt;

  List<CustomerFeedback> get allCustomerFeedback => List.unmodifiable(_customerFeedback);
  List<CustomerFeedback> get pendingCustomerFeedback =>
      _customerFeedback.where((f) => f.status == FeedbackStatus.pending).toList();
  List<CustomerFeedback> get approvedCustomerFeedback =>
      _customerFeedback.where((f) => f.status == FeedbackStatus.approved).toList();
  List<CustomerFeedback> get ignoredCustomerFeedback =>
      _customerFeedback.where((f) => f.status == FeedbackStatus.ignored).toList();

  double get averageApprovedRating {
    final approved = approvedCustomerFeedback;
    if (approved.isEmpty) return 0.0;
    return approved.fold<int>(0, (sum, f) => sum + f.stars) / approved.length;
  }

  /// Submits new customer feedback to the Admin pending moderation queue.
  /// Returns an AppStrings error key if spam-blocked or rate-limited, else null.
  Future<String?> submitCustomerFeedback({
    required int stars,
    String comment = '',
    String customerName = '',
  }) async {
    final linkError = CustomerFeedback.validateOpinion(comment);
    if (linkError != null) return linkError;

    if (_lastFeedbackSubmitAt != null &&
        DateTime.now().difference(_lastFeedbackSubmitAt!).inSeconds < 15) {
      return 'feedbackCooldownError';
    }

    final entry = CustomerFeedback(
      id: _uid('FDB'),
      stars: stars.clamp(1, 4),
      comment: comment.trim(),
      customerName: customerName.trim(),
      createdAt: DateTime.now(),
      status: FeedbackStatus.pending,
    );

    _customerFeedback.insert(0, entry);
    _lastFeedbackSubmitAt = DateTime.now();
    notifyListeners();
    try {
      await _repository.saveCustomerFeedback(_customerFeedback);
    } catch (e) {
      debugPrint('Failed to persist customer feedback: $e');
    }
    return null;
  }

  /// Admin approves or ignores a customer feedback submission.
  Future<void> moderateCustomerFeedback(String id, FeedbackStatus newStatus) async {
    final idx = _customerFeedback.indexWhere((f) => f.id == id);
    if (idx == -1) return;
    _customerFeedback[idx] = _customerFeedback[idx].copyWith(status: newStatus);
    notifyListeners();
    try {
      await _repository.saveCustomerFeedback(_customerFeedback);
    } catch (e) {
      debugPrint('Failed to persist moderated feedback: $e');
    }
  }

  Future<void> deleteCustomerFeedback(String id) async {
    if (_deferToSuperAdmin('feedbackDelete', '${tr('apprFeedbackDelete')}: $id', {'id': id})) return;
    _customerFeedback.removeWhere((f) => f.id == id);
    notifyListeners();
    try {
      await _repository.saveCustomerFeedback(_customerFeedback);
    } catch (e) {
      debugPrint('Failed to delete customer feedback: $e');
    }
  }

  // Repository Data Caches
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String? get closingCloudSyncError => _repository.lastClosingSyncError;

  void clearClosingCloudSyncError() {
    _repository.clearClosingSyncError();
    notifyListeners();
  }

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<WashBooking> _bookings = [];
  List<WashBooking> get bookings => _bookings;

  List<StationBay> _bays = [];
  /// Wash bays with their live status: a bay is busy only while a car in it is
  /// assigned or washing (drying frees it), so a finished car never leaves it "Busy".
  List<StationBay> get bays {
    final source = _publicQueueSnapshot ?? _bookings;
    final inBay = source.where((b) => !b.isCarpet && WashDispatcher.occupiesWashBay(b.status)).toList();
    final used = <String>{};
    final result = <StationBay>[];
    for (final bay in _bays) {
      if (bay.type == BayType.mobileVan || bay.status == BayStatus.maintenance) {
        result.add(bay);
        continue;
      }
      WashBooking? active;
      for (final b in inBay) {
        if (b.assignedBay == bay.type && !used.contains(b.id)) {
          active = b;
          break;
        }
      }
      if (active != null) used.add(active.id);
      result.add(active == null
          ? bay.copyWith(status: BayStatus.vacant, clearActive: true)
          : bay.copyWith(
              status: BayStatus.occupied,
              activeBookingId: active.id,
              activeLicensePlate: active.licensePlate,
              startedAt: active.washStartedAt,
            ));
    }
    // Customer view: the public queue may not say which bay a car is in.
    final unplaced = inBay.where((b) => !used.contains(b.id) && b.assignedBay == null).toList();
    for (var i = 0; i < result.length && unplaced.isNotEmpty; i++) {
      final bay = result[i];
      if (bay.type == BayType.mobileVan || !bay.isVacant) continue;
      final b = unplaced.removeAt(0);
      result[i] = bay.copyWith(status: BayStatus.occupied, activeLicensePlate: b.licensePlate);
    }
    return result;
  }

  List<WashPackage> _packages = [];
  List<WashPackage> get packages => _packages;

  List<CarWashServiceItem> _serviceItems = [];
  List<CarWashServiceItem> get serviceItems => _serviceItems;
  List<CarWashServiceItem> get activeServiceItems => _serviceItems.where((i) => i.isActive).toList();

  List<BankIncomingTransaction> _bankIncomingTransactions = [];
  List<BankIncomingTransaction> get bankIncomingTransactions => _bankIncomingTransactions;

  final Set<String> _deletedBankTxnIds = {};
  final Set<String> _deletedStationReceiptBookingIds = {};

  bool isStationReceiptDeleted(String bookingId) => _deletedStationReceiptBookingIds.contains(bookingId);
  bool isBankTxnDeleted(String id) => _deletedBankTxnIds.contains(id);

  // No heartbeat until a phone really reports: never start as "online".
  SentinelConfig _sentinelConfig = const SentinelConfig();
  SentinelConfig get sentinelConfig => _sentinelConfig;

  /// PayGuard phones (Manager, Brighten, ...) with what each one last reported.
  List<PayGuardPhone> _payGuardPhones = [];
  List<PayGuardPhone> get payGuardPhones => _payGuardPhones;

  int get payGuardOnlineCount =>
      _payGuardPhones.where((p) => p.status == PayGuardPhoneStatus.online).length;

  /// True only when there is at least one phone and every phone reported recently.
  bool get payGuardAllOnline =>
      _payGuardPhones.isNotEmpty && payGuardOnlineCount == _payGuardPhones.length;

  /// Lowest battery among phones that reported one; null when none has.
  int? get payGuardLowestBattery {
    final levels = _payGuardPhones.map((p) => p.batteryLevel).whereType<int>().toList();
    if (levels.isEmpty) return null;
    return levels.reduce((a, b) => a < b ? a : b);
  }

  PayGuardPhone? payGuardPhoneById(String? id) {
    if (id == null) return null;
    for (final p in _payGuardPhones) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<StaffMember> _staff = [];
  List<StaffMember> get staff => _staff;

  List<CommissionLog> _commissionLogs = [];
  List<CommissionLog> get commissionLogs => _commissionLogs;

  List<StaffCredential> _credentials = [];
  List<StaffCredential> get credentials => _credentials;

  /// Authenticate entered PIN for requested role via deep authenticator module (synchronous check)
  bool authenticateRole(UserRole role, String enteredPin) {
    return StaffAuthenticator.authenticate(
      role: role,
      enteredPin: enteredPin,
      credentials: _credentials,
    );
  }

  /// Retrieves the matched credential if PIN and role match an active record.
  StaffCredential? getMatchedCredential(UserRole role, String enteredPin) {
    final pin = enteredPin.trim();
    final roleCredentials = _credentials.where((c) => c.role == role && c.isActive).toList();
    try {
      return roleCredentials.firstWhere((c) => c.pin.trim() == pin);
    } catch (_) {
      return null;
    }
  }

  /// Staff sign-in. Live: Supabase Auth (see SupabaseWashRepositoryImpl.verifyStaffPin);
  /// when the internet is down, a desk role can unlock with the PIN it last used
  /// online on this device. In-memory test repositories keep their own check.
  Future<bool> authenticateRoleAsync(UserRole role, String enteredPin) async {
    final ok = await _repository.verifyStaffPin(role, enteredPin);
    if (!ok) return false;

    final session = _repository.currentStaffSession;
    if (session != null) {
      _activeStaffFullName = session.fullName;
      _activeStaffUsername = session.username;
      _isSuperAdmin = role == UserRole.admin && session.isSuperAdmin;
      notifyListeners();
      if (!session.isOffline) {
        // Staff-only lists (washers, commission logs) are not readable while signed out,
        // so a fresh sign-in must load them now (otherwise the desk shows 0 washers).
        // Each step on its own: one failing must not stop the other or the sign-in.
        try {
          await _refreshStaff();
        } catch (e) {
          debugPrint('Staff list refresh after sign-in failed: $e');
        }
        try {
          await _refreshCredentials();
        } catch (e) {
          debugPrint('Credentials refresh after sign-in failed: $e');
        }
        // PayGuard data is staff-only too: load it now, not on the next page reload.
        try {
          await _refreshPayGuard();
        } catch (e) {
          debugPrint('PayGuard refresh after sign-in failed: $e');
        }
      }
      return true;
    }

    if (role == UserRole.admin) {
      final cred = getMatchedCredential(role, enteredPin);
      final isSuper = cred != null &&
          (cred.username.toLowerCase() == 'admin' ||
              cred.fullName.toLowerCase().contains('super admin') ||
              cred.id == 'cred-admin');
      setSuperAdminStatus(isSuper);
    }
    return true;
  }

  /// Supervisor approval on a desk (e.g. Manager/Admin PIN to unlock a closed shift):
  /// checks the PIN WITHOUT signing in as that person, so the desk stays signed in
  /// as itself.
  Future<bool> verifyPinWithoutSignIn(UserRole role, String pin) => _repository.checkStaffPin(role, pin);

  /// Why the last sign-in failed: wrong_pin, not_linked, offline_no_record, locked.
  String? get lastAuthFailure => _repository.lastAuthFailure;

  /// Signed-in staff session from Supabase, or null (customer / in-memory tests).
  StaffSession? get staffSession => _repository.currentStaffSession;

  bool get isOfflineStaffSession => _repository.currentStaffSession?.isOffline == true;

  /// Saves made without internet that are still waiting to be sent.
  int get pendingSaveCount => _repository.pendingWriteCount;

  /// True when the offline queue is full and new saves are being refused.
  bool get pendingQueueFull => PendingWriteQueue.isFull;

  /// Saves the server refused (rules or wrong data, not a network drop). Shown to staff as
  /// "not saved" so nothing is lost silently; they can send one again or remove it.
  List<PendingWrite> get refusedSaves => _repository.refusedSaves;
  int get refusedSaveCount => _currentRole == UserRole.customer ? 0 : _repository.refusedSaves.length;

  Future<bool> retryRefusedSave(int index) async {
    final ok = await _repository.retryRefusedSave(index);
    if (ok) await syncStationState(force: true);
    notifyListeners();
    return ok;
  }

  void dismissRefusedSave(int index) {
    final list = _repository.refusedSaves;
    if (index < 0 || index >= list.length) return;
    final w = list[index];
    logStaffAction(
      staffName: activeStaffFullName ?? currentRole.displayName,
      role: currentRole,
      category: StaffActionCategory.adminCorrection,
      title: 'Not-saved change removed • ${w.method} ${w.endpoint.split('?').first}',
      stepTrail: ['Queued: ${w.queuedAt.toIso8601String()}', 'Server said: ${w.body?['__error'] ?? ''}'],
      anomalyWarning: 'A change the server refused was removed without being saved',
      isPotentialMistake: true,
    );
    _repository.dismissRefusedSave(index);
    notifyListeners();
  }

  // Currently active customer booking (for live tracking in Customer UI)
  String? _activeTrackingBookingId;
  String? get activeTrackingBookingId => _activeTrackingBookingId;

  WashBooking? get activeTrackingBooking {
    if (_activeTrackingBookingId == null) return null;
    try {
      return _bookings.firstWhere((b) => b.id == _activeTrackingBookingId);
    } catch (_) {
      return null;
    }
  }

  void setActiveTrackingBooking(String bookingId) {
    _activeTrackingBookingId = bookingId;
    notifyListeners();
  }

  void clearActiveTrackingBooking() {
    _activeTrackingBookingId = null;
    notifyListeners();
  }

  /// Clears all booked vehicles from queue, history, and bays, along with all operational history across the app
  Future<void> clearAllBookings() async {
    _bookings = [];
    _hasMoreOlderBookings = false;
    _commissionLogs = [];
    _activeTrackingBookingId = null;
    _bays = _bays.map((b) => b.copyWith(
      status: BayStatus.vacant,
      activeBookingId: null,
      activeLicensePlate: null,
      assignedWasherName: null,
    )).toList();
    _bankDeposits.clear();
    _dailyFinancialClosings.clear();
    _pettyCashExpenses.clear();
    _washerAttendances.clear();
    _weeklyCommissionReports.clear();
    _dailyHandovers.clear();
    _stockTransactions.clear();
    _pendingApprovals.clear();
    _supplyRecipes = SupplyRecipeBook.defaults();
    _consumables = List.from(InitialInventorySeed.getConsumables());
    _showerRecords.clear();
    _retailSales.clear();
    _todayDisbursements.clear();
    _shiftAttendance.clear();
    _unsavedAttendanceKeys.clear();
    _hasNewCashierClosingAlert = false;
    _latestClosingAlert = null;
    _repository.clearClosingSyncError();
    notifyListeners();
    await _repository.clearAllBookings();
    try {
      final freshBays = await _repository.getBays();
      if (freshBays.isNotEmpty) {
        _bays = List.from(freshBays);
      }
    } catch (_) {}
    notifyListeners();
  }

  /// Privacy-safe lookup for a customer's specific vehicle
  /// Customer screens: cars still waiting or washing today (car wash only).
  /// Drying cars are out of the bays, so they are not in this queue.
  /// For customers this comes from the station_status RPC (no names or phones).
  List<WashBooking>? _publicQueueSnapshot;
  List<WashBooking> get customerQueueAhead {
    final source = _publicQueueSnapshot ?? _bookings;
    return source
        .where((b) => !b.isCarpet && WashDispatcher.needsWashBay(b.status))
        .toList();
  }

  /// Customer search: this phone's bookings first, then the server (status only).
  /// Customer tracking: the car in progress (washing, drying, ready) with this 4-digit
  /// [code], sent by SMS at Start Wash. The [plate] is optional; when given it must match.
  /// Carpets are not tracked. Null when nothing matches.
  Future<WashBooking?> searchCustomerBooking(String code, {String plate = ''}) async {
    final c = code.trim();
    if (!RegExp(r'^\d{4}$').hasMatch(c)) return null;
    final local = _findTrackableByCode(c, plate);
    if (local != null) return local;
    final remote = await _repository.findCustomerBooking(code: c, plate: plate);
    if (remote == null || remote.isCarpet || !_isTrackableStatus(remote.status)) return null;
    if (!_bookings.any((b) => b.id == remote.id)) {
      _bookings = [remote, ..._bookings];
      notifyListeners();
    }
    return remote;
  }

  static bool _isTrackableStatus(WashStatus s) =>
      s == WashStatus.washing || s == WashStatus.drying || s == WashStatus.readyForPickup;

  static String _cleanPlate(String p) => p.trim().toUpperCase().replaceAll(' ', '').replaceAll('-', '');

  WashBooking? _findTrackableByCode(String code, String plate) {
    final p = _cleanPlate(plate);
    for (final b in _bookings) {
      if (b.isCarpet || b.trackCode != code || !_isTrackableStatus(b.status)) continue;
      if (p.isNotEmpty && _cleanPlate(b.licensePlate) != p) continue;
      return b;
    }
    return null;
  }

  /// Gives a car its 4-digit tracking code at Start Wash (once), saved with the booking.
  Future<String?> _ensureTrackCode(String bookingId) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    if (i == -1 || _bookings[i].isCarpet) return null;
    final existing = _bookings[i].trackCode;
    if (existing != null && existing.isNotEmpty) return existing;
    final code = (1000 + math.Random.secure().nextInt(9000)).toString();
    _bookings[i] = _bookings[i].copyWith(trackCode: code);
    notifyListeners();
    try {
      await _repository.saveTrackCode(bookingId, code);
    } catch (e) {
      debugPrint('Track code save error: $e');
    }
    return code;
  }

  WashBooking? findBookingByPhoneOrPlate(String query, {bool? isCarpet}) {
    final clean = query.trim().toUpperCase().replaceAll(' ', '').replaceAll('-', '');
    if (clean.isEmpty) return null;
    try {
      return _bookings.firstWhere((b) {
        if (isCarpet != null && b.isCarpet != isCarpet) return false;
        // Customer tracking: a wash marked Completed (or cancelled) can no longer be tracked.
        if (b.status == WashStatus.completed || b.status == WashStatus.cancelled) return false;
        final pPlate = b.licensePlate.toUpperCase().replaceAll(' ', '').replaceAll('-', '');
        final pPhone = b.customerPhone.replaceAll(' ', '').replaceAll('-', '');
        return pPlate.contains(clean) || clean.contains(pPlate) || pPhone.contains(clean) || clean.contains(pPhone);
      });
    } catch (_) {
      return null;
    }
  }

  // Shower Service State
  final List<ShowerRecord> _showerRecords = [];
  List<ShowerRecord> get showerRecords => List.unmodifiable(_showerRecords);

  double _showerPricePerPerson = 50.0;
  double get showerPricePerPerson => _showerPricePerPerson;

  void updateShowerPrice(double price) {
    if (_deferToSuperAdmin('showerPrice', '${tr('apprShowerPrice')}: ${price.toStringAsFixed(0)} ETB', {'price': price})) return;
    _showerPricePerPerson = price;
    notifyListeners();
  }

  Future<void> recordShowerEntry({
    required int userCount,
    required PaymentMethod paymentMethod,
    required String cashierName,
    String? role,
    String? receiptScreenshot,
    String? transactionRef,
    String? notes,
    String? paidToPhone,
  }) async {
    final effectiveRole = role ?? (currentRole == UserRole.manager ? 'operationalManager' : 'cashier');
    final record = ShowerRecord(
      id: _uid('SHW'),
      userCount: userCount,
      unitPrice: _showerPricePerPerson,
      totalAmount: userCount * _showerPricePerPerson,
      paymentMethod: paymentMethod,
      recordedAt: DateTime.now(),
      recordedBy: cashierName,
      recordedByRole: effectiveRole,
      receiptScreenshot: receiptScreenshot,
      transactionRef: transactionRef,
      notes: notes,
      paidToPhone: paymentMethod.isDigital ? paidToPhone : null,
    );
    _showerRecords.insert(0, record);
    // One soap bar is used for each person booked.
    await _adjustShowerSoap(-userCount, record.id);
    // One ticket of this desk's batch and one soap of the store's batch per person.
    _bumpShowerBatches(ShowerBatch.deskOfRole(effectiveRole), userCount, record.totalAmount);

    final total = userCount * _showerPricePerPerson;
    final stepList = [
      'Users Count: $userCount persons',
      'Price Per Person: ${_showerPricePerPerson.toStringAsFixed(0)} ETB',
      'Total Amount: ${total.toStringAsFixed(0)} ETB',
      'Payment: ${paymentMethod.name.toUpperCase()}',
      if (transactionRef != null && transactionRef.isNotEmpty) 'Transaction Ref: $transactionRef',
      if (receiptScreenshot != null) 'Proof photo attached',
      if (record.paidToPhone != null) 'Paid to account: ${record.paidToPhone}',
    ];

    String? warning;
    bool isMistake = false;
    if (paymentMethod != PaymentMethod.cash && (transactionRef == null || transactionRef.trim().isEmpty) && receiptScreenshot == null) {
      warning = 'Digital shower payment recorded without reference or screenshot';
      isMistake = true;
    }

    logStaffAction(
      staffName: cashierName,
      role: currentRole,
      category: StaffActionCategory.showerService,
      title: 'Shower Service Logged • $userCount Persons (${total.toStringAsFixed(0)} ETB)',
      stepTrail: stepList,
      relatedEntityId: record.id,
      anomalyWarning: warning,
      isPotentialMistake: isMistake,
      metadata: {'showerId': record.id, 'users': userCount, 'total': total, 'method': paymentMethod.name},
    );

    notifyListeners();
    try {
      await _repository.upsertShowerRecord(record);
    } catch (e) {
      debugPrint('Failed to persist shower records: $e');
    }
    await loadShowerBatches();
  }

  Future<void> updateShowerRecord({
    required String id,
    int? userCount,
    PaymentMethod? paymentMethod,
    String? notes,
    String? paidToPhone,
  }) async {
    final idx = _showerRecords.indexWhere((s) => s.id == id);
    if (idx != -1) {
      final existing = _showerRecords[idx];
      final newCount = userCount ?? existing.userCount;
      // After closing only the payment method may change (rule: the amount needs the Admin).
      if (newCount != existing.userCount) _guardDeskEdit(existing.recordedAt, existing.recordedByRole);
      final newMethod = paymentMethod ?? existing.paymentMethod;
      if (newCount != existing.userCount) await _adjustShowerSoap(existing.userCount - newCount, id);
      // The account it was paid to goes with the method: kept/changed for digital, none for cash
      // (so VAT on Brighten money and the owner's check see the edit).
      final isDigital = newMethod != PaymentMethod.cash;
      _showerRecords[idx] = ShowerRecord(
        id: existing.id,
        userCount: newCount,
        unitPrice: existing.unitPrice,
        totalAmount: newCount * existing.unitPrice,
        paymentMethod: newMethod,
        recordedAt: existing.recordedAt,
        recordedBy: existing.recordedBy,
        recordedByRole: existing.recordedByRole,
        receiptScreenshot: existing.receiptScreenshot,
        transactionRef: existing.transactionRef,
        notes: notes ?? existing.notes,
        paidToPhone: isDigital ? (paidToPhone ?? existing.paidToPhone) : null,
        confirmStatus: isDigital ? existing.confirmStatus : null,
        confirmedBy: isDigital ? existing.confirmedBy : null,
        confirmedAt: isDigital ? existing.confirmedAt : null,
      );
      notifyListeners();
      try {
        await _repository.upsertShowerRecord(_showerRecords[idx]);
      } catch (e) {
        debugPrint('Failed to update shower records: $e');
      }
      await loadShowerBatches();
    }
  }

  /// The shower soap is a store item ('Soap for Shower'): [change] bars are added (+) or used (-).
  /// A shower is never blocked when the soap is finished: the stock stays at 0 and the
  /// Storekeeper sees it as out of stock.
  Future<void> _adjustShowerSoap(int change, String showerId) async {
    if (change == 0) return;
    final idx = _consumables.indexWhere((c) => c.id == 'CS-018' || c.name.toLowerCase().startsWith('soap for shower'));
    if (idx == -1) return;
    final item = _consumables[idx];
    final newStock = (item.currentStock + change).clamp(0.0, double.infinity);
    final used = item.currentStock - newStock; // what really changed (never below 0)
    if (used == 0) return;
    final updated = item.copyWith(currentStock: newStock);
    _consumables[idx] = updated;
    final tx = StockTransaction(
      id: _uid('SHS'),
      date: DateTime.now(),
      itemId: item.id,
      itemName: item.name,
      type: 'showerSoap',
      quantity: used.abs(),
      unit: item.unit,
      unitCostEtb: item.unitCostEtb,
      totalCostEtb: used.abs() * item.unitCostEtb,
      recordedBy: activeStaffFullName ?? 'Station',
      notes: change < 0 ? 'Shower $showerId: ${-change} bar(s) used' : 'Shower $showerId changed: ${change} bar(s) put back',
    );
    _stockTransactions.insert(0, tx);
    notifyListeners();
    try {
      await _repository.saveConsumable(updated);
      await _repository.recordStockTransaction(tx);
    } catch (e) {
      debugPrint('Shower soap stock save failed: $e');
    }
  }

  Future<void> deleteShowerRecord(String id, {bool deletedOnServer = false}) async {
    final gone = _showerRecords.where((s) => s.id == id).firstOrNull;
    if (gone != null) _guardDeskEdit(gone.recordedAt, gone.recordedByRole);
    if (gone != null) await _adjustShowerSoap(gone.userCount, id);
    _showerRecords.removeWhere((s) => s.id == id);
    _extraShowers.remove(id);
    notifyListeners();
    if (!deletedOnServer) {
      try {
        await _repository.deleteShowerRecordById(id);
      } catch (e) {
        debugPrint('Failed to delete shower records: $e');
      }
    }
    await loadShowerBatches();
  }

  /// The desk role saved on a payment ('cashier' / 'operationalManager') for the signed-in desk.
  String? get _myDeskPaymentRole => switch (_currentRole) {
        UserRole.cashier => 'cashier',
        UserRole.manager => 'operationalManager',
        _ => null,
      };

  bool _isMyDeskPayment(String? collectedByRole) {
    if (_currentRole == UserRole.admin) return true;
    final mine = _myDeskPaymentRole;
    if (mine == null) return false;
    final r = (collectedByRole ?? '').toLowerCase();
    if (mine == 'cashier') return r == 'cashier';
    return r == 'operationalmanager' || r == 'manager';
  }

  /// Paid cars and carpets whose payment method this desk may correct: its own payments of
  /// today and yesterday (the Admin: everyone's), one method only (not split).
  List<WashBooking> paymentMethodFixCandidates() {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final list = _bookings.where((b) {
      final p = b.payment;
      if (!p.isPaid || p.isSplit || p.isOnAccount || b.status == WashStatus.cancelled) return false;
      if (!_isMyDeskPayment(p.collectedByRole)) return false;
      final at = FinancialTotalsService.revenueMoment(b);
      return StationTime.isSameDay(at, now) || StationTime.isSameDay(at, yesterday);
    }).toList()
      ..sort((a, b) => FinancialTotalsService.revenueMoment(b).compareTo(FinancialTotalsService.revenueMoment(a)));
    return list;
  }

  /// Corrects the payment method of a paid car (rule: the desk that saved it, even after its
  /// closing; the amount never changes here, that needs the Admin). A digital method needs
  /// the account it was paid to. The owner's check starts again (pending).
  Future<void> correctPaymentMethod(String bookingId, PaymentMethod method, {String? paidToPhone}) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    if (i == -1) throw StateError(tr('methodFixNotFound'));
    final b = _bookings[i];
    final p = b.payment;
    if (!p.isPaid || p.isSplit || p.isOnAccount) throw StateError(tr('methodFixNotAllowed'));
    if (!_isMyDeskPayment(p.collectedByRole)) throw StateError(tr('methodFixOtherDesk'));
    if (method == p.method && (method == PaymentMethod.cash || paidToPhone == p.paidToPhone)) return;
    if (method.isDigital && (paidToPhone == null || paidToPhone.isEmpty)) {
      throw StateError(tr('methodFixPickAccount'));
    }
    final afterClosing = isMomentInClosedShift(FinancialTotalsService.revenueMoment(b), p.collectedByRole);
    final fixed = b.copyWith(
      payment: PaymentInfo(
        isPaid: true,
        method: method,
        amount: p.amount,
        tipAmount: p.tipAmount,
        transactionRef: p.transactionRef,
        receiptScreenshot: p.receiptScreenshot,
        paidAt: p.paidAt,
        overpaymentAction: p.overpaymentAction,
        verificationStatus: 'unverified',
        collectedByRole: p.collectedByRole,
        collectedByName: p.collectedByName,
        paidToPhone: method.isDigital ? paidToPhone : null,
      ),
    );
    final list = List<WashBooking>.from(_bookings);
    list[i] = fixed;
    _bookings = list;
    notifyListeners();
    await _repository.savePaymentCorrection(fixed);
    logStaffAction(
      staffName: activeStaffFullName ?? currentRole.name,
      role: currentRole,
      category: StaffActionCategory.paymentProcessing,
      title: 'Payment method corrected • ${b.licensePlate}',
      stepTrail: [
        'Amount: ${p.amount.toStringAsFixed(0)} ETB (unchanged)',
        'Before: ${p.method.name}${p.paidToPhone != null ? ' → ${p.paidToPhone}' : ''}',
        'After: ${method.name}${method.isDigital ? ' → $paidToPhone' : ''}',
        if (afterClosing) 'Corrected after the shift was closed',
      ],
      relatedEntityId: b.id,
    );
  }

  /// Paid cars of the last 7 days the Admin may refund (not refunded yet).
  List<WashBooking> refundCandidates() {
    final from = StationTime.now().subtract(const Duration(days: 7));
    return _bookings
        .where((b) =>
            b.payment.isPaid &&
            !b.payment.isRefunded &&
            !b.payment.isOnAccount &&
            b.status != WashStatus.cancelled &&
            FinancialTotalsService.revenueMoment(b).isAfter(from))
        .toList()
      ..sort((a, b) => FinancialTotalsService.revenueMoment(b).compareTo(FinancialTotalsService.revenueMoment(a)));
  }

  /// The Admin refunds a paid car (rule: Admin only). The car's price goes back to the
  /// customer in cash from [desk]'s drawer today ('cashier' or 'manager'; a 'Refund'
  /// cash-out), and the car gives its washers no commission (taken out of that day's
  /// payout). The tip stays with the washers. The car stays in that day's sales.
  Future<void> refundCarPayment(String bookingId, {required String reason, required String desk}) async {
    if (_currentRole != UserRole.admin) throw StateError(tr('refundAdminOnly'));
    if (reason.trim().isEmpty) throw StateError(tr('refundNeedsReason'));
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    if (i == -1) throw StateError(tr('methodFixNotFound'));
    final b = _bookings[i];
    if (!b.payment.isPaid || b.payment.isRefunded || b.payment.isOnAccount) throw StateError(tr('refundNotAllowed'));
    final by = activeStaffFullName ?? 'Admin';
    final refunded = b.copyWith(
      payment: b.payment.copyWith(refundedAt: DateTime.now(), refundedBy: by, refundReason: reason.trim()),
    );
    final list = List<WashBooking>.from(_bookings);
    list[i] = refunded;
    _bookings = list;
    notifyListeners();
    await _repository.savePaymentCorrection(refunded);

    final amount = FinancialTotalsService.bookingAmount(b);
    final plate = b.licensePlate.trim().isNotEmpty ? b.licensePlate : b.customerName;
    await recordPettyCashExpense(
      amount: amount,
      category: 'Refund',
      reason: 'Refund • $plate • ${reason.trim()}',
      cashierName: by,
      deskRole: desk == 'manager' ? 'manager' : 'cashier',
    );

    // Washer commission: out of the payout of the day the car was paid (that desk).
    final payDesk = _deskForRole(b.payment.collectedByRole);
    final paidDay = FinancialTotalsService.revenueMoment(b);
    if (StationTime.isSameDay(paidDay, DateTime.now())) {
      autoRecordDeskCommission(payDesk, by: by);
    } else {
      await _removeFromDayPayout(b, paidDay, payDesk, keepTips: true);
    }

    logStaffAction(
      staffName: by,
      role: currentRole,
      category: StaffActionCategory.adminCorrection,
      title: 'Refund • $plate • ${amount.toStringAsFixed(0)} ETB',
      stepTrail: [
        'Reason: ${reason.trim()}',
        'Paid on ${DateFormatter.formatShortDateTime(paidDay)} (${b.payment.method.name}) to the ${b.payment.collectedByRole ?? '-'} desk',
        'Cash given back from the $desk drawer today',
        'Washer commission on this car removed; tip kept',
      ],
      relatedEntityId: b.id,
    );
  }

  // ===================================================================================
  // CREDIT CAR WASH: institutions (government offices, companies) that pay later.
  // The Admin keeps the institutions, their coupon books and credit prices; the desks book
  // their cars and settle them "on account" with a signed coupon; the Admin and the
  // Accountant see the balances and record the institutions' payments.
  // ===================================================================================

  List<CreditCustomer> _creditCustomers = [];
  Map<String, CreditBalance> _creditBalances = {};
  List<CreditWash> _recentCreditWashes = [];
  List<CreditPayment> _recentCreditPayments = [];

  List<CreditCustomer> get creditCustomers => List.unmodifiable(_creditCustomers);
  List<CreditCustomer> get activeCreditCustomers => _creditCustomers.where((c) => c.isActive).toList();
  CreditCustomer? creditCustomerById(String? id) =>
      id == null ? null : _creditCustomers.where((c) => c.id == id).firstOrNull;
  CreditBalance creditBalanceOf(String customerId) => _creditBalances[customerId] ?? const CreditBalance();
  double get totalCreditOwed => _creditBalances.values.fold<double>(0, (s, b) => s + b.balance);
  /// Credit washes of the last 30 days (Admin and Accountant), newest first.
  List<CreditWash> get recentCreditWashes => List.unmodifiable(_recentCreditWashes);
  List<CreditPayment> get recentCreditPayments => List.unmodifiable(_recentCreditPayments);

  bool get _seesCreditAccounts => _currentRole == UserRole.admin || _currentRole == UserRole.accountant;

  /// Institutions for every staff role; balances, recent washes and payments for the Admin
  /// and the Accountant. Small reads (one row per institution, last 30 days of washes).
  Future<void> loadCreditData() async {
    if (_currentRole == UserRole.customer) return;
    try {
      _creditCustomers = List.from(await _repository.getCreditCustomers());
      if (_seesCreditAccounts) {
        final balances = await _repository.getCreditBalances();
        if (balances != null) _creditBalances = balances;
        _recentCreditWashes = List.from(await _repository.getCreditWashes(
            from: DateTime.now().subtract(const Duration(days: 30)), limit: 300));
        _recentCreditPayments = List.from(await _repository.getCreditPayments(limit: 100));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Credit data load failed: $e');
    }
  }

  /// The Admin adds or changes an institution (name, contact, plates, coupon books, prices).
  // ------------------------------------------------------------------
  // Admin "Needs your action": items the Admin marked as noted (✓). A noted item stays hidden
  // until something changes: a new payment / review / request comes in, or an item's stock
  // drops further. Shared by the Admin's devices (app_config_admin_noted, Admin only).
  // ------------------------------------------------------------------
  Map<String, dynamic> _adminNoted = {};
  bool _adminNotedLoaded = false;

  Future<void> ensureAdminNotedLoaded() async {
    if (_adminNotedLoaded) return;
    _adminNotedLoaded = true;
    try {
      _adminNoted = await _repository.getAdminNoted();
      notifyListeners();
    } catch (e) {
      debugPrint('Admin noted load error: $e');
    }
  }

  /// The ids behind a needs-your-action row.
  List<String> adminActionIds(String key) => switch (key) {
        'notReceived' => [for (final e in notReceivedDigitalPayments) e.id],
        'toConfirm' => [for (final e in digitalPaymentEntries.where((e) => e.isPending && e.canBeConfirmedBy('admin'))) e.id],
        'closingWarn' => [for (final c in closingsWithDigitalWarnings) c.id],
        'missed' => [for (final r in pendingMissedCars) r.id],
        'reviews' => [for (final f in pendingCustomerFeedback) f.id],
        'transfers' => [for (final t in transfersToConfirm) t.id],
        _ => const [],
      };

  /// True when every item of the row was noted (a new one shows the row again).
  bool adminNotedAll(String key) {
    final ids = adminActionIds(key);
    final noted = _adminNoted['ids:$key'];
    return ids.isNotEmpty && noted is List && ids.every(noted.contains);
  }

  bool adminNotedLowItem(ConsumableItem c) {
    final n = _adminNoted['low:${c.id}'];
    return n is num && c.currentStock >= n;
  }

  bool adminNotedRequest(String requestId) => _adminNoted['req:$requestId'] == true;

  Future<void> noteAdminAction(String key) => _noteAdmin(() => _adminNoted['ids:$key'] = adminActionIds(key));
  Future<void> noteLowItem(ConsumableItem c) => _noteAdmin(() => _adminNoted['low:${c.id}'] = c.currentStock);
  Future<void> noteStoreRequest(String requestId) => _noteAdmin(() => _adminNoted['req:$requestId'] = true);

  Future<void> _noteAdmin(void Function() change) async {
    if (_currentRole != UserRole.admin && !_isSuperAdmin) return;
    change();
    // Forget what no longer needs action, so it shows again if it comes back.
    final lowIds = {for (final c in lowStoreItems) c.id};
    final openReqs = {for (final r in openStoreRequests) r.id};
    _adminNoted.removeWhere((k, v) =>
        (k.startsWith('low:') && !lowIds.contains(k.substring(4))) ||
        (k.startsWith('req:') && !openReqs.contains(k.substring(4))));
    for (final k in _adminNoted.keys.where((k) => k.startsWith('ids:')).toList()) {
      final current = adminActionIds(k.substring(4)).toSet();
      final kept = (_adminNoted[k] as List).where(current.contains).toList();
      if (kept.isEmpty) {
        _adminNoted.remove(k);
      } else {
        _adminNoted[k] = kept;
      }
    }
    notifyListeners();
    try {
      await _repository.saveAdminNoted(_adminNoted);
    } catch (e) {
      debugPrint('Admin noted save error: $e');
    }
  }

  // ------------------------------------------------------------------
  // Loyalty levels (Silver / Gold / Platinum per plate). Rules: see loyalty.dart.
  // ------------------------------------------------------------------
  LoyaltyRules _loyaltyRules = LoyaltyRules.defaults;
  LoyaltyRules get loyaltyRules => _loyaltyRules;
  final Map<String, ({DateTime at, LoyaltyStatus status})> _loyaltyCache = {};

  static String loyaltyPlateKey(String plate) => plate.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

  /// Only the Super Admin changes the loyalty rules (they are part of the Admin-only prices record).
  Future<void> saveLoyaltyRules(LoyaltyRules rules) async {
    if (!_isSuperAdmin) throw StateError(tr('loyaltySuperAdminOnly'));
    final problem = rules.problem;
    if (problem != null) throw StateError(tr(problem));
    _loyaltyRules = rules;
    _loyaltyCache.clear();
    notifyListeners();
    await _persistPricingConfig();
  }

  /// Where a car stands for a visit now: one small lookup (its counted washes), kept 5 minutes.
  /// Null when the programme is off, the plate is too short, or the lookup fails.
  /// Desks skip the lookup while the programme is off; the customer app (which cannot read
  /// the rules itself) passes [useServerRules] and gets them with the lookup.
  Future<LoyaltyStatus?> loyaltyFor(String plate, {bool refresh = false, bool useServerRules = false}) async {
    final key = loyaltyPlateKey(plate);
    if (key.length < 3) return null;
    if (!useServerRules && !_loyaltyRules.enabled) return null;
    final cached = _loyaltyCache[key];
    if (!refresh && cached != null && DateTime.now().difference(cached.at).inMinutes < 5) {
      return cached.status.rules.enabled ? cached.status : null;
    }
    final res = await _repository.getCarLoyalty(key);
    if (res == null) return null;
    final rules = res.rules != null ? LoyaltyRules.fromJson(res.rules) : _loyaltyRules;
    final status = LoyaltyStatus.compute(rules, res.visits, asOf: DateTime.now());
    _loyaltyCache[key] = (at: DateTime.now(), status: status);
    return rules.enabled ? status : null;
  }

  Future<LoyaltyStatus?> _loyaltyForNewVisit(String plate) async {
    if (!_loyaltyRules.enabled) return null;
    try {
      return await loyaltyFor(plate);
    } catch (e) {
      debugPrint('Loyalty lookup error: $e');
      return null;
    }
  }

  /// The new level a car reached with this (paid) visit, or null. Used right after payment to
  /// offer the level-up SMS.
  LoyaltyLevel? loyaltyLevelUp(String bookingId) {
    final b = _bookings.where((x) => x.id == bookingId).firstOrNull;
    if (b == null || !b.payment.isPaid || b.isCarpet || b.payment.isCredit || b.loyaltyLevel == null) return null;
    final level = LoyaltyLevel.values.where((l) => l.name == b.loyaltyLevel).firstOrNull ?? LoyaltyLevel.none;
    final before = LoyaltyStatus(
      rules: _loyaltyRules,
      level: level,
      washes: b.loyaltyWashes ?? 0,
      money: b.loyaltyMoney ?? 0,
      lastVisit: null,
      levelBeforeDrop: level,
    );
    _loyaltyCache.remove(loyaltyPlateKey(b.licensePlate));
    final after = before.afterPaying(b.totalPrice);
    return after.index > level.index ? after : null;
  }

  String _loyaltyPeriodText() {
    final d = _loyaltyRules.keepDays;
    return d % 7 == 0
        ? tr('loyaltyPeriodWeeks').replaceAll('{n}', '${d ~/ 7}')
        : tr('loyaltyPeriodDays').replaceAll('{n}', '$d');
  }

  /// The level-up SMS (desk language), e.g. "... Your car AA-12345 is now GOLD ...".
  String getLoyaltyLevelSmsText(WashBooking b, LoyaltyLevel level) {
    final pct = _loyaltyRules.percentOf(level);
    final key = level == LoyaltyLevel.platinum ? 'loyaltySmsPlatinum' : 'loyaltySmsLevelUp';
    return tr(key)
            .replaceAll('{plate}', b.licensePlate)
            .replaceAll('{level}', level.smsName)
            .replaceAll('{pct}', pct == pct.roundToDouble() ? pct.toStringAsFixed(0) : pct.toStringAsFixed(1))
            .replaceAll('{period}', _loyaltyPeriodText()) +
        _smsWebLinkFooter();
  }

  /// Opens the desk's SMS app with the level-up message (the desk taps Send); also copied.
  Future<bool> sendLoyaltyLevelSms(String bookingId, LoyaltyLevel level) async {
    final b = _bookings.where((x) => x.id == bookingId).firstOrNull;
    if (b == null) return false;
    final message = getLoyaltyLevelSmsText(b, level);
    try {
      WidgetsFlutterBinding.ensureInitialized();
      await Clipboard.setData(ClipboardData(text: message));
    } catch (e) {
      debugPrint('Clipboard copy error: $e');
    }
    final cleanPhone = b.customerPhone.trim().replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (cleanPhone.isEmpty) return false;
    try {
      await UrlLauncherHelper.openUrl('sms:$cleanPhone?body=${Uri.encodeComponent(smsSafeText(message))}');
      return true;
    } catch (e) {
      debugPrint('SMS launcher error: $e');
      return false;
    }
  }

  LoyaltyRules? _serverLoyaltyRules;
  Future<LoyaltyRules?>? _serverLoyaltyRulesLookup;

  /// Customer app: the rules as saved on the server (customers cannot read the prices record).
  /// One tiny lookup per app session; null when it cannot be read.
  Future<LoyaltyRules?> serverLoyaltyRules() {
    if (_loyaltyRules.enabled) return Future.value(_loyaltyRules);
    return _serverLoyaltyRulesLookup ??= () async {
      try {
        final res = await _repository.getCarLoyalty('000');
        if (res?.rules != null) _serverLoyaltyRules = LoyaltyRules.fromJson(res!.rules);
      } catch (e) {
        debugPrint('Loyalty rules lookup error: $e');
      }
      return _serverLoyaltyRules;
    }();
  }

  ({DateTime at, List<LoyalCar> cars})? _loyalCarsCache;

  /// Admin and Accountant: the cars that have a level now, highest level first (one lookup,
  /// kept 10 minutes). Only cars washed in the last 3 periods can still have a level.
  Future<List<LoyalCar>?> loyalCars({bool refresh = false}) async {
    final c = _loyalCarsCache;
    if (!refresh && c != null && DateTime.now().difference(c.at).inMinutes < 10) return c.cars;
    final now = DateTime.now();
    final since = now.subtract(Duration(days: _loyaltyRules.keepDays * 3));
    final res = await _repository.getLoyaltyCars(since);
    if (res == null) return null;
    final cars = <LoyalCar>[
      for (final r in res)
        LoyalCar(plate: r.plate, name: r.name, phone: r.phone, status: LoyaltyStatus.compute(_loyaltyRules, r.visits, asOf: now)),
    ].where((x) => x.status.level != LoyaltyLevel.none).toList()
      ..sort((a, b) {
        final byLevel = b.status.level.index.compareTo(a.status.level.index);
        if (byLevel != 0) return byLevel;
        return (b.status.lastVisit ?? now).compareTo(a.status.lastVisit ?? now);
      });
    _loyalCarsCache = (at: now, cars: cars);
    return cars;
  }

  /// The level a booking stands for in lists (history): after this visit when it is paid,
  /// else the level it was charged at. Null when the visit has no loyalty details.
  LoyaltyLevel? loyaltyLevelOf(WashBooking b) {
    if (b.loyaltyLevel == null || b.isCarpet || b.payment.isCredit) return null;
    final level = LoyaltyLevel.values.where((l) => l.name == b.loyaltyLevel).firstOrNull ?? LoyaltyLevel.none;
    if (!b.payment.isPaid || b.payment.isRefunded) return level;
    return LoyaltyStatus(
      rules: _loyaltyRules,
      level: level,
      washes: b.loyaltyWashes ?? 0,
      money: b.loyaltyMoney ?? 0,
      lastVisit: null,
      levelBeforeDrop: level,
    ).afterPaying(b.totalPrice);
  }

  /// The cached status of a plate (no lookup), for screens that already asked.
  LoyaltyStatus? cachedLoyalty(String plate) {
    final c = _loyaltyCache[loyaltyPlateKey(plate)];
    return (c != null && c.status.rules.enabled) ? c.status : null;
  }

  Future<void> saveCreditCustomer(CreditCustomer c) async {
    if (_currentRole != UserRole.admin && !_isSuperAdmin) throw StateError(tr('creditAdminOnly'));
    if (c.name.trim().isEmpty) throw StateError(tr('creditNeedsName'));
    final i = _creditCustomers.indexWhere((x) => x.id == c.id);
    final isNew = i == -1;
    if (isNew) {
      _creditCustomers.add(c);
    } else {
      _creditCustomers[i] = c;
    }
    _creditCustomers.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    notifyListeners();
    await _repository.saveCreditCustomer(c);
    logStaffAction(
      staffName: activeStaffFullName ?? 'Admin',
      role: currentRole,
      category: StaffActionCategory.adminGovernance,
      title: '${isNew ? 'Credit institution added' : 'Credit institution changed'} • ${c.name}',
      stepTrail: [
        if (c.plates.isNotEmpty) 'Plates: ${c.plates.join(', ')}',
        if (c.couponRanges.isNotEmpty) 'Coupons: ${c.couponRanges.join(', ')}',
        'Services with a credit price: ${c.prices.length}',
        if (!c.isActive) 'Not active',
      ],
      relatedEntityId: c.id,
    );
  }

  /// New institution id.
  String newCreditCustomerId() => _uid('CRC');

  /// Car wash detailing services this institution has a credit price for, for [carType].
  List<CarWashServiceItem> creditServicesFor(CreditCustomer c, CarType carType) =>
      activeServiceItems.where((s) => c.priceFor(s.id, carType) != null).toList();

  /// Preset packages this institution has a credit price for, for [carType].
  List<WashPackage> creditPackagesFor(CreditCustomer c, CarType carType) =>
      packages.where((p) => c.priceFor(CreditCustomer.packageKey(p.id), carType) != null).toList();

  /// A desk books an institution's car (price from the institution's credit prices; the
  /// desk can not change it). The car then goes through the normal queue.
  Future<WashBooking> registerCreditWash({
    required String customerId,
    required String licensePlate,
    required CarType carType,
    List<String> serviceIds = const [],
    /// A preset package instead of single services (its own credit price).
    String? packageId,
    String driverPhone = '',
    BayType? bay,
    List<StaffMember> washers = const [],
  }) async {
    final c = creditCustomerById(customerId);
    if (c == null || !c.isActive) throw StateError(tr('creditPickInstitution'));
    final plate = licensePlate.trim().toUpperCase();
    if (plate.isEmpty) throw StateError(tr('enterPlate'));
    if (!c.allowsPlate(plate)) throw StateError(tr('creditPlateNotListed'));
    final pkg = packageId == null ? null : packages.where((p) => p.id == packageId).firstOrNull;
    if (packageId != null && pkg == null) throw StateError(tr('creditNoPriceForService'));
    final total = pkg != null
        ? c.priceFor(CreditCustomer.packageKey(pkg.id), carType)
        : c.totalFor(serviceIds, carType);
    if (total == null) throw StateError(tr('creditNoPriceForService'));
    final items = pkg != null ? const <CarWashServiceItem>[] : activeServiceItems.where((s) => serviceIds.contains(s.id)).toList();
    final normal = pkg != null ? pkg.getPriceFor(carType) : items.fold<double>(0, (sum, s) => sum + s.getPriceFor(carType));
    if (packages.isEmpty) throw StateError(tr('bookingFailedPrefix'));
    // Credit cars are always washed at the station: a station bay, never the van.
    if (bay == BayType.mobileVan) throw StateError(tr('creditStationOnly'));
    return registerWalkInGate(
      serviceType: ServiceType.walkInStation,
      customerName: c.name,
      licensePlate: plate,
      customerPhone: driverPhone.trim(),
      carType: carType,
      package: pkg ?? packages.first,
      assignedBay: bay,
      washerId: washers.isEmpty ? null : washers.first.id,
      washerName: washers.isEmpty ? null : washers.map((w) => w.name).join(', '),
      washerIds: washers.isEmpty ? null : washers.map((w) => w.id).toList(),
      paymentMethod: PaymentMethod.cash,
      customTotalPrice: total,
      standardPrice: normal,
      selectedServices: pkg != null ? null : items.map((s) => s.name).toList(),
      creditCustomerId: c.id,
      creditCustomerName: c.name,
    );
  }

  /// Why a coupon number can not be used (null when it can): not a number, not in the
  /// institution's coupon books, or already used. Checks this device first, then the server.
  Future<String?> creditCouponProblem(String customerId, String couponText, {String? bookingId}) async {
    final c = creditCustomerById(customerId);
    final n = int.tryParse(couponText.trim());
    if (c == null) return tr('creditPickInstitution');
    if (n == null || n <= 0) return tr('creditCouponNumberInvalid');
    if (!c.couponInRange(n)) return tr('creditCouponNotInBook');
    final used = await _repository.creditCouponUsedBy(customerId, n);
    if (used != null && used != bookingId) return tr('creditCouponAlreadyUsed');
    return null;
  }

  /// Settles a finished credit car on account: the signed coupon (number, driver, photo)
  /// replaces the payment. No cash or digital money; the institution owes the price.
  Future<void> settleCreditWash({
    required String bookingId,
    required String couponText,
    required String driverName,
    required String couponPhoto,
  }) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    if (i == -1) throw StateError(tr('methodFixNotFound'));
    final b = _bookings[i];
    if (!b.payment.isCredit) throw StateError(tr('creditNotCreditCar'));
    if (b.payment.isPaid) throw StateError(tr('paymentAlreadyRecordedElsewhere'));
    // A car is paid only after its wash is finished (rules sheet).
    if (b.status != WashStatus.completed && b.status != WashStatus.readyForPickup) {
      throw StateError(tr('creditFinishWashFirst'));
    }
    if (driverName.trim().isEmpty) throw StateError(tr('creditNeedsDriver'));
    if (couponPhoto.trim().isEmpty) throw StateError(tr('creditNeedsPhoto'));
    final problem = await creditCouponProblem(b.payment.creditCustomerId!, couponText, bookingId: b.id);
    if (problem != null) throw StateError(problem);
    final coupon = int.parse(couponText.trim());
    final role = currentRole == UserRole.manager ? 'operationalManager' : (currentRole == UserRole.admin ? 'admin' : 'cashier');
    final by = activeStaffFullName ?? currentRole.displayName;
    final now = DateTime.now();
    final settled = b.copyWith(
      payment: b.payment.copyWith(
        isPaid: true,
        method: PaymentMethod.cash,
        amount: b.totalPrice,
        paidAt: now,
        onAccount: true,
        couponNo: coupon.toString().padLeft(4, '0'),
        driverName: driverName.trim(),
        receiptScreenshot: couponPhoto,
        collectedByRole: role,
        collectedByName: by,
      ),
    );
    final list = List<WashBooking>.from(_bookings);
    list[i] = settled;
    _bookings = list;
    notifyListeners();

    final wash = CreditWash(
      customerId: b.payment.creditCustomerId!,
      customerName: b.payment.creditCustomerName ?? b.customerName,
      couponNo: coupon,
      bookingId: b.id,
      plate: b.licensePlate,
      carType: b.carType,
      services: b.selectedServices ?? [b.package.name],
      amount: b.totalPrice,
      driverName: driverName.trim(),
      couponPhoto: couponPhoto,
      desk: role == 'operationalManager' ? 'manager' : role,
      recordedBy: by,
      washedAt: now,
    );
    final storedPhoto = await _repository.saveCreditWash(wash);
    var toSave = settled;
    if (storedPhoto != null && storedPhoto != couponPhoto) {
      toSave = settled.copyWith(payment: settled.payment.copyWith(receiptScreenshot: storedPhoto));
      final j = _bookings.indexWhere((x) => x.id == b.id);
      if (j != -1) {
        final l2 = List<WashBooking>.from(_bookings);
        l2[j] = toSave;
        _bookings = l2;
      }
    }
    await _repository.saveOnAccountPayment(toSave);
    if (_seesCreditAccounts) {
      _recentCreditWashes.insert(0, wash);
      final old = creditBalanceOf(wash.customerId);
      _creditBalances[wash.customerId] = CreditBalance(washed: old.washed + wash.amount, cars: old.cars + 1, paid: old.paid);
    }
    // Washers earn on a credit car the day it is washed, like any other car.
    autoRecordDeskCommission(_deskForRole(role), by: by);
    notifyListeners();

    logStaffAction(
      staffName: by,
      role: currentRole,
      category: StaffActionCategory.paymentProcessing,
      title: 'Credit car on account • ${wash.customerName} • ${b.licensePlate}',
      stepTrail: [
        'Coupon: ${wash.couponLabel}',
        'Driver: ${wash.driverName}',
        'Services: ${wash.services.join(', ')}',
        'Amount owed: ${wash.amount.toStringAsFixed(0)} ETB',
        'Signed coupon photo attached',
      ],
      relatedEntityId: b.id,
    );
  }

  /// The Admin or the Accountant records money an institution paid.
  Future<void> recordCreditPayment({
    required String customerId,
    required double amount,
    required DateTime paidAt,
    required String account,
    String reference = '',
    String note = '',
  }) async {
    if (!_seesCreditAccounts) throw StateError(tr('creditPaymentAdminAccountant'));
    final c = creditCustomerById(customerId);
    if (c == null) throw StateError(tr('creditPickInstitution'));
    if (amount <= 0) throw StateError(tr('creditPaymentAmountInvalid'));
    final p = CreditPayment(
      id: _uid('CRP'),
      customerId: customerId,
      amount: amount,
      paidAt: paidAt,
      account: account,
      reference: reference.trim(),
      note: note.trim(),
      recordedBy: activeStaffFullName ?? currentRole.displayName,
      recordedByRole: _currentRole == UserRole.accountant ? 'accountant' : 'admin',
    );
    _recentCreditPayments.insert(0, p);
    final old = creditBalanceOf(customerId);
    _creditBalances[customerId] = CreditBalance(washed: old.washed, cars: old.cars, paid: old.paid + amount);
    notifyListeners();
    await _repository.saveCreditPayment(p);
    logStaffAction(
      staffName: p.recordedBy,
      role: currentRole,
      category: StaffActionCategory.adminGovernance,
      title: 'Credit payment received • ${c.name} • ${amount.toStringAsFixed(0)} ETB',
      stepTrail: [
        'Paid on ${DateFormatter.formatShortDate(paidAt)} into $account',
        if (p.reference.isNotEmpty) 'Reference: ${p.reference}',
        if (p.note.isNotEmpty) 'Note: ${p.note}',
        'Balance left: ${creditBalanceOf(customerId).balance.toStringAsFixed(0)} ETB',
      ],
      relatedEntityId: p.id,
    );
  }

  /// One institution's credit washes and payments in [from]..[to) (for its statement).
  Future<(List<CreditWash>, List<CreditPayment>)> creditStatement(String customerId, DateTime from, DateTime to) async {
    final washes = await _repository.getCreditWashes(customerId: customerId, from: from, to: to, limit: 500);
    final pays = (await _repository.getCreditPayments(customerId: customerId, limit: 500))
        .where((p) => !p.paidAt.isBefore(from) && p.paidAt.isBefore(to))
        .toList();
    return (washes, pays);
  }

  /// Every institution's credit washes and payments in [from]..[to) (the Credit car wash
  /// screen of the Admin and the Accountant).
  Future<(List<CreditWash>, List<CreditPayment>)> creditActivity(DateTime from, DateTime to) async {
    final washes = await _repository.getCreditWashes(from: from, to: to, limit: 2000);
    final pays = _seesCreditAccounts
        ? (await _repository.getCreditPayments(limit: 1000))
            .where((p) => !p.paidAt.isBefore(from) && p.paidAt.isBefore(to))
            .toList()
        : <CreditPayment>[];
    return (washes, pays);
  }

  // New credit washes for the Admin / Accountant badge ("seen" kept in this browser).
  static const String _creditSeenKey = 'bishe_credit_washes_seen_at';
  DateTime? get _creditSeenAt => DateTime.tryParse(LocalStorageHelper.getString(_creditSeenKey) ?? '');
  List<CreditWash> get unseenCreditWashes {
    final seen = _creditSeenAt;
    return _recentCreditWashes.where((w) => seen == null || w.washedAt.isAfter(seen)).toList();
  }

  void markCreditWashesSeen() {
    LocalStorageHelper.setString(_creditSeenKey, DateTime.now().toIso8601String());
    notifyListeners();
  }

  /// True when the desk that recorded at [at] ([role]) has already closed that shift.
  bool isMomentInClosedShift(DateTime at, String? role) {
    final r = (role ?? '').toLowerCase();
    final isManager = r == 'manager' || r == 'operationalmanager';
    for (final c in _dailyFinancialClosings) {
      if (!c.isConfirmed) continue;
      if (!StationTime.isSameDay(c.closingDate, at)) continue;
      final closes = isManager ? c.shiftType == 'night' : c.shiftType == 'day';
      if (closes && !at.isAfter(c.closedAt)) return true;
    }
    return false;
  }

  /// A desk may change or remove its own shower / shop entry until its closing; after that
  /// only the Super Admin can (with a reason, through the Super Admin delete).
  void _guardDeskEdit(DateTime at, String? role) {
    if (_isSuperAdmin) return;
    if (isMomentInClosedShift(at, role)) throw StateError(tr('closedShiftEntryLocked'));
  }

  // --- Shower tickets (red: Cashier, blue: Manager) and soaps (Storekeeper) in batches ---
  List<ShowerBatch> _showerBatches = const [];
  List<ShowerBatch> get showerBatches => _showerBatches;

  /// The batch in use by [holder] ('cashier', 'manager' or 'storekeeper'), or null.
  ShowerBatch? openShowerBatch(String holder) =>
      _showerBatches.where((b) => b.isOpen && b.holder == holder).firstOrNull;

  /// Reconciled batches, newest first.
  List<ShowerBatch> get closedShowerBatches => _showerBatches.where((b) => !b.isOpen).toList();

  /// The holder the signed-in screen works for: the desk, the store, or null (Admin).
  String? get myShowerBatchHolder => _currentRole == UserRole.storekeeper ? ShowerBatch.storekeeper : _myDesk;

  /// Tickets / soaps left at or below this: the holder is warned to ask for the next batch.
  static const int showerBatchLowAt = 50;
  int get showerBatchLowAtValue => showerBatchLowAt;

  Future<void> loadShowerBatches() async {
    if (_currentRole == UserRole.customer && _repository.currentStaffSession == null) return;
    try {
      _showerBatches = List.of(await _repository.getShowerBatches());
      notifyListeners();
    } catch (e) {
      debugPrint('Shower batches load failed: $e');
    }
  }

  void _bumpShowerBatches(String desk, int persons, double amount) {
    if (persons == 0) return;
    _showerBatches = [
      for (final b in _showerBatches)
        (b.isOpen && (b.holder == desk || b.holder == ShowerBatch.storekeeper))
            ? b.copyWith(usedPersons: b.usedPersons + persons, usedAmount: b.usedAmount + amount)
            : b,
    ];
  }

  /// Admin: hands a batch to a holder (red tickets to the Cashier, blue to the Manager,
  /// soaps to the Storekeeper). One open batch per holder.
  Future<void> issueShowerBatch({required String holder, required int quantity}) async {
    if (_currentRole != UserRole.admin) throw StateError(tr('showerBatchAdminOnly'));
    if (quantity <= 0) throw StateError(tr('showerBatchQtyInvalid'));
    await loadShowerBatches();
    if (openShowerBatch(holder) != null) throw StateError(tr('showerBatchStillOpen'));
    final batch = ShowerBatch(
      id: _uid('SHB'),
      holder: holder,
      quantity: quantity,
      issuedAt: DateTime.now(),
      issuedBy: activeStaffFullName ?? 'Admin',
    );
    try {
      await _repository.insertShowerBatch(batch);
    } catch (_) {
      throw StateError(tr('showerBatchSaveError'));
    }
    logStaffAction(
      staffName: batch.issuedBy,
      role: currentRole,
      category: StaffActionCategory.showerService,
      title: 'Shower batch given • $holder × $quantity',
      stepTrail: ['Holder: $holder', 'Quantity: $quantity', 'Batch: ${batch.id}'],
      relatedEntityId: batch.id,
    );
    await loadShowerBatches();
  }

  /// The holder reconciles its batch once it is used up: [countedLeft] tickets / soaps are
  /// physically left. The Admin sees what is missing and gives the next batch.
  Future<ShowerBatch> closeShowerBatch({required String holder, required int countedLeft, String? note}) async {
    if (holder != myShowerBatchHolder && _currentRole != UserRole.admin) {
      throw StateError(tr('showerBatchNotYours'));
    }
    if (countedLeft < 0) throw StateError(tr('showerBatchQtyInvalid'));
    await loadShowerBatches(); // the server's latest count
    final open = openShowerBatch(holder);
    if (open == null) throw StateError(tr('showerBatchNone'));
    final cleanNote = (note ?? '').trim();
    final closed = open.copyWith(
      status: 'closed',
      closedAt: DateTime.now(),
      closedBy: activeStaffFullName ?? currentRole.displayName,
      countedLeft: countedLeft,
      note: cleanNote.isEmpty ? null : cleanNote,
    );
    if (closed.missing != 0 && cleanNote.isEmpty) throw StateError(tr('showerBatchReasonNeeded'));
    await _repository.closeShowerBatch(closed);
    _showerBatches = [for (final b in _showerBatches) b.id == closed.id ? closed : b];
    logStaffAction(
      staffName: closed.closedBy ?? '',
      role: currentRole,
      category: StaffActionCategory.showerService,
      title: 'Shower batch reconciled • $holder (${closed.usedPersons}/${closed.quantity})',
      stepTrail: [
        'Given: ${closed.quantity}',
        'Recorded in the app: ${closed.usedPersons} (${closed.usedAmount.toStringAsFixed(0)} ETB)',
        'Counted left: $countedLeft',
        'Missing: ${closed.missing}',
        if (closed.note != null) 'Reason: ${closed.note}',
      ],
      relatedEntityId: closed.id,
      anomalyWarning: closed.missing != 0 ? 'Shower batch difference: ${closed.missing}' : null,
      isPotentialMistake: closed.missing != 0,
    );
    notifyListeners();
    return closed;
  }

  // --- Retail Merchandise Catalog & Direct Sales State ---
  List<RetailItem> _retailItems = List.from(RetailItem.getDefaultOfficialItems());
  List<RetailItem> get retailItems => List.unmodifiable(_retailItems.where((i) => i.isActive));
  List<RetailItem> get allRetailItems => List.unmodifiable(_retailItems);

  final List<RetailSaleRecord> _retailSales = [];
  List<RetailSaleRecord> get retailSales => List.unmodifiable(_retailSales);

  Future<RetailSaleRecord> recordRetailSale({
    required RetailItem item,
    required int quantity,
    required PaymentMethod paymentMethod,
    required String cashierName,
    String? role,
    String? customerName,
    String? customerPhone,
    String? receiptScreenshot,
    String? transactionRef,
    String? notes,
    String? paidToPhone,
  }) async {
    final effectiveQty = quantity < 1 ? 1 : quantity;
    final effectiveRole = role ?? (currentRole == UserRole.manager ? 'operationalManager' : 'cashier');
    final saleDesk = effectiveRole == 'operationalManager' || effectiveRole == 'manager' ? 'manager' : 'cashier';
    // Sold only from what the desk signed for: none on the card, no sale.
    if (retailOnDesk(saleDesk, item.id) < effectiveQty) {
      throw RetailStockException(item.name, retailOnDesk(saleDesk, item.id));
    }
    final record = RetailSaleRecord(
      id: _uid('RET'),
      itemId: item.id,
      itemName: item.name,
      quantity: effectiveQty,
      unitPrice: item.sellingPriceEtb,
      unitCost: item.unitCostEtb,
      totalAmount: effectiveQty * item.sellingPriceEtb,
      paymentMethod: paymentMethod,
      recordedAt: DateTime.now(),
      recordedBy: cashierName,
      recordedByRole: effectiveRole,
      customerName: customerName,
      customerPhone: customerPhone,
      receiptScreenshot: receiptScreenshot,
      transactionRef: transactionRef,
      notes: notes,
      paidToPhone: paymentMethod.isDigital ? paidToPhone : null,
    );
    _retailSales.insert(0, record);

    // The items leave the desk's card (the store stock changed when they were handed out).
    await _takeFromDeskCard(saleDesk, item.id, effectiveQty);
    final remaining = retailOnDesk(saleDesk, item.id);
    final total = effectiveQty * item.sellingPriceEtb;
    final isLowStock = remaining <= 0;
    final stepList = [
      'Item: ${item.name}',
      'Quantity: $effectiveQty',
      'Unit Price: ${item.sellingPriceEtb.toStringAsFixed(0)} ETB',
      'Total: ${total.toStringAsFixed(0)} ETB',
      'Payment: ${paymentMethod.name.toUpperCase()}',
      if (transactionRef != null && transactionRef.isNotEmpty) 'Transaction Ref: $transactionRef',
      if (receiptScreenshot != null) 'Proof photo attached',
      if (record.paidToPhone != null) 'Paid to account: ${record.paidToPhone}',
      if (customerName != null) 'Customer: $customerName ($customerPhone)',
      'Left on the desk card: $remaining units',
      if (isLowStock)
        '⚠️ Desk card empty for this item: ask the Storekeeper for more',
    ];

    String? warning;
    bool isMistake = false;
    if (paymentMethod != PaymentMethod.cash && (transactionRef == null || transactionRef.trim().isEmpty) && receiptScreenshot == null) {
      warning = 'Digital retail payment recorded without reference or screenshot';
      isMistake = true;
    } else if (isLowStock) {
      warning = 'Desk card is empty for ${item.name}';
    }

    logStaffAction(
      staffName: cashierName,
      role: currentRole,
      category: StaffActionCategory.retailSale,
      title: isLowStock
          ? 'Retail Sale & LOW STOCK ALERT • ${item.name} (x$effectiveQty)'
          : 'Retail Sale • ${item.name} (x$effectiveQty)',
      stepTrail: stepList,
      relatedEntityId: record.id,
      anomalyWarning: warning,
      isPotentialMistake: isMistake,
      metadata: {'saleId': record.id, 'item': item.name, 'total': total, 'method': paymentMethod.name, 'remaining': remaining, 'isLowStock': isLowStock},
    );

    notifyListeners();

    await _repository.upsertRetailSale(record);
    return record;
  }

  Future<void> updateRetailSale({
    required String id,
    int? quantity,
    PaymentMethod? paymentMethod,
    String? notes,
  }) async {
    final idx = _retailSales.indexWhere((s) => s.id == id);
    if (idx == -1) return;
    final existing = _retailSales[idx];
    final newQty = (quantity ?? existing.quantity) < 1 ? 1 : (quantity ?? existing.quantity);
    // After closing only the payment method may change (rule: the amount needs the Admin).
    if (newQty != existing.quantity) _guardDeskEdit(existing.recordedAt, existing.recordedByRole);
    final newMethod = paymentMethod ?? existing.paymentMethod;
    _retailSales[idx] = existing.copyWith(
      quantity: newQty,
      totalAmount: newQty * existing.unitPrice,
      paymentMethod: newMethod,
      notes: notes ?? existing.notes,
    );
    notifyListeners();
    await _repository.upsertRetailSale(_retailSales[idx]);
  }

  Future<void> deleteRetailSale(String id) async {
    final gone = _retailSales.where((s) => s.id == id).firstOrNull;
    if (gone != null) _guardDeskEdit(gone.recordedAt, gone.recordedByRole);
    _retailSales.removeWhere((s) => s.id == id);
    _extraRetail.remove(id);
    notifyListeners();
    await _repository.deleteRetailSaleRecord(id);
  }

  /// Cancels a retail purchase, automatically returns quantity to inventory stock,
  /// and logs an urgent audit action alerting Admin and Accountant.
  Future<void> cancelRetailSale({
    required String saleId,
    required String reason,
    required String cancelledByStaff,
    required UserRole cancelledByRole,
  }) async {
    final idx = _retailSales.indexWhere((s) => s.id == saleId);
    if (idx == -1) return;
    final sale = _retailSales[idx];
    _guardDeskEdit(sale.recordedAt, sale.recordedByRole);
    _retailSales.removeAt(idx);

    // The items go back on the desk's card (or, if that closing is done, into the store).
    final leftover = await _giveBackToDeskCard(sale.recordedByRole == 'operationalManager' || sale.recordedByRole == 'manager' ? 'manager' : 'cashier', sale.itemId, sale.quantity);
    final itemIdx = _retailItems.indexWhere((i) => i.id == sale.itemId);
    if (leftover > 0 && itemIdx != -1) {
      final item = _retailItems[itemIdx];
      _retailItems[itemIdx] = item.copyWith(currentStock: item.currentStock + leftover);
      await _saveRetailStock(sale.itemId, leftover);
    }

    notifyListeners();
    await _repository.deleteRetailSaleRecord(sale.id);

    logStaffAction(
      staffName: cancelledByStaff,
      role: cancelledByRole,
      category: StaffActionCategory.retailSale,
      title: 'Retail Sale Cancelled: ${sale.quantity}x ${sale.itemName}',
      stepTrail: [
        'Cancelled by: $cancelledByStaff (${cancelledByRole.name})',
        'Item: ${sale.itemName}',
        'Quantity Refunded: ${sale.quantity}',
        'Refund Amount: ${sale.totalAmount.toStringAsFixed(0)} ETB (${sale.paymentMethod.name})',
        'Reason: $reason',
        'Stock automatically restocked (+${sale.quantity})',
      ],
      relatedEntityId: sale.id,
      actualCollectedPrice: -sale.totalAmount,
      mentorInsight: 'Retail sale cancellation recorded. Stock restored to inventory and refund noted for accountant reconciliation.',
      metadata: {
        'saleId': sale.id,
        'itemId': sale.itemId,
        'quantity': sale.quantity,
        'refundAmount': sale.totalAmount,
        'reason': reason,
        'cancelledBy': cancelledByStaff,
      },
    );
  }

  Future<void> addOrUpdateRetailItem(RetailItem item) async {
    // Shop items (and their stock) are set by the Admin, not the Storekeeper.
    if (_currentRole == UserRole.storekeeper) return;
    if (_deferToSuperAdmin('retailItemSave', '${tr('apprRetailSave')}: ${item.name}', {'item': item.toJson()})) return;
    final idx = _retailItems.indexWhere((r) => r.id == item.id);
    if (idx != -1) {
      _retailItems[idx] = item;
    } else {
      _retailItems.add(item);
    }
    notifyListeners();
    await _repository.saveRetailItem(item, sortOrder: idx != -1 ? idx : _retailItems.length - 1);
    await _persistPricingConfig(); // keeps the old list in step for devices without the table

    logStaffAction(
      staffName: activeStaffFullName ?? 'Admin',
      role: currentRole,
      category: StaffActionCategory.adminGovernance,
      title: idx != -1 ? 'Retail Item Modified • ${item.name}' : 'New Retail Item Added • ${item.name}',
      stepTrail: [
        'Item: ${item.name}',
        'Selling Price: ${item.sellingPriceEtb.toStringAsFixed(0)} ETB',
        'Cost Price: ${item.unitCostEtb.toStringAsFixed(0)} ETB',
        'Stock Count: ${item.currentStock}',
        'Persisted to inventory configuration',
      ],
      relatedEntityId: item.id,
      catalogStandardPrice: item.sellingPriceEtb,
      mentorInsight: 'Retail merchandise catalog updated. Storekeeper & cashiers synced live.',
      metadata: {'itemId': item.id, 'name': item.name, 'price': item.sellingPriceEtb},
    );
  }

  Future<bool> deleteRetailItem(String id) async {
    if (_deferToSuperAdmin('retailItemDelete', '${tr('apprRetailDelete')}: ${_retailItems.where((r) => r.id == id).firstOrNull?.name ?? id}', {'id': id})) return false;
    if (!isSuperAdmin && _currentRole != UserRole.admin) return false;
    _retailItems.removeWhere((r) => r.id == id);
    notifyListeners();
    await _repository.deleteRetailItemRow(id);
    await _persistPricingConfig();

    logStaffAction(
      staffName: activeStaffFullName ?? 'Admin',
      role: currentRole,
      category: StaffActionCategory.adminGovernance,
      title: 'Retail Item Deleted • #$id',
      stepTrail: ['Removed SKU #$id from active retail merchandise catalog'],
      relatedEntityId: id,
      mentorInsight: 'Discontinued merchandise item removed from active catalog.',
    );
    return true;
  }

  /// Resolves a retail item's localized name using the active language (EN / OM / AM).
  String retailItemLocalizedName(String itemId, {String? fallback}) {
    final item = _retailItems.where((r) => r.id == itemId).firstOrNull ??
        RetailItem.getDefaultOfficialItems().where((r) => r.id == itemId).firstOrNull;
    if (item != null) return item.localizedName(_currentLang);
    if (fallback != null && fallback.isNotEmpty) return fallback;
    return itemId;
  }

  /// Checks car/carpet bookings, retail sales, and shower records for an already claimed transaction ref.
  String? findDuplicateReceiptOwner(String refCode, {String? excludeBookingId}) {
    final clean = refCode.trim().toLowerCase();
    if (clean.isEmpty) return null;
    final dupBooking = _bookings
        .where((b) =>
            b.id != excludeBookingId &&
            (b.payment.transactionRef?.trim().toLowerCase() == clean))
        .firstOrNull;
    if (dupBooking != null) {
      return '${dupBooking.licensePlate} (${dupBooking.customerName})';
    }
    final dupRetail = _retailSales
        .where((r) => r.transactionRef?.trim().toLowerCase() == clean)
        .firstOrNull;
    if (dupRetail != null) {
      return retailItemLocalizedName(dupRetail.itemId, fallback: dupRetail.itemName);
    }
    final dupShower = _showerRecords
        .where((s) => s.transactionRef?.trim().toLowerCase() == clean)
        .firstOrNull;
    if (dupShower != null) {
      return tr('stationShowerService');
    }
    return null;
  }

  Future<void> restockRetailItem({
    required String itemId,
    required int addedQuantity,
    double? unitCostEtb,
    String supplier = '',
    String recordedBy = 'Storekeeper',
    String notes = '',
  }) async {
    // The Storekeeper adds stock only by signing for an Admin purchase.
    if (_currentRole == UserRole.storekeeper && !_receivingPurchase) return;
    await _applyPendingRetailReturns();
    final idx = _retailItems.indexWhere((r) => r.id == itemId);
    if (idx == -1 || addedQuantity <= 0) return;
    final current = _retailItems[idx];
    final effectiveCost = unitCostEtb ?? current.unitCostEtb;
    _retailItems[idx] = current.copyWith(
      currentStock: current.currentStock + addedQuantity,
      unitCostEtb: effectiveCost,
    );
    final tx = StockTransaction(
      id: _uid('STX-RTL'),
      date: DateTime.now(),
      itemId: current.id,
      itemName: current.name,
      type: 'receiveStock',
      quantity: addedQuantity.toDouble(),
      unit: 'Units',
      unitCostEtb: effectiveCost,
      totalCostEtb: addedQuantity * effectiveCost,
      supplier: supplier,
      recordedBy: recordedBy,
      notes: notes.isEmpty ? 'Retail shop restock: ${current.name}' : notes,
    );
    _stockTransactions.insert(0, tx);
    notifyListeners();
    await _saveRetailStock(itemId, addedQuantity, unitCost: unitCostEtb);
    await _repository.recordStockTransaction(tx);
  }

  // --- VAT & Post-VAT Revenue Helpers ---
  static const double vatRate = 0.15;

  /// Deducts 15% VAT from collected wash + delivery revenue prior to washer commission.
  /// Shower & customer tips are 100% VAT-exempt.
  double netWashRevenueAfterVat(double grossWashAmount) =>
      grossWashAmount * (1.0 - vatRate);

  // --- Admin-Editable Once-Per-Order Delivery Mode Add-on Fees ---
  double _carValetDeliveryFee = 200.0;
  double _carHomeDeliveryFee = 300.0;
  double _carpetHomeDeliveryFee = 150.0;
  double _carpetValetDeliveryFee = 200.0;

  double get carValetDeliveryFee => _carValetDeliveryFee;
  double get carHomeDeliveryFee => _carHomeDeliveryFee;
  double get carpetHomeDeliveryFee => _carpetHomeDeliveryFee;
  double get carpetValetDeliveryFee => _carpetValetDeliveryFee;

  /// Returns the once-per-order surcharge added on top of base At-Station rates
  /// when VIP Driver / Valet Pickup & Return or At Customer Home is chosen.
  double getDeliveryAddonFee(ServiceType mode, {bool isCarpet = false}) {
    switch (mode) {
      case ServiceType.walkInStation:
      case ServiceType.phoneCallBooking:
        return 0.0;
      case ServiceType.valetPickUp:
        return isCarpet ? _carpetValetDeliveryFee : _carValetDeliveryFee;
      case ServiceType.atHomeMobile:
        return isCarpet ? _carpetHomeDeliveryFee : _carHomeDeliveryFee;
    }
  }

  Future<void> updateDeliveryAddonFee({
    required bool isCarpet,
    required ServiceType mode,
    required double fee,
  }) async {
    if (mode == ServiceType.walkInStation) return;
    final sanitized = fee < 0 ? 0.0 : fee;
    if (isCarpet) {
      if (mode == ServiceType.atHomeMobile) {
        _carpetHomeDeliveryFee = sanitized;
      } else if (mode == ServiceType.valetPickUp) {
        _carpetValetDeliveryFee = sanitized;
      }
    } else {
      if (mode == ServiceType.valetPickUp) {
        _carValetDeliveryFee = sanitized;
      } else if (mode == ServiceType.atHomeMobile) {
        _carHomeDeliveryFee = sanitized;
      }
    }
    notifyListeners();
    await _persistPricingConfig();
  }

  /// Adds [delta] to a shop item's stock on the server in one step (never overwrites
  /// another device's change) and keeps the server's answer.
  Future<void> _saveRetailStock(String itemId, int delta, {double? unitCost}) async {
    if (delta == 0 && (unitCost ?? 0) <= 0) return;
    int? n;
    try {
      n = await _repository.adjustRetailStock(itemId, delta, unitCost: unitCost);
    } catch (e) {
      debugPrint('Shop stock save failed: $e');
    }
    if (n == null) {
      // No answer from the server (offline: the change waits in the send queue and goes
      // later). The prices record is never re-saved from here: only the Admin changes prices.
      return;
    }
    final i = _retailItems.indexWhere((r) => r.id == itemId);
    if (i != -1 && _retailItems[i].currentStock != n) {
      _retailItems[i] = _retailItems[i].copyWith(currentStock: n);
      notifyListeners();
    }
  }

  /// Shop items from their own table; keeps the current list when it cannot be read.
  Future<bool> _loadRetailItemsTable() async {
    try {
      final rows = await _repository.getRetailItems();
      if (rows != null && rows.isNotEmpty) {
        _retailItems = rows;
        return true;
      }
    } catch (e) {
      debugPrint('Shop items load failed: $e');
    }
    return false;
  }

  Future<void> _persistPricingConfig() async {
    await _repository.savePricingAndCommissionConfig({
      'carValetDeliveryFee': _carValetDeliveryFee,
      'carHomeDeliveryFee': _carHomeDeliveryFee,
      'carpetHomeDeliveryFee': _carpetHomeDeliveryFee,
      'carpetValetDeliveryFee': _carpetValetDeliveryFee,
      'carpetTypeAPrice': _carpetTypeAStationPrice,
      'carpetTypeBPrice': _carpetTypeBStationPrice,
      'teamCommissionRate': _teamCommissionRate,
      'retailItems': _retailItems.map((r) => r.toJson()).toList(),
      'loyalty': _loyaltyRules.toJson(),
    });
  }

  // --- Live Online Booking Notifier State (Cashier & Operational Manager) ---
  final Set<String> _knownOnlineBookingIds = {};
  bool _hasOnlineAlertBaseline = false;
  final List<WashBooking> _pendingOnlineAlerts = [];
  int _onlineBookingAlertEpoch = 0;
  bool _isLoadingOlderBookings = false;
  bool _hasMoreOlderBookings = true;

  List<WashBooking> get pendingOnlineAlerts => List.unmodifiable(_pendingOnlineAlerts);
  int get onlineBookingAlertEpoch => _onlineBookingAlertEpoch;
  bool get isLoadingOlderBookings => _isLoadingOlderBookings;
  bool get hasMoreOlderBookings => _hasMoreOlderBookings;

  void _syncOnlineBookingAlerts(List<WashBooking> bookings, {bool notify = false}) {
    final onlineBookings = bookings.where((b) => b.isOnlineBooking).toList();
    if (!_hasOnlineAlertBaseline) {
      _knownOnlineBookingIds.addAll(onlineBookings.map((b) => b.id));
      _hasOnlineAlertBaseline = true;
      return;
    }
    var addedNew = false;
    for (final b in onlineBookings) {
      if (!_knownOnlineBookingIds.contains(b.id)) {
        _knownOnlineBookingIds.add(b.id);
        _pendingOnlineAlerts.insert(0, b);
        _onlineBookingAlertEpoch++;
        addedNew = true;
      }
    }
    if (addedNew && notify) {
      notifyListeners();
    }
  }

  void acknowledgeOnlineAlerts() {
    if (_pendingOnlineAlerts.isEmpty) return;
    _pendingOnlineAlerts.clear();
    notifyListeners();
  }

  // Carpet Cleaning Pricing (ETB per m²) Matrix across 3 delivery modes
  double _carpetTypeAStationPrice = 120.0;
  double _carpetTypeBStationPrice = 180.0;

  double get carpetTypeAStationPrice => _carpetTypeAStationPrice;
  double get carpetTypeAHomePrice => _carpetHomeDeliveryFee;
  double get carpetTypeAValetPrice => _carpetValetDeliveryFee;

  double get carpetTypeBStationPrice => _carpetTypeBStationPrice;
  double get carpetTypeBHomePrice => _carpetHomeDeliveryFee;
  double get carpetTypeBValetPrice => _carpetValetDeliveryFee;

  double get carpetTypeAPricePerSqM => _carpetTypeAStationPrice;
  double get carpetTypeBPricePerSqM => _carpetTypeBStationPrice;

  /// Base per-m² rate is uniform At-Station pricing; delivery modes add a flat per-order fee.
  double getCarpetPricePerSqM(String carpetType, ServiceType serviceType) {
    return carpetType == 'type_b' ? _carpetTypeBStationPrice : _carpetTypeAStationPrice;
  }

  Future<void> updateCarpetPackagePrice({
    required String type,
    required ServiceType mode,
    required double price,
  }) async {
    if (mode == ServiceType.walkInStation) {
      if (type == 'type_a') {
        _carpetTypeAStationPrice = price;
      } else {
        _carpetTypeBStationPrice = price;
      }
      notifyListeners();
      await _persistPricingConfig();
    } else {
      await updateDeliveryAddonFee(isCarpet: true, mode: mode, fee: price);
    }
  }

  Future<void> updateCarpetPricing({double? typeAPrice, double? typeBPrice}) async {
    if (typeAPrice != null) _carpetTypeAStationPrice = typeAPrice;
    if (typeBPrice != null) _carpetTypeBStationPrice = typeBPrice;
    notifyListeners();
    await _persistPricingConfig();
  }

  // Carpet Specialty Add-on Services (Editable by Super Admin)
  final List<Map<String, dynamic>> _carpetAddonServices = [
    {
      'id': 'cpt_stain_extraction',
      'name': 'Deep Chemical Stain Extraction',
      'category': 'Specialty',
      'price': 350.0,
      'description': 'Targeted enzyme chemical extraction for coffee, ink & oil stains',
    },
    {
      'id': 'cpt_antibacterial',
      'name': 'Anti-Bacterial Sanitization & Perfume',
      'category': 'Sanitization',
      'price': 250.0,
      'description': 'Hospital-grade steam disinfection and long-lasting fresh aroma',
    },
    {
      'id': 'cpt_express_dry',
      'name': 'Express Dehumidifier Drying (Same Day)',
      'category': 'Express',
      'price': 400.0,
      'description': 'High-velocity heated air blower drying for 4-hour turnaround',
    },
  ];

  List<Map<String, dynamic>> get carpetAddonServices => _carpetAddonServices;

  void addCarpetAddonService(Map<String, dynamic> item) {
    if (_deferToSuperAdmin('carpetAddonAdd', '${tr('apprCarpetAdd')}: ${item['name'] ?? ''}', {'item': item})) return;
    _carpetAddonServices.add(item);
    notifyListeners();
  }

  void updateCarpetAddonService(Map<String, dynamic> updated) {
    if (_deferToSuperAdmin('carpetAddonUpdate', '${tr('apprCarpetUpdate')}: ${updated['name'] ?? ''}', {'item': updated})) return;
    final idx = _carpetAddonServices.indexWhere((i) => i['id'] == updated['id']);
    if (idx != -1) {
      _carpetAddonServices[idx] = updated;
      notifyListeners();
    }
  }

  void deleteCarpetAddonService(String id) {
    if (_deferToSuperAdmin('carpetAddonDelete', '${tr('apprCarpetDelete')}: $id', {'id': id})) return;
    _carpetAddonServices.removeWhere((i) => i['id'] == id);
    notifyListeners();
  }

  // Segmented Queues
  List<WashBooking> get carWashBookings => _bookings.where((b) => !b.isCarpet).toList();
  List<WashBooking> get carpetWashBookings => _bookings.where((b) => b.isCarpet).toList();
  int get activeCarQueueCount => _bookings
      .where((b) => !b.isCarpet && (b.status.isOngoing || b.status == WashStatus.pending || b.status == WashStatus.confirmed))
      .length;
  int get activeCarpetQueueCount => _bookings
      .where((b) => b.isCarpet && (b.status.isOngoing || b.status == WashStatus.pending || b.status == WashStatus.confirmed))
      .length;

  /// Unarrived online or phone bookings scheduled for today (or earlier) whose customer has NOT checked in yet.
  List<WashBooking> get unarrivedOnlineBookingsToday {
    final now = DateTime.now();
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return _bookings.where((b) {
      if (!(b.isOnlineBooking || b.isPhoneBooking) || b.status != WashStatus.pending || b.isPostponed || b.payment.isPaid) {
        return false;
      }
      if (b.scheduledTime == null) return true;
      return !b.scheduledTime!.isAfter(todayEnd);
    }).toList();
  }

  /// Active arrived vehicles (in bays, drying, waiting, or unfinished completed) NOT yet finished & paid.
  List<WashBooking> get openArrivedQueueBookings {
    return _bookings.where((b) {
      if (b.status == WashStatus.cancelled) return false;
      final done = b.status == WashStatus.completed || b.status == WashStatus.readyForPickup;
      if (done && b.payment.isPaid) return false;
      if (b.isOnlineBooking && b.status == WashStatus.pending) return false;
      return true;
    }).toList();
  }

  /// Active vehicles explicitly or automatically handed over from Day Cashier to Operational Manager.
  List<WashBooking> get handedOverToManagerBookings {
    return openArrivedQueueBookings.where((b) => b.isHandedOverToManager && !b.isPostponed).toList();
  }

  /// Carry-over / postponed / prepaid unfinished orders surfaced in Accountant & Admin audits.
  List<WashBooking> get carryOverAuditBookings {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    return _bookings.where((b) {
      if (b.status == WashStatus.cancelled) return false;
      final done = b.status == WashStatus.completed || b.status == WashStatus.readyForPickup;
      if (done && b.payment.isPaid) return false;
      if (b.isOnlineBooking && b.status == WashStatus.pending && !b.isPostponed && !b.payment.isPaid) {
        return false;
      }
      final createdDay = DateTime(b.createdAt.year, b.createdAt.month, b.createdAt.day);
      final isFromEarlierDay = createdDay.isBefore(todayStart);
      final isPrepaidUnfinished = b.payment.isPaid && !done;
      return b.isPostponed || isFromEarlierDay || isPrepaidUnfinished;
    }).toList();
  }

  DateTime _bookingRevenueDate(WashBooking b) => FinancialTotalsService.revenueMoment(b).toLocal();

  bool _isBookingPaidOnDate(WashBooking b, DateTime target) {
    if (!b.payment.isPaid) return false;
    return StationTime.isSameDay(FinancialTotalsService.revenueMoment(b), target);
  }

  // ---------------------------------------------------------------------------
  // ONE source of money numbers (lib/core/services/financial_totals_service.dart).
  // "Today" = the station day in Bishoftu (UTC+3), 00:00–23:59.
  // ---------------------------------------------------------------------------

  /// Who paid a petty cash expense. Old records have no role: anything logged after
  /// today's day-shift closing is the night manager's, everything else the cashier's.
  String _pettyRole(PettyCashExpense e) => e.loggedByRole ?? _roleByShiftTime(e.loggedAt);
  String _depositRole(BankDepositRecord d) => d.depositedByRole ?? _roleByShiftTime(d.depositedAt);

  /// Which desk paid a petty cash expense ('cashier' or 'manager').
  String pettyRoleOf(PettyCashExpense e) => _pettyRole(e);

  /// Which desk made a bank deposit ('cashier' or 'manager').
  String depositRoleOf(BankDepositRecord d) => _depositRole(d);

  String _roleByShiftTime(DateTime t) {
    for (final c in _dailyFinancialClosings) {
      if (c.shiftType == 'day' && StationTime.isSameDay(c.closingDate, t)) {
        return t.isAfter(c.closedAt) ? 'manager' : 'cashier';
      }
    }
    return 'cashier';
  }

  /// Money for any period. Every screen should use this or the getters below.
  FinancialTotals totalsFor({
    required bool Function(DateTime moment) inPeriod,
    MoneyScope scope = MoneyScope.station,
    double cashHandedOver = 0,
  }) {
    return FinancialTotalsService.compute(
      inPeriod: inPeriod,
      bookings: _moneyBookings,
      showers: _moneyShowers,
      retail: _moneyRetail,
      pettyCash: _moneyPetty,
      deposits: _bankDeposits,
      scope: scope,
      commissionRate: _teamCommissionRate,
      cashHandedOver: cashHandedOver,
      pettyRole: _pettyRole,
      depositRole: _depositRole,
      commissionOf: bookingCommissionETB,
      // Station-wide only: the Manager's transfers and kept cash deposited into Brighten
      // also count for VAT.
      extraBrightenVatBase: scope == MoneyScope.station ? _brightenExtraVatBase(inPeriod) : 0,
    );
  }

  /// The cars counted for money: the working window (today, yesterday, unpaid) plus the paid
  /// cars of the pay month when a month screen loaded them (Admin, Accountant), each once.
  List<WashBooking> get _moneyBookings {
    if (_monthBookings.isEmpty) return _bookings;
    final ids = {for (final b in _bookings) b.id};
    return [..._bookings, ..._monthBookings.where((b) => !ids.contains(b.id))];
  }

  double _brightenExtraVatBase(bool Function(DateTime) inPeriod) {
    var base = 0.0;
    for (final t in _monthTransfers) {
      if (t.toAccount == AccountTransfer.toBrighten && t.counts && inPeriod(t.at)) base += t.amount;
    }
    for (final h in _heldCash) {
      if (h.settled && h.settledHow == 'deposit' && h.settledTo == 'brighten' && h.settledAt != null && inPeriod(h.settledAt!)) {
        base += h.amount;
      }
    }
    return base;
  }

  /// Money for one station day (default: today).
  FinancialTotals totalsForDay({DateTime? day, MoneyScope scope = MoneyScope.station}) {
    final target = day ?? DateTime.now();
    return totalsFor(inPeriod: (m) => StationTime.isSameDay(m, target), scope: scope);
  }

  FinancialTotals get todayTotals => totalsForDay();
  FinancialTotals get cashierTodayTotals => totalsForDay(scope: MoneyScope.cashier);
  FinancialTotals get managerTodayTotals => totalsForDay(day: managerShiftDay, scope: MoneyScope.manager);

  /// The Manager works until midnight, never after. Until he closes, his shift is the day
  /// it started on: after midnight (until noon) an unclosed night shift of yesterday is
  /// still his shift, and its closing counts for yesterday. Otherwise: today.
  DateTime get managerShiftDay {
    final now = DateTime.now();
    if (StationTime.now().hour >= 12) return now;
    final y = now.subtract(const Duration(days: 1));
    if (isDateClosed(y, shiftType: 'night')) return now;
    // Only when there is something of yesterday to close (his money, or cash the
    // Cashier handed him yesterday).
    final hisMoney = totalsForDay(day: y, scope: MoneyScope.manager).grossRevenue;
    final handedToHim = _dailyFinancialClosings.any((c) =>
        c.shiftType == 'day' &&
        c.handoverMethod == 'manager_otp' &&
        c.isHandoverAccepted &&
        c.cashRemaining > 0 &&
        StationTime.isSameDay(c.closingDate, y));
    return (hisMoney > 0 || handedToHim) ? y : now;
  }

  /// True after midnight while yesterday's night shift is still open (see [managerShiftDay]).
  bool get managerYesterdayShiftOpen => !StationTime.isSameDay(managerShiftDay, DateTime.now());

  /// From 23:00 until the night shift is closed: the Manager is reminded to close.
  bool get managerCloseBeforeMidnightWarning =>
      StationTime.now().hour >= 23 && !isTodayNightShiftClosed;

  /// Shares of the washers on duty today, in % as set by the admin (seniority tiers).
  /// When this is not 100, the admin sees a warning and the shares are scaled to 100%.
  double get onDutySharesTotalPercent => presentWashersToday.fold<double>(
      0.0, (sum, w) => sum + (w.commissionRate > 0 ? w.commissionRate : (1.0 / (availableWashers.isEmpty ? 1 : availableWashers.length))) * 100.0);

  bool get onDutySharesNeedFix => presentWashersToday.isNotEmpty && (onDutySharesTotalPercent - 100.0).abs() > 0.5;

  // Computed Properties for Dashboard & Metrics (same day basis as the money)
  int get totalCompletedCarsToday {
    final now = DateTime.now();
    return _bookings.where((b) {
      return !b.isCarpet &&
          b.status == WashStatus.completed &&
          StationTime.isSameDay(FinancialTotalsService.revenueMoment(b), now);
    }).length;
  }

  int get totalCompletedCarpetsToday {
    final now = DateTime.now();
    return _bookings.where((b) {
      return b.isCarpet &&
          b.status == WashStatus.completed &&
          StationTime.isSameDay(FinancialTotalsService.revenueMoment(b), now);
    }).length;
  }

  int get todayCarpetCleanedCount => totalCompletedCarpetsToday;

  int get activeQueueCount {
    return _bookings
        .where((b) => b.status.isOngoing || b.status == WashStatus.pending || b.status == WashStatus.confirmed)
        .length;
  }

  int get todayShowerUserCount {
    final now = DateTime.now();
    return _showerRecords.where((s) {
      final d = s.recordedAt.toLocal();
      return d.year == now.year && d.month == now.month && d.day == now.day;
    }).fold(0, (sum, s) => sum + s.userCount);
  }

  double get todayShowerRevenueETB {
    final now = DateTime.now();
    return _showerRecords.where((s) {
      final d = s.recordedAt.toLocal();
      return d.year == now.year && d.month == now.month && d.day == now.day;
    }).fold(0.0, (sum, s) => sum + s.totalAmount);
  }

  double get todayShowerCashETB {
    final now = DateTime.now();
    return _showerRecords.where((s) {
      final d = s.recordedAt.toLocal();
      return s.isCash && d.year == now.year && d.month == now.month && d.day == now.day;
    }).fold(0.0, (sum, s) => sum + s.totalAmount);
  }

  double get todayShowerDigitalETB {
    final now = DateTime.now();
    return _showerRecords.where((s) {
      final d = s.recordedAt.toLocal();
      return s.isDigital && d.year == now.year && d.month == now.month && d.day == now.day;
    }).fold(0.0, (sum, s) => sum + s.totalAmount);
  }

  int get todayRetailSalesCount {
    final now = DateTime.now();
    return _retailSales
        .where((r) => _isSameDay(r.recordedAt, now))
        .fold(0, (sum, r) => sum + r.quantity);
  }

  double get todayRetailRevenueETB {
    final now = DateTime.now();
    return _retailSales
        .where((r) => _isSameDay(r.recordedAt, now))
        .fold(0.0, (sum, r) => sum + r.totalAmount);
  }

  double get todayRetailCashETB {
    final now = DateTime.now();
    return _retailSales
        .where((r) => r.isCash && _isSameDay(r.recordedAt, now))
        .fold(0.0, (sum, r) => sum + r.totalAmount);
  }

  double get todayRetailDigitalETB {
    final now = DateTime.now();
    return _retailSales
        .where((r) => r.isDigital && _isSameDay(r.recordedAt, now))
        .fold(0.0, (sum, r) => sum + r.totalAmount);
  }

  double get todayRetailCogsETB {
    final now = DateTime.now();
    return _retailSales
        .where((r) => _isSameDay(r.recordedAt, now))
        .fold(0.0, (sum, r) => sum + r.totalCost);
  }

  double get todayCustomerTipsETB {
    final now = DateTime.now();
    return _bookings
        .where((b) => _isBookingPaidOnDate(b, now))
        .fold(0.0, (sum, b) => sum + b.payment.tipAmount);
  }

  double get todayCashTipsETB {
    final now = DateTime.now();
    return _bookings
        .where((b) => b.payment.method == PaymentMethod.cash && _isBookingPaidOnDate(b, now))
        .fold(0.0, (sum, b) => sum + b.payment.tipAmount);
  }

  double get todayDigitalTipsETB {
    final now = DateTime.now();
    return _bookings
        .where((b) => b.payment.method != PaymentMethod.cash && _isBookingPaidOnDate(b, now))
        .fold(0.0, (sum, b) => sum + b.payment.tipAmount);
  }

  double get todayCarpetRevenueETB => todayTotals.carpetRevenue;

  double get todayVehicleRevenueETB => todayTotals.carWashRevenue;

  List<WashBooking> get _paidBookingsToday {
    final now = DateTime.now();
    return _bookings.where((b) => _isBookingPaidOnDate(b, now)).toList();
  }

  double get serviceRevenueTodayETB {
    return _paidBookingsToday.fold(0.0, (sum, b) => sum + (b.payment.amount > 0 ? b.payment.amount : b.totalPrice));
  }

  /// Direct bank SMS credits (Telebirr or CBE) received today on Bishe Sentinel phone
  /// that have not yet been matched or attached to an existing paid booking.
  double get todayDirectBankCreditsETB {
    final now = DateTime.now();
    return _bankIncomingTransactions.where((tx) {
      final recDate = tx.receivedAt.toLocal();
      final isToday = recDate.year == now.year && recDate.month == now.month && recDate.day == now.day;
      if (!isToday) return false;
      final alreadyCounted = _bookings.any((b) =>
        _isBookingPaidOnDate(b, now) &&
        (b.id == tx.matchedBookingId ||
         (b.payment.transactionRef != null &&
          b.payment.transactionRef!.trim().isNotEmpty &&
          b.payment.transactionRef!.trim().toLowerCase() == tx.refNo.trim().toLowerCase()))
      );
      return !alreadyCounted;
    }).fold(0.0, (sum, tx) => sum + tx.amount);
  }

  /// 15% VAT payable exclusively from vehicle wash revenue (Carpet, Shower & Tips are VAT exempt).
  double get vatDeductedTodayETB => todayVehicleRevenueETB * vatRate;

  /// Net vehicle wash revenue after deducting 15% VAT.
  double get netVehicleRevenueTodayETB => netWashRevenueAfterVat(todayVehicleRevenueETB);

  /// Wash revenue after deducting 15% VAT (Car wash net + 100% exempt Carpet revenue).
  double get netServiceRevenueTodayETB => netVehicleRevenueTodayETB + todayCarpetRevenueETB;

  /// Net collected business revenue excl. VAT & tips (Net Wash + Carpet + Shower + Retail).
  double get netBusinessRevenueTodayETB => netServiceRevenueTodayETB + todayShowerRevenueETB + todayRetailRevenueETB;

  /// Daily prorated facility & house rent accrual (Monthly Rent ÷ 30 days).
  /// The month's house rent (entered by the Admin) per day; 0 until entered.
  double get dailyFacilityRentAccrualETB => monthlyFacilityRentETB / 30.0;

  /// The month's house rent entered by the Admin (0 until entered).
  double get monthlyFacilityRentETB => monthExpenseAmount(MonthlyExpense.rent) / payrollMonthsInRange;


  bool _isManagerBooking(WashBooking b) {
    final role = (b.payment.collectedByRole ?? '').toLowerCase();
    return role == 'operationalmanager' || role == 'manager';
  }

  bool _isManagerRoleStr(String? rawRole) {
    final role = (rawRole ?? '').toLowerCase();
    return role == 'operationalmanager' || role == 'manager';
  }



  bool _isSameDay(DateTime a, DateTime b) => StationTime.isSameDay(a, b);

  double get cashierTodayCashETB => cashierTodayTotals.cash;
  double get managerTodayCashETB => managerTodayTotals.cash;
  double get cashierTodayDigitalETB => cashierTodayTotals.digital;
  double get managerTodayDigitalETB => managerTodayTotals.digital;

  // Sales of the shift: money taken (cash + digital) plus credit cars settled on account.
  double get cashierTodayRevenueETB => cashierTodayCashETB + cashierTodayDigitalETB + cashierTodayTotals.creditSales;
  double get managerTodayRevenueETB => managerTodayCashETB + managerTodayDigitalETB + managerTodayTotals.creditSales;

  /// The total revenue during a working day is strictly the sum of money collected
  /// by the cashier plus by the operational manager
  double get totalRevenueTodayETB => cashierTodayRevenueETB + managerTodayRevenueETB;
  double get totalCashRevenueETB => cashierTodayCashETB + managerTodayCashETB;
  double get totalDigitalRevenueETB => cashierTodayDigitalETB + managerTodayDigitalETB;

  double get digitalRevenueETB => totalDigitalRevenueETB;
  double get cashRevenueETB => totalCashRevenueETB;

  double get totalCommissionsPaidETB {
    return _commissionLogs.fold(0.0, (sum, log) => sum + log.commissionEarnedETB);
  }

  // --- Team Commission Pool & Daily Washer Attendance ---
  double _teamCommissionRate = 0.15; // Default 15%, editable by Admin
  double get teamCommissionRate => _teamCommissionRate;

  Future<void> setTeamCommissionRate(double rate) async {
    if (_deferToSuperAdmin('teamCommissionRate', '${tr('apprTeamRate')}: ${(rate * 100).toStringAsFixed(0)}%', {'rate': rate})) return;
    _teamCommissionRate = rate;
    notifyListeners();
    await _persistPricingConfig();
  }

  /// Post-15%-VAT wash commission shared across present washers (excludes direct tips).
  double get teamWashCommissionTodayETB => netServiceRevenueTodayETB * _teamCommissionRate;

  // Shower has 0% VAT and 0% washer commission; tips go 100% directly to each booking's assigned washer
  // Same money service as every screen (new pay rules: each washer's share x own rate).
  double get teamCommissionPoolTodayETB => todayTotals.commissionPoolWithTips;

  // Washer attendance: who is at work RIGHT NOW. Marked by the Cashier or Manager
  // whenever a washer leaves or comes back. Start Wash records this list on the car,
  // and that car's commission is shared by those washers only. Saved in
  // washer_shift_attendance (one row per day per washer; the shift column is always
  // 'day') so every device sees the same list. A washer with no record counts as present.
  static const String dayShift = 'day';
  final Map<String, bool> _shiftAttendance = {}; // '<shift>|<washerId>' -> present
  final Set<String> _unsavedAttendanceKeys = {};
  String _shiftAttendanceDateKey = '';

  void _resetShiftAttendanceIfNewDay() {
    final key = WasherShiftAttendance.dateKey(StationTime.now());
    if (_shiftAttendanceDateKey != key) {
      _shiftAttendance.clear();
      _unsavedAttendanceKeys.clear();
      _shiftAttendanceDateKey = key;
    }
  }

  /// Attendance is one list per station day (stored with shift 'day').
  String get currentWorkShift => dayShift;

  bool isWasherPresentInShift(String washerId, String shift) {
    _resetShiftAttendanceIfNewDay();
    return _shiftAttendance['$shift|$washerId'] ?? true;
  }

  /// Attendance now: washerId -> present.
  Map<String, bool> get washerAttendanceToday =>
      Map.unmodifiable({for (final w in availableWashers) w.id: isWasherPresentToday(w.id)});

  /// Present now.
  bool isWasherPresentToday(String washerId) => isWasherPresentInShift(washerId, currentWorkShift);

  /// Marks a washer present / absent from now on (cars already started keep their crew).
  void setWasherAttendance(String washerId, bool isPresent) => _setShiftAttendance({washerId: isPresent});

  void markAllWashersPresent() => _setShiftAttendance({for (final w in availableWashers) w.id: true});

  /// Staff who are not washers (cashier, manager, security, cleaner, ...).
  List<StaffMember> get nonWasherStaff => _staff.where((s) => !s.isWasher).toList();

  /// Daily attendance for every staff member uses the same day list as washers
  /// (washer_shift_attendance keeps the staff id). Non-washers never enter the commission.
  bool isStaffPresentToday(String staffId) => isWasherPresentToday(staffId);

  void setStaffAttendance(String staffId, bool isPresent) => _setShiftAttendance({staffId: isPresent});

  void _setShiftAttendance(Map<String, bool> changes) {
    _resetShiftAttendanceIfNewDay();
    final shift = currentWorkShift;
    final day = StationTime.now();
    final now = DateTime.now();
    final by = _activeStaffFullName ?? _currentRole.name;
    final records = <WasherShiftAttendance>[];
    changes.forEach((washerId, present) {
      final key = '$shift|$washerId';
      _shiftAttendance[key] = present;
      _unsavedAttendanceKeys.add(key);
      records.add(WasherShiftAttendance(
        id: WasherShiftAttendance.idFor(day, shift, washerId),
        shiftDate: day,
        shift: shift,
        washerId: washerId,
        isPresent: present,
        updatedBy: by,
        updatedAt: now,
      ));
    });
    notifyListeners();
    _repository.saveWasherShiftAttendance(records).then((_) {
      for (final r in records) {
        _unsavedAttendanceKeys.remove('${r.shift}|${r.washerId}');
      }
    }).catchError((Object e) {
      debugPrint('Shift attendance save error: $e');
    });
  }

  /// Loads today's attendance (saved by any device). Changes not yet saved here are kept.
  Future<void> _refreshShiftAttendance() async {
    if (_currentRole == UserRole.customer && _repository.currentStaffSession == null && !_isTestEnvironment()) return;
    try {
      final list = await _repository.getWasherShiftAttendance(StationTime.now());
      _resetShiftAttendanceIfNewDay();
      for (final r in list) {
        final key = '${r.shift}|${r.washerId}';
        if (_unsavedAttendanceKeys.contains(key)) continue;
        _shiftAttendance[key] = r.isPresent;
      }
    } catch (e) {
      debugPrint('Shift attendance refresh error: $e');
    }
  }

  List<StaffMember> get presentWashersToday =>
      availableWashers.where((w) => isWasherPresentToday(w.id)).toList();

  int get presentWashersCount => presentWashersToday.length;
  int get totalWashersCount => availableWashers.length;

  // Seniority Tier % Share (Editable by Super Admin, sums to 100%)
  // Level 4 (Lead Specialist): 35%, Level 3 (Senior): 30%, Level 2 (Standard): 20%, Level 1 (Junior): 15%
  Map<int, double> _seniorityTierPercentages = {
    4: 35.0,
    3: 30.0,
    2: 20.0,
    1: 15.0,
  };
  Map<int, double> get seniorityTierPercentages => Map.unmodifiable(_seniorityTierPercentages);

  void updateSeniorityTierPercentages(Map<int, double> newPercentages) {
    if (!_isSuperAdmin) {
      submitPendingApproval(
        actionType: ApprovalActionType.updateSeniorityShare,
        title: 'Update Seniority Commission Shares',
        description: 'T4: ${newPercentages[4]}%, T3: ${newPercentages[3]}%, T2: ${newPercentages[2]}%, T1: ${newPercentages[1]}%',
        payload: {'shares': {for (final e in newPercentages.entries) '${e.key}': e.value}},
      );
      return;
    }
    _seniorityTierPercentages = Map.from(newPercentages);
    notifyListeners();
  }

  /// Tips credited to one washer: each tip is shared equally by that car's assigned washers.
  double getDirectTipsForWasher(String washerId, List<WashBooking> bookings) {
    double total = 0.0;
    for (final b in bookings) {
      if (!b.payment.isPaid || b.payment.tipAmount <= 0) continue;
      final assigned = b.assignedWasherIdList;
      if (assigned.contains(washerId)) total += b.payment.tipAmount / assigned.length;
    }
    return total;
  }

  double getTodayDirectTipsForWasher(String washerId) =>
      getDirectTipsForWasher(washerId, _paidBookingsToday);

  /// Calculates individual dividend for each active washer based on their assigned commission percentage
  /// and attendance now. Only washers PRESENT now divide the shared commission [pool].
  /// When [tipBookings] is supplied, each paid booking's tip goes only to its assigned
  /// washers, shared equally, instead of being split across the team.
  Map<String, WasherDividend> calculateWasherDividends(
    double pool, {
    List<WashBooking>? tipBookings,
  }) {
    final washers = availableWashers;
    bool presentInShift(String id) => isWasherPresentToday(id);
    final directTipsByWasher = <String, double>{};
    double attributedTipsTotal = 0.0;
    if (tipBookings != null) {
      final washerIds = washers.map((w) => w.id).toSet();
      for (final b in tipBookings) {
        if (!b.payment.isPaid || b.payment.tipAmount <= 0) continue;
        final assigned = b.assignedWasherIdList.where(washerIds.contains).toList();
        if (assigned.isEmpty) continue;
        final each = b.payment.tipAmount / assigned.length;
        for (final id in assigned) {
          directTipsByWasher[id] = (directTipsByWasher[id] ?? 0.0) + each;
        }
        attributedTipsTotal += b.payment.tipAmount;
      }
    }

    final sharedPool = (pool - attributedTipsTotal).clamp(0.0, double.infinity);

    if (washers.isEmpty || (sharedPool <= 0 && attributedTipsTotal <= 0)) {
      final Map<String, WasherDividend> emptyResult = {};
      for (final w in washers) {
        final basePct = (w.commissionRate > 0 ? w.commissionRate : (1.0 / (washers.isEmpty ? 1 : washers.length))) * 100.0;
        emptyResult[w.id] = WasherDividend(
          washerId: w.id,
          washerName: w.name,
          skillLevel: w.skillSeniorityLevel,
          isPresent: presentInShift(w.id),
          percentageShare: 0.0,
          earnedETB: 0.0,
          customTierName: '${basePct.toStringAsFixed(1)}% Base',
        );
      }
      return emptyResult;
    }

    final present = washers.where((w) => presentInShift(w.id)).toList();
    if (present.isEmpty) {
      final Map<String, WasherDividend> allAbsent = {};
      for (final w in washers) {
        final basePct = (w.commissionRate > 0 ? w.commissionRate : (1.0 / washers.length)) * 100.0;
        allAbsent[w.id] = WasherDividend(
          washerId: w.id,
          washerName: w.name,
          skillLevel: w.skillSeniorityLevel,
          isPresent: false,
          percentageShare: 0.0,
          earnedETB: directTipsByWasher[w.id] ?? 0.0,
          customTierName: '${basePct.toStringAsFixed(1)}% Base',
        );
      }
      return allAbsent;
    }

    // Sum of assigned commission rates among PRESENT washers
    double totalPresentWeight = 0.0;
    for (final w in present) {
      final rate = (w.commissionRate > 0 ? w.commissionRate : (1.0 / washers.length));
      totalPresentWeight += rate;
    }

    if (totalPresentWeight <= 0) return {};

    final Map<String, WasherDividend> result = {};

    for (final w in washers) {
      final isPresent = presentInShift(w.id);
      final baseRate = (w.commissionRate > 0 ? w.commissionRate : (1.0 / washers.length));
      final basePct = baseRate * 100.0;
      final personalTip = directTipsByWasher[w.id] ?? 0.0;

      if (!isPresent) {
        result[w.id] = WasherDividend(
          washerId: w.id,
          washerName: w.name,
          skillLevel: w.skillSeniorityLevel,
          isPresent: false,
          percentageShare: 0.0,
          earnedETB: personalTip,
          customTierName: '${basePct.toStringAsFixed(1)}% Base',
        );
      } else {
        // Relative Proportional Redistribution for shared commission, plus 100% personal tips:
        final shareFraction = baseRate / totalPresentWeight;
        final percent = shareFraction * 100.0;
        final amount = (shareFraction * sharedPool) + personalTip;

        result[w.id] = WasherDividend(
          washerId: w.id,
          washerName: w.name,
          skillLevel: w.skillSeniorityLevel,
          isPresent: true,
          percentageShare: percent,
          earnedETB: amount,
          customTierName: '${basePct.toStringAsFixed(1)}% Base',
        );
      }
    }

    return result;
  }

  /// Whole-day dividends (Admin / Accountant): every car's commission goes to the
  /// washers present when its wash started.
  Map<String, WasherDividend> get washerDividendsToday => teamDividendsFor(_paidBookingsToday);

  // --- Owner Bank Accounts for Cash Deposits ---
  static const String ownerAccountAName = 'Commercial Bank of Ethiopia (CBE)';
  static const String ownerAccountANumber = '1000 4829 1048 2';
  static const String ownerAccountBName = 'Awash Bank';
  static const String ownerAccountBNumber = '0142 5930 1823 4';

  // Bank Deposits List (Cash deposits confirmed by Cashier to Owner Bank)
  final List<BankDepositRecord> _bankDeposits = _getInitialBankDeposits();
  List<BankDepositRecord> get bankDeposits => List.unmodifiable(_bankDeposits);
  List<BankDepositRecord> get bankDepositRecords => List.unmodifiable(_bankDeposits);

  // Daily Financial Closings (Confirmed shift reports by Cashier)
  final List<DailyFinancialClosing> _dailyFinancialClosings = _getInitialDailyClosings();
  List<DailyFinancialClosing> get dailyFinancialClosings => List.unmodifiable(_dailyFinancialClosings);

  bool _hasNewCashierClosingAlert = false;
  bool get hasNewCashierClosingAlert => _hasNewCashierClosingAlert;
  DailyFinancialClosing? _latestClosingAlert;
  DailyFinancialClosing? get latestClosingAlert => _latestClosingAlert;

  void dismissCashierClosingAlert() {
    _hasNewCashierClosingAlert = false;
    notifyListeners();
  }

  // Logged-in Staff Context
  String? _activeStaffFullName;
  String? get activeStaffFullName => _activeStaffFullName;
  String? _activeStaffUsername;
  String? get activeStaffUsername => _activeStaffUsername;

  void setActiveStaff(String fullName, String username) {
    _activeStaffFullName = fullName;
    _activeStaffUsername = username;
    notifyListeners();
  }

  void clearActiveStaff() {
    _activeStaffFullName = null;
    _activeStaffUsername = null;
    notifyListeners();
  }

  // Daily Commission Disbursement, per desk.
  // The Cashier and the Operational Manager work like two cashiers: each is
  // responsible for the payments THEY collected (cars, carpets, retail, showers;
  // cash or digital), whether in the day shift or, for the manager, the night shift.
  // Washer commission follows the same rule: each desk disburses the commission on
  // its own collections only, so no payment is ever disbursed twice. Each desk's
  // payout is recorded in commission_disbursements so a reload or another device
  // sees it. The desk only records the payout; the money is paid later by the
  // Accountant / Admin on payroll.
  static const String cashierDesk = 'cashier';
  static const String managerDesk = 'manager';
  final Map<String, CommissionDisbursement> _todayDisbursements = {};
  String _todayDisbursementsKey = '';

  /// The desk that is signed in: Operational Manager, otherwise the Cashier.
  String get currentCommissionDesk => _currentRole == UserRole.manager ? managerDesk : cashierDesk;

  // --- Desk lists: each desk sees its own. Waiting items stay until someone acts;
  // finished items show until the end of today, then only on Admin / Accountant. ---
  MoneyScope get _myDeskScope => _currentRole == UserRole.manager ? MoneyScope.manager : MoneyScope.cashier;

  /// This desk's own money today (Cashier or Manager, by who is signed in).
  FinancialTotals get myDeskTodayTotals => totalsForDay(scope: _myDeskScope);

  /// Retail sales this desk made today, newest first.
  List<RetailSaleRecord> get myDeskRetailSalesToday => _retailSales
      .where((r) => FinancialTotalsService.inScope(_myDeskScope, r.recordedByRole) && StationTime.isToday(r.recordedAt))
      .toList()
    ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

  /// Shower entries this desk recorded today, newest first.
  List<ShowerRecord> get myDeskShowerRecordsToday => _showerRecords
      .where((s) => FinancialTotalsService.inScope(_myDeskScope, s.recordedByRole) && StationTime.isToday(s.recordedAt))
      .toList()
    ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

  double get myDeskShowerCashTodayETB => myDeskShowerRecordsToday
      .where((s) => s.paymentMethod == PaymentMethod.cash)
      .fold<double>(0, (sum, s) => sum + s.totalAmount);
  double get myDeskShowerDigitalTodayETB => myDeskShowerRecordsToday
      .where((s) => s.paymentMethod != PaymentMethod.cash)
      .fold<double>(0, (sum, s) => sum + s.totalAmount);

  /// This desk's missed car / carpet reports: waiting ones (any age) and ones decided today.
  List<MissedCarRequest> get myDeskMissedCarRequests => _missedCars
      .where((r) => r.requestedRole == currentCommissionDesk)
      .where((r) => r.isPending || StationTime.isToday(r.decidedAt ?? r.createdAt))
      .toList();

  MoneyScope _scopeOfDesk(String desk) => desk == managerDesk ? MoneyScope.manager : MoneyScope.cashier;

  /// Commission pool (rate x net service after VAT, plus tips) on one desk's own
  /// collections today.
  double shiftCommissionPoolETB(String desk) =>
      totalsForDay(scope: _scopeOfDesk(desk)).commissionPoolWithTips +
      _lateCarsForDesk(desk).fold<double>(0.0, (sum, b) => sum + bookingCommissionETB(b) + b.payment.tipAmount);

  /// Missed cars washed on an earlier day and approved today: their commission is
  /// paid in this desk's payout today (the desk that took the cash, or that reported
  /// a car paid into the Admin's bank account).
  List<WashBooking> _lateCarsForDesk(String desk) {
    final now = DateTime.now();
    final key = CommissionDisbursement.dateKey(StationTime.now());
    return _bookings
        .where((b) =>
            b.lateCommissionDay == key &&
            b.payment.isPaid &&
            b.status != WashStatus.cancelled &&
            !StationTime.isSameDay(FinancialTotalsService.revenueMoment(b), now) &&
            FinancialTotalsService.inScope(_scopeOfDesk(desk), b.payment.collectedByRole))
        .toList();
  }

  /// Commission pool on the signed-in desk's own collections today.
  double get shiftCommissionPoolTodayETB => shiftCommissionPoolETB(currentCommissionDesk);

  List<WashBooking> _paidBookingsTodayForShift(String desk) => [
        ..._paidBookingsToday.where((b) => FinancialTotalsService.inScope(_scopeOfDesk(desk), b.payment.collectedByRole)),
        ..._lateCarsForDesk(desk),
      ];

  /// Washer dividends from one desk's own collections (the cars and carpets it took
  /// payment for). Each car's commission goes to the washers present at its Start Wash.
  Map<String, WasherDividend> washerDividendsForShift(String desk) =>
      teamDividendsFor(_paidBookingsTodayForShift(desk));

  /// Commission of one paid car or carpet (tips not included): team rate x price after
  /// 15% VAT for cars, x full price for carpets (VAT exempt). Adds up to the totals'
  /// commission pool.
  double bookingCommissionETB(WashBooking b) {
    if (b.payment.isRefunded) return 0.0; // refunded by the Admin: no commission
    if (FinancialTotalsService.usesPayRulesV2(b)) {
      return FinancialTotalsService.commissionByWasherV2(b, washerOwnRate).values.fold<double>(0.0, (s, v) => s + v);
    }
    final amount = FinancialTotalsService.bookingAmount(b);
    final net = b.isCarpet ? amount : amount * (1 - FinancialTotalsService.vatRate);
    return net * _teamCommissionRate;
  }

  /// A washer's own commission rate (20% / 25%), set by the Admin in the staff list.
  double washerOwnRate(String washerId) {
    final w = _staff.where((s) => s.id == washerId).firstOrNull;
    return (w != null && w.commissionRate > 0) ? w.commissionRate : 0.0;
  }

  /// Daily washer pool (new pay rules): one line per washer per paid car today, with the
  /// price, the washer's share, tip and total. Desks: their own collections only.
  List<WasherPoolRow> washerPoolRowsToday({bool deskOnly = true}) =>
      washerPoolRowsFor(deskOnly ? _paidBookingsTodayForShift(currentCommissionDesk) : _paidBookingsToday);

  /// Pool lines (one per washer per paid car, new pay rules) for any set of bookings.
  List<WasherPoolRow> washerPoolRowsFor(Iterable<WashBooking> list) {
    final names = {for (final w in _staff) w.id: w.name};
    final rows = <WasherPoolRow>[];
    final seen = <String>{};
    for (final b in list) {
      if (!seen.add(b.id)) continue;
      if (!b.payment.isPaid || b.status == WashStatus.cancelled || !FinancialTotalsService.usesPayRulesV2(b)) continue;
      final shares = FinancialTotalsService.shareByWasherV2(b);
      final tipTo = b.payment.tipAmount > 0 ? b.tipRecipientIds : const <String>[];
      final tipEach = tipTo.isEmpty ? 0.0 : b.payment.tipAmount / tipTo.length;
      for (final id in {...shares.keys, ...tipTo}) {
        rows.add(WasherPoolRow(
          at: FinancialTotalsService.revenueMoment(b),
          washerId: id,
          washerName: names[id] ?? id,
          plate: b.licensePlate,
          pricePaid: FinancialTotalsService.bookingAmount(b),
          share: shares[id] ?? 0.0,
          tip: tipTo.contains(id) ? tipEach : 0.0,
        ));
      }
    }
    rows.sort((a, b) => a.at.compareTo(b.at));
    return rows;
  }

  // --- Monthly washer shares (Admin / Accountant): the cars of the payroll range,
  // loaded only when the card is opened (one query, at most 500 bookings). ---
  List<WasherPoolRow> _washerMonthRows = const [];
  String? _washerMonthKey;
  bool _washerMonthLoading = false;
  List<WasherPoolRow> get washerMonthRows => _washerMonthRows;
  bool get washerMonthLoading => _washerMonthLoading;

  Future<void> loadWasherMonthRows({bool force = false}) => loadMonthMoney(force: force);

  // --- The month's money (Admin / Accountant / Manager): paid cars of the period and
  // the Manager's transfers, loaded only when a month card is opened. ---
  List<WashBooking> _monthBookings = const [];
  List<AccountTransfer> _monthTransfers = const [];
  List<AccountTransfer> get monthTransfers => _monthTransfers;
  DateTime get monthFrom => _payrollFrom;
  DateTime get monthTo => _payrollTo;

  Future<void> loadMonthMoney({bool force = false}) async {
    final from = _payrollFrom;
    final to = _payrollTo;
    final key = '${from.toIso8601String()}|${to.toIso8601String()}';
    if (!force && _washerMonthKey == key) return;
    _washerMonthLoading = true;
    notifyListeners();
    try {
      final end = DateTime(to.year, to.month, to.day, 23, 59, 59);
      final fetched = await _repository.getPaidBookingsInRange(from, end);
      final seen = <String>{};
      _monthBookings = [..._bookings, ...fetched].where((b) {
        if (!b.payment.isPaid || !seen.add(b.id)) return false;
        final at = FinancialTotalsService.revenueMoment(b);
        return !at.isBefore(from) && !at.isAfter(end);
      }).toList();
      _washerMonthRows = washerPoolRowsFor(_monthBookings);
      // The month's showers, shop sales and petty cash, read once from the server: the
      // phone's own lists hold only the newest 300 (a month has more, e.g. showers).
      await _loadMonthSmallMoney(from, end);
      try {
        _monthTransfers = await _repository.getAccountTransfersInRange(from, end.add(const Duration(seconds: 1)));
      } catch (e) {
        debugPrint('Account transfers load failed: $e');
        _monthTransfers = const [];
      }
      try {
        _monthExpenses = await _repository.getMonthlyExpenses(from, to);
      } catch (e) {
        debugPrint('Monthly expenses load failed: $e');
        _monthExpenses = const [];
      }
      _washerMonthKey = key;
    } catch (e) {
      debugPrint('Month money load failed: $e');
    } finally {
      _washerMonthLoading = false;
      notifyListeners();
    }
  }

  // --- The Admin's monthly expenses (rent, chemicals, government tax, misc) + VAT. ---
  List<MonthlyExpense> _monthExpenses = const [];
  List<MonthlyExpense> get monthExpenses => _monthExpenses;

  bool _hasExpenseRow(String category) => _monthExpenses.any((e) => e.category == category);

  /// Chemicals used in the picked period: the cost of the empty-for-full container
  /// exchanges the Storekeeper recorded (quantity x unit cost).
  double get autoChemicalsExpense {
    final from = _payrollFrom;
    final end = DateTime(_payrollTo.year, _payrollTo.month, _payrollTo.day, 23, 59, 59);
    // Washing and wear items only (shared 25% washers / 75% Admin); maintenance supplies
    // and the shower soap are the Admin's own costs.
    final shared = {
      for (final c in _consumables)
        if (c.group == ConsumableItem.groupWash || c.group == ConsumableItem.groupWear) c.id,
    };
    final known = {for (final c in _consumables) c.id};
    return _stockTransactions
        .where((t) => t.type == 'emptyExchangeConsumption' && !t.date.isBefore(from) && !t.date.isAfter(end))
        .where((t) => shared.contains(t.itemId) || !known.contains(t.itemId))
        .fold<double>(0, (s, t) => s + t.totalCostEtb);
  }

  /// Maintenance supplies issued in the picked period (generator oil, welding rods...):
  /// the Admin's own cost, never in the washers' share.
  double get maintenanceIssuedInPeriod {
    final from = _payrollFrom;
    final end = DateTime(_payrollTo.year, _payrollTo.month, _payrollTo.day, 23, 59, 59);
    return _stockTransactions
        .where((t) => t.type == 'maintenanceIssue' && !t.date.isBefore(from) && !t.date.isAfter(end))
        .fold<double>(0, (s, t) => s + t.totalCostEtb);
  }

  /// Misc in the picked period: everything the desks paid from petty cash.
  double get autoMiscExpense {
    final from = _payrollFrom;
    final end = DateTime(_payrollTo.year, _payrollTo.month, _payrollTo.day, 23, 59, 59);
    return _moneyPetty
        .where((e) => !e.loggedAt.isBefore(from) && !e.loggedAt.isAfter(end))
        .fold<double>(0, (s, e) => s + e.amount);
  }

  /// The value worked out by the app for a field (null: the Admin enters it himself).
  double? autoMonthExpense(String category) => switch (category) {
        MonthlyExpense.chemicals => autoChemicalsExpense,
        MonthlyExpense.misc => autoMiscExpense,
        MonthlyExpense.vat => monthAccountSummary.vat,
        _ => null,
      };

  /// True while the field still shows the app's own figure (the Admin has not changed it).
  bool monthExpenseIsAuto(String category) => autoMonthExpense(category) != null && !_hasExpenseRow(category);

  /// The amount of one expense in the picked period: what the Admin saved (all its months),
  /// or the app's own figure for chemicals, misc and VAT until he changes it.
  double monthExpenseAmount(String category) {
    if (_hasExpenseRow(category)) {
      return _monthExpenses.where((e) => e.category == category).fold<double>(0, (s, e) => s + e.amount);
    }
    return autoMonthExpense(category) ?? 0.0;
  }

  /// The Admin's own extra lines of the picked period (label in note).
  List<MonthlyExpense> get monthCustomExpenses =>
      _monthExpenses.where((e) => MonthlyExpense.isCustom(e.category)).toList()
        ..sort((a, b) => a.category.compareTo(b.category));

  double get monthCustomExpensesTotal => monthCustomExpenses.fold<double>(0, (s, e) => s + e.amount);

  /// The period's expenses: rent, chemicals, government tax, misc, VAT and the Admin's own lines.
  double get monthExpensesTotal =>
      MonthlyExpense.categories.fold<double>(0, (s, c) => s + monthExpenseAmount(c)) +
      monthExpenseAmount(MonthlyExpense.vat) +
      monthCustomExpensesTotal;

  /// The Admin adds a line of his own for the picked month (e.g. a repair).
  Future<bool> addCustomMonthlyExpense(String label, double amount) async {
    final l = label.trim();
    if (l.isEmpty || amount <= 0) return false;
    return saveMonthlyExpense('${MonthlyExpense.customPrefix}${DateTime.now().millisecondsSinceEpoch}', amount, note: l);
  }

  /// The washers' 25% of the period's expenses, and how many washers share it.
  double get washersExpensePart => monthExpensesTotal * MonthlyExpense.washersPart;
  int get expenseSharingWasherCount => availableWashers.length;

  /// The Admin enters (or changes) one of the month's expenses. Only for a single
  /// picked month; a Secondary Admin's change waits for the Super Admin.
  Future<bool> saveMonthlyExpense(String category, double amount, {String? note}) async {
    if (_currentRole != UserRole.admin || !payrollIsSingleMonth) return false;
    final isCustom = MonthlyExpense.isCustom(category);
    if (!(MonthlyExpense.categories.contains(category) || category == MonthlyExpense.vat || isCustom) || amount < 0) return false;
    final month = MonthlyExpense.monthStart(_payrollFrom);
    if (_deferToSuperAdmin('monthlyExpense', '${tr('apprMonthlyExpense')}: ${isCustom ? (note ?? category) : tr('expense_$category')}',
        {'category': category, 'amount': amount, 'note': note, 'month': MonthlyExpense.monthKey(month)})) {
      return true;
    }
    final e = MonthlyExpense(
      month: month,
      category: category,
      amount: amount,
      note: note,
      updatedBy: activeStaffFullName ?? 'Admin',
      updatedAt: DateTime.now(),
    );
    await _repository.upsertMonthlyExpense(e);
    _monthExpenses = [
      ..._monthExpenses.where((x) => !(x.month == month && x.category == category)),
      e,
    ];
    logStaffAction(
      staffName: activeStaffFullName ?? 'Admin',
      role: currentRole,
      category: StaffActionCategory.adminGovernance,
      title: 'Monthly expense saved • $category',
      stepTrail: ['Month: ${MonthlyExpense.monthKey(month)}', 'Amount: ${amount.toStringAsFixed(0)} ETB',
        if (note != null && note.isNotEmpty) 'Note: $note'],
    );
    notifyListeners();
    return true;
  }

  /// Which account a digital payment went to: 'manager', 'brighten', 'owner' or ''.
  static String _accountKey(String? paidTo) {
    final t = (paidTo ?? '').toLowerCase();
    return (t == 'manager' || t == 'brighten' || t == 'owner') ? t : '';
  }

  /// The period's money in the Manager's and Brighten's accounts, and the VAT
  /// (15% of all station money that reached Brighten's accounts; tips not included).
  AccountMoneySummary get monthAccountSummary {
    final from = _payrollFrom;
    final end = DateTime(_payrollTo.year, _payrollTo.month, _payrollTo.day, 23, 59, 59);
    bool inRange(DateTime t) => !t.isBefore(from) && !t.isAfter(end);
    var mgr = 0.0, mgrTips = 0.0, br = 0.0, brTips = 0.0;
    for (final b in _monthBookings) {
      if (b.status == WashStatus.cancelled) continue;
      final digital = FinancialTotalsService.digitalPart(b);
      if (digital <= 0) continue;
      final tip = b.payment.tipAmount;
      final price = digital - tip;
      switch (_accountKey(b.payment.paidToPhone)) {
        case 'manager':
          mgr += price;
          mgrTips += tip;
        case 'brighten':
          br += price;
          brTips += tip;
      }
    }
    for (final r in _moneyRetail) {
      if (!r.isDigital || !inRange(r.recordedAt)) continue;
      final k = _accountKey(r.paidToPhone);
      if (k == 'manager') mgr += r.totalAmount;
      if (k == 'brighten') br += r.totalAmount;
    }
    for (final sh in _moneyShowers) {
      if (!sh.isDigital || !inRange(sh.recordedAt)) continue;
      final k = _accountKey(sh.paidToPhone);
      if (k == 'manager') mgr += sh.totalAmount;
      if (k == 'brighten') br += sh.totalAmount;
    }
    // Cash a desk kept and later deposited: into Brighten (VAT) or the Manager's account.
    for (final h in _heldCash) {
      if (!h.settled || h.settledHow != 'deposit' || h.settledAt == null || !inRange(h.settledAt!)) continue;
      if (h.settledTo == 'brighten') br += h.amount;
      if (h.settledTo == 'manager') mgr += h.amount;
    }
    // A transfer the Admin marked "not received" is left out; waiting ones count.
    final toOwner = _monthTransfers.where((t) => t.toAccount == AccountTransfer.toOwner && t.counts).fold<double>(0, (s, t) => s + t.amount);
    final toBrighten = _monthTransfers.where((t) => t.toAccount == AccountTransfer.toBrighten && t.counts).fold<double>(0, (s, t) => s + t.amount);
    return AccountMoneySummary(
      managerReceived: mgr,
      managerTips: mgrTips,
      sentToOwner: toOwner,
      sentToBrighten: toBrighten,
      brightenFromCustomers: br,
      brightenTips: brTips,
    );
  }

  /// The Manager records money he sent on from his account (to the owner and/or Brighten).
  Future<void> recordAccountTransfers({
    required double toOwner,
    required double toBrighten,
    required String method,
    String? reference,
    String? photo,
  }) async {
    final by = activeStaffFullName ?? (currentRole == UserRole.manager ? 'Operational Manager' : 'Admin');
    final role = currentRole == UserRole.manager ? 'manager' : currentRole.name;
    final now = DateTime.now();
    final list = <AccountTransfer>[
      if (toOwner > 0)
        AccountTransfer(
          id: 'TRF-${now.microsecondsSinceEpoch}-O', at: now, toAccount: AccountTransfer.toOwner, amount: toOwner,
          method: method, reference: reference, recordedBy: by, recordedByRole: role, photo: photo,
        ),
      if (toBrighten > 0)
        AccountTransfer(
          id: 'TRF-${now.microsecondsSinceEpoch}-B', at: now, toAccount: AccountTransfer.toBrighten, amount: toBrighten,
          method: method, reference: reference, recordedBy: by, recordedByRole: role, photo: photo,
        ),
    ];
    if (list.isEmpty) return;
    for (final t in list) {
      await _repository.insertAccountTransfer(t);
    }
    final end = DateTime(_payrollTo.year, _payrollTo.month, _payrollTo.day, 23, 59, 59);
    _monthTransfers = [
      ...list.where((t) => !t.at.isBefore(_payrollFrom) && !t.at.isAfter(end)),
      ..._monthTransfers,
    ];
    logStaffAction(
      staffName: by,
      role: currentRole,
      category: StaffActionCategory.paymentProcessing,
      title: "Manager's account money sent on",
      stepTrail: [
        if (toOwner > 0) 'To the owner: ${toOwner.toStringAsFixed(0)} ETB',
        if (toBrighten > 0) 'To Brighten: ${toBrighten.toStringAsFixed(0)} ETB',
        'Method: $method',
        if (reference != null && reference.isNotEmpty) 'Reference: $reference',
        if (photo != null && photo.isNotEmpty) 'Photo attached',
      ],
    );
    if (_currentRole == UserRole.admin) {
      _pendingTransfers = [...list, ..._pendingTransfers];
    }
    notifyListeners();
  }

  // --- The Manager's transfers waiting for the Admin's (owner's) confirmation ---
  List<AccountTransfer> _pendingTransfers = const [];
  List<AccountTransfer> get transfersToConfirm => _pendingTransfers;

  Future<void> loadPendingTransfers() async {
    if (_currentRole != UserRole.admin) return;
    try {
      _pendingTransfers = await _repository.getPendingAccountTransfers();
      notifyListeners();
    } catch (e) {
      debugPrint('Pending transfers load failed: $e');
    }
  }

  /// The Admin confirms the money reached the owner's or Brighten's account
  /// ([received] true) or did not ([received] false).
  Future<bool> confirmAccountTransfer(String id, {required bool received}) async {
    if (_currentRole != UserRole.admin) return false;
    final t = [..._pendingTransfers, ..._monthTransfers].where((x) => x.id == id).firstOrNull;
    if (t == null) return false;
    final by = activeStaffFullName ?? 'Admin';
    final done = t.confirm(received ? AccountTransfer.received : AccountTransfer.notReceived, by, DateTime.now());
    _pendingTransfers = _pendingTransfers.where((x) => x.id != id).toList();
    _monthTransfers = [for (final x in _monthTransfers) x.id == id ? done : x];
    notifyListeners();
    await _repository.confirmAccountTransfer(done);
    logStaffAction(
      staffName: by,
      role: currentRole,
      category: StaffActionCategory.paymentProcessing,
      title: received ? 'Manager transfer received' : 'Manager transfer NOT received',
      stepTrail: [
        '${t.toAccount == AccountTransfer.toBrighten ? 'To Brighten' : 'To the owner'}: ${t.amount.toStringAsFixed(0)} ETB',
        'Sent by ${t.recordedBy} • ${t.method}${(t.reference ?? '').isNotEmpty ? ' • ${t.reference}' : ''}',
      ],
      relatedEntityId: id,
      isPotentialMistake: !received,
    );
    return true;
  }

  /// Digital tips to pay in cash (new pay rules), one line per ticked washer, newest
  /// first. [desk] 'cashier' / 'manager' limits it to the desk that took the payment.
  List<TipPayoutLine> tipPayoutLines({required bool Function(DateTime) inPeriod, String? desk}) {
    final names = {for (final w in _staff) w.id: w.name};
    final lines = <TipPayoutLine>[];
    for (final b in _bookings) {
      final tip = b.payment.tipAmount;
      if (!b.payment.isPaid || tip <= 0 || b.status == WashStatus.cancelled) continue;
      if (!FinancialTotalsService.usesPayRulesV2(b)) continue;
      final at = FinancialTotalsService.revenueMoment(b);
      if (!inPeriod(at)) continue;
      final payingDesk = _deskForRole(b.payment.collectedByRole) == managerDesk ? 'manager' : 'cashier';
      if (desk != null && desk != payingDesk) continue;
      final ids = b.tipRecipientIds;
      if (ids.isEmpty) continue;
      final to = (b.payment.paidToPhone ?? '').toLowerCase();
      final receivedIn = (to == 'manager' || to == 'brighten' || to == 'owner') ? to : 'station';
      // Paid only once the desk uploaded the signed tips payroll sheet for it.
      final sheet = _tipSheets.where((t) => t.bookingIds.contains(b.id)).firstOrNull;
      for (final id in ids) {
        lines.add(TipPayoutLine(
          bookingId: b.id,
          plate: b.licensePlate,
          at: at,
          washerId: id,
          washerName: names[id] ?? id,
          amount: tip / ids.length,
          desk: payingDesk,
          receivedIn: receivedIn,
          paid: b.tipPaidWasherIds?.contains(id) ?? false,
          sheetId: sheet?.id,
        ));
      }
    }
    lines.sort((a, b) => b.at.compareTo(a.at));
    return lines;
  }

  // --- Signed tips payroll sheets (photo loaded only when opened). ---
  List<TipPayoutSheet> _tipSheets = [];
  List<TipPayoutSheet> get tipSheets => List.unmodifiable(_tipSheets);
  bool _tipSheetsLoaded = false;

  /// Paid cars with a tip from the last 35 days (the phone keeps only today, yesterday and
  /// unpaid cars), so tips still to pay from earlier days stay on the tips payroll.
  Future<void> _loadTippedBookings() async {
    try {
      final list = await _repository.getPaidTippedBookings(DateTime.now().subtract(const Duration(days: 35)));
      if (list.isEmpty) return;
      for (final b in list) {
        _extraBookings[b.id] = b;
      }
      _keepExtraBookings();
      notifyListeners();
    } catch (e) {
      debugPrint('Tipped cars load failed: $e');
    }
  }

  Future<void> loadTipSheets({bool force = false}) async {
    if (_tipSheetsLoaded && !force) return;
    try {
      _tipSheets = await _repository.getTipPayoutSheets(DateTime.now().subtract(const Duration(days: 35)));
      _tipSheetsLoaded = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Tip sheets load failed: $e');
    }
  }

  Future<String?> tipSheetImage(String id) => _repository.getTipPayoutSheetImage(id);

  /// Unpaid digital tips of one desk (last 35 days), per washer: the tips payroll to pay.
  /// [onlyToday]: true = this station day only, false = earlier days only, null = all.
  Map<String, double> unpaidTipsByWasher(String desk, {bool? onlyToday}) {
    final out = <String, double>{};
    final since = DateTime.now().subtract(const Duration(days: 35));
    bool keep(DateTime t) {
      if (!t.isAfter(since)) return false;
      if (onlyToday == null) return true;
      return StationTime.isToday(t) == onlyToday;
    }
    for (final l in tipPayoutLines(inPeriod: keep, desk: desk)) {
      if (l.paid) continue;
      out[l.washerId] = (out[l.washerId] ?? 0) + l.amount;
    }
    return out;
  }

  /// The desk paid all its unpaid tips in cash and uploads the photo of the sheet the
  /// washers signed. Returns the saved sheet, or null when there was nothing to pay.
  Future<TipPayoutSheet?> markTipsPaidWithSheet({required String desk, required String sheetImage}) async {
    if (sheetImage.isEmpty) return null;
    final since = DateTime.now().subtract(const Duration(days: 35));
    final unpaid = tipPayoutLines(inPeriod: (t) => t.isAfter(since), desk: desk).where((l) => !l.paid).toList();
    if (unpaid.isEmpty) return null;
    final tips = <String, double>{};
    for (final l in unpaid) {
      tips[l.washerId] = (tips[l.washerId] ?? 0) + l.amount;
    }
    final now = DateTime.now();
    final by = activeStaffFullName ?? (desk == 'manager' ? 'Operational Manager' : 'Cashier');
    final sheet = TipPayoutSheet(
      id: 'TIPS-$desk-${now.microsecondsSinceEpoch}',
      shiftDate: now,
      desk: desk,
      washerTips: tips,
      bookingIds: unpaid.map((l) => l.bookingId).toSet().toList(),
      total: tips.values.fold<double>(0, (a, b) => a + b),
      sheetImage: sheetImage,
      paidBy: by,
      paidAt: now,
    );
    await _repository.insertTipPayoutSheet(sheet);
    _tipSheets = [TipPayoutSheet(
      id: sheet.id, shiftDate: sheet.shiftDate, desk: sheet.desk, washerTips: sheet.washerTips,
      bookingIds: sheet.bookingIds, total: sheet.total, paidBy: sheet.paidBy, paidAt: sheet.paidAt,
    ), ..._tipSheets];
    // Mark each car's tip as paid for its washers.
    final byBooking = <String, Set<String>>{};
    for (final l in unpaid) {
      byBooking.putIfAbsent(l.bookingId, () => <String>{}).add(l.washerId);
    }
    for (final e in byBooking.entries) {
      final i = _bookings.indexWhere((b) => b.id == e.key);
      if (i == -1) continue;
      _bookings[i] = _bookings[i].copyWith(tipPaidWasherIds: {...?_bookings[i].tipPaidWasherIds, ...e.value}.toList());
      try {
        await _repository.saveBookingTeam(_bookings[i]);
      } catch (err) {
        debugPrint('Tip paid save error: $err');
      }
    }
    logStaffAction(
      staffName: by,
      role: currentRole,
      category: StaffActionCategory.paymentProcessing,
      title: 'Tips paid to washers (signed sheet) • ${sheet.total.toStringAsFixed(0)} ETB',
      stepTrail: [for (final t in tips.entries) '${washerNamesFor([t.key])}: ${t.value.toStringAsFixed(0)} ETB'],
      relatedEntityId: sheet.id,
    );
    notifyListeners();
    return sheet;
  }

  /// The desk has paid a washer their part of a digital tip in cash.
  Future<void> markTipPaid(String bookingId, String washerId) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    if (i == -1) return;
    final done = {...?_bookings[i].tipPaidWasherIds, washerId}.toList();
    _bookings[i] = _bookings[i].copyWith(tipPaidWasherIds: done);
    notifyListeners();
    logStaffAction(
      staffName: activeStaffFullName ?? (currentRole == UserRole.manager ? 'Operational Manager' : 'Cashier'),
      role: currentRole,
      category: StaffActionCategory.paymentProcessing,
      title: 'Tip paid in cash • ${_bookings[i].licensePlate}',
      stepTrail: ['Washer: ${washerNamesFor([washerId])}', 'Booking ID: $bookingId'],
      relatedEntityId: bookingId,
    );
    try {
      await _repository.saveBookingTeam(_bookings[i]);
    } catch (e) {
      debugPrint('Tip paid save error: $e');
    }
  }

  // --- Which desk owns a car (collects its payment): the one that registered it, or
  // the one it was transferred to. Both desks see every car. ---
  String? get _myDesk => _currentRole == UserRole.manager
      ? managerDesk
      : (_currentRole == UserRole.cashier ? cashierDesk : null);
  String? get myDesk => _myDesk;

  /// 'cashier', 'manager', or null (any desk, e.g. an online booking).
  String? ownerDeskOf(WashBooking b) => b.isHandedOverToManager ? managerDesk : b.ownerDesk;

  /// The signed-in desk may collect this car's payment (Admin always may).
  bool canCollectPayment(WashBooking b) {
    final mine = _myDesk;
    if (mine == null) return true;
    final owner = ownerDeskOf(b);
    return owner == null || owner == mine;
  }

  /// Unpaid, not cancelled cars this desk owns (to transfer when leaving).
  List<WashBooking> unpaidCarsOfDesk(String desk) => _bookings
      .where((b) => !b.payment.isPaid && b.status != WashStatus.cancelled && ownerDeskOf(b) == desk)
      .toList();

  /// Moves an unpaid car to the other desk: it then collects (and is credited with) it.
  Future<void> transferBookingToDesk(String bookingId, String toDesk) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    if (i == -1 || _bookings[i].payment.isPaid) return;
    if (toDesk != cashierDesk && toDesk != managerDesk) return;
    final b = _bookings[i];
    _bookings[i] = b.copyWith(
      ownerDesk: toDesk,
      // Back to the Cashier: no longer "handed over to the Manager".
      isHandedOverToManager: toDesk == managerDesk ? b.isHandedOverToManager : false,
    );
    notifyListeners();
    logStaffAction(
      staffName: activeStaffFullName ?? (currentRole == UserRole.manager ? 'Operational Manager' : 'Cashier'),
      role: currentRole,
      category: StaffActionCategory.shiftHandover,
      title: 'Car transferred to the ${toDesk == managerDesk ? 'Manager' : 'Cashier'} • ${b.licensePlate}',
      stepTrail: ['From: ${ownerDeskOf(b) ?? 'any desk'}', 'To: $toDesk', 'Booking ID: $bookingId'],
      relatedEntityId: bookingId,
    );
    try {
      await _repository.saveBookingTeam(_bookings[i]);
    } catch (e) {
      debugPrint('Car transfer save error: $e');
    }
  }

  /// Leaving: every unpaid car of my desk goes to the other desk. Returns how many.
  Future<int> transferMyUnpaidCarsToOtherDesk() async {
    final mine = _myDesk;
    if (mine == null) return 0;
    final other = mine == cashierDesk ? managerDesk : cashierDesk;
    final cars = unpaidCarsOfDesk(mine);
    for (final b in cars) {
      await transferBookingToDesk(b.id, other);
    }
    return cars.length;
  }

  /// Changes the washers assigned to a car (before payment); they share its price.
  Future<void> updateAssignedWashers(String bookingId, List<String> washerIds) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    if (i == -1 || _bookings[i].payment.isPaid || washerIds.isEmpty) return;
    final chosen = availableWashers.where((w) => washerIds.contains(w.id)).toList();
    if (chosen.isEmpty) return;
    _bookings[i] = _bookings[i].copyWith(
      assignedWasherId: chosen.first.id,
      assignedWasherName: chosen.map((w) => w.name).join(', '),
      assignedWasherIds: chosen.map((w) => w.id).toList(),
    );
    notifyListeners();
    try {
      await _repository.saveBookingTeam(_bookings[i]);
    } catch (e) {
      debugPrint('Washers save error: $e');
    }
  }

  /// Washers ticked for a car's tip at payment (shared equally). Saved with the booking.
  Future<void> setTipRecipients(String bookingId, List<String> washerIds) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    if (i == -1) return;
    _bookings[i] = _bookings[i].copyWith(tipWasherIds: List.of(washerIds));
    notifyListeners();
    try {
      await _repository.saveBookingTeam(_bookings[i]);
    } catch (e) {
      debugPrint('Tip washers save error: $e');
    }
  }

  /// True from the first day of the new pay rules (car shares, no washer attendance).
  bool get payRulesV2Active => !DateTime.now().isBefore(FinancialTotalsService.payRulesV2From);

  /// New pay rules: a car can only be paid once at least one washer is assigned to it.
  bool needsWasherBeforePayment(WashBooking b) =>
      b.assignedWasherIdList.isEmpty && !DateTime.now().isBefore(FinancialTotalsService.payRulesV2From);

  /// Washers who share one car's commission: the crew recorded at Start Wash (or at
  /// payment when no Start Wash was pressed), else the washers present now.
  List<String> washCrewOf(WashBooking b) {
    // New pay rules: only the washers the desk ticked for this car.
    if (FinancialTotalsService.usesPayRulesV2(b)) return b.assignedWasherIdList;
    final crew = b.crewWasherIds;
    if (crew != null && crew.isNotEmpty) return crew;
    return presentWashersToday.map((w) => w.id).toList();
  }

  /// Dividends for a set of paid cars / carpets. Per car: its commission is shared by
  /// its crew by seniority %; its tip goes to its assigned washers, shared equally (no
  /// assigned washer: the tip is shared by the crew like commission).
  /// percentageShare = the washer's part of the commission (tips not included).
  Map<String, WasherDividend> teamDividendsFor(List<WashBooking> bookings) {
    final washers = availableWashers;
    final byId = {for (final w in washers) w.id: w};
    double rateOf(StaffMember w) => w.commissionRate > 0 ? w.commissionRate : 1.0 / (washers.isEmpty ? 1 : washers.length);
    final commission = <String, double>{};
    final tips = <String, double>{};
    final shares = <String, double>{};
    double totalCommission = 0.0;

    for (final b in bookings) {
      if (!b.payment.isPaid || b.status == WashStatus.cancelled) continue;
      if (b.payment.isRefunded) continue; // refunded by the Admin: no share, no commission
      if (FinancialTotalsService.usesPayRulesV2(b)) {
        // New rules: the price is shared by the assigned washers (commission estimate =
        // share × own rate); the tip goes to the washers ticked for it, shared equally.
        for (final e in FinancialTotalsService.shareByWasherV2(b).entries) {
          if (!byId.containsKey(e.key)) continue;
          shares[e.key] = (shares[e.key] ?? 0.0) + e.value;
          final c = e.value * washerOwnRate(e.key);
          commission[e.key] = (commission[e.key] ?? 0.0) + c;
          totalCommission += c;
        }
        final tipV2 = b.payment.tipAmount;
        final tipTo = b.tipRecipientIds;
        if (tipV2 > 0 && tipTo.isNotEmpty) {
          for (final id in tipTo.where(byId.containsKey)) {
            tips[id] = (tips[id] ?? 0.0) + tipV2 / tipTo.length;
          }
        }
        continue;
      }
      var share = bookingCommissionETB(b);
      totalCommission += share;
      final tip = b.payment.tipAmount;
      final assigned = b.assignedWasherIdList.where(byId.containsKey).toList();
      if (tip > 0) {
        if (assigned.isNotEmpty) {
          for (final id in assigned) {
            tips[id] = (tips[id] ?? 0.0) + tip / assigned.length;
          }
        } else {
          share += tip;
        }
      }
      final crew = washCrewOf(b).where(byId.containsKey).toList();
      if (crew.isEmpty) continue;
      final weight = crew.fold<double>(0.0, (sum, id) => sum + rateOf(byId[id]!));
      if (weight <= 0) continue;
      for (final id in crew) {
        commission[id] = (commission[id] ?? 0.0) + share * rateOf(byId[id]!) / weight;
      }
    }

    final result = <String, WasherDividend>{};
    for (final w in washers) {
      final c = commission[w.id] ?? 0.0;
      final t = tips[w.id] ?? 0.0;
      final basePct = rateOf(w) * 100.0;
      result[w.id] = WasherDividend(
        washerId: w.id,
        washerName: w.name,
        skillLevel: w.skillSeniorityLevel,
        isPresent: isWasherPresentToday(w.id) || c > 0 || t > 0,
        percentageShare: totalCommission > 0 ? (c / totalCommission) * 100.0 : 0.0,
        earnedETB: c + t,
        tipETB: t,
        shareETB: shares[w.id] ?? 0.0,
        customTierName: '${basePct.toStringAsFixed(1)}% Base',
      );
    }
    return result;
  }

  // --- Missed cars: washed and paid, but never registered at the desk ---
  final List<MissedCarRequest> _missedCars = [];
  List<MissedCarRequest> get missedCarRequests => List.unmodifiable(_missedCars);
  List<MissedCarRequest> get pendingMissedCars => _missedCars.where((r) => r.isPending).toList();

  Future<void> _refreshMissedCars() async {
    if (_currentRole == UserRole.customer && _repository.currentStaffSession == null && !_isTestEnvironment()) return;
    try {
      final list = await _repository.getMissedCarRequests();
      _missedCars
        ..clear()
        ..addAll(list);
    } catch (e) {
      debugPrint('Missed cars refresh error: $e');
    }
  }

  String get _myStaffRoleKey => _currentRole == UserRole.manager
      ? 'manager'
      : (_currentRole == UserRole.admin ? 'admin' : 'cashier');

  /// Reports a car that was washed and paid but never registered, for any past
  /// date. Desks: waits for Admin approval. Admin: approved at once (after CCTV).
  /// Throws StateError('missedCarFutureTime') for a time in the future.
  Future<MissedCarRequest> reportMissedCar({
    required String plate,
    required bool isCarpet,
    required WashPackage package,
    required CarType carType,
    required double price,
    double tip = 0.0,
    required DateTime washedAt,
    required PaymentMethod method,
    required String receivedBy,
    String? transactionRef,
    String? paidToPhone,
    required List<String> washerIds,
    required String reason,
    ServiceType serviceType = ServiceType.walkInStation,
    List<String>? selectedServices,
    String? carpetType,
    double? carpetAreaSqMeters,
    String? carpetDimensions,
  }) async {
    final isAdmin = _currentRole == UserRole.admin;
    if (washedAt.isAfter(DateTime.now().add(const Duration(minutes: 5)))) {
      throw StateError('missedCarFutureTime');
    }
    final by = _activeStaffFullName ?? _currentRole.name;
    final request = MissedCarRequest(
      id: 'mc-${DateTime.now().microsecondsSinceEpoch}',
      createdAt: DateTime.now(),
      requestedBy: by,
      requestedRole: _myStaffRoleKey,
      status: MissedCarRequest.pending,
      plate: plate.trim().toUpperCase(),
      isCarpet: isCarpet,
      packageId: package.id,
      packageName: package.name,
      carType: carType.name,
      price: price,
      tip: tip,
      washedAt: washedAt,
      paymentMethod: method.name,
      receivedBy: receivedBy,
      transactionRef: (transactionRef == null || transactionRef.trim().isEmpty) ? null : transactionRef.trim(),
      paidToPhone: method == PaymentMethod.cash ? null : paidToPhone,
      washerIds: washerIds,
      reason: reason.trim(),
      serviceType: serviceType.name,
      selectedServices: isCarpet ? null : selectedServices,
      carpetType: isCarpet ? carpetType : null,
      carpetAreaSqMeters: isCarpet ? carpetAreaSqMeters : null,
      carpetDimensions: isCarpet ? carpetDimensions : null,
    );
    _missedCars.insert(0, request);
    notifyListeners();
    await _repository.addMissedCarRequest(request);
    logStaffAction(
      staffName: by,
      role: _currentRole,
      category: StaffActionCategory.adminCorrection,
      title: 'Missed car or carpet service reported',
      stepTrail: ['Plate: ${request.plate}', 'Price: ${request.price} ETB', 'Reason: ${request.reason}'],
      relatedEntityId: request.id,
      metadata: {'missedCarId': request.id, 'plate': request.plate},
    );
    if (isAdmin) {
      return approveMissedCar(request.id, note: 'Recorded by Admin');
    }
    return request;
  }

  /// Admin approves a missed car: it becomes a normal paid booking dated on the day
  /// it was washed. If washed on an earlier day, its washer commission is added to
  /// the collecting desk's payout today.
  Future<MissedCarRequest> approveMissedCar(String requestId, {String? note}) async {
    final i = _missedCars.indexWhere((r) => r.id == requestId);
    if (i == -1) throw StateError('missedCarNotFound');
    final r = _missedCars[i];
    if (!r.isPending) return r;
    if (_deferToSuperAdmin('missedCarApprove', '${tr('apprMissedApprove')}: ${r.plate}', {'id': requestId, 'note': note})) return r;
    final adminName = _activeStaffFullName ?? 'Admin';
    final package = _packages.firstWhere((p) => p.id == r.packageId, orElse: () => _packages.first);
    final carType = CarType.values.firstWhere((c) => c.name == r.carType, orElse: () => CarType.automobile);
    final method = PaymentMethod.values.firstWhere((m) => m.name == r.paymentMethod, orElse: () => PaymentMethod.cash);
    final washers = availableWashers.where((w) => r.washerIds.contains(w.id)).toList();
    final serviceType = ServiceType.values.firstWhere((s) => s.name == r.serviceType, orElse: () => ServiceType.walkInStation);
    final washedToday = StationTime.isSameDay(r.washedAt, DateTime.now());
    final lateNote = 'Late entry: reported by ${r.requestedBy} (${r.requestedRole}), approved by $adminName'
        '${r.reason.isEmpty ? '' : ' — ${r.reason}'}';

    final draft = WashBooking(
      id: r.isCarpet ? 'CPT-${(100 + _bookings.length + 1)}' : 'BSH-${(100 + _bookings.length + 1)}',
      customerName: r.isCarpet ? 'Carpet Client (${r.plate})' : 'Walk-In (${r.plate})',
      customerPhone: '',
      serviceType: serviceType,
      carType: carType,
      licensePlate: r.plate,
      package: package,
      status: WashStatus.completed,
      assignedWasherId: washers.isEmpty ? null : washers.first.id,
      assignedWasherName: washers.isEmpty ? null : washers.map((w) => w.name).join(', '),
      assignedWasherIds: washers.isEmpty ? null : washers.map((w) => w.id).toList(),
      crewWasherIds: washers.map((w) => w.id).toList(),
      washStartedAt: r.washedAt,
      completedAt: r.washedAt,
      lateCommissionDay: washedToday ? null : CommissionDisbursement.dateKey(StationTime.now()),
      lateNote: lateNote,
      payment: PaymentInfo(isPaid: false, method: method, amount: r.price),
      createdAt: r.washedAt,
      isCarpet: r.isCarpet,
      carpetType: r.carpetType,
      carpetAreaSqMeters: r.carpetAreaSqMeters,
      carpetDimensions: r.carpetDimensions,
      selectedServices: r.selectedServices,
      customTotalPrice: r.price,
    );
    final created = await _repository.createBooking(draft);
    final paid = await _repository.processPayment(
      bookingId: created.id,
      method: method,
      amount: r.price,
      tipAmount: r.tip,
      transactionRef: r.transactionRef,
      paidToPhone: r.paidToPhone,
      collectedByRole: r.collectingRole,
      collectedByName: r.requestedBy,
      paidAt: r.washedAt,
    );
    // Keep the crew / late-entry details on the server copy too.
    await _repository.saveBookingTeam(paid.copyWith(
      assignedWasherId: draft.assignedWasherId,
      assignedWasherName: draft.assignedWasherName,
      assignedWasherIds: draft.assignedWasherIds,
      crewWasherIds: draft.crewWasherIds,
      washStartedAt: draft.washStartedAt,
      lateCommissionDay: draft.lateCommissionDay,
      lateNote: draft.lateNote,
    ));

    final decided = r.decide(status: MissedCarRequest.approved, by: adminName, note: note, bookingId: created.id);
    _missedCars[i] = decided;
    await _repository.updateMissedCarRequest(decided);
    logStaffAction(
      staffName: adminName,
      role: UserRole.admin,
      category: StaffActionCategory.adminCorrection,
      title: 'Missed car or carpet service approved',
      stepTrail: ['Plate: ${r.plate}', 'Price: ${r.price} ETB', 'Washed: ${r.washedAt.toIso8601String()}'],
      relatedEntityId: created.id,
      metadata: {'missedCarId': r.id, 'bookingId': created.id},
    );
    await _refreshBookingsAndBays();
    // Its commission is recorded for the desk that took the money.
    autoRecordDeskCommission(_deskForRole(r.collectingRole), by: r.requestedBy);
    return decided;
  }

  /// Admin rejects a missed car report (nothing is counted).
  Future<void> rejectMissedCar(String requestId, {String? note}) async {
    if (_deferToSuperAdmin('missedCarReject', '${tr('apprMissedReject')}: $requestId', {'id': requestId, 'note': note})) return;
    final i = _missedCars.indexWhere((r) => r.id == requestId);
    if (i == -1 || !_missedCars[i].isPending) return;
    final decided = _missedCars[i].decide(
      status: MissedCarRequest.rejected,
      by: _activeStaffFullName ?? 'Admin',
      note: note,
    );
    _missedCars[i] = decided;
    notifyListeners();
    await _repository.updateMissedCarRequest(decided);
  }

  /// Today's cars and carpets (wash started or paid today), newest first: the crew log
  /// showing which washers shared each car.
  List<WashBooking> get todayCrewLog {
    final now = DateTime.now();
    final list = _bookings
        .where((b) =>
            b.status != WashStatus.cancelled &&
            ((b.washStartedAt != null && StationTime.isSameDay(b.washStartedAt!, now)) || _isBookingPaidOnDate(b, now)))
        .toList();
    list.sort((a, b) => (b.washStartedAt ?? b.createdAt).compareTo(a.washStartedAt ?? a.createdAt));
    return list;
  }

  /// Washer names for ids (unknown ids are skipped).
  String washerNamesFor(List<String> ids) {
    final names = <String>[];
    for (final id in ids) {
      final w = _staff.where((s) => s.id == id).firstOrNull;
      if (w != null) names.add(w.name);
    }
    return names.join(', ');
  }

  /// Washer dividends for the signed-in desk.
  Map<String, WasherDividend> get washerDividendsThisShift => washerDividendsForShift(currentCommissionDesk);

  CommissionDisbursement? _disbursementFor(String desk) {
    final key = CommissionDisbursement.dateKey(StationTime.now());
    if (_todayDisbursementsKey != key) {
      _todayDisbursements.clear();
      _todayDisbursementsKey = key;
    }
    return _todayDisbursements[desk];
  }

  /// Loads today's payout records (saved by any device). Local records not yet on
  /// the server (e.g. made offline) are kept.
  Future<void> _refreshTodayDisbursements() async {
    // Signed-out customers cannot read payouts; skip the request instead of a refused call.
    if (_currentRole == UserRole.customer && _repository.currentStaffSession == null && !_isTestEnvironment()) return;
    try {
      final today = StationTime.now();
      final list = await _repository.getCommissionDisbursements(today);
      _disbursementFor(cashierDesk); // drops yesterday's records
      for (final d in list) {
        if (d.desk == cashierDesk || d.desk == managerDesk) _todayDisbursements[d.desk] = d;
      }
    } catch (e) {
      debugPrint('Commission payouts refresh error: $e');
    }
  }

  /// True when this desk's commission was disbursed and nothing new was collected since.
  bool get isDailyCommissionDisbursedToday {
    final rec = _disbursementFor(currentCommissionDesk);
    if (rec == null) return false;
    return shiftCommissionPoolTodayETB <= rec.poolAmount + 0.01;
  }

  /// This desk's commission not yet disbursed.
  double get undisbursedCommissionPoolTodayETB {
    final paid = _disbursementFor(currentCommissionDesk)?.poolAmount ?? 0.0;
    final extra = shiftCommissionPoolTodayETB - paid;
    return extra > 0.01 ? extra : 0.0;
  }

  /// Strict shift-closing prerequisite: each desk disburses the commission on its
  /// own collections before closing or handing over.
  bool get requiresDailyCommissionDisbursementBeforeClosing =>
      undisbursedCommissionPoolTodayETB > 0.01;

  /// Commission is recorded automatically: each time Paid is pressed (and once more at
  /// shift closing, for any later change) the desk's commission so far is recorded as owed
  /// to the washers who shared each car. The Accountant / Admin still pay it on payroll.
  void autoRecordDeskCommission(String desk, {String? by}) {
    final recorded = _disbursementFor(desk)?.poolAmount ?? 0.0;
    if ((shiftCommissionPoolETB(desk) - recorded).abs() <= 0.01) return;
    markDailyCommissionDisbursed(disbursedBy: by, desk: desk);
  }

  static String _deskForRole(String? role) {
    final r = (role ?? '').toLowerCase();
    return (r == 'operationalmanager' || r == 'manager') ? managerDesk : cashierDesk;
  }

  void markDailyCommissionDisbursed({String? disbursedBy, String? desk}) {
    desk ??= currentCommissionDesk;
    final now = DateTime.now();
    final dividends = washerDividendsForShift(desk);
    final previous = _disbursementFor(desk);
    final shares = <String, double>{};
    final tipShares = <String, double>{};
    // New pay rules: commission is recorded for the monthly payroll; tips are paid in cash now.
    final newRules = !StationTime.now().isBefore(FinancialTotalsService.payRulesV2From);

    for (final w in availableWashers) {
      final div = dividends[w.id];
      // Present in the shift(s) this desk's money was collected in, not only the current one.
      final isPres = div?.isPresent ?? isWasherPresentToday(w.id);
      final shiftEarned = (isPres && div != null) ? div.earnedETB : 0.0;
      if (newRules) {
        // New rules: the washer's share of the cars (the payroll turns it into commission).
        shares[w.id] = div?.shareETB ?? 0.0;
        if ((div?.tipETB ?? 0.0) > 0) tipShares[w.id] = div!.tipETB;
      } else {
        shares[w.id] = shiftEarned;
      }
      // Only the part of this desk's payout not recorded before; the other desk's amounts are kept.
      // New rules: the record keeps the washer's share, so turn it back into commission
      // (share x own rate) before comparing (earlier the share was compared with the
      // commission, the difference went below 0 and nothing more was added).
      final prevRecorded = previous?.washerShares[w.id] ?? 0.0;
      final prevEarned = newRules ? prevRecorded * washerOwnRate(w.id) : prevRecorded;
      final delta = shiftEarned - prevEarned;
      final existing = getWasherAttendanceForDate(w.id, now);
      recordWasherDailyAttendance(
        washerId: w.id,
        washerName: w.name,
        date: now,
        isPresent: isPres || (existing?.isPresent ?? false),
        carsWashedCount: isPres ? _paidBookingsToday.length : (existing?.carsWashedCount ?? 0),
        commissionEarnedETB: (existing?.commissionEarnedETB ?? 0.0) + (delta > 0 ? delta : 0.0),
      );
    }

    final record = CommissionDisbursement(
      id: CommissionDisbursement.idFor(StationTime.now(), desk),
      shiftDate: StationTime.now(),
      desk: desk,
      poolAmount: shiftCommissionPoolETB(desk),
      washerShares: shares,
      washerTips: tipShares,
      disbursedBy: disbursedBy ?? _activeStaffFullName ?? (desk == managerDesk ? 'Operational Manager' : 'Cashier'),
      disbursedByRole: desk == managerDesk ? 'manager' : 'cashier',
      disbursedAt: now,
    );
    _todayDisbursements[desk] = record;
    _repository.saveCommissionDisbursement(record).catchError((Object e) {
      debugPrint('Commission payout save error: $e');
    });
    notifyListeners();
  }

  /// Takes a deleted car out of the payout record of the day it was paid (that desk).
  Future<void> _removeFromDayPayout(WashBooking b, DateTime day, String desk, {bool keepTips = false}) async {
    try {
      final records = await _repository.getCommissionDisbursements(day);
      final rec = records.where((r) => r.desk == desk).firstOrNull;
      if (rec == null) return;
      final newRules = FinancialTotalsService.usesPayRulesV2(b);
      final minus = newRules ? FinancialTotalsService.shareByWasherV2(b) : <String, double>{};
      final shares = Map<String, double>.from(rec.washerShares);
      if (newRules) {
        minus.forEach((id, v) {
          final left = (shares[id] ?? 0.0) - v;
          shares[id] = left > 0.005 ? left : 0.0;
        });
      }
      final tips = Map<String, double>.from(rec.washerTips);
      final tipTo = (b.payment.tipAmount > 0 && !keepTips) ? b.tipRecipientIds : const <String>[];
      for (final id in tipTo) {
        final left = (tips[id] ?? 0.0) - b.payment.tipAmount / tipTo.length;
        tips[id] = left > 0.005 ? left : 0.0;
      }
      final pool = rec.poolAmount - bookingCommissionETB(b) - (keepTips ? 0.0 : b.payment.tipAmount);
      await _repository.saveCommissionDisbursement(CommissionDisbursement(
        id: rec.id,
        shiftDate: rec.shiftDate,
        desk: rec.desk,
        poolAmount: pool > 0 ? pool : 0.0,
        washerShares: shares,
        washerTips: tips,
        disbursedBy: rec.disbursedBy,
        disbursedByRole: rec.disbursedByRole,
        disbursedAt: rec.disbursedAt,
      ));
    } catch (e) {
      debugPrint('Day payout correction failed: $e');
    }
  }

  WasherDailyAttendance? getWasherAttendanceForDate(String washerId, DateTime date) {
    for (final a in _washerAttendances) {
      if (a.washerId == washerId &&
          a.date.year == date.year &&
          a.date.month == date.month &&
          a.date.day == date.day) {
        return a;
      }
    }
    return null;
  }

  double getDailyCommissionTotalForDate(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return teamCommissionPoolTodayETB;
    }
    return _washerAttendances
        .where((a) =>
            a.date.year == date.year &&
            a.date.month == date.month &&
            a.date.day == date.day)
        .fold(0.0, (sum, a) => sum + a.commissionEarnedETB);
  }

  bool isWasherPresentOnDate(String washerId, DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      // Worked today if present now OR shared any car today (e.g. left after car 5).
      return isWasherPresentToday(washerId) || (washerDividendsToday[washerId]?.earnedETB ?? 0.0) > 0;
    }
    final record = getWasherAttendanceForDate(washerId, date);
    if (record != null) return record.isPresent || record.commissionEarnedETB > 0;

    // Reconcile from stored DailyFinancialClosing dividends on that date across reloads.
    final dayClosings = _dailyFinancialClosings.where(
      (c) => c.closingDate.year == date.year && c.closingDate.month == date.month && c.closingDate.day == date.day,
    );
    final washer = _staff.where((s) => s.id == washerId).firstOrNull;
    if (washer != null) {
      for (final c in dayClosings) {
        if (c.washerDividends.isNotEmpty) {
          return (c.washerDividends[washer.name] ?? 0.0) > 0;
        }
      }
    }
    return true;
  }

  double getWasherCommissionForDate(String washerId, DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      // What the washer earned from today's cars, even if marked absent later.
      return washerDividendsToday[washerId]?.earnedETB ?? 0.0;
    }
    final record = getWasherAttendanceForDate(washerId, date);
    if (record != null) {
      return record.commissionEarnedETB;
    }
    final washer = _staff.where((s) => s.id == washerId).firstOrNull;
    if (washer == null) return 0.0;

    final dayClosings = _dailyFinancialClosings.where(
      (c) => c.closingDate.year == date.year && c.closingDate.month == date.month && c.closingDate.day == date.day,
    );
    for (final c in dayClosings) {
      if (c.washerDividends.containsKey(washer.name)) {
        return c.washerDividends[washer.name] ?? 0.0;
      }
    }

    // Fallback: compute from paid washes attributed to that date when closing dividends weren't stored.
    final paidOnDate = _bookings.where((b) => _isBookingPaidOnDate(b, date)).toList();
    if (paidOnDate.isEmpty) return 0.0;
    final poolOnDate = totalsForDay(day: date).commissionPool;
    final directTipOnDate = getDirectTipsForWasher(washerId, paidOnDate);
    if (availableWashers.isEmpty) return directTipOnDate;
    return (poolOnDate / availableWashers.length) + directTipOnDate;
  }

  // Petty Cash Expenses (Cashier emergency operational spends)
  final List<PettyCashExpense> _pettyCashExpenses = [];
  List<PettyCashExpense> get pettyCashExpenses => List.unmodifiable(_pettyCashExpenses);

  /// Loads petty cash from the server (last 35 days). Entries made on this device and
  /// not yet on the server (e.g. sent later when back online) are kept.
  Future<bool> _loadPettyCashExpenses() async {
    try {
      final loaded = await _repository.getPettyCashExpenses();
      final known = loaded.map((e) => e.id).toSet();
      final localOnly = _pettyCashExpenses.where((e) => !known.contains(e.id)).toList();
      _pettyCashExpenses
        ..clear()
        ..addAll([...localOnly, ...loaded])
        ..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
      return true;
    } catch (e) {
      debugPrint('Failed to load petty cash expenses: $e');
      return false;
    }
  }

  /// All petty cash paid out today (day cashier + night manager).
  double get todayPettyCashExpensesETB => todayTotals.pettyCash;
  double get cashierTodayPettyCashETB => cashierTodayTotals.pettyCash;
  double get managerTodayPettyCashETB => managerTodayTotals.pettyCash;

  Future<void> recordPettyCashExpense({
    required double amount,
    required String category,
    required String reason,
    String? receiptScreenshot,
    String? voucherScreenshot,
    required String cashierName,
    String? deskRole,
  }) async {
    final screenshot = voucherScreenshot ?? receiptScreenshot;
    final expense = PettyCashExpense(
      // Full timestamp: the id is the table's key, so it must not repeat.
      id: _uid('PCE'),
      amount: amount,
      category: category,
      reason: reason,
      receiptScreenshot: screenshot,
      loggedByCashier: cashierName,
      loggedAt: DateTime.now(),
      loggedByRole: deskRole ?? (_currentRole == UserRole.manager ? 'manager' : 'cashier'),
    );
    _pettyCashExpenses.insert(0, expense);
    notifyListeners();
    // Saved on the server at once (queued when offline), so every desk, the Admin and
    // the Accountant see it, and it stays after the page is refreshed.
    try {
      await _repository.addPettyCashExpense(expense);
    } catch (e) {
      debugPrint('Failed to save petty cash expense: $e');
    }
  }

  // Washer Daily Attendance Records
  final List<WasherDailyAttendance> _washerAttendances = [];
  List<WasherDailyAttendance> get washerAttendances => List.unmodifiable(_washerAttendances);

  Future<void> recordWasherDailyAttendance({
    required String washerId,
    required String washerName,
    required DateTime date,
    required bool isPresent,
    bool isExcused = false,
    int carsWashedCount = 0,
    double commissionEarnedETB = 0.0,
    String? notes,
  }) async {
    final existingIdx = _washerAttendances.indexWhere((a) =>
        a.washerId == washerId &&
        a.date.year == date.year &&
        a.date.month == date.month &&
        a.date.day == date.day);

    final record = WasherDailyAttendance(
      id: 'ATT-$washerId-${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}',
      washerId: washerId,
      washerName: washerName,
      date: date,
      isPresent: isPresent,
      isExcused: isExcused,
      carsWashedCount: carsWashedCount,
      commissionEarnedETB: commissionEarnedETB,
      notes: notes,
    );

    if (existingIdx != -1) {
      _washerAttendances[existingIdx] = record;
    } else {
      _washerAttendances.add(record);
    }
    notifyListeners();
  }

  static List<BankDepositRecord> _getInitialBankDeposits() {
    return [];
  }

  static List<DailyFinancialClosing> _getInitialDailyClosings() {
    return [];
  }

  /// Calculates breakdown of money received by each PaymentMethod
  Map<PaymentMethod, double> getRevenueByPaymentMethod({DateTime? start, DateTime? end}) {
    final result = <PaymentMethod, double>{
      for (final m in PaymentMethod.values) m: 0.0,
    };
    for (final b in _bookings) {
      if (!b.payment.isPaid) continue;
      final paidDate = _bookingRevenueDate(b);
      if (start != null && paidDate.isBefore(start)) continue;
      if (end != null && paidDate.isAfter(end)) continue;
      result[b.payment.method] = (result[b.payment.method] ?? 0.0) + FinancialTotalsService.bookingAmount(b) + b.payment.tipAmount;
    }
    for (final s in _showerRecords) {
      if (start != null && s.recordedAt.isBefore(start)) continue;
      if (end != null && s.recordedAt.isAfter(end)) continue;
      result[s.paymentMethod] = (result[s.paymentMethod] ?? 0.0) + s.totalAmount;
    }
    for (final r in _retailSales) {
      if (start != null && r.recordedAt.isBefore(start)) continue;
      if (end != null && r.recordedAt.isAfter(end)) continue;
      result[r.paymentMethod] = (result[r.paymentMethod] ?? 0.0) + r.totalAmount;
    }
    return result;
  }

  /// Calculates count of transactions per PaymentMethod
  Map<PaymentMethod, int> getTransactionCountByPaymentMethod({DateTime? start, DateTime? end}) {
    final result = <PaymentMethod, int>{
      for (final m in PaymentMethod.values) m: 0,
    };
    for (final b in _bookings) {
      if (!b.payment.isPaid) continue;
      final paidDate = _bookingRevenueDate(b);
      if (start != null && paidDate.isBefore(start)) continue;
      if (end != null && paidDate.isAfter(end)) continue;
      result[b.payment.method] = (result[b.payment.method] ?? 0) + 1;
    }
    for (final s in _showerRecords) {
      if (start != null && s.recordedAt.isBefore(start)) continue;
      if (end != null && s.recordedAt.isAfter(end)) continue;
      result[s.paymentMethod] = (result[s.paymentMethod] ?? 0) + 1;
    }
    for (final r in _retailSales) {
      if (start != null && r.recordedAt.isBefore(start)) continue;
      if (end != null && r.recordedAt.isAfter(end)) continue;
      result[r.paymentMethod] = (result[r.paymentMethod] ?? 0) + 1;
    }
    return result;
  }

  /// Total cash deposited into owner bank accounts today
  double get totalCashDepositedTodayETB => todayTotals.bankDeposits;
  double get cashierTodayDepositsETB => cashierTodayTotals.bankDeposits;
  double get managerTodayDepositsETB => managerTodayTotals.bankDeposits;

  /// Total cash currently sitting in the cashier drawer awaiting bank deposit
  double get undepositedCashTodayETB {
    final diff = totalCashRevenueETB - totalCashDepositedTodayETB - todayPettyCashExpensesETB;
    return diff < 0 ? 0.0 : diff;
  }

  /// Checks if a given date has an approved daily closing report
  bool isDateClosed(DateTime date, {String? shiftType}) {
    final dayClosing = latestDayClosing;
    return _dailyFinancialClosings.any((c) {
      final matchesDate = c.closingDate.year == date.year &&
          c.closingDate.month == date.month &&
          c.closingDate.day == date.day &&
          c.isConfirmed &&
          (shiftType == null || c.shiftType == shiftType);
      if (!matchesDate) return false;
      // If evaluating night closing for today, ensure it did not occur prior to the day closing
      if (shiftType == 'night' && dayClosing != null && c.closingDate.isBefore(dayClosing.closingDate)) {
        return false;
      }
      return true;
    });
  }

  bool get isTodayClosed => isDateClosed(DateTime.now());
  bool get isTodayDayShiftClosed => isDateClosed(DateTime.now(), shiftType: 'day');
  bool get isTodayNightShiftClosed => isDateClosed(managerShiftDay, shiftType: 'night');

  DailyFinancialClosing? get pendingCashierHandover {
    final now = DateTime.now();
    for (final c in _dailyFinancialClosings) {
      if (c.shiftType == 'day' &&
          c.handoverMethod == 'manager_otp' &&
          !c.isHandoverAccepted &&
          (c.handoverOtp ?? '').trim().isNotEmpty &&
          ((c.closingDate.year == now.year &&
                  c.closingDate.month == now.month &&
                  c.closingDate.day == now.day) ||
              now.difference(c.closingDate).inHours.abs() <= 48)) {
        return c;
      }
    }
    return null;
  }

  DailyFinancialClosing? get pendingCashierAdminHandover {
    final now = DateTime.now();
    for (final c in _dailyFinancialClosings) {
      if (c.shiftType == 'day' &&
          c.handoverMethod == 'admin_otp' &&
          !c.isHandoverAccepted &&
          (c.handoverOtp ?? '').trim().isNotEmpty &&
          ((c.closingDate.year == now.year &&
                  c.closingDate.month == now.month &&
                  c.closingDate.day == now.day) ||
              now.difference(c.closingDate).inHours.abs() <= 48)) {
        return c;
      }
    }
    return null;
  }

  DailyFinancialClosing? get pendingAdminNightHandover {
    final now = DateTime.now();
    for (final c in _dailyFinancialClosings) {
      if (c.shiftType == 'night' &&
          !c.isHandoverAccepted &&
          (c.handoverOtp ?? '').trim().isNotEmpty &&
          ((c.closingDate.year == now.year &&
                  c.closingDate.month == now.month &&
                  c.closingDate.day == now.day) ||
              now.difference(c.closingDate).inHours.abs() <= 48)) {
        return c;
      }
    }
    return null;
  }

  DailyFinancialClosing? get latestDayClosing {
    final now = DateTime.now();
    for (final c in _dailyFinancialClosings) {
      if (c.shiftType == 'day' &&
          c.closingDate.year == now.year &&
          c.closingDate.month == now.month &&
          c.closingDate.day == now.day) {
        return c;
      }
    }
    return null;
  }

  DailyFinancialClosing? get latestNightClosing {
    final now = DateTime.now();
    for (final c in _dailyFinancialClosings) {
      if (c.shiftType == 'night' &&
          c.closingDate.year == now.year &&
          c.closingDate.month == now.month &&
          c.closingDate.day == now.day) {
        return c;
      }
    }
    return null;
  }

  // --- Cash a desk kept after closing ("Keep with me") until it is settled. ---
  List<HeldCash> _heldCash = [];
  List<HeldCash> get heldCash => List.unmodifiable(_heldCash);
  List<HeldCash> get openHeldCash => _heldCash.where((h) => !h.settled).toList();
  List<HeldCash> openHeldCashFor(String deskRole) =>
      _heldCash.where((h) => !h.settled && h.heldByRole == deskRole).toList();

  Future<void> loadHeldCash() async {
    try {
      _heldCash = await _repository.getHeldCash(DateTime.now().subtract(const Duration(days: 35)));
      notifyListeners();
    } catch (e) {
      debugPrint('Held cash load failed: $e');
    }
  }

  Future<String?> heldCashProof(String id) => _repository.getHeldCashProof(id);

  /// Overdue at the end of the desk's next day's shift: its next closing after the
  /// holding day was made without settling it, or two station days have started since.
  bool isHeldCashOverdue(HeldCash h, {DateTime? now}) {
    if (h.settled) return false;
    final t = now ?? DateTime.now();
    final heldDay = StationTime.dayOf(h.heldSince);
    final nextClosed = _dailyFinancialClosings.any((c) {
      final r = c.closedByRole.toLowerCase();
      final sameDesk = (r == 'manager' || r == 'operationalmanager') == (h.heldByRole == 'manager');
      return sameDesk && c.closedAt.isAfter(h.heldSince) && StationTime.dayOf(c.closedAt).isAfter(heldDay);
    });
    return nextClosed || !StationTime.dayOf(t).isBefore(heldDay.add(const Duration(days: 2)));
  }

  /// The desk deposited the cash it kept into the owner's, the Manager's or Brighten's
  /// account, with the photo of the slip / transfer (required).
  Future<bool> settleHeldCashByDeposit(String id, {required String toAccount, required String reference, required String proofImage}) async {
    if (proofImage.isEmpty || !const ['owner', 'manager', 'brighten'].contains(toAccount)) return false;
    final h = _heldCash.where((x) => x.id == id && !x.settled).firstOrNull;
    if (h == null) return false;
    final by = activeStaffFullName ?? (currentRole == UserRole.manager ? 'Operational Manager' : 'Cashier');
    final done = h.settle(how: 'deposit', to: toAccount, ref: reference.trim(), proof: proofImage, by: by);
    await _repository.upsertHeldCash(done);
    _heldCash = [for (final x in _heldCash) x.id == id ? done : x];
    // The list keeps no photo (it is read when opened).
    logStaffAction(
      staffName: by,
      role: currentRole,
      category: StaffActionCategory.shiftHandover,
      title: 'Held cash deposited • ${h.amount.toStringAsFixed(0)} ETB → $toAccount',
      stepTrail: ['Held since: ${h.heldSince.toIso8601String()}', 'Account: $toAccount', 'Reference: $reference'],
      relatedEntityId: id,
    );
    notifyListeners();
    return true;
  }

  /// The float (emergency cash the Admin gave) each desk keeps in its drawer: the Cashier
  /// and the Manager. Payments made before any cash comes in come out of it; at closing
  /// it is refilled from the shift's cash up to this amount and only the rest is handed
  /// over. When the cash was not enough, the next shift starts with what was left.
  static const double defaultCashierFloatETB = 1000.0;
  static const double floatTargetETB = 1000.0;
  /// Closings from before the float was carried from shift to shift are not read (a
  /// full float is assumed): the Manager had none before.
  static DateTime floatCarryFrom = DateTime.utc(2026, 12, 22, 21); // 23 Dec 00:00 EAT

  /// The Cashier's float at the start of today (see [floatStartFor]).
  double get cashierFloatETB => floatStartFor('cashier');

  bool _isDeskClosing(DailyFinancialClosing c, String desk) =>
      c.closedByRole == desk || (desk == 'manager' && c.closedByRole == 'operationalManager');

  /// This shift's closing of the desk (same station day, as for the drawer money).
  DailyFinancialClosing? deskClosingToday(String desk) {
    final now = DateTime.now();
    final list = _dailyFinancialClosings
        .where((c) => _isDeskClosing(c, desk) && c.isConfirmed && StationTime.isSameDay(c.closingDate, now))
        .toList()
      ..sort((a, b) => b.closedAt.compareTo(a.closedAt));
    return list.firstOrNull;
  }

  /// The float the desk started today with: what it kept at its last closing before today
  /// (full when there is none yet, or it was before the float was carried over).
  double floatStartFor(String desk) {
    final todayStart = StationTime.startOfDayUtc(StationTime.dayOf(DateTime.now()));
    final earlier = _dailyFinancialClosings
        .where((c) =>
            _isDeskClosing(c, desk) &&
            c.isConfirmed &&
            c.closingDate.toUtc().isBefore(todayStart) &&
            !c.closedAt.toUtc().isBefore(floatCarryFrom))
        .toList()
      ..sort((a, b) => b.closedAt.compareTo(a.closedAt));
    final last = earlier.firstOrNull;
    if (last == null || last.countedCash == null) return floatTargetETB;
    return last.floatKept.clamp(0, floatTargetETB).toDouble();
  }

  /// The float in the desk's drawer now: after its closing, what it kept; before, the
  /// start float plus the shift's cash in and out (can be below 0 when payouts exceed it).
  double floatNowFor(String desk) {
    final today = deskClosingToday(desk);
    if (today != null) return today.floatKept;
    final moved = desk == 'manager' ? managerCustodyCashETB : cashierDrawerBalanceETB;
    return floatStartFor(desk) + moved;
  }

  /// The day is closed when the night closing was handed to the Super Admin and accepted.
  /// True when cash is still held by a desk (the day is closed, but money is pending).
  bool get hasOpenHeldCash => _heldCash.any((h) => !h.settled);

  bool get isTodayFullyClosed {
    final now = DateTime.now();
    return _dailyFinancialClosings.any((c) =>
        c.shiftType == 'night' &&
        c.isHandoverAccepted &&
        now.difference(c.closedAt).inHours < 30);
  }

  double get managerCarriedCashETB {
    final now = managerShiftDay;
    for (final c in _dailyFinancialClosings) {
      if (c.shiftType == 'day' &&
          c.handoverMethod == 'manager_otp' &&
          c.isHandoverAccepted &&
          c.closingDate.year == now.year &&
          c.closingDate.month == now.month &&
          c.closingDate.day == now.day) {
        return c.cashRemaining;
      }
    }
    return 0.0;
  }

  /// Cash collected after subtracting day-shift carried cash already counted inside undepositedCashTodayETB.
  double get nightShiftAdditionalCashETB {
    // If day shift is not closed yet, all cash collected belongs strictly to the day cashier drawer.
    if (!isTodayDayShiftClosed) return 0.0;

    final now = DateTime.now();
    for (final c in _dailyFinancialClosings) {
      if (c.shiftType == 'day' &&
          c.closingDate.year == now.year &&
          c.closingDate.month == now.month &&
          c.closingDate.day == now.day) {
        // If day shift handover is pending OTP acceptance, manager has not assumed custody yet.
        if (c.handoverMethod == 'manager_otp' && !c.isHandoverAccepted) {
          return 0.0;
        }
      }
    }

    final extra = undepositedCashTodayETB - managerCarriedCashETB;
    return extra > 0 ? extra : 0.0;
  }

  /// Role-specific physical cash in Cashier drawer. Drops to 0.00 once day shift is closed and handed over or deposited.
  double get cashierDrawerBalanceETB {
    final now = DateTime.now();
    for (final c in _dailyFinancialClosings) {
      if (c.shiftType == 'day' &&
          c.isConfirmed &&
          c.closingDate.year == now.year &&
          c.closingDate.month == now.month &&
          c.closingDate.day == now.day) {
        return 0.0;
      }
    }
    // Drawer = cash collected − petty cash − bank deposits − tips paid out (cashier's own).
    // Can be below 0 when payouts came out of her float before any cash came in.
    return cashierTodayTotals.drawerBalance;
  }

  /// Role-specific physical cash in Operational Manager custody.
  double get managerCustodyCashETB {
    final now = managerShiftDay;
    final dayClosing = latestDayClosing;
    for (final c in _dailyFinancialClosings) {
      if (c.shiftType == 'night' &&
          c.isConfirmed &&
          c.closingDate.year == now.year &&
          c.closingDate.month == now.month &&
          c.closingDate.day == now.day) {
        if (dayClosing != null && c.closingDate.isBefore(dayClosing.closingDate)) {
          continue;
        }
        return 0.0;
      }
    }

    // Night custody = cash handed over by the day cashier + night cash collected
    //                 − night petty cash − night bank deposits.
    // Not clamped: tips or petty cash paid above the cash taken show as a minus (a shortage).
    return managerCarriedCashETB + managerTodayTotals.drawerBalance;
  }

  bool _verifyHandoverOtp(String? expectedOtp, String? enteredOtp) {
    final expected = (expectedOtp ?? '').trim();
    final actual = (enteredOtp ?? '').trim();
    // Fail-closed: never accept when stored OTP is missing/empty or differs.
    if (expected.isEmpty || actual.isEmpty) return false;
    return expected == actual;
  }

  Future<bool> acceptCashierHandover({
    required String managerName,
    String? enteredOtp,
  }) async {
    final now = DateTime.now();
    bool isEligibleDate(DateTime d) =>
        (d.year == now.year && d.month == now.month && d.day == now.day) ||
        now.difference(d).inHours.abs() <= 48;

    int index = _dailyFinancialClosings.indexWhere(
      (c) =>
          c.shiftType == 'day' &&
          c.handoverMethod == 'manager_otp' &&
          !c.isHandoverAccepted &&
          isEligibleDate(c.closingDate),
    );

    if (index == -1) {
      // Cross-device sync: fetch latest closings from cloud in case cashier submitted on another terminal
      await syncStationState(force: true);
      index = _dailyFinancialClosings.indexWhere(
        (c) =>
            c.shiftType == 'day' &&
            c.handoverMethod == 'manager_otp' &&
            !c.isHandoverAccepted &&
            isEligibleDate(c.closingDate),
      );
    }

    if (index != -1) {
      final record = _dailyFinancialClosings[index];
      if (!_verifyHandoverOtp(record.handoverOtp, enteredOtp)) {
        return false;
      }
      final updated = record.copyWith(
        isHandoverAccepted: true,
        acceptedByName: managerName,
        acceptedAt: now,
      );
      _dailyFinancialClosings[index] = updated;
      _hasNewCashierClosingAlert = false;
      _latestClosingAlert = null;
      try {
        await _repository.saveDailyFinancialClosing(updated);
      } catch (e) {
        debugPrint('Failed to save handover acceptance: $e');
      }

      logStaffAction(
        staffName: managerName,
        role: UserRole.manager,
        category: StaffActionCategory.shiftHandover,
        title: 'Night Shift Handover Accepted via 6-Digit OTP ($managerName)',
        stepTrail: [
          'Operational Manager: $managerName',
          '6-Digit OTP Verified',
          'Handover Cash Custody: ${record.handoverCashAmount.toStringAsFixed(0)} ETB',
          'Night shift operation active',
        ],
        relatedEntityId: record.id,
        actualCollectedPrice: record.handoverCashAmount,
        mentorInsight: 'Shift custody transfer validated via secure one-time passcode.',
        metadata: {'closingId': record.id, 'manager': managerName, 'cash': record.handoverCashAmount},
      );

      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> acceptAdminHandover({
    required String adminName,
    String? enteredOtp,
    String? shiftType,
  }) async {
    final now = DateTime.now();
    bool isEligibleDate(DateTime d) =>
        (d.year == now.year && d.month == now.month && d.day == now.day) ||
        now.difference(d).inHours.abs() <= 48;

    int index = -1;
    if (shiftType == null) {
      index = _dailyFinancialClosings.indexWhere(
        (c) =>
            c.shiftType == 'night' &&
            !c.isHandoverAccepted &&
            isEligibleDate(c.closingDate),
      );
      if (index == -1) {
        index = _dailyFinancialClosings.indexWhere(
          (c) =>
              c.shiftType == 'day' &&
              !c.isHandoverAccepted &&
              isEligibleDate(c.closingDate),
        );
      }
    } else {
      index = _dailyFinancialClosings.indexWhere(
        (c) =>
            (shiftType == 'day' ? c.shiftType == 'day' : c.shiftType == 'night') &&
            !c.isHandoverAccepted &&
            isEligibleDate(c.closingDate),
      );
    }

    if (index == -1) {
      // Cross-device sync: fetch latest closings from cloud in case handover submitted on another terminal
      await syncStationState(force: true);
      if (shiftType == null) {
        index = _dailyFinancialClosings.indexWhere(
          (c) =>
              c.shiftType == 'night' &&
              !c.isHandoverAccepted &&
              isEligibleDate(c.closingDate),
        );
        if (index == -1) {
          index = _dailyFinancialClosings.indexWhere(
            (c) =>
                c.shiftType == 'day' &&
                !c.isHandoverAccepted &&
                isEligibleDate(c.closingDate),
          );
        }
      } else {
        index = _dailyFinancialClosings.indexWhere(
          (c) =>
              (shiftType == 'day' ? c.shiftType == 'day' : c.shiftType == 'night') &&
              !c.isHandoverAccepted &&
              isEligibleDate(c.closingDate),
        );
      }
    }

    if (index != -1) {
      final record = _dailyFinancialClosings[index];
      // The night closing closes the day: only the Super Admin accepts it.
      if (record.shiftType == 'night' && _currentRole == UserRole.admin && !_isSuperAdmin) {
        return false;
      }
      if (!_verifyHandoverOtp(record.handoverOtp, enteredOtp)) {
        return false;
      }
      final updated = record.copyWith(
        isHandoverAccepted: true,
        acceptedByName: adminName,
        acceptedAt: now,
        handoverTo: record.shiftType == 'day' ? 'Admin / Owner' : record.handoverTo,
        handoverMethod: record.shiftType == 'day' ? 'admin_otp' : record.handoverMethod,
      );
      _dailyFinancialClosings[index] = updated;
      _hasNewCashierClosingAlert = false;
      _latestClosingAlert = null;
      try {
        await _repository.saveDailyFinancialClosing(updated);
      } catch (e) {
        debugPrint('Failed to save admin handover acceptance: $e');
      }

      logStaffAction(
        staffName: adminName,
        role: UserRole.admin,
        category: StaffActionCategory.shiftHandover,
        title: 'Admin Handover Accepted • ${record.shiftType.toUpperCase()} Shift ($adminName)',
        stepTrail: [
          'Admin: $adminName',
          'Shift: ${record.shiftType.toUpperCase()}',
          'Handover Method: ${updated.handoverMethod}',
          'Cash Custody Received: ${record.handoverCashAmount.toStringAsFixed(0)} ETB',
        ],
        relatedEntityId: record.id,
        actualCollectedPrice: record.handoverCashAmount,
        mentorInsight: 'Admin verified and received physical cash handover custody.',
        metadata: {'closingId': record.id, 'admin': adminName, 'cash': record.handoverCashAmount},
      );

      notifyListeners();
      return true;
    }
    return false;
  }

  /// Unlocks today's day shift closing so the cashier can continue recording, washing, and collecting payments for new cars.
  Future<bool> unlockDayShiftClosing() async {
    final now = DateTime.now();
    final index = _dailyFinancialClosings.indexWhere((c) =>
        c.shiftType == 'day' &&
        c.closingDate.year == now.year &&
        c.closingDate.month == now.month &&
        c.closingDate.day == now.day);

    if (index != -1) {
      final closing = _dailyFinancialClosings.removeAt(index);
      _repository.clearClosingSyncError();
      _hasNewCashierClosingAlert = false;
      _latestClosingAlert = null;
      try {
        await _repository.deleteDailyFinancialClosing(closing.id);
      } catch (e) {
        debugPrint('Failed to delete daily closing during unlock: $e');
      }
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Unlocks today's night shift closing so the operational manager can continue recording, washing, and collecting payments for new cars before Admin handover.
  Future<bool> unlockNightShiftClosing() async {
    final now = DateTime.now();
    final index = _dailyFinancialClosings.indexWhere((c) =>
        c.shiftType == 'night' &&
        c.closingDate.year == now.year &&
        c.closingDate.month == now.month &&
        c.closingDate.day == now.day);

    if (index != -1) {
      final closing = _dailyFinancialClosings.removeAt(index);
      _repository.clearClosingSyncError();
      try {
        await _repository.deleteDailyFinancialClosing(closing.id);
      } catch (e) {
        debugPrint('Failed to delete night closing during unlock: $e');
      }
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Cashier records cash deposit to Owner Bank Account A or B
  Future<void> recordBankDeposit({
    required double amount,
    required String accountKey,
    required String referenceSlipNumber,
    String? receiptScreenshot,
    required String cashierName,
    String? notes,
  }) async {
    final accountName = accountKey == 'account_b' ? ownerAccountBName : ownerAccountAName;
    final accountNumber = accountKey == 'account_b' ? ownerAccountBNumber : ownerAccountANumber;
    final bankName = accountKey == 'account_b' ? 'Awash Bank' : 'Commercial Bank of Ethiopia (CBE)';

    final deposit = BankDepositRecord(
      id: _uid('dep'),
      amount: amount,
      accountKey: accountKey,
      accountName: accountName,
      accountNumber: accountNumber,
      bankName: bankName,
      referenceSlipNumber: referenceSlipNumber,
      receiptScreenshot: receiptScreenshot,
      depositedAt: DateTime.now(),
      cashierName: cashierName,
      notes: notes,
      depositedByRole: _currentRole == UserRole.manager ? 'manager' : 'cashier',
    );

    _bankDeposits.insert(0, deposit);
    notifyListeners();
    // Saved on the server (before, deposits lived only in this device's memory).
    try {
      await _repository.insertBankDeposit(deposit);
    } catch (e) {
      debugPrint('Bank deposit save error: $e');
    }
  }

  /// Bank deposits of the last 35 days from the server (no photos), merged with any
  /// made on this device that are not there yet.
  Future<bool> _loadBankDeposits() async {
    try {
      final loaded = await _repository.getBankDeposits(DateTime.now().subtract(const Duration(days: 35)));
      final known = loaded.map((d) => d.id).toSet();
      final localOnly = _bankDeposits.where((d) => !known.contains(d.id)).toList();
      _bankDeposits
        ..clear()
        ..addAll([...localOnly, ...loaded])
        ..sort((a, b) => b.depositedAt.compareTo(a.depositedAt));
      return true;
    } catch (e) {
      debugPrint('Failed to load bank deposits: $e');
      return false;
    }
  }

  /// The slip photo of a deposit (read only when opened).
  Future<String?> bankDepositPhoto(BankDepositRecord d) async {
    if (d.receiptScreenshot != null && d.receiptScreenshot!.isNotEmpty) return d.receiptScreenshot;
    if (!d.hasPhoto) return null;
    return _repository.getBankDepositPhoto(d.id);
  }

  // --- Manual confirmation of digital payments (PayGuard on hold) ---

  /// How far back the confirmation lists look.
  static const Duration digitalPaymentWindow = Duration(days: 14);

  /// Manual confirmation started on this day. Digital payments from before it, with no account
  /// ticked, are not listed (they were paid before the account tick existed).
  /// Not final only so tests can move it.
  static DateTime manualConfirmationStart = DateTime(2026, 12, 10);

  bool _listDigital(String? paidTo, DateTime at, DateTime since) {
    if (at.isBefore(since)) return false;
    if (paidTo != null && paidTo.isNotEmpty) return true;
    return !at.isBefore(manualConfirmationStart);
  }

  /// Every digital payment (cars, carpets, retail, showers), newest first. A payment with no
  /// account ticked (e.g. a missed car approved later) is listed for the Owner to check.
  /// Today's money list of one desk (same records and day as the desk totals):
  /// cars, carpets, retail and showers it collected, newest first. A split payment
  /// gives a cash line and a digital line. For the Manager the cash the day cashier
  /// handed over with the OTP is added as its own cash line.
  List<DeskMoneyRow> deskMoneyRows({required bool manager}) {
    final scope = manager ? MoneyScope.manager : MoneyScope.cashier;
    final now = DateTime.now();
    bool today(DateTime m) => StationTime.isSameDay(m, now);
    String? account(String? id) => (id == null || id.isEmpty) ? DigitalPaymentEntry.noAccount : id;
    final out = <DeskMoneyRow>[];

    for (final b in _bookings) {
      final p = b.payment;
      if (!p.isPaid || b.status == WashStatus.cancelled) continue;
      if (!FinancialTotalsService.inScope(scope, p.collectedByRole)) continue;
      final at = FinancialTotalsService.revenueMoment(b);
      if (!today(at)) continue;
      final title = b.licensePlate.trim().isNotEmpty ? b.licensePlate : b.customerName;
      final service = b.localizedServiceDisplayName(_currentLang);
      final cash = FinancialTotalsService.cashPart(b);
      final digital = FinancialTotalsService.digitalPart(b);
      if (cash > 0) {
        out.add(DeskMoneyRow(at: at, title: title, service: service, amount: cash, method: PaymentMethod.cash, isSplit: p.isSplit));
      }
      if (digital > 0) {
        final method = p.isSplit
            ? (p.splitDigitalMethod ?? (p.method == PaymentMethod.cash ? PaymentMethod.telebirr : p.method))
            : p.method;
        out.add(DeskMoneyRow(
          at: at,
          title: title,
          service: service,
          amount: digital,
          method: method,
          paidToPhone: account(p.paidToPhone),
          confirmStatus: PaymentConfirmStatus.parse(p.confirmStatus).key,
          isSplit: p.isSplit,
        ));
      }
    }
    for (final r in _retailSales) {
      if (!FinancialTotalsService.inScope(scope, r.recordedByRole) || !today(r.recordedAt)) continue;
      out.add(DeskMoneyRow(
        at: r.recordedAt,
        title: r.quantity > 1 ? '${r.itemName} ×${r.quantity}' : r.itemName,
        service: tr('moneyKindRetail'),
        amount: r.totalAmount,
        method: r.paymentMethod,
        paidToPhone: r.isDigital ? account(r.paidToPhone) : null,
        confirmStatus: r.isDigital ? PaymentConfirmStatus.parse(r.confirmStatus).key : null,
      ));
    }
    for (final sh in _showerRecords) {
      if (!FinancialTotalsService.inScope(scope, sh.recordedByRole) || !today(sh.recordedAt)) continue;
      out.add(DeskMoneyRow(
        at: sh.recordedAt,
        title: '${tr('moneyKindShower')} ×${sh.userCount}',
        service: tr('moneyKindShower'),
        amount: sh.totalAmount,
        method: sh.paymentMethod,
        paidToPhone: sh.isDigital ? account(sh.paidToPhone) : null,
        confirmStatus: sh.isDigital ? PaymentConfirmStatus.parse(sh.confirmStatus).key : null,
      ));
    }
    if (manager) {
      final handover = acceptedDayHandoverToday;
      if (handover != null && handover.cashRemaining > 0) {
        out.add(DeskMoneyRow(
          at: handover.acceptedAt ?? handover.closedAt,
          title: tr('cashFromCashierOtp'),
          service: handover.acceptedByName ?? '',
          amount: handover.cashRemaining,
          method: PaymentMethod.cash,
          isHandover: true,
        ));
      }
    }
    out.sort((a, b) => b.at.compareTo(a.at));
    return out;
  }

  /// The day cashier's cash handover (OTP) that the Manager accepted today, if any.
  DailyFinancialClosing? get acceptedDayHandoverToday {
    final now = DateTime.now();
    for (final c in _dailyFinancialClosings) {
      if (c.shiftType == 'day' &&
          c.handoverMethod == 'manager_otp' &&
          c.isHandoverAccepted &&
          c.closingDate.year == now.year &&
          c.closingDate.month == now.month &&
          c.closingDate.day == now.day) {
        return c;
      }
    }
    return null;
  }

  List<DigitalPaymentEntry> get digitalPaymentEntries {
    final since = DateTime.now().subtract(digitalPaymentWindow);
    final out = <DigitalPaymentEntry>[];
    // The same cars the money totals count (the working window plus the pay month an Admin
    // or Accountant screen loaded), so a closing's live check never calls a payment of an
    // older day "no account ticked" just because that car is outside the working window.
    for (final b in _moneyBookings) {
      final p = b.payment;
      final paidTo = p.paidToPhone;
      if (!p.isPaid || b.status == WashStatus.cancelled) continue;
      final amount = FinancialTotalsService.digitalPart(b);
      if (amount <= 0) continue;
      final at = FinancialTotalsService.revenueMoment(b);
      if (!_listDigital(paidTo, at, since)) continue;
      out.add(DigitalPaymentEntry(
        kind: b.isCarpet ? DigitalPaymentKind.carpet : DigitalPaymentKind.car,
        id: b.id,
        title: b.licensePlate.trim().isNotEmpty ? b.licensePlate : b.customerName,
        amount: amount,
        method: p.isSplit ? (p.splitDigitalMethod ?? PaymentMethod.telebirr) : p.method,
        isSplit: p.isSplit,
        paidToPhone: (paidTo == null || paidTo.isEmpty) ? DigitalPaymentEntry.noAccount : paidTo,
        collectedByRole: p.collectedByRole ?? 'cashier',
        collectedByName: p.collectedByName ?? 'Cashier',
        at: at,
        receiptScreenshot: p.receiptScreenshot,
        transactionRef: p.transactionRef,
        status: PaymentConfirmStatus.parse(p.confirmStatus),
        confirmedBy: p.confirmedBy,
        confirmedAt: p.confirmedAt,
      ));
    }
    for (final r in _retailSales) {
      final paidTo = r.paidToPhone;
      if (!r.isDigital || !_listDigital(paidTo, r.recordedAt, since)) continue;
      out.add(DigitalPaymentEntry(
        kind: DigitalPaymentKind.retail,
        id: r.id,
        title: r.quantity > 1 ? '${r.itemName} ×${r.quantity}' : r.itemName,
        amount: r.totalAmount,
        method: r.paymentMethod,
        paidToPhone: (paidTo == null || paidTo.isEmpty) ? DigitalPaymentEntry.noAccount : paidTo,
        collectedByRole: r.recordedByRole,
        collectedByName: r.recordedBy,
        at: r.recordedAt,
        receiptScreenshot: r.receiptScreenshot,
        transactionRef: r.transactionRef,
        status: PaymentConfirmStatus.parse(r.confirmStatus),
        confirmedBy: r.confirmedBy,
        confirmedAt: r.confirmedAt,
      ));
    }
    for (final sh in _showerRecords) {
      final paidTo = sh.paidToPhone;
      if (!sh.isDigital || !_listDigital(paidTo, sh.recordedAt, since)) continue;
      out.add(DigitalPaymentEntry(
        kind: DigitalPaymentKind.shower,
        id: sh.id,
        title: 'Shower ×${sh.userCount}',
        amount: sh.totalAmount,
        method: sh.paymentMethod,
        paidToPhone: (paidTo == null || paidTo.isEmpty) ? DigitalPaymentEntry.noAccount : paidTo,
        collectedByRole: sh.recordedByRole,
        collectedByName: sh.recordedBy,
        at: sh.recordedAt,
        receiptScreenshot: sh.receiptScreenshot,
        transactionRef: sh.transactionRef,
        status: PaymentConfirmStatus.parse(sh.confirmStatus),
        confirmedBy: sh.confirmedBy,
        confirmedAt: sh.confirmedAt,
      ));
    }
    out.sort((a, b) => b.at.compareTo(a.at));
    return out;
  }

  /// Manager desk list: payments into his own account (he confirms) and payments he collected himself.
  /// Waiting ones stay until checked; checked ones show until the end of today
  /// (older ones stay on the Admin list).
  List<DigitalPaymentEntry> get managerDigitalPayments => digitalPaymentEntries
      .where((e) => e.visibleToManager)
      .where((e) => e.isPending || StationTime.isToday(e.confirmedAt ?? e.at))
      .toList();

  /// Admin (Owner) list: every digital payment, from every desk and account.
  List<DigitalPaymentEntry> get adminDigitalPayments => digitalPaymentEntries;

  /// Payments still waiting for the Manager (money sent to his account).
  int get managerPaymentsToConfirmCount =>
      digitalPaymentEntries.where((e) => e.isPending && e.canBeConfirmedBy('manager')).length;

  /// Payments still waiting for the Owner (money sent to the Brighten or Owner accounts).
  int get adminPaymentsToConfirmCount =>
      digitalPaymentEntries.where((e) => e.isPending && e.canBeConfirmedBy('admin')).length;

  /// Payments an account owner marked as not received (any account). The Admin is alerted.
  List<DigitalPaymentEntry> get notReceivedDigitalPayments =>
      digitalPaymentEntries.where((e) => e.isNotReceived).toList();

  /// Recent closings done with digital payments not balanced (last 3 days). The Admin is alerted.
  /// Closings of the last 3 days that closed with a digital-payment gap and still have
  /// one now: the note disappears once every digital payment of that desk and day is
  /// confirmed received (checked again live, not only the note saved at closing).
  List<DailyFinancialClosing> get closingsWithDigitalWarnings {
    final since = DateTime.now().subtract(const Duration(days: 3));
    return _dailyFinancialClosings
        .where((c) => c.digitalCheckWarning != null && c.closedAt.isAfter(since))
        .where((c) => !_digitalGapResolved(liveDigitalCheckFor(c)))
        .toList();
  }

  /// The digital payments of a closing's desk and day as they stand now.
  DigitalCheckSummary liveDigitalCheckFor(DailyFinancialClosing c) =>
      digitalCheckForDesk(manager: c.closedByRole == 'manager', day: c.closedAt);

  /// Resolved only when this phone has that day's payments and every one is confirmed
  /// (with nothing loaded, the saved note stays).
  bool _digitalGapResolved(DigitalCheckSummary live) => live.recordedDigital > 0 && !live.hasMismatch;

  /// Digital payments of one desk for one day, as checked at shift closing.
  DigitalCheckSummary digitalCheckForDesk({required bool manager, DateTime? day}) {
    final target = day ?? (manager ? managerShiftDay : DateTime.now());
    final scope = manager ? MoneyScope.manager : MoneyScope.cashier;
    final entries = digitalPaymentEntries.where((e) =>
        FinancialTotalsService.inScope(scope, e.collectedByRole) && StationTime.isSameDay(e.at, target));
    return DigitalCheckSummary.from(entries, recordedDigital: totalsForDay(day: target, scope: scope).digital);
  }

  /// The account owner checks a digital payment: Manager for his account, Owner (Admin) for
  /// Brighten and Owner. Returns false when this role may not confirm that payment.
  Future<bool> setDigitalPaymentStatus(DigitalPaymentEntry entry, PaymentConfirmStatus status) async {
    if (!entry.canBeConfirmedBy(currentRole.name)) return false;
    final by = activeStaffFullName ?? currentRole.displayName;
    final at = DateTime.now();
    switch (entry.kind) {
      case DigitalPaymentKind.car:
      case DigitalPaymentKind.carpet:
        final bIdx = _bookings.indexWhere((b) => b.id == entry.id);
        if (bIdx != -1) {
          final b = _bookings[bIdx];
          final list = List<WashBooking>.from(_bookings);
          list[bIdx] = b.copyWith(
            payment: b.payment.copyWith(confirmStatus: status.key, confirmedBy: by, confirmedAt: at),
          );
          _bookings = list;
          notifyListeners();
        }
        // An older car of a loaded pay month (Admin / Accountant): update that copy too.
        final mIdx = _monthBookings.indexWhere((b) => b.id == entry.id);
        if (mIdx != -1) {
          final b = _monthBookings[mIdx];
          final list = List<WashBooking>.from(_monthBookings);
          list[mIdx] = b.copyWith(
            payment: b.payment.copyWith(confirmStatus: status.key, confirmedBy: by, confirmedAt: at),
          );
          _monthBookings = list;
          notifyListeners();
        }
        await _repository.setBookingPaymentConfirmation(
          bookingId: entry.id,
          status: status.key,
          confirmedBy: by,
          confirmedAt: at,
        );
      case DigitalPaymentKind.retail:
        // Refresh from the server so a sale just recorded on another desk is in the list.
        try {
          final latest = await _repository.getRetailSales();
          if (latest.isNotEmpty) {
            final known = latest.map((r) => r.id).toSet();
            final localOnly = _retailSales.where((r) => !known.contains(r.id)).toList();
            _retailSales
              ..clear()
              ..addAll([...localOnly, ...latest]);
          }
        } catch (_) {}
        final rIdx = _retailSales.indexWhere((r) => r.id == entry.id);
        if (rIdx == -1) return false;
        _retailSales[rIdx] = _retailSales[rIdx].copyWith(confirmStatus: status.key, confirmedBy: by, confirmedAt: at);
        notifyListeners();
        await _repository.upsertRetailSale(_retailSales[rIdx]);
      case DigitalPaymentKind.shower:
        try {
          final latest = await _repository.getShowerRecords();
          if (latest.isNotEmpty) {
            final known = latest.map((r) => r.id).toSet();
            final localOnly = _showerRecords.where((r) => !known.contains(r.id)).toList();
            _showerRecords
              ..clear()
              ..addAll([...localOnly, ...latest]);
          }
        } catch (_) {}
        final sIdx = _showerRecords.indexWhere((r) => r.id == entry.id);
        if (sIdx == -1) return false;
        _showerRecords[sIdx] = _showerRecords[sIdx].copyWith(confirmStatus: status.key, confirmedBy: by, confirmedAt: at);
        notifyListeners();
        await _repository.upsertShowerRecord(_showerRecords[sIdx]);
    }

    final notReceived = status == PaymentConfirmStatus.notReceived;
    final line = '${entry.title} • ${entry.amount.toStringAsFixed(0)} ETB • ${entry.method.shortName} '
        '→ ${entry.paidToPhone} • collected by ${entry.collectedByName}';
    logStaffAction(
      staffName: by,
      role: currentRole,
      category: StaffActionCategory.shiftHandover,
      title: notReceived
          ? 'Digital payment marked NOT received: ${entry.title}'
          : (status == PaymentConfirmStatus.confirmed
              ? 'Digital payment confirmed: ${entry.title}'
              : 'Digital payment check reset: ${entry.title}'),
      stepTrail: [line],
      relatedEntityId: entry.id,
      anomalyWarning: notReceived ? 'Money not received on the ${entry.paidToPhone} account: $line' : null,
      isPotentialMistake: notReceived,
      metadata: {'paymentId': entry.id, 'kind': entry.kind.name, 'status': status.key, 'account': entry.paidToPhone},
    );
    return true;
  }

  /// Confirms daily/shift financial transactions closing summary
  Future<DailyFinancialClosing> confirmDailyClosing({
    required String cashierName,
    String? notes,
    String shiftType = 'day',
    String closedByRole = 'cashier',
    String handoverTo = 'Operational Manager',
    String handoverMethod = 'manager_otp', // 'manager_otp', 'bank_deposit', 'admin_otp'
    String? bankAccountKey,
    String? bankReferenceSlip,
    String? digitalCheckReason,
    double? countedCash,
    String? varianceReason,
    bool includeHeldCash = false,
  }) async {
    final now = DateTime.now();

    final openArrivedSnapshot = List<WashBooking>.from(openArrivedQueueBookings);
    final isEndOfBusinessDay = shiftType == 'night' || handoverMethod != 'manager_otp';
    if (shiftType == 'day' && handoverMethod == 'manager_otp') {
      bool autoHandedOver = false;
      for (final b in openArrivedSnapshot) {
        if (!b.isHandedOverToManager && !b.isPostponed) {
          await _repository.handoverBookingToManager(
            bookingId: b.id,
            handedOverBy: cashierName,
            note: 'Handed over at Day Shift closing',
          );
          autoHandedOver = true;
        }
      }
      if (autoHandedOver) {
        await _refreshBookingsAndBays();
      }
    }
    int clearedOnlineNoShows = 0;
    if (isEndOfBusinessDay) {
      final expiredNoShows = List<WashBooking>.from(unarrivedOnlineBookingsToday);
      for (final b in expiredNoShows) {
        await _repository.deleteBooking(b.id);
      }
      clearedOnlineNoShows = expiredNoShows.length;
      if (clearedOnlineNoShows > 0) {
        await _refreshBookingsAndBays();
      }
    }

    final isManager = shiftType == 'night' || closedByRole == 'operationalManager' || closedByRole == 'manager';
    // Record any commission not yet recorded (e.g. a price edited after payment).
    autoRecordDeskCommission(isManager ? managerDesk : cashierDesk, by: cashierName);
    // Same numbers as every screen: FinancialTotalsService for this shift's role, today.
    // The Manager's shift day: yesterday when he closes after midnight (counts for yesterday).
    final shiftDay = isManager ? managerShiftDay : now;
    final lateClosing = !StationTime.isSameDay(shiftDay, now);
    final t = totalsForDay(day: shiftDay, scope: isManager ? MoneyScope.manager : MoneyScope.cashier);

    final carpetRev = t.carpetRevenue;
    final showerRev = t.showerRevenue;
    final retailRev = t.retailRevenue;
    final retailCount = t.retailItems;
    final retailCogs = t.retailCost;
    final tipsRev = t.tips;
    // Sales only, as every revenue figure in the app; the tips are saved apart (totalTipsAmount).
    final gross = t.grossRevenue - t.tips;
    final cash = t.cash;
    final digital = t.digital;
    // Washer commission on this desk's own collections (same rule as the money above).
    // Washer commission on this desk's own collections (tips are kept apart: tipsRev).
    final comm = t.commissionPool;
    // Net after the Brighten VAT, the shop's cost and the washers' commission.
    final net = t.netRevenue - retailCogs - t.commissionPool;
    final deposited = t.bankDeposits;
    final petty = t.pettyCash;
    final remainingCash = isManager ? managerCustodyCashETB : cashierDrawerBalanceETB;

    final breakdown = <String, double>{};
    t.byMethod.forEach((m, amt) {
      if (amt > 0) breakdown[m.shortName] = amt;
    });

    final divMap = washerDividendsForShift(isManager ? managerDesk : cashierDesk);
    final divSummary = <String, double>{};
    divMap.forEach((id, div) {
      if (div.isPresent && div.earnedETB > 0) {
        divSummary[div.washerName] = div.earnedETB;
      }
    });

    final carried = shiftType == 'night' ? managerCarriedCashETB : 0.0;
    // Cash count: the Cashier starts each day with a float (1000 ETB) and keeps it in her
    // drawer; she hands over (or deposits) everything above it. The Manager hands over all.
    // Both desks keep a float now; it starts from what was kept at the last closing.
    final floatKeep = floatStartFor(isManager ? 'manager' : 'cashier');
    // Cash the desk kept after an earlier closing and brings back now.
    final deskRole = isManager ? 'manager' : 'cashier';
    final heldBack = includeHeldCash ? openHeldCashFor(deskRole) : const <HeldCash>[];
    final heldBackTotal = heldBack.fold<double>(0, (a, h) => a + h.amount);
    final expectedCash = remainingCash + floatKeep + heldBackTotal;
    final counted = countedCash ?? expectedCash;
    // Refill the float from the shift's cash (up to the full amount); hand over the rest.
    final keptFloat = counted < floatTargetETB ? counted : floatTargetETB;
    final handoverAmount = counted - keptFloat;
    final totalCashToHandover = handoverAmount;

    // Determine OTP and Handover Target based on method
    String? otp;
    bool isAccepted = false;
    String targetRecipient = handoverTo;
    double finalRemainingCash = handoverAmount;
    double finalDeposited = deposited;

    if (shiftType == 'night') {
      targetRecipient = 'Admin / Owner';
      otp = (1000 + (now.millisecondsSinceEpoch % 9000)).toString();
      isAccepted = false; // Admin must verify with OTP
    } else {
      if (handoverMethod == 'bank_deposit') {
        final accName = bankAccountKey == 'account_b' ? ownerAccountBName : ownerAccountAName;
        targetRecipient = 'Bank Deposit ($accName)';
        isAccepted = true;
        otp = null;
        if (handoverAmount > 0) {
          await recordBankDeposit(
            amount: handoverAmount,
            accountKey: bankAccountKey ?? 'account_a',
            referenceSlipNumber: bankReferenceSlip ?? 'DEP-${now.millisecondsSinceEpoch}',
            cashierName: cashierName,
            notes: notes ?? 'Automatic deposit during Cashier daily closing fallback',
          );
          finalDeposited += handoverAmount;
          finalRemainingCash = 0.0;
        }
      } else if (handoverMethod == 'keep_with_me') {
        // She keeps the cash above her float and settles it later (deposit or next closing).
        targetRecipient = 'Kept by Cashier';
        otp = null;
        isAccepted = true;
      } else if (handoverMethod == 'admin_otp') {
        targetRecipient = 'Admin / Owner';
        otp = (1000 + (now.millisecondsSinceEpoch % 9000)).toString();
        isAccepted = false; // Admin must verify with OTP
      } else {
        // manager_otp
        targetRecipient = 'Operational Manager';
        otp = (1000 + (now.millisecondsSinceEpoch % 9000)).toString();
        isAccepted = false; // Manager must verify with OTP
      }
    }

    final auditParts = <String>[];
    if (openArrivedSnapshot.isNotEmpty) {
      final postponedList = openArrivedSnapshot.where((b) => b.isPostponed).toList();
      final unpostponedList = openArrivedSnapshot.where((b) => !b.isPostponed).toList();
      if (isEndOfBusinessDay) {
        if (postponedList.isNotEmpty) {
          final platesPreview = postponedList.map((b) => '${b.licensePlate}${b.payment.isPaid ? " [PAID]" : ""}').take(5).join(', ');
          auditParts.add('Postponed to next morning (${postponedList.length}): $platesPreview');
        }
        if (unpostponedList.isNotEmpty) {
          final platesPreview = unpostponedList.map((b) => b.licensePlate).take(5).join(', ');
          auditParts.add('Carry-over open vehicles (${unpostponedList.length}): $platesPreview');
        }
      } else {
        final activeHandover = unpostponedList.isNotEmpty ? unpostponedList : openArrivedSnapshot;
        final platesPreview = activeHandover.map((b) => '${b.licensePlate}${b.payment.isPaid ? " [PAID]" : ""}').take(5).join(', ');
        auditParts.add('Handed over to Operational Manager (${activeHandover.length}): $platesPreview');
        if (postponedList.isNotEmpty && unpostponedList.isNotEmpty) {
          final postPreview = postponedList.map((b) => b.licensePlate).take(3).join(', ');
          auditParts.add('Postponed carry-over (${postponedList.length}): $postPreview');
        }
      }
    }
    if (clearedOnlineNoShows > 0) {
      auditParts.add('Expired online no-shows cleared: $clearedOnlineNoShows');
    }
    // Digital payments must be confirmed by the account owners. Closing is still allowed,
    // but any gap is written on the closing (with the reason) and the Admin is alerted.
    final digitalCheck = digitalCheckForDesk(manager: isManager, day: shiftDay);
    String? digitalWarning;
    if (digitalCheck.hasMismatch) {
      final reason = digitalCheckReason?.trim();
      digitalWarning = '${digitalCheck.describe()}'
          '${reason != null && reason.isNotEmpty ? ' • Reason: $reason' : ' • No reason given'}';
    }
    final cleanUserNotes = notes?.trim();
    final combinedClosingNotes = [
      if (cleanUserNotes != null && cleanUserNotes.isNotEmpty) cleanUserNotes,
      ...auditParts,
    ].join(' • ');

    final closing = DailyFinancialClosing(
      id: 'closing-${shiftDay.year}-${shiftDay.month.toString().padLeft(2, '0')}-${shiftDay.day.toString().padLeft(2, '0')}-$shiftType',
      // A night closing done after midnight is yesterday's closing.
      closingDate: lateClosing ? DateTime(shiftDay.year, shiftDay.month, shiftDay.day, 23, 59) : now,
      closedAt: now,
      cashierName: cashierName,
      grossRevenue: gross,
      cashRevenue: cash,
      digitalRevenue: digital,
      providerBreakdown: breakdown,
      carsWashedCount: t.carsWashed,
      carpetsCleanedCount: t.carpetsCleaned,
      carpetRevenue: carpetRev,
      showerUsersCount: t.showerUsers,
      showerRevenue: showerRev,
      retailSalesCount: retailCount,
      retailRevenue: retailRev,
      retailCogs: retailCogs,
      totalTipsAmount: tipsRev,
      commissionPool: comm,
      netStationProfit: net,
      cashDeposited: finalDeposited,
      pettyCashExpenses: petty,
      cashRemaining: finalRemainingCash,
      washerDividends: divSummary,
      notes: combinedClosingNotes.isNotEmpty ? combinedClosingNotes : null,
      isConfirmed: true,
      expectedCash: expectedCash,
      countedCash: counted,
      floatKept: keptFloat,
      varianceReason: (varianceReason == null || varianceReason.trim().isEmpty) ? null : varianceReason.trim(),
      shiftType: shiftType,
      closedByRole: closedByRole,
      handoverTo: targetRecipient,
      handoverCashAmount: totalCashToHandover,
      isHandoverAccepted: isAccepted,
      carriedCashAmount: carried,
      handoverMethod: shiftType == 'night' ? 'admin_otp' : handoverMethod,
      handoverOtp: otp,
      bankAccountName: handoverMethod == 'bank_deposit' ? (bankAccountKey == 'account_b' ? ownerAccountBName : ownerAccountAName) : null,
      bankAccountNumber: handoverMethod == 'bank_deposit' ? (bankAccountKey == 'account_b' ? ownerAccountBNumber : ownerAccountANumber) : null,
      depositSlipRef: handoverMethod == 'bank_deposit' ? bankReferenceSlip : null,
      digitalCheckWarning: digitalWarning,
    );

    _dailyFinancialClosings.removeWhere((c) =>
        c.closingDate.year == shiftDay.year &&
        c.closingDate.month == shiftDay.month &&
        c.closingDate.day == shiftDay.day &&
        c.shiftType == shiftType);
    _dailyFinancialClosings.insert(0, closing);

    try {
      await _repository.saveDailyFinancialClosing(closing);
    } catch (e) {
      debugPrint('Failed to persist daily closing to repository: $e');
    }

    _hasNewCashierClosingAlert = true;
    _latestClosingAlert = closing;

    if (digitalWarning != null) {
      logStaffAction(
        staffName: cashierName,
        role: isManager ? UserRole.manager : UserRole.cashier,
        category: StaffActionCategory.shiftHandover,
        title: '${isManager ? 'Night' : 'Day'} closing with digital payments not balanced',
        stepTrail: [digitalWarning],
        relatedEntityId: closing.id,
        anomalyWarning: digitalWarning,
        isPotentialMistake: true,
        metadata: {'closingId': closing.id, 'shiftType': shiftType},
      );
    }

    notifyListeners();
    // Cash kept by the desk: open until deposited (with a photo) or brought to a closing.
    if (shiftType != 'night' && handoverMethod == 'keep_with_me' && handoverAmount > 0) {
      final held = HeldCash(
        id: 'HELD-${now.microsecondsSinceEpoch}',
        closingId: closing.id,
        heldBy: cashierName,
        heldByRole: deskRole,
        amount: handoverAmount,
        heldSince: now,
        reason: (notes == null || notes.trim().isEmpty) ? null : notes.trim(),
      );
      _heldCash = [held, ..._heldCash];
      try {
        await _repository.upsertHeldCash(held);
      } catch (e) {
        debugPrint('Held cash save error: $e');
      }
    }
    for (final h in heldBack) {
      final done = h.settle(how: 'next_closing', ref: closing.id, by: cashierName, at: now);
      _heldCash = [for (final x in _heldCash) x.id == h.id ? done : x];
      try {
        await _repository.upsertHeldCash(done);
      } catch (e) {
        debugPrint('Held cash settle error: $e');
      }
    }
    return closing;
  }

  /// Weekly commission accumulation per washer (Washers are paid weekly)
  Map<String, double> get weeklyWasherCommissions {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeek = DateTime(monday.year, monday.month, monday.day);

    final weeklyPaid = _bookings.where((b) {
      final paidDate = _bookingRevenueDate(b);
      return b.payment.isPaid && (paidDate.isAfter(startOfWeek) || paidDate.isAtSameMomentAs(startOfWeek));
    }).toList();

    final weeklyPool = getCommissionPoolForDateRange(startOfWeek, now);

    final dividends = calculateWasherDividends(weeklyPool, tipBookings: weeklyPaid);
    final result = <String, double>{};
    for (final entry in dividends.entries) {
      result[entry.value.washerName] = entry.value.earnedETB;
    }
    return result;
  }

  /// Total weekly accumulated washer commission pool
  double get weeklyTotalCommissionPool {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeek = DateTime(monday.year, monday.month, monday.day);

    final weeklyPaid = _bookings.where((b) {
      final paidDate = _bookingRevenueDate(b);
      return b.payment.isPaid && (paidDate.isAfter(startOfWeek) || paidDate.isAtSameMomentAs(startOfWeek));
    }).toList();

    return weeklyPaid.isEmpty ? 0.0 : getCommissionPoolForDateRange(startOfWeek, now);
  }

  /// Total monthly salary of everyone in the staff & payroll list (paid monthly).
  double get monthlyTotalBaseSalary {
    return _staff.fold<double>(0.0, (sum, s) => sum + s.baseSalaryMonthlyETB);
  }

  // --- Weekly Washer Commission Reports (Reported by Cashier to Admin) ---
  final List<WeeklyCommissionReport> _weeklyCommissionReports = _getInitialWeeklyCommissionReports();
  List<WeeklyCommissionReport> get weeklyCommissionReports => List.unmodifiable(_weeklyCommissionReports);
  WeeklyCommissionReport? get latestWeeklyCommissionReport =>
      _weeklyCommissionReports.isNotEmpty ? _weeklyCommissionReports.first : null;

  static List<WeeklyCommissionReport> _getInitialWeeklyCommissionReports() {
    return [];
  }

  /// Cashier submits weekly washer commission report to Admin
  Future<WeeklyCommissionReport> submitWeeklyCommissionReportToAdmin({
    required String cashierName,
    String? notes,
  }) async {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeek = DateTime(monday.year, monday.month, monday.day);
    final pool = weeklyTotalCommissionPool;
    final washerShares = weeklyWasherCommissions;

    final report = WeeklyCommissionReport(
      id: 'wcr-${now.year}-${now.month}-${now.day}-${now.millisecondsSinceEpoch.toString().substring(7)}',
      weekStartDate: startOfWeek,
      weekEndDate: now,
      reportedAt: now,
      cashierName: cashierName,
      totalWeeklyPool: pool,
      washerCommissions: washerShares,
      notes: notes,
      isSubmitted: true,
    );

    _weeklyCommissionReports.insert(0, report);
    notifyListeners();
    return report;
  }

  /// Accountant or Admin disburses the weekly commission report
  Future<void> disburseWeeklyCommission(String reportId) async {
    final idx = _weeklyCommissionReports.indexWhere((r) => r.id == reportId);
    if (idx != -1) {
      final existing = _weeklyCommissionReports[idx];
      _weeklyCommissionReports[idx] = existing.copyWith(
        isDisbursed: true,
        disbursedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  final Set<int> _paidWeeklyCommissionWeekOffsets = {};

  bool isWeeklyCommissionPaid(int weekOffset) {
    if (_paidWeeklyCommissionWeekOffsets.contains(weekOffset)) return true;
    final now = DateTime.now().subtract(Duration(days: weekOffset * 7));
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return _weeklyCommissionReports.any((r) =>
        r.weekStartDate.year == monday.year &&
        r.weekStartDate.month == monday.month &&
        r.weekStartDate.day == monday.day &&
        r.isDisbursed);
  }

  Future<void> confirmWeeklyCommissionPaid(int weekOffset) async {
    _paidWeeklyCommissionWeekOffsets.add(weekOffset);
    final now = DateTime.now().subtract(Duration(days: weekOffset * 7));
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final existingReportIdx = _weeklyCommissionReports.indexWhere((r) =>
        r.weekStartDate.year == monday.year &&
        r.weekStartDate.month == monday.month &&
        r.weekStartDate.day == monday.day);
    if (existingReportIdx != -1) {
      _weeklyCommissionReports[existingReportIdx] = _weeklyCommissionReports[existingReportIdx].copyWith(
        isDisbursed: true,
        disbursedAt: DateTime.now(),
      );
    } else {
      await submitWeeklyCommissionReportToAdmin(
        cashierName: activeStaffFullName ?? 'Cashier',
        notes: 'Weekly commission confirmed and disbursed by Accountant.',
      );
      if (_weeklyCommissionReports.isNotEmpty) {
        _weeklyCommissionReports[0] = _weeklyCommissionReports[0].copyWith(
          isDisbursed: true,
          disbursedAt: DateTime.now(),
        );
      }
    }
    notifyListeners();
  }

  Future<void> disburseAndReportDailyCommissionToAdmin({required String cashierName}) async {
    markDailyCommissionDisbursed(disbursedBy: cashierName);
    notifyListeners();
  }

  // --- Monthly / Date-Range Washer Commission Payouts (Admin Payout Hub) ---
  final List<MonthlyCommissionPayout> _monthlyCommissionPayouts = [];
  List<MonthlyCommissionPayout> get monthlyCommissionPayouts => List.unmodifiable(_monthlyCommissionPayouts);

  /// Commission pool (incl. tips) for station days [start]..[end] — same rules as "today".
  double getCommissionPoolForDateRange(DateTime start, DateTime end) {
    return totalsFor(inPeriod: (m) => StationTime.isWithinDays(m, start, end)).commissionPoolWithTips;
  }

  Map<String, double> getWasherCommissionsForDateRange(DateTime start, DateTime end) {
    final startDay = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);
    final daysCount = endDay.difference(startDay).inDays + 1;
    final washers = availableWashers;
    final result = <String, double>{};
    for (final w in washers) {
      result[w.name] = 0.0;
    }

    double sumDaily = 0.0;
    for (final w in washers) {
      double earned = 0.0;
      for (int i = 0; i < daysCount; i++) {
        final d = startDay.add(Duration(days: i));
        earned += getWasherCommissionForDate(w.id, d);
      }
      result[w.name] = earned;
      sumDaily += earned;
    }

    if (sumDaily > 0.01) {
      return result;
    }

    final rangePool = getCommissionPoolForDateRange(start, end);
    if (rangePool > 0.01 && washers.isNotEmpty) {
      final perWasher = rangePool / washers.length;
      for (final w in washers) {
        result[w.name] = perWasher;
      }
    }
    return result;
  }

  bool isPeriodCommissionPaid(DateTime start, DateTime end) {
    final startDay = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);
    return _monthlyCommissionPayouts.any((p) {
      final pStart = DateTime(p.periodStartDate.year, p.periodStartDate.month, p.periodStartDate.day);
      final pEnd = DateTime(p.periodEndDate.year, p.periodEndDate.month, p.periodEndDate.day);
      return (pStart.isAtSameMomentAs(startDay) && pEnd.isAtSameMomentAs(endDay)) ||
          (p.periodStartDate.year == start.year &&
              p.periodStartDate.month == start.month &&
              p.periodEndDate.year == end.year &&
              p.periodEndDate.month == end.month &&
              start.day == 1 &&
              end.day >= 28);
    });
  }

  MonthlyCommissionPayout? getPeriodCommissionPayout(DateTime start, DateTime end) {
    final startDay = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);
    for (final p in _monthlyCommissionPayouts) {
      final pStart = DateTime(p.periodStartDate.year, p.periodStartDate.month, p.periodStartDate.day);
      final pEnd = DateTime(p.periodEndDate.year, p.periodEndDate.month, p.periodEndDate.day);
      if ((pStart.isAtSameMomentAs(startDay) && pEnd.isAtSameMomentAs(endDay)) ||
          (p.periodStartDate.year == start.year &&
              p.periodStartDate.month == start.month &&
              p.periodEndDate.year == end.year &&
              p.periodEndDate.month == end.month &&
              start.day == 1 &&
              end.day >= 28)) {
        return p;
      }
    }
    return null;
  }

  Future<MonthlyCommissionPayout> disburseMonthlyCommission({
    required DateTime startDate,
    required DateTime endDate,
    required String periodLabel,
    required String adminName,
    String? notes,
  }) async {
    final startDay = DateTime(startDate.year, startDate.month, startDate.day);
    final endDay = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);
    final pool = getCommissionPoolForDateRange(startDay, endDay);
    final washerShares = getWasherCommissionsForDateRange(startDay, endDay);
    final now = DateTime.now();

    final payout = MonthlyCommissionPayout(
      id: 'mcp-${now.year}-${now.month}-${now.millisecondsSinceEpoch.toString().substring(7)}',
      periodStartDate: startDay,
      periodEndDate: endDay,
      periodLabel: periodLabel,
      disbursedAt: now,
      disbursedBy: adminName,
      totalAmountETB: pool,
      washerPayouts: washerShares,
      notes: notes,
    );

    _monthlyCommissionPayouts.insert(0, payout);

    for (int offset = 0; offset <= 4; offset++) {
      final wNow = now.subtract(Duration(days: offset * 7));
      final wMonday = wNow.subtract(Duration(days: wNow.weekday - 1));
      if (!wMonday.isBefore(startDay) && !wMonday.isAfter(endDay)) {
        _paidWeeklyCommissionWeekOffsets.add(offset);
      }
    }

    logStaffAction(
      staffName: adminName,
      role: UserRole.admin,
      category: StaffActionCategory.adminGovernance,
      title: 'Washer Commission Disbursed • ${pool.toStringAsFixed(0)} ETB ($periodLabel)',
      stepTrail: [
        'Period: $periodLabel',
        'Commission Pool: ${pool.toStringAsFixed(0)} ETB',
        'Eligible Washers: ${washerShares.length} members',
        'Disbursed by Admin $adminName',
      ],
      relatedEntityId: payout.id,
      actualCollectedPrice: pool,
      mentorInsight: 'Washer commission payout executed for $periodLabel. Washer ledger updated.',
      metadata: {'payoutId': payout.id, 'pool': pool, 'washers': washerShares.length},
    );

    notifyListeners();
    return payout;
  }

  // --- Live Staff Telemetry & Event Stream (Super AI Live Audit) ---
  final List<StaffActionEvent> _recentStaffActions = [];
  List<StaffActionEvent> get recentStaffActions => List.unmodifiable(_recentStaffActions);

  void logStaffAction({
    required String staffName,
    required UserRole role,
    required StaffActionCategory category,
    required String title,
    required List<String> stepTrail,
    String? relatedEntityId,
    String? anomalyWarning,
    bool isPotentialMistake = false,
    double? catalogStandardPrice,
    double? actualCollectedPrice,
    double? discountAmount,
    bool isNegotiatedPrice = false,
    String? mentorInsight,
    String? coachingScript,
    Map<String, dynamic> metadata = const {},
    Map<String, dynamic>? devStatePayload,
  }) {
    String computedInsight = mentorInsight ?? '';
    String computedCoaching = coachingScript ?? '';

    if (computedInsight.isEmpty) {
      if (isPotentialMistake) {
        computedInsight = '⚠️ Anomaly Detected: ${anomalyWarning ?? "Staff oversight flagged"}';
        computedCoaching = 'Review action: ${anomalyWarning ?? "Ensure operational compliance."}';
      } else if (isNegotiatedPrice) {
        final disc = discountAmount ?? ((catalogStandardPrice ?? 0) - (actualCollectedPrice ?? 0));
        computedInsight = '🏷️ Negotiated Price Used (-${disc.toStringAsFixed(0)} ETB discount off catalog rate).';
        computedCoaching = 'Verify customer frequent status before approving custom rate.';
      } else if (category == StaffActionCategory.adminGovernance) {
        computedInsight = '🛡️ Master Administrative Configuration modified and saved to cloud.';
      } else if (category == StaffActionCategory.shiftHandover) {
        computedInsight = '🔒 Shift custody transition recorded.';
      } else if (category == StaffActionCategory.inventoryAction) {
        computedInsight = '📦 Storeroom consumable stock updated.';
      } else {
        computedInsight = '✅ Operational action executed normally.';
      }
    }

    final event = StaffActionEvent(
      id: 'EVT-${DateTime.now().millisecondsSinceEpoch}-${_recentStaffActions.length}',
      timestamp: DateTime.now(),
      staffName: staffName.trim().isNotEmpty ? staffName.trim() : (activeStaffFullName ?? role.displayName),
      role: role,
      category: category,
      title: title,
      stepTrail: stepTrail,
      relatedEntityId: relatedEntityId,
      anomalyWarning: anomalyWarning,
      isPotentialMistake: isPotentialMistake,
      catalogStandardPrice: catalogStandardPrice,
      actualCollectedPrice: actualCollectedPrice,
      discountAmount: discountAmount,
      isNegotiatedPrice: isNegotiatedPrice,
      mentorInsight: computedInsight,
      coachingScript: computedCoaching.isNotEmpty ? computedCoaching : null,
      metadata: metadata,
      devStatePayload: devStatePayload ?? metadata,
    );

    _recentStaffActions.insert(0, event);
    if (_recentStaffActions.length > 200) {
      _recentStaffActions.removeLast();
    }
    notifyListeners();
    _repository.saveStaffActions(_recentStaffActions).catchError((e) {
      debugPrint('Failed to save staff action telemetry: $e');
    });
  }

  // --- Station Pulse & Autonomous Vitals (Super AI) ---
  // Same money service as the Admin overview: today's sales (paid day), tips left out.
  double get todayGrossRevenue => todayTotals.grossRevenue - todayTotals.tips;

  double get averageTurnaroundMinutes {
    final now = DateTime.now();
    final completed = _bookings.where((b) =>
      b.status == WashStatus.completed &&
      b.completedAt != null &&
      b.createdAt.year == now.year &&
      b.createdAt.month == now.month &&
      b.createdAt.day == now.day
    ).toList();
    if (completed.isEmpty) return 24.0; // Benchmark default
    double totalMins = 0;
    for (final b in completed) {
      final diff = b.completedAt!.difference(b.createdAt).inMinutes;
      totalMins += diff > 0 ? diff : 15;
    }
    return (totalMins / completed.length).clamp(5.0, 120.0);
  }

  double get todayComplianceScore {
    if (_recentStaffActions.isEmpty) return 100.0;
    final mistakeCount = _recentStaffActions.where((a) => a.isPotentialMistake).length;
    final score = 100.0 - (mistakeCount * 5.0);
    return score.clamp(50.0, 100.0);
  }

  String get activeBaysSummary {
    final live = bays;
    final occupied = live.where((b) => b.isOccupied).length;
    return '$occupied/${live.length}';
  }

  String? get autonomousOperationalInsight {
    final mistakes = _recentStaffActions.where((a) => a.isPotentialMistake).toList();
    if (mistakes.isNotEmpty) {
      final m = mistakes.first;
      return 'Staff Coaching Alert: ${m.staffName} on ${m.title} — ${m.anomalyWarning ?? "Please review compliance."}';
    }
    final negotiated = _recentStaffActions.where((a) => a.isNegotiatedPrice).toList();
    if (negotiated.length >= 3) {
      final totalDisc = negotiated.fold<double>(0.0, (acc, a) => acc + a.effectiveDiscount);
      return 'Discount Trend: ${negotiated.length} custom discounts applied today totaling -${totalDisc.toStringAsFixed(0)} ETB. Monitor station margin policies.';
    }
    return 'Station Vitals: All operational workflows (Vehicle, Carpet, Retail, Showers) operating within standard compliance tolerances.';
  }

  /// Direct In-Super-AI Correction: Admin fixes staff mistake on a Booking
  Future<bool> correctBookingRecord({
    required String bookingId,
    String? newPlate,
    String? newCustomerName,
    String? newCustomerPhone,
    CarType? newCarType,
    double? newPrice,
    PaymentMethod? newPaymentMethod,
    String? newTransactionReference,
    BayType? newBay,
    String? newWasherId,
    String? newWasherName,
    WashStatus? newStatus,
    double? newCarpetArea,
    required String adminName,
    String? reason,
  }) async {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return false;

    final old = _bookings[idx];
    final steps = <String>[];

    String plate = old.licensePlate;
    if (newPlate != null && newPlate.trim().isNotEmpty && newPlate.trim() != old.licensePlate) {
      steps.add('Plate: ${old.licensePlate} -> ${newPlate.trim()}');
      plate = newPlate.trim();
    }

    String customerName = old.customerName;
    if (newCustomerName != null && newCustomerName.trim().isNotEmpty && newCustomerName.trim() != old.customerName) {
      steps.add('Customer: ${old.customerName} -> ${newCustomerName.trim()}');
      customerName = newCustomerName.trim();
    }

    String phone = old.customerPhone;
    if (newCustomerPhone != null && newCustomerPhone.trim().isNotEmpty && newCustomerPhone.trim() != old.customerPhone) {
      steps.add('Phone: ${old.customerPhone} -> ${newCustomerPhone.trim()}');
      phone = newCustomerPhone.trim();
    }

    CarType carType = old.carType;
    if (newCarType != null && newCarType != old.carType) {
      steps.add('Car Type: ${old.carType.displayName} -> ${newCarType.displayName}');
      carType = newCarType;
    }

    double price = old.totalPrice;
    if (newPrice != null && (newPrice - old.totalPrice).abs() > 0.01) {
      steps.add('Price: ${old.totalPrice} ETB -> $newPrice ETB');
      price = newPrice;
    }

    PaymentMethod payMethod = old.payment.method;
    String? ref = old.payment.transactionRef;
    double payAmount = old.payment.amount > 0 ? old.payment.amount : price;

    if (newPaymentMethod != null && newPaymentMethod != old.payment.method) {
      steps.add('Payment: ${old.payment.method.name} -> ${newPaymentMethod.name}');
      payMethod = newPaymentMethod;
    }

    if (newTransactionReference != null && newTransactionReference.trim() != (old.payment.transactionRef ?? '')) {
      steps.add('Ref: ${old.payment.transactionRef ?? "none"} -> ${newTransactionReference.trim()}');
      ref = newTransactionReference.trim();
    }

    BayType? bay = old.assignedBay;
    if (newBay != null && newBay != old.assignedBay) {
      steps.add('Bay: ${old.assignedBay?.name ?? "unassigned"} -> ${newBay.name}');
      bay = newBay;
    }

    String? washerId = old.assignedWasherId;
    String? washerName = old.assignedWasherName;
    if (newWasherId != null && newWasherId != old.assignedWasherId) {
      steps.add('Washer: ${old.assignedWasherName ?? "unassigned"} -> ${newWasherName ?? newWasherId}');
      washerId = newWasherId;
      washerName = newWasherName;
    }

    WashStatus status = old.status;
    if (newStatus != null && newStatus != old.status) {
      steps.add('Status: ${old.status.name} -> ${newStatus.name}');
      status = newStatus;
    }

    double? carpetArea = old.carpetAreaSqMeters;
    if (newCarpetArea != null && newCarpetArea > 0 && newCarpetArea != old.carpetAreaSqMeters) {
      steps.add('Carpet Area: ${old.carpetAreaSqMeters ?? 0}m² -> ${newCarpetArea}m²');
      carpetArea = newCarpetArea;
    }

    final updatedPayment = old.payment.copyWith(
      amount: newPrice ?? payAmount,
      method: payMethod,
      transactionRef: ref,
    );

    final updatedBooking = old.copyWith(
      licensePlate: plate,
      customerName: customerName,
      customerPhone: phone,
      carType: carType,
      customTotalPrice: price,
      payment: updatedPayment,
      assignedBay: bay,
      assignedWasherId: washerId,
      assignedWasherName: washerName,
      // A correction to one washer replaces the whole assigned list.
      assignedWasherIds: washerId != old.assignedWasherId && washerId != null ? [washerId] : null,
      status: status,
      carpetAreaSqMeters: carpetArea,
    );

    _bookings[idx] = updatedBooking;

    logStaffAction(
      staffName: adminName,
      role: UserRole.admin,
      category: StaffActionCategory.adminCorrection,
      title: 'Admin Corrected Booking #${bookingId.length > 8 ? bookingId.substring(bookingId.length - 8) : bookingId}',
      stepTrail: steps.isNotEmpty ? steps : ['Admin reviewed and confirmed booking without modifications'],
      relatedEntityId: bookingId,
      metadata: {
        'bookingId': bookingId,
        'plate': plate,
        'price': price,
        'method': payMethod.name,
        'reason': reason ?? 'Administrative data correction',
      },
    );

    notifyListeners();
    return true;
  }

  /// Direct In-Super-AI Correction: Admin fixes staff mistake on a Retail Sale
  Future<bool> correctRetailSaleRecord({
    required String saleId,
    int? newQuantity,
    double? newTotalAmount,
    PaymentMethod? newPaymentMethod,
    String? newReference,
    required String adminName,
    String? reason,
  }) async {
    final idx = _retailSales.indexWhere((s) => s.id == saleId);
    if (idx == -1) return false;

    final old = _retailSales[idx];
    final steps = <String>[];

    int qty = old.quantity;
    if (newQuantity != null && newQuantity > 0 && newQuantity != old.quantity) {
      steps.add('Quantity: ${old.quantity} -> $newQuantity');
      final diff = newQuantity - old.quantity;
      final corrDesk = old.recordedByRole == 'operationalManager' || old.recordedByRole == 'manager' ? 'manager' : 'cashier';
      if (diff > 0) {
        final availNow = retailOnDesk(corrDesk, old.itemId);
        await _takeFromDeskCard(corrDesk, old.itemId, diff < availNow ? diff : availNow);
      } else if (diff < 0) {
        await _giveBackToDeskCard(corrDesk, old.itemId, -diff);
      }
      qty = newQuantity;
    }

    double total = old.totalAmount;
    if (newTotalAmount != null && newTotalAmount > 0 && (newTotalAmount - old.totalAmount).abs() > 0.01) {
      steps.add('Total: ${old.totalAmount} ETB -> $newTotalAmount ETB');
      total = newTotalAmount;
    }

    PaymentMethod method = old.paymentMethod;
    if (newPaymentMethod != null && newPaymentMethod != old.paymentMethod) {
      steps.add('Method: ${old.paymentMethod.name} -> ${newPaymentMethod.name}');
      method = newPaymentMethod;
    }

    String? ref = old.transactionRef;
    if (newReference != null && newReference.trim() != (old.transactionRef ?? '')) {
      steps.add('Ref: ${old.transactionRef ?? "none"} -> ${newReference.trim()}');
      ref = newReference.trim();
    }

    _retailSales[idx] = old.copyWith(
      quantity: qty,
      totalAmount: total,
      paymentMethod: method,
      transactionRef: ref,
    );

    logStaffAction(
      staffName: adminName,
      role: UserRole.admin,
      category: StaffActionCategory.adminCorrection,
      title: 'Admin Corrected Retail Sale #${saleId.length > 8 ? saleId.substring(saleId.length - 8) : saleId}',
      stepTrail: steps.isNotEmpty ? steps : ['Reviewed without change'],
      relatedEntityId: saleId,
      metadata: {'saleId': saleId, 'total': total, 'reason': reason ?? 'Admin retail correction'},
    );

    notifyListeners();
    return true;
  }

  /// Direct In-Super-AI Correction: Admin fixes staff mistake on a Shower Record
  Future<bool> correctShowerRecord({
    required String recordId,
    int? newUserCount,
    double? newTotalAmount,
    PaymentMethod? newPaymentMethod,
    String? newReference,
    required String adminName,
    String? reason,
  }) async {
    final idx = _showerRecords.indexWhere((s) => s.id == recordId);
    if (idx == -1) return false;

    final old = _showerRecords[idx];
    final steps = <String>[];

    int users = old.userCount;
    if (newUserCount != null && newUserCount > 0 && newUserCount != old.userCount) {
      steps.add('Users: ${old.userCount} -> $newUserCount');
      users = newUserCount;
    }

    double total = old.totalAmount;
    if (newTotalAmount != null && newTotalAmount > 0 && (newTotalAmount - old.totalAmount).abs() > 0.01) {
      steps.add('Total: ${old.totalAmount} ETB -> $newTotalAmount ETB');
      total = newTotalAmount;
    }

    PaymentMethod method = old.paymentMethod;
    if (newPaymentMethod != null && newPaymentMethod != old.paymentMethod) {
      steps.add('Method: ${old.paymentMethod.name} -> ${newPaymentMethod.name}');
      method = newPaymentMethod;
    }

    String? ref = old.transactionRef;
    if (newReference != null && newReference.trim() != (old.transactionRef ?? '')) {
      steps.add('Ref: ${old.transactionRef ?? "none"} -> ${newReference.trim()}');
      ref = newReference.trim();
    }

    _showerRecords[idx] = old.copyWith(
      userCount: users,
      totalAmount: total,
      paymentMethod: method,
      transactionRef: ref,
    );

    logStaffAction(
      staffName: adminName,
      role: UserRole.admin,
      category: StaffActionCategory.adminCorrection,
      title: 'Admin Corrected Shower Record #${recordId.length > 8 ? recordId.substring(recordId.length - 8) : recordId}',
      stepTrail: steps.isNotEmpty ? steps : ['Reviewed without change'],
      relatedEntityId: recordId,
      metadata: {'recordId': recordId, 'total': total, 'reason': reason ?? 'Admin shower correction'},
    );

    notifyListeners();
    try {
      await _repository.upsertShowerRecord(_showerRecords[idx]);
    } catch (e) {
      debugPrint('Failed to save shower records after admin correction: $e');
    }
    return true;
  }

  int get availableBaysCount {
    return bays.where((b) => b.type != BayType.mobileVan && b.isVacant).length;
  }

  bool get isMobileVanAvailable {
    final van = _bays.firstWhere(
      (b) => b.type == BayType.mobileVan,
      orElse: () => const StationBay(type: BayType.mobileVan),
    );
    return van.isVacant;
  }

  List<StaffMember> get availableWashers {
    // Only staff saved as Washer (older Lead Detailer records are read as Washer).
    return _staff.where((s) => s.isWasher).toList();
  }

  // --- Cross-Device Station Synchronization Engine ---
  Timer? _stationHeartbeatTimer;
  bool _isSyncing = false;
  String _lastKnownClosingSyncFingerprint = '';
  String _lastKnownBookingSyncFingerprint = '';
  DateTime? _lastMasterConfigSync;

  bool _isTestEnvironment() {
    try {
      final binding = WidgetsBinding.instance.runtimeType.toString();
      return binding.contains('Test') || binding.contains('Automated');
    } catch (_) {
      // No binding at all: the app always starts one first (main.dart), so this is a plain
      // unit test; no background sync may run there (it would race with the test).
      return true;
    }
  }

  // Change signal: the last counters seen per area; null until the first read.
  Map<String, int>? _seenChanges;
  _AppResumeWatcher? _resumeWatcher;

  void startStationSync({bool forceEvenInTest = false}) {
    if (!forceEvenInTest && _isTestEnvironment()) return;
    _stationHeartbeatTimer?.cancel();
    _stationHeartbeatTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      syncStationState();
    });
    // A phone that was asleep or in another tab catches up the moment it is used again
    // (browsers slow down timers in the background).
    if (_resumeWatcher == null) {
      try {
        final watcher = _AppResumeWatcher(() => syncStationState(force: true));
        WidgetsBinding.instance.addObserver(watcher); // throws where no binding runs (plain tests)
        _resumeWatcher = watcher;
      } catch (_) {}
    }
  }

  void stopStationSync() {
    _stationHeartbeatTimer?.cancel();
    _stationHeartbeatTimer = null;
    if (_resumeWatcher != null) {
      try {
        WidgetsBinding.instance.removeObserver(_resumeWatcher!);
      } catch (_) {}
      _resumeWatcher = null;
    }
  }

  /// The activity log from the server (only new rows after the first read). Keeps this
  /// phone's own list when the server gives nothing (desks cannot read others' actions).
  Future<bool> _reloadStaffActions() async {
    try {
      final actions = await _repository.getStaffActions();
      if (actions.isEmpty) return false;
      final ids = {for (final a in actions) a.id};
      final mine = _recentStaffActions.where((a) => !ids.contains(a.id));
      final merged = [...actions, ...mine]..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      _recentStaffActions
        ..clear()
        ..addAll(merged.take(200));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Reloads just the data of the areas another device changed. True when something was read.
  Future<bool> _reloadChangedAreas(Set<String> areas) async {
    var read = false;
    if (areas.contains('desk_cards')) {
      await loadRetailDesk();
      // A confirmed return that could not be put back while saves were waiting (offline):
      // put it back now that the queue is empty (the server claim stops a double return).
      if (_repository.pendingWriteCount == 0 &&
          retailDeskLines.any((l) => l.isConfirmed && !l.returnApplied && l.qtyReturned > 0)) {
        await _applyPendingRetailReturns(reload: false);
      }
      read = true;
    }
    if (areas.contains('money')) {
      await loadShowerBatches();
    }
    // Activity log (its own table and area): only the Admin and the Accountant read it.
    if ((areas.contains('activity') || areas.contains('settings')) &&
        (_currentRole == UserRole.admin || _currentRole == UserRole.accountant)) {
      if (await _reloadStaffActions()) read = true;
    }
    if (areas.contains('credit')) {
      await loadCreditData();
      read = true;
    }
    if (areas.contains('store')) {
      await loadStockPurchases();
      await loadStoreRequests();
      await _loadRetailItemsTable();
      // Store movements (their own table): only the rows added since the last read.
      try {
        _stockTransactions = List.from(await _repository.getStockTransactions());
      } catch (_) {}
      // Store items (their own table).
      try {
        final consumables = await _repository.getConsumables();
        if (consumables.isNotEmpty) _consumables = List.from(consumables);
      } catch (_) {}
      read = true;
    }
    if (areas.contains('money')) {
      // While saves still wait to be sent, entries made on this phone are kept even if the
      // server does not have them yet (they would vanish until the queue is sent).
      final waiting = _repository.pendingWriteCount > 0;
      try {
        final showers = await _repository.getShowerRecords();
        final known = showers.map((x) => x.id).toSet();
        final localOnly = waiting ? _showerRecords.where((x) => !known.contains(x.id)).toList() : const <ShowerRecord>[];
        _showerRecords
          ..clear()
          ..addAll([...localOnly, ...showers]);
      } catch (_) {}
      try {
        final sales = await _repository.getRetailSales();
        final known = sales.map((x) => x.id).toSet();
        final localOnly = waiting ? _retailSales.where((x) => !known.contains(x.id)).toList() : const <RetailSaleRecord>[];
        _retailSales
          ..clear()
          ..addAll([...localOnly, ...sales]);
      } catch (_) {}
      await _loadPettyCashExpenses();
      await _loadBankDeposits();
      await loadHeldCash();
      await loadPendingTransfers();
      await loadTipSheets(force: true);
      await _refreshTodayDisbursements(); // commission payouts recorded on another phone
      // An open month card: refresh its small lists now (transfers, monthly expenses);
      // the month's cars reload the next time the card is opened.
      if (_washerMonthKey != null) {
        try {
          final end = DateTime(_payrollTo.year, _payrollTo.month, _payrollTo.day, 23, 59, 59);
          _monthTransfers = await _repository.getAccountTransfersInRange(_payrollFrom, end.add(const Duration(seconds: 1)));
          _monthExpenses = await _repository.getMonthlyExpenses(_payrollFrom, _payrollTo);
        } catch (_) {}
        _washerMonthKey = null;
      }
      read = true;
    }
    if (areas.contains('settings')) {
      // Store items, stock movements, the activity log and staff logins live in this area.
      try {
        final consumables = await _repository.getConsumables();
        if (consumables.isNotEmpty) _consumables = List.from(consumables);
      } catch (_) {}
      try {
        _stockTransactions = List.from(await _repository.getStockTransactions());
      } catch (_) {}
      try {
        final creds = await _repository.getStaffCredentials();
        if (creds.isNotEmpty) _credentials = _deduplicateCredentials(creds);
      } catch (_) {}
      read = true;
    }
    if (areas.contains('approvals') && (_currentRole == UserRole.admin || _currentRole == UserRole.accountant)) {
      await _loadDeletedRecords();
      await _loadPendingApprovals();
      read = true;
    }
    return read;
  }

  /// The areas whose counters moved since the last check (empty on the first read);
  /// null when the counters cannot be read (then the old checks run).
  Future<Set<String>?> _changedAreas() async {
    Map<String, int>? now;
    try {
      now = await _repository.getStationChanges();
    } catch (_) {
      now = null;
    }
    if (now == null || now.isEmpty) return null;
    final before = _seenChanges;
    _seenChanges = now;
    if (before == null) return <String>{};
    return {for (final e in now.entries) if (before[e.key] != e.value) e.key};
  }

  Future<void> syncStationState({bool force = false}) async {
    if (_isSyncing && !force) return;
    _isSyncing = true;
    try {
      // Send saves that were made while the internet was down (staff only).
      if (_repository.pendingWriteCount > 0) {
        final sent = await _repository.flushPendingWrites();
        if (sent > 0) {
          force = true;
          notifyListeners();
        }
      }

      // Customers (not signed in): bays + queue from the station_status RPC (cached 20 s).
      if (_currentRole == UserRole.customer && _repository.currentStaffSession == null) {
        final snapshot = await _repository.getPublicQueueSnapshot();
        if (snapshot != null) {
          _publicQueueSnapshot = snapshot;
          _bays = await _repository.getBays();
          notifyListeners();
        }
      }

      // Once a station day: cars left unfinished before midnight move to this morning.
      final stationToday = StationTime.dayOf(DateTime.now());
      if (_lastMidnightSweepDay != stationToday && _bookings.isNotEmpty && _repository.currentStaffSession != null && !_isTestEnvironment()) {
        _lastMidnightSweepDay = stationToday;
        if (await postponeUnfinishedFromEarlierDays() > 0) notifyListeners();
      }

      bool needRefreshClosings = force;
      bool needRefreshBookings = force;
      bool needRefreshOthers = false;

      // Change signal: reload only the areas another device changed.
      final changed = await _changedAreas();
      if (changed != null) {
        if (changed.contains('bookings')) needRefreshBookings = true;
        if (changed.contains('closings')) needRefreshClosings = true;
        if (changed.any((a) => const ['desk_cards', 'store', 'money', 'settings', 'approvals', 'credit'].contains(a))) {
          needRefreshOthers = true;
        }
      } else if (!force) {
        final stamps = await _repository.checkStationSyncTimestamps();
        final closingFingerprint = '${stamps['closingId']}_${stamps['closingClosedAt']}_${stamps['closingNotes']}';
        final bookingFingerprint = '${stamps['bookingId']}_${stamps['bookingStatus']}_${stamps['bookingUpdatedAt']}';

        if (closingFingerprint != _lastKnownClosingSyncFingerprint && closingFingerprint != '__') {
          needRefreshClosings = true;
          _lastKnownClosingSyncFingerprint = closingFingerprint;
        }
        if (bookingFingerprint != _lastKnownBookingSyncFingerprint && bookingFingerprint != '__') {
          needRefreshBookings = true;
          _lastKnownBookingSyncFingerprint = bookingFingerprint;
        }
      }

      bool stateChanged = false;

      // 0. Today's commission payout records (tiny, filtered query; staff only). With the
      // change signal they are read only when money changed.
      if (_currentRole != UserRole.customer && (changed == null || force || needRefreshOthers || needRefreshBookings)) {
        final before = _todayDisbursements.values.map((d) => '${d.id}:${d.poolAmount}').join(',') +
            _shiftAttendance.entries.map((e) => '${e.key}=${e.value}').join(',');
        await _refreshTodayDisbursements();
        await _refreshShiftAttendance();
        await _refreshMissedCars();
        final after = _todayDisbursements.values.map((d) => '${d.id}:${d.poolAmount}').join(',') +
            _shiftAttendance.entries.map((e) => '${e.key}=${e.value}').join(',');
        if (before != after) stateChanged = true;
      }

      // 1. Refresh Daily Financial Closings & Shift Handover OTPs
      if (needRefreshClosings) {
        try {
          final cloudClosings = await _repository.getDailyFinancialClosings();
          if (cloudClosings.isNotEmpty) {
            _dailyFinancialClosings
              ..clear()
              ..addAll(cloudClosings);
            stateChanged = true;

            // Check if there is an unaccepted handover from cashier/manager to alert the receiver
            final pendingCashier = pendingCashierHandover;
            final pendingAdmin = pendingCashierAdminHandover;
            if (pendingCashier != null) {
              _hasNewCashierClosingAlert = true;
              _latestClosingAlert = pendingCashier;
            } else if (pendingAdmin != null) {
              _hasNewCashierClosingAlert = true;
              _latestClosingAlert = pendingAdmin;
            } else {
              _hasNewCashierClosingAlert = false;
              _latestClosingAlert = null;
            }
          }
        } catch (e) {
          debugPrint('Sync closings error: $e');
        }
      }

      // 2. Refresh Wash Bookings & Bays
      if (needRefreshBookings) {
        try {
          // Only the cars that changed (a full read when forced, e.g. the app comes back).
          await _loadBookings(full: force);
          _syncOnlineBookingAlerts(_bookings);
          stateChanged = true;
        } catch (e) {
          debugPrint('Sync bookings error: $e');
        }

        try {
          final cloudBays = await _repository.getBays();
          _bays = List.from(cloudBays);
          stateChanged = true;
        } catch (e) {
          debugPrint('Sync bays error: $e');
        }
      }

      // 3. Periodic or Forced Master Config & Storeroom / Shower / Telemetry Sync (every 60s or on force)
      // With the change signal: when an area moved, plus a safety pass every 5 minutes.
      // Without it (SQL not run yet): every 60 seconds, as before.
      final now = DateTime.now();
      final masterEvery = changed == null ? 60 : 300;
      final shouldSyncMaster = force ||
          _lastMasterConfigSync == null ||
          now.difference(_lastMasterConfigSync!).inSeconds >= masterEvery;
      // Only the areas that moved, when the full pass is not due.
      if (!shouldSyncMaster && changed != null && changed.isNotEmpty) {
        if (await _reloadChangedAreas(changed)) stateChanged = true;
      }
      if (shouldSyncMaster) {
        _lastMasterConfigSync = now;
        try {
          final showers = await _repository.getShowerRecords();
          // An empty list is real when nothing waits to be saved (the last entry was deleted).
          if (showers.isNotEmpty || _repository.pendingWriteCount == 0) {
            _showerRecords
              ..clear()
              ..addAll(showers);
            stateChanged = true;
          }
        } catch (_) {}

        if (await _loadPettyCashExpenses()) stateChanged = true;
        if (await _loadBankDeposits()) stateChanged = true;
        await loadHeldCash();
        await loadPendingTransfers();
        await loadRetailDesk();
        // After this phone's own queue was sent (reconnect), put back confirmed returns now.
        if (_repository.pendingWriteCount == 0 &&
            retailDeskLines.any((l) => l.isConfirmed && !l.returnApplied && l.qtyReturned > 0)) {
          await _applyPendingRetailReturns(reload: false);
        }
        await loadStockPurchases();
        await loadStoreRequests();
        await loadShowerBatches();
        await loadCreditData();
        if (_currentRole == UserRole.admin || _currentRole == UserRole.accountant) {
          await _loadDeletedRecords();
          await _loadPendingApprovals();
          stateChanged = true;
        }

        if (_currentRole == UserRole.admin || _currentRole == UserRole.accountant) {
          if (await _reloadStaffActions()) stateChanged = true;
        }

        try {
          final assets = await _repository.getFixedAssets();
          if (assets.isNotEmpty) {
            _fixedAssets = List.from(assets);
            stateChanged = true;
          }
        } catch (_) {}

        try {
          final consumables = await _repository.getConsumables();
          if (consumables.isNotEmpty) {
            _consumables = List.from(consumables);
            stateChanged = true;
          }
        } catch (_) {}

        try {
          final handovers = await _repository.getDailyHandovers();
          _dailyHandovers = List.from(handovers);
          stateChanged = true;
        } catch (_) {}

        try {
          final stockTxs = await _repository.getStockTransactions();
          _stockTransactions = List.from(stockTxs);
          stateChanged = true;
        } catch (_) {}

        try {
          final loadedRetailSales = await _repository.getRetailSales();
          if (loadedRetailSales.isNotEmpty || _repository.pendingWriteCount == 0) {
            _retailSales
              ..clear()
              ..addAll(loadedRetailSales);
            stateChanged = true;
          }
        } catch (_) {}

        try {
          final creds = await _repository.getStaffCredentials();
          if (creds.isNotEmpty) {
            _credentials = _deduplicateCredentials(creds);
            stateChanged = true;
          }
        } catch (_) {}

        try {
          final pkgs = await _repository.getPackages();
          if (pkgs.isNotEmpty) {
            _packages = List.from(pkgs);
            stateChanged = true;
          }
        } catch (_) {}

        try {
          final pricingConfig = await _repository.getPricingAndCommissionConfig();
          if (pricingConfig.isNotEmpty) {
            if (pricingConfig['loyalty'] is Map) _loyaltyRules = LoyaltyRules.fromJson(pricingConfig['loyalty']);
            final rawRetail = pricingConfig['retailItems'];
            if (rawRetail is List && rawRetail.isNotEmpty) {
              _retailItems = rawRetail
                  .whereType<Map>()
                  .map((e) => RetailItem.fromJson(Map<String, dynamic>.from(e)))
                  .toList();
              stateChanged = true;
            }
          }
        } catch (_) {}
        // The shop items table (when there) is the record for items and stock.
        if (await _loadRetailItemsTable()) stateChanged = true;
      }

      if (stateChanged) {
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Station sync heartbeat exception: $e');
    } finally {
      _isSyncing = false;
    }
  }

  @override
  void dispose() {
    stopStationSync();
    super.dispose();
  }

  // --- Actions ---

  Future<void> loadData() async {
    // The Gemini key no longer lives in browsers: wipe any copy saved by older versions.
    LocalStorageHelper.setString(LocalStorageHelper.keyGeminiApiKey, null);
    _loadDeletedIdsFromStorage();
    _isLoading = true;
    _errorMessage = null;
    _repository.clearClosingSyncError();
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getPackages(),
        _repository.getStaffMembers(),
        _repository.getBays(),
        _repository.getBookings(),
        _repository.getCommissionLogs(),
        _repository.getStaffCredentials(),
        _repository.getTikTokReels(),
        _repository.getFixedAssets(),
        _repository.getConsumables(),
        _repository.getDailyHandovers(),
        _repository.getStockTransactions(),
        _repository.getPricingAndCommissionConfig(),
      ]);
      _packages = List.from(results[0] as List<WashPackage>);
      _staff = List.from(results[1] as List<StaffMember>);
      _bays = List.from(results[2] as List<StationBay>);
      _bookings = List.from(results[3] as List<WashBooking>);
      _syncOnlineBookingAlerts(_bookings);
      _commissionLogs = List.from(results[4] as List<CommissionLog>);
      _credentials = _deduplicateCredentials(results[5] as List<StaffCredential>);
      final reels = results[6] as List<TikTokAdVideo>;
      if (reels.isNotEmpty) {
        _tiktokReels = List.from(reels);
      }
      final assets = results[7] as List<FixedAsset>;
      if (assets.isNotEmpty) {
        _fixedAssets = List.from(assets);
      }
      final consumables = results[8] as List<ConsumableItem>;
      if (consumables.isNotEmpty) {
        _consumables = List.from(consumables);
      }
      _dailyHandovers = List.from(results[9] as List<DailyHandover>);
      _stockTransactions = List.from(results[10] as List<StockTransaction>);
      await _loadSupplyRecipes();
      final pricingConfig = results[11] as Map<String, dynamic>;
      if (pricingConfig.isNotEmpty) {
        _carValetDeliveryFee = (pricingConfig['carValetDeliveryFee'] as num?)?.toDouble() ?? _carValetDeliveryFee;
        _carHomeDeliveryFee = (pricingConfig['carHomeDeliveryFee'] as num?)?.toDouble() ?? _carHomeDeliveryFee;
        _carpetHomeDeliveryFee = (pricingConfig['carpetHomeDeliveryFee'] as num?)?.toDouble() ?? _carpetHomeDeliveryFee;
        _carpetValetDeliveryFee = (pricingConfig['carpetValetDeliveryFee'] as num?)?.toDouble() ?? _carpetValetDeliveryFee;
        _carpetTypeAStationPrice = (pricingConfig['carpetTypeAPrice'] as num?)?.toDouble() ?? _carpetTypeAStationPrice;
        _carpetTypeBStationPrice = (pricingConfig['carpetTypeBPrice'] as num?)?.toDouble() ?? _carpetTypeBStationPrice;
        _teamCommissionRate = (pricingConfig['teamCommissionRate'] as num?)?.toDouble() ?? _teamCommissionRate;
        if (pricingConfig['loyalty'] is Map) _loyaltyRules = LoyaltyRules.fromJson(pricingConfig['loyalty']);
        final rawRetail = pricingConfig['retailItems'];
        if (rawRetail is List && rawRetail.isNotEmpty) {
          _retailItems = rawRetail
              .whereType<Map>()
              .map((e) => RetailItem.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      }
      // The shop items table (when there) is the record for items and stock.
      await _loadRetailItemsTable();

      try {
        final loadedRetailSales = await _repository.getRetailSales();
        _retailSales
          ..clear()
          ..addAll(loadedRetailSales);
      } catch (_) {}

      try {
        final closings = await _repository.getDailyFinancialClosings();
        _dailyFinancialClosings
          ..clear()
          ..addAll(closings);
        await _refreshTodayDisbursements();
        await _refreshShiftAttendance();
        await _refreshMissedCars();
        if (pendingCashierHandover == null &&
            pendingCashierAdminHandover == null &&
            pendingAdminNightHandover == null) {
          _hasNewCashierClosingAlert = false;
          _latestClosingAlert = null;
        }
      } catch (_) {}

      try {
        final hotline = await _repository.getCustomerPhoneBookingNumber();
        if (hotline.isNotEmpty) {
          _customerPhoneBookingNumber = hotline;
        }
      } catch (_) {}

      try {
        _customerFeedback = List.from(await _repository.getCustomerFeedback());
      } catch (_) {}

      try {
        final items = await _repository.getServiceItems();
        if (items.isNotEmpty) {
          _serviceItems = List.from(items);
        } else {
          _serviceItems = List.from(CarWashServiceItem.getInitialServiceItems());
        }
      } catch (_) {
        _serviceItems = List.from(CarWashServiceItem.getInitialServiceItems());
      }

      try {
        final txs = await _repository.getBankIncomingTransactions();
        _bankIncomingTransactions = List.from(txs);
        _sentinelConfig = await _repository.getSentinelConfig();
        _payGuardPhones = List.from(await _repository.getPayGuardPhones());
      } catch (_) {}

      try {
        final loadedShowers = await _repository.getShowerRecords();
        if (loadedShowers.isNotEmpty) {
          _showerRecords
            ..clear()
            ..addAll(loadedShowers);
        }
      } catch (_) {}

      await _loadPettyCashExpenses();
      await _loadBankDeposits();
      await _loadDeletedRecords();
      await _loadPendingApprovals();
      // Cash kept by a desk after closing (open ones; no photos).
      if (_currentRole != UserRole.customer) {
        await loadHeldCash();
        await loadPendingTransfers();
        await loadRetailDesk();
        await loadStockPurchases();
        await loadStoreRequests();
        await loadShowerBatches();
        await loadCreditData();
        await loadTipSheets();
        await _loadTippedBookings();
      }

      try {
        final loadedActions = await _repository.getStaffActions();
        if (loadedActions.isNotEmpty) {
          _recentStaffActions
            ..clear()
            ..addAll(loadedActions);
        }
      } catch (_) {}
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    startStationSync();
  }

  /// Customer books a new car wash
  /// "Cashier • Chaltu" when a desk agreed a price different from the standard one, else null.
  String? _negotiatedBy(double? price, double? standard) {
    if (price == null || standard == null || (price - standard).abs() <= 0.5) return null;
    if (_currentRole != UserRole.cashier && _currentRole != UserRole.manager && _currentRole != UserRole.admin) {
      return null;
    }
    return '${_currentRole.displayName} • ${_activeStaffFullName ?? _currentRole.displayName}';
  }

  /// Standard (catalog) price of a booking. Older bookings without a stored one: package price
  /// plus delivery fee for cars; custom-service bookings and carpets keep their booked price.
  double standardPriceFor(WashBooking b) {
    if (b.standardPrice != null && b.standardPrice! > 0) return b.standardPrice!;
    if (b.isCarpet || (b.selectedServices != null && b.selectedServices!.isNotEmpty)) return b.totalPrice;
    return b.package.getPriceFor(b.carType) + getDeliveryAddonFee(b.serviceType, isCarpet: false);
  }

  /// True when the booked price differs from the standard price.
  bool hasNegotiatedPrice(WashBooking b) => (b.totalPrice - standardPriceFor(b)).abs() > 0.5;

  /// Once washing has started (or it is paid), only the Admin may change the price.
  bool isPriceLocked(WashBooking b) {
    if (_currentRole == UserRole.admin) return false;
    return b.washStartedAt != null ||
        b.payment.isPaid ||
        b.status == WashStatus.washing ||
        b.status == WashStatus.drying ||
        b.status == WashStatus.completed ||
        b.status == WashStatus.readyForPickup;
  }

  // --- Order changed while washing (customer adds or drops services) ---

  /// A car being washed and not yet paid: the Cashier or Manager (or Admin) may change its order.
  bool canChangeOrderDuringWash(WashBooking b) {
    if (b.payment.isPaid || b.isCarpet || b.status == WashStatus.cancelled) return false;
    final started = b.washStartedAt != null ||
        b.status == WashStatus.washing ||
        b.status == WashStatus.drying ||
        b.status == WashStatus.completed ||
        b.status == WashStatus.readyForPickup;
    if (!started) return false;
    return _currentRole == UserRole.cashier || _currentRole == UserRole.manager || _currentRole == UserRole.admin;
  }

  /// Standard price of one service by name (0 when unknown).
  double _servicePriceByName(String name, CarType carType) {
    for (final i in _serviceItems) {
      if (i.name == name) return i.getPriceFor(carType);
    }
    return 0.0;
  }

  /// Compares the booked order with the new one. Checklist bookings change their service list;
  /// package bookings may switch package and add/remove single services on top (add-ons).
  OrderChangeQuote quoteOrderChange(WashBooking b, {WashPackage? package, required Set<String> services}) {
    final isChecklist = b.selectedServices != null && b.selectedServices!.isNotEmpty;
    final before = (isChecklist ? b.selectedServices! : (b.addOnServices ?? const <String>[])).toSet();
    final added = services.difference(before).toList()..sort();
    final removed = before.difference(services).toList()..sort();
    final newPkg = isChecklist ? b.package : (package ?? b.package);
    final pkgChanged = newPkg.id != b.package.id;
    final pkgDiff = pkgChanged ? newPkg.getPriceFor(b.carType) - b.package.getPriceFor(b.carType) : 0.0;
    var std = pkgDiff;
    for (final n in added) {
      std += _servicePriceByName(n, b.carType);
    }
    for (final n in removed) {
      std -= _servicePriceByName(n, b.carType);
    }
    return OrderChangeQuote(
      isChecklist: isChecklist,
      added: added,
      removed: removed,
      fromPackage: pkgChanged ? b.package : null,
      toPackage: pkgChanged ? newPkg : null,
      standardDelta: std,
      addedPrices: {for (final n in added) n: _servicePriceByName(n, b.carType)},
      removedPrices: {for (final n in removed) n: _servicePriceByName(n, b.carType)},
    );
  }

  /// Applies an order change during the wash. [changeAmount] is the price the desk agreed for the
  /// change (the standard difference by default, negotiable). New price = current price + change.
  Future<WashBooking> changeOrderDuringWash({
    required String bookingId,
    WashPackage? package,
    required Set<String> services,
    required double changeAmount,
  }) async {
    final b = _bookings.where((x) => x.id == bookingId).firstOrNull;
    if (b == null) throw StateError('Booking not found');
    if (!canChangeOrderDuringWash(b)) throw StateError(tr('orderChangeNotAllowed'));
    final q = quoteOrderChange(b, package: package, services: services);
    if (!q.hasChange) return b;

    final oldPrice = b.totalPrice;
    // A loyalty car pays its discount on the change too; the price before it follows the change.
    final loyaltyOn = b.loyaltyPercent > 0 && b.loyaltyBase != null;
    final paidChange = loyaltyOn ? (changeAmount * (100 - b.loyaltyPercent) / 100).roundToDouble() : changeAmount;
    final newBase = loyaltyOn ? ((b.loyaltyBase! + changeAmount) < 0 ? 0.0 : b.loyaltyBase! + changeAmount) : null;
    final newPrice = (oldPrice + paidChange) < 0 ? 0.0 : oldPrice + paidChange;
    final oldStd = standardPriceFor(b);
    final newStd = oldStd + q.standardDelta;
    final who = '${_currentRole.displayName} • ${_activeStaffFullName ?? _currentRole.displayName}';
    final now = DateTime.now();
    final hh = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final line = '$hh $who: ${q.describe()} • change ${changeAmount >= 0 ? '+' : ''}${changeAmount.toStringAsFixed(0)} ETB'
        '${(changeAmount - q.standardDelta).abs() > 0.5 ? ' (standard ${q.standardDelta >= 0 ? '+' : ''}${q.standardDelta.toStringAsFixed(0)})' : ''}'
        ' • ${oldPrice.toStringAsFixed(0)} → ${newPrice.toStringAsFixed(0)} ETB';

    final newPkg = q.toPackage ?? b.package;
    // 1. Package and price (the normal booking update; the desk price lock does not apply here).
    final afterPrice = await _repository.updateBookingDetails(
      bookingId: bookingId,
      package: newPkg,
      customTotalPrice: newPrice,
    );
    // 2. Services, add-ons, standard price, who agreed the price, and the change log.
    final updated = afterPrice.copyWith(
      selectedServices: q.isChecklist ? (services.toList()..sort()) : b.selectedServices,
      addOnServices: q.isChecklist ? b.addOnServices : (services.toList()..sort()),
      standardPrice: newStd,
      priceSetBy: ((newBase ?? newPrice) - newStd).abs() > 0.5 ? who : '',
      orderChanges: [...?b.orderChanges, line],
      loyaltyBase: newBase,
    );
    await _repository.saveBookingTeam(updated);

    final idx = _bookings.indexWhere((x) => x.id == bookingId);
    if (idx != -1) {
      final list = List<WashBooking>.from(_bookings);
      list[idx] = updated;
      _bookings = list;
    }
    logStaffAction(
      staffName: _activeStaffFullName ?? _currentRole.displayName,
      role: _currentRole,
      category: StaffActionCategory.vehicleBooking,
      title: 'Order changed during wash: ${b.licensePlate}',
      stepTrail: [line],
      relatedEntityId: bookingId,
      metadata: {
        'bookingId': bookingId,
        'added': q.added,
        'removed': q.removed,
        'standardDelta': q.standardDelta,
        'changeAmount': changeAmount,
        'oldPrice': oldPrice,
        'newPrice': newPrice,
      },
    );
    notifyListeners();
    return updated;
  }

  Future<WashBooking> bookNewWash({
    required String customerName,
    required String customerPhone,
    required ServiceType serviceType,
    required CarType carType,
    required String licensePlate,
    required WashPackage package,
    String? deliveryLocation,
    PaymentMethod paymentMethod = PaymentMethod.cash,
    DateTime? scheduledTime,
    bool isPhoneBooking = false,
    String? gpsCoordinates,
    bool isCarpet = false,
    String? carpetType,
    double? carpetAreaSqMeters,
    String? carpetDimensions,
    double? customTotalPrice,
    List<String>? selectedServices,
    double tipAmount = 0.0,
    String? assignedWasherId,
    String? assignedWasherName,
    List<String>? assignedWasherIds,
    double? standardPrice,
  }) async {
    final bookingId = isCarpet
        ? 'CPT-${(100 + _bookings.length + 1)}'
        : 'BSH-${(100 + _bookings.length + 1)}';
    final price = customTotalPrice ?? package.getPriceFor(carType);

    final newBooking = WashBooking(
      id: bookingId,
      // A desk's phone booking belongs to that desk (it collects the payment).
      ownerDesk: _myDesk,
      customerName: customerName,
      customerPhone: customerPhone,
      serviceType: serviceType,
      deliveryLocation: deliveryLocation,
      carType: carType,
      licensePlate: licensePlate.toUpperCase(),
      package: package,
      status: WashStatus.pending,
      assignedWasherId: assignedWasherId,
      assignedWasherName: assignedWasherName,
      assignedWasherIds: assignedWasherIds,
      payment: PaymentInfo(
        isPaid: false,
        method: paymentMethod,
        amount: price,
        tipAmount: tipAmount,
      ),
      createdAt: DateTime.now(),
      scheduledTime: scheduledTime,
      isPhoneBooking: isPhoneBooking,
      gpsCoordinates: gpsCoordinates,
      isCarpet: isCarpet,
      carpetType: carpetType,
      carpetAreaSqMeters: carpetAreaSqMeters,
      carpetDimensions: carpetDimensions,
      customTotalPrice: customTotalPrice,
      selectedServices: selectedServices,
      isOnlineBooking: !isPhoneBooking,
      standardPrice: standardPrice,
      priceSetBy: _negotiatedBy(customTotalPrice, standardPrice),
    );

    final created = await _repository.createBooking(newBooking);
    _activeTrackingBookingId = created.id;
    await _refreshBookingsAndBays();
    return created;
  }

  /// Cashier registers walk-in gate entry
  Future<WashBooking> registerWalkInGate({
    String? customerName,
    required String licensePlate,
    required String customerPhone,
    required CarType carType,
    required WashPackage package,
    BayType? assignedBay,
    String? washerId,
    String? washerName,
    List<String>? washerIds,
    required PaymentMethod paymentMethod,
    bool markPaid = false,
    String? transactionRef,
    String? receiptScreenshot,
    bool isPhoneBooking = false,
    bool isCarpet = false,
    String? carpetType,
    double? carpetAreaSqMeters,
    String? carpetDimensions,
    double? customTotalPrice,
    List<String>? selectedServices,
    double tipAmount = 0.0,
    ServiceType? serviceType,
    double? standardPrice,
    String? creditCustomerId,
    String? creditCustomerName,
  }) async {
    final bookingId = isCarpet
        ? 'CPT-${(100 + _bookings.length + 1)}'
        : 'BSH-${(100 + _bookings.length + 1)}';
    // Loyalty: a regular car pays its level's discount, negotiated price included (not carpets
    // or credit cars). The price before the discount is kept on the booking.
    final loyalty = (!isCarpet && (creditCustomerId == null || creditCustomerId.isEmpty))
        ? await _loyaltyForNewVisit(licensePlate)
        : null;
    final basePrice = customTotalPrice ?? package.getPriceFor(carType);
    final loyaltyOn = loyalty != null && loyalty.percent > 0;
    final price = loyaltyOn ? loyalty.discounted(basePrice) : basePrice;
    final finalName = (customerName != null && customerName.trim().isNotEmpty)
        ? customerName.trim()
        : isCarpet
            ? 'Carpet Client (${licensePlate.toUpperCase()})'
            : 'Walk-In (${licensePlate.toUpperCase()})';

    final newBooking = WashBooking(
      id: bookingId,
      // The desk that registers a car collects its payment (unless it transfers it).
      ownerDesk: _myDesk,
      customerName: finalName,
      customerPhone: customerPhone,
      serviceType: serviceType ?? (assignedBay == BayType.mobileVan ? ServiceType.atHomeMobile : ServiceType.walkInStation),
      carType: carType,
      licensePlate: licensePlate.toUpperCase(),
      package: package,
      status: WashStatus.pending, // Gate booked car enters active queue pending wash start
      assignedBay: assignedBay,
      assignedWasherId: washerId,
      assignedWasherName: washerName ?? 'Team Washers',
      assignedWasherIds: washerIds,
      payment: PaymentInfo(
        isPaid: markPaid,
        method: paymentMethod,
        amount: price,
        tipAmount: tipAmount,
        transactionRef: transactionRef,
        receiptScreenshot: receiptScreenshot,
        paidAt: markPaid ? DateTime.now() : null,
        creditCustomerId: creditCustomerId,
        creditCustomerName: creditCustomerName,
      ),
      createdAt: DateTime.now(),
      isPhoneBooking: isPhoneBooking,
      isCarpet: isCarpet,
      carpetType: carpetType,
      carpetAreaSqMeters: carpetAreaSqMeters,
      carpetDimensions: carpetDimensions,
      customTotalPrice: loyaltyOn ? price : customTotalPrice,
      selectedServices: selectedServices,
      isOnlineBooking: false,
      standardPrice: standardPrice,
      loyaltyLevel: loyalty?.level.name,
      loyaltyPercent: loyaltyOn ? loyalty.percent : 0,
      loyaltyBase: loyaltyOn ? basePrice : null,
      loyaltyWashes: loyalty?.washes,
      loyaltyMoney: loyalty?.money,
      priceSetBy: creditCustomerId != null
          ? 'Credit price • ${creditCustomerName ?? ''}'
          : _negotiatedBy(customTotalPrice, standardPrice),
    );

    final created = await _repository.createBooking(newBooking);
    await _refreshBookingsAndBays();
    if (markPaid) {
      _loyaltyCache.remove(loyaltyPlateKey(licensePlate));
      autoRecordDeskCommission(currentCommissionDesk, by: _activeStaffFullName);
    }

    final stepList = <String>[
      if (isCarpet) ...[
        'Division: Carpet Washing Service',
        'Tracking Tag: ${licensePlate.toUpperCase()}',
        if (carpetType != null) 'Carpet Type: $carpetType',
        if (carpetAreaSqMeters != null) 'Area: ${carpetAreaSqMeters}m²',
      ] else ...[
        'Division: Vehicle Washing Service',
        'Plate: ${licensePlate.toUpperCase()}',
        'Car Type: ${carType.displayName}',
        'Package: ${package.name}',
      ],
      'Customer: $finalName ($customerPhone)',
      'Price: ${price.toStringAsFixed(0)} ETB',
      'Payment: ${paymentMethod.name.toUpperCase()}${markPaid ? " (Paid)" : " (Unpaid)"}',
      if (transactionRef != null && transactionRef.isNotEmpty) 'Transaction Ref: $transactionRef',
      if (receiptScreenshot != null) 'Digital Proof Screenshot Attached',
      if (assignedBay != null) 'Assigned Bay: ${assignedBay.name}',
      if (washerName != null) 'Assigned Washer: $washerName',
    ];

    String? warning;
    bool isMistake = false;
    if (paymentMethod != PaymentMethod.cash && (transactionRef == null || transactionRef.trim().isEmpty) && receiptScreenshot == null) {
      warning = 'Digital transfer recorded without transaction reference or proof screenshot';
      isMistake = true;
    } else if (price <= 0) {
      warning = 'Zero ETB total price entered';
      isMistake = true;
    }

    final standardCatalogPrice = isCarpet
        ? ((carpetAreaSqMeters ?? 1) * (carpetType == 'type_b' ? _carpetTypeBStationPrice : _carpetTypeAStationPrice))
        : package.getPriceFor(carType);
    final bool isNegotiated = customTotalPrice != null && (customTotalPrice - standardCatalogPrice).abs() > 0.01;
    final discount = isNegotiated && standardCatalogPrice > basePrice ? (standardCatalogPrice - basePrice) : 0.0;

    logStaffAction(
      staffName: activeStaffFullName ?? currentRole.displayName,
      role: currentRole,
      category: isCarpet ? StaffActionCategory.carpetBooking : StaffActionCategory.vehicleBooking,
      title: isCarpet
          ? 'Carpet Booked • Tag ${licensePlate.toUpperCase()}'
          : 'Vehicle Booked • Plate ${licensePlate.toUpperCase()} (${carType.displayName})',
      stepTrail: stepList,
      relatedEntityId: created.id,
      anomalyWarning: warning,
      isPotentialMistake: isMistake,
      catalogStandardPrice: standardCatalogPrice,
      actualCollectedPrice: price,
      discountAmount: discount,
      isNegotiatedPrice: isNegotiated,
      mentorInsight: isNegotiated
          ? 'Negotiated rate applied: Catalog ${standardCatalogPrice.toStringAsFixed(0)} ETB vs ${price.toStringAsFixed(0)} ETB (-${discount.toStringAsFixed(0)} ETB discount).'
          : 'Standard catalog tariff enforced without variance.',
      coachingScript: isNegotiated
          ? 'Check customer frequency before confirming ${discount.toStringAsFixed(0)} ETB discount.'
          : null,
      metadata: {
        'bookingId': created.id,
        'plate': licensePlate.toUpperCase(),
        'carType': carType.displayName,
        'package': package.name,
        'price': price,
        'standardPrice': standardCatalogPrice,
        'isNegotiated': isNegotiated,
        'discount': discount,
        'method': paymentMethod.name,
        'isCarpet': isCarpet,
      },
      devStatePayload: {
        'entity': 'WashBooking',
        'id': created.id,
        'licensePlate': licensePlate.toUpperCase(),
        'carType': carType.name,
        'package': package.name,
        'price': price,
        'standardPrice': standardCatalogPrice,
        'isNegotiated': isNegotiated,
        'discount': discount,
        'paymentMethod': paymentMethod.name,
        'isPaid': markPaid,
        'assignedBay': assignedBay?.name,
        'assignedWasher': washerName,
      },
    );

    return created;
  }

  static const String webAppUrl = 'https://bishecarwash.vercel.app';

  /// Text handed to the phone's SMS app: phones cut the message at "&" (and "#"), so a
  /// service name such as "Shampoo & Fiber Towel" or "BOOK ONLINE & FEEDBACK" lost the
  /// rest of the message, the app link included. Those signs are written out instead.
  static String smsSafeText(String message) => message
      .replaceAll('&', ' and ')
      .replaceAll('#', 'No. ')
      .replaceAll(RegExp(r'[ ]{2,}'), ' ');

  String _smsWebLinkFooter() {
    if (currentLang == 'OM') {
      return '\n\nAJAJA ONLINE FI YAADA:\n$webAppUrl';
    } else if (currentLang == 'AM') {
      return '\n\nኦንላይን ትዕዛዝ እና አስተያየት:\n$webAppUrl';
    }
    return '\n\nBOOK ONLINE & FEEDBACK:\n$webAppUrl';
  }

  /// Registration & Intake SMS notifying customer of their carpet tracking tag
  String getCarpetRegistrationSmsText(WashBooking booking) {
    final customerName = booking.customerName.isNotEmpty ? booking.customerName : 'Valued Customer';
    final tag = booking.licensePlate.isNotEmpty ? booking.licensePlate : booking.id;
    final cType = booking.carpetType == 'type_b' ? 'Deep Clean (Type B)' : 'Standard Clean (Type A)';
    final dims = booking.carpetDimensions != null && booking.carpetDimensions!.isNotEmpty ? ' (${booking.carpetDimensions})' : '';
    final amountStr = 'ETB ${booking.totalPrice.toStringAsFixed(2)}';
    final footer = _smsWebLinkFooter();

    if (currentLang == 'OM') {
      return 'Kabajamaa $customerName, kiliimii ($tag, $cType$dims) galmaa\'eera. Gatiin: $amountStr.$footer';
    } else if (currentLang == 'AM') {
      return 'ውድ $customerName፣ የካርፔት ($tag፣ $cType$dims) ተመዝግቧል። ዋጋ: $amountStr።$footer';
    }

    return 'Dear $customerName, carpet ($tag, $cType$dims) registered. Total: $amountStr.$footer';
  }

  /// Dispatches intake/registration SMS to customer with carpet tag number
  Future<bool> sendCarpetRegistrationSms(WashBooking booking) async {
    final rawPhone = booking.customerPhone.trim();
    final cleanPhone = rawPhone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    final message = getCarpetRegistrationSmsText(booking);

    debugPrint('--- [CARPET INTAKE SMS DISPATCH] ---');
    debugPrint('From Cashier: $_cashierSmsPhone');
    debugPrint('To Customer: $cleanPhone');
    debugPrint('Message: $message');
    debugPrint('-----------------------------------');

    // Automatically copy message to system clipboard for instant pasting on desktop web or mobile
    try {
      WidgetsFlutterBinding.ensureInitialized();
      await Clipboard.setData(ClipboardData(text: message));
    } catch (e) {
      debugPrint('Clipboard copy error: $e');
    }

    if (cleanPhone.isNotEmpty) {
      try {
        final uriStr = 'sms:$cleanPhone?body=${Uri.encodeComponent(smsSafeText(message))}';
        await UrlLauncherHelper.openUrl(uriStr);
        return true;
      } catch (e) {
        debugPrint('SMS launcher error: $e');
      }
    }
    return true;
  }

  String getCustomerCompletionSmsText(WashBooking booking) {
    final customerName = booking.customerName.isNotEmpty ? booking.customerName : 'Valued Customer';
    final amountStr = 'ETB ${booking.totalPrice.toStringAsFixed(2)}';
    final footer = _smsWebLinkFooter();
    if (booking.isCarpet) {
      final tag = booking.licensePlate.isNotEmpty ? booking.licensePlate : booking.id;
      final cType = booking.carpetType == 'type_b' ? 'Deep Clean (Type B)' : 'Standard Clean (Type A)';
      final dims = booking.carpetDimensions != null && booking.carpetDimensions!.isNotEmpty ? ' (${booking.carpetDimensions})' : '';

      if (currentLang == 'OM') {
        return 'Kabajamaa $customerName, kiliimii ($tag, $cType$dims) guutummaatti xumuramee qophiida. Maaloo $amountStr kaffalaa.$footer';
      } else if (currentLang == 'AM') {
        return 'ውድ $customerName፣ የካርፔት ($tag፣ $cType$dims) ተጠናቆ ዝግጁ ሆኗል። እባክዎ $amountStr ይክፈሉ።$footer';
      }

      return 'Dear $customerName, carpet ($tag, $cType$dims) is completed and ready. Pay $amountStr.$footer';
    }
    final pkgName = booking.serviceDisplayName;
    final plate = booking.licensePlate;

    if (currentLang == 'OM') {
      return 'Kabajamaa $customerName, dhiqaan ($pkgName, $plate) xumurameera. Maaloo $amountStr kaffalaa.$footer';
    } else if (currentLang == 'AM') {
      return 'ውድ $customerName፣ መኪና ($pkgName፣ $plate) ተጠናቋል። እባክዎ $amountStr ይክፈሉ።$footer';
    }

    return 'Dear $customerName, car wash ($pkgName, $plate) is ready. Pay $amountStr.$footer';
  }

  /// SMS with the 4-digit tracking code (sent at Start Wash), in the desk's language.
  String getTrackCodeSmsText(WashBooking booking) {
    final name = booking.customerName.isNotEmpty ? booking.customerName : 'Valued Customer';
    final code = booking.trackCode ?? '';
    final plate = booking.licensePlate;
    if (currentLang == 'OM') {
      return 'Kabajamaa $name, konkolaataan keessan ($plate) dhiqamuu jalqabeera. Hordofuuf $webAppUrl banaa, "Hordofi" keessatti koodii $code galchaa. Koodiin hanga dhiqaan xumuramutti hojjeta.';
    } else if (currentLang == 'AM') {
      return 'ውድ $name፣ መኪናዎ ($plate) መታጠብ ጀምሯል። ለመከታተል $webAppUrl ይክፈቱ፣ በ"ክትትል" ውስጥ ኮድ $code ያስገቡ። ኮዱ እጥበቱ እስኪጠናቀቅ ይሰራል።';
    }
    return 'Dear $name, your car ($plate) is now being washed. To follow it live, open $webAppUrl, tap Track and enter code $code. The code works until the wash is completed.';
  }

  /// Opens the desk's SMS app with the tracking code (the cashier taps Send), like the
  /// "car is ready" SMS. The text is also copied, so it can be pasted elsewhere.
  Future<bool> sendTrackCodeSms(WashBooking booking) async {
    final live = _bookings.where((b) => b.id == booking.id).firstOrNull ?? booking;
    if (live.trackCode == null || live.trackCode!.isEmpty) return false;
    final cleanPhone = live.customerPhone.trim().replaceAll(RegExp(r'[\s\-\(\)]'), '');
    final message = getTrackCodeSmsText(live);
    try {
      WidgetsFlutterBinding.ensureInitialized();
      await Clipboard.setData(ClipboardData(text: message));
    } catch (e) {
      debugPrint('Clipboard copy error: $e');
    }
    if (cleanPhone.isEmpty) return false;
    try {
      await UrlLauncherHelper.openUrl('sms:$cleanPhone?body=${Uri.encodeComponent(smsSafeText(message))}');
      return true;
    } catch (e) {
      debugPrint('SMS launcher error: $e');
      return false;
    }
  }

  /// Dispatches completion SMS to customer using cashier's personal device SIM / SMS app
  Future<bool> sendCustomerCompletionSms(WashBooking booking) async {
    final rawPhone = booking.customerPhone.trim();
    final cleanPhone = rawPhone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    final message = getCustomerCompletionSmsText(booking);

    debugPrint('--- [SMS DISPATCH GATEWAY] ---');
    debugPrint('From Cashier: $_cashierSmsPhone');
    debugPrint('To Customer: $cleanPhone');
    debugPrint('Message: $message');
    debugPrint('------------------------------');

    // Automatically copy completion message to system clipboard for instant pasting on desktop web or mobile
    try {
      WidgetsFlutterBinding.ensureInitialized();
      await Clipboard.setData(ClipboardData(text: message));
    } catch (e) {
      debugPrint('Clipboard copy error: $e');
    }

    if (cleanPhone.isNotEmpty) {
      try {
        final uriStr = 'sms:$cleanPhone?body=${Uri.encodeComponent(smsSafeText(message))}';
        await UrlLauncherHelper.openUrl(uriStr);
        return true;
      } catch (e) {
        debugPrint('SMS launcher error: $e');
      }
    }
    return true;
  }

  /// Cashier or Operational Manager approves online booking arrival at station.
  /// Carpet arrivals automatically dispatch their registration tag SMS immediately.
  Future<void> approveOnlineBookingArrival(String bookingId) async {
    final idxBefore = _bookings.indexWhere((b) => b.id == bookingId);
    final before = idxBefore >= 0 ? _bookings[idxBefore] : null;
    await updateWashStatus(bookingId, WashStatus.confirmed);
    final idxAfter = _bookings.indexWhere((b) => b.id == bookingId);
    var booking = idxAfter >= 0 ? _bookings[idxAfter] : before;
    // The desk that approves the arrival owns the car from now on (collects it, and it
    // moves with "Transfer all" when that desk leaves). Admin approvals keep it for any desk.
    final desk = _myDesk;
    if (idxAfter >= 0 && desk != null && ownerDeskOf(_bookings[idxAfter]) == null) {
      _bookings[idxAfter] = _bookings[idxAfter].copyWith(ownerDesk: desk);
      booking = _bookings[idxAfter];
      notifyListeners();
      try {
        await _repository.saveBookingTeam(_bookings[idxAfter]);
      } catch (e) {
        debugPrint('Online car owner save error: $e');
      }
    }
    if (booking != null && booking.isCarpet) {
      await sendCarpetRegistrationSms(booking);
    }
  }

  /// An online booking's car arrived: the desk saves what was agreed at the station
  /// (details, services, price, bay, washers) on the same booking and approves the
  /// arrival. [standardPrice] is the preset price of the final services; [price] the
  /// agreed one (the Admin sees both). A price that may not change any more is kept.
  Future<WashBooking?> approveArrivalWithDetails({
    required String bookingId,
    required String customerName,
    required String customerPhone,
    required String licensePlate,
    required CarType carType,
    required WashPackage package,
    List<String>? selectedServices,
    required double standardPrice,
    required double price,
    required BayType bay,
    List<StaffMember> washers = const [],
  }) async {
    final existing = _bookings.where((b) => b.id == bookingId).firstOrNull;
    if (existing == null) return null;
    final bookedPrice = FinancialTotalsService.bookingAmount(existing);
    final basePrice = isPriceLocked(existing) ? bookedPrice : price;
    // Loyalty discount on arrival (the online price included), like a walk-in.
    final loyalty = (!existing.isCarpet && !existing.payment.isCredit && existing.loyaltyLevel == null)
        ? await _loyaltyForNewVisit(licensePlate)
        : null;
    final loyaltyOn = loyalty != null && loyalty.percent > 0;
    final finalPrice = loyaltyOn ? loyalty.discounted(basePrice) : basePrice;
    await updateBookingDetails(
      bookingId: bookingId,
      licensePlate: licensePlate,
      customerName: customerName,
      customerPhone: customerPhone,
      carType: carType,
      package: package,
      customTotalPrice: finalPrice,
    );
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    if (i != -1) {
      _bookings[i] = _bookings[i].copyWith(
        standardPrice: standardPrice,
        priceSetBy: _negotiatedBy(basePrice, standardPrice) ?? '',
        selectedServices: selectedServices ?? _bookings[i].selectedServices,
        loyaltyLevel: loyalty?.level.name,
        loyaltyPercent: loyaltyOn ? loyalty.percent : null,
        loyaltyBase: loyaltyOn ? basePrice : null,
        loyaltyWashes: loyalty?.washes,
        loyaltyMoney: loyalty?.money,
      );
      notifyListeners();
      try {
        await _repository.saveBookingTeam(_bookings[i]);
      } catch (e) {
        debugPrint('Arrival price save error: $e');
      }
    }
    await approveOnlineBookingArrival(bookingId);
    await assignBayAndWasher(bookingId: bookingId, bay: bay, washers: washers.isEmpty ? null : washers);
    logStaffAction(
      staffName: activeStaffFullName ?? currentRole.displayName,
      role: currentRole,
      category: StaffActionCategory.washStatusUpdate,
      title: 'Online booking arrived • ${licensePlate.toUpperCase()}',
      stepTrail: [
        'Booked online: ${bookedPrice.toStringAsFixed(0)} ETB',
        'Preset price of the final services: ${standardPrice.toStringAsFixed(0)} ETB',
        'Agreed price: ${finalPrice.toStringAsFixed(0)} ETB',
        if (selectedServices != null && selectedServices.isNotEmpty) 'Services: ${selectedServices.join(', ')}',
        'Bay: ${bay.name}',
        if (washers.isNotEmpty) 'Washers: ${washers.map((w) => w.name).join(', ')}',
      ],
      relatedEntityId: bookingId,
    );
    return _bookings.where((b) => b.id == bookingId).firstOrNull;
  }

  /// Cars of an earlier station day that were not finished and paid by midnight move to
  /// this morning's queue (postponed, reason "Not finished before midnight"). Runs once a
  /// day on any desk or Admin device that is open (the first one does it; it is safe to
  /// run twice). Not-yet-arrived online bookings are left to their own no-show rule.
  /// Returns how many cars were moved.
  Future<int> postponeUnfinishedFromEarlierDays() async {
    if (_currentRole != UserRole.cashier && _currentRole != UserRole.manager && _currentRole != UserRole.admin) {
      return 0;
    }
    final now = DateTime.now();
    final today = StationTime.dayOf(now);
    final morning = StationTime.startOfDayUtc(today).add(const Duration(hours: 8)).toLocal();
    final moving = _bookings.where((b) {
      if (b.status == WashStatus.cancelled) return false;
      final done = b.status == WashStatus.completed || b.status == WashStatus.readyForPickup;
      if (done && b.payment.isPaid) return false;
      if (b.isOnlineBooking && b.status == WashStatus.pending) return false; // not arrived yet
      // Booked for later (a future time): not a car of an earlier day.
      if (b.scheduledTime != null && !b.isPostponed && b.scheduledTime!.isAfter(now)) return false;
      final since = b.isPostponed ? (b.postponedAt ?? b.createdAt) : b.createdAt;
      return StationTime.dayOf(since).isBefore(today);
    }).toList();
    var moved = 0;
    for (final b in moving) {
      try {
        await _repository.postponeBooking(
          bookingId: b.id,
          nextScheduledTime: morning,
          reason: tr('postponedMidnightReason'),
          postponedByRole: 'Station (midnight)',
        );
        moved++;
      } catch (e) {
        debugPrint('Midnight postpone failed for ${b.id}: $e');
      }
    }
    if (moved > 0) {
      logStaffAction(
        staffName: activeStaffFullName ?? currentRole.displayName,
        role: currentRole,
        category: StaffActionCategory.washStatusUpdate,
        title: 'Not finished before midnight: $moved car(s) moved to this morning',
        stepTrail: [for (final b in moving.take(10)) '${b.licensePlate} • ${b.status.name}${b.payment.isPaid ? ' • paid' : ''}'],
      );
      await _refreshBookingsAndBays();
    }
    return moved;
  }

  DateTime? _lastMidnightSweepDay;

  /// Before a closing: read this day's cars and money again from the server, so a phone
  /// that missed a change (or still holds deleted records) cannot save wrong totals.
  Future<void> refreshBeforeClosing() async {
    if (_repository.currentStaffSession == null) return;
    try {
      await _loadBookings();
      await _reloadChangedAreas({'money', 'desk_cards'});
    } catch (e) {
      debugPrint('Refresh before closing failed: $e');
    }
    notifyListeners();
  }

  /// Cashier hands over an unfinished arrived vehicle to Operational Manager for Night Shift continuation
  Future<void> handoverBookingToManager({
    required String bookingId,
    String? note,
  }) async {
    await _repository.handoverBookingToManager(
      bookingId: bookingId,
      handedOverBy: activeStaffFullName ?? 'Cashier',
      note: note,
    );
    await _refreshBookingsAndBays();
  }

  /// Postpones an arrived unfinished vehicle to the next day's morning queue
  Future<void> postponeBookingToNextDay({
    required String bookingId,
    String? reason,
    String? postponedByRole,
  }) async {
    final now = DateTime.now();
    final nextMorning = DateTime(now.year, now.month, now.day + 1, 8, 0);
    final roleLabel = postponedByRole ??
        (currentRole == UserRole.manager ? 'Operational Manager' : 'Cashier');
    await _repository.postponeBooking(
      bookingId: bookingId,
      nextScheduledTime: nextMorning,
      reason: reason,
      postponedByRole: roleLabel,
    );
    await _refreshBookingsAndBays();
  }

  /// Cashier updates wash status (e.g. Assigned -> Washing -> Drying -> Completed)
  Future<void> updateWashStatus(String bookingId, WashStatus newStatus) async {
    final b = _bookings.firstWhere((b) => b.id == bookingId, orElse: () => _bookings.first);
    await _repository.updateWashStatus(bookingId, newStatus);

    logStaffAction(
      staffName: activeStaffFullName ?? currentRole.displayName,
      role: currentRole,
      category: StaffActionCategory.washStatusUpdate,
      title: 'Status Updated: ${newStatus.name.toUpperCase()} (#$bookingId)',
      stepTrail: [
        'Booking: $bookingId',
        'Plate: ${b.licensePlate}',
        'New Wash Status: ${newStatus.name.toUpperCase()}',
        if (newStatus == WashStatus.completed) 'SMS Completion Notification Dispatched',
      ],
      relatedEntityId: bookingId,
      metadata: {'bookingId': bookingId, 'status': newStatus.name, 'plate': b.licensePlate},
    );

    await _refreshBookingsAndBays();
    // Start Wash: the washers present now share this car's commission,
    // and the car gets its tracking code (sent to the customer by SMS from the desk).
    if (newStatus == WashStatus.washing) {
      await _saveWashTeam(bookingId);
      await _ensureTrackCode(bookingId);
    }
  }

  /// Records on a car who is responsible for it ([assigned], one or more washers) and,
  /// the first time it starts washing (or is paid without a Start Wash), the washers
  /// present now: they share its commission. Later attendance changes do not change it.
  Future<void> _saveWashTeam(String bookingId, {List<StaffMember>? assigned, bool recordCrew = true}) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    if (i == -1) return;
    var b = _bookings[i];
    var changed = false;
    if (assigned != null && assigned.isNotEmpty) {
      b = b.copyWith(
        assignedWasherId: assigned.first.id,
        assignedWasherName: assigned.map((w) => w.name).join(', '),
        assignedWasherIds: assigned.map((w) => w.id).toList(),
      );
      changed = true;
    }
    if (recordCrew && (b.crewWasherIds == null || b.crewWasherIds!.isEmpty)) {
      final crew = presentWashersToday.map((w) => w.id).toList();
      if (crew.isNotEmpty) {
        b = b.copyWith(crewWasherIds: crew, washStartedAt: DateTime.now());
        changed = true;
      }
    }
    if (!changed) return;
    _bookings[i] = b;
    notifyListeners();
    try {
      await _repository.saveBookingTeam(b);
    } catch (e) {
      debugPrint('Wash team save error: $e');
    }
  }

  /// Cashier assigns car to Bay 1, Bay 2 or Mobile Van
  Future<void> assignBayAndWasher({
    required String bookingId,
    required BayType bay,
    String? washerId,
    String? washerName,
    List<StaffMember>? washers,
  }) async {
    // Several washers can be assigned; the first one is also kept as the main washer.
    if (washers != null && washers.isNotEmpty) {
      washerId = washers.first.id;
      washerName = washers.map((w) => w.name).join(', ');
    }
    await _repository.assignBayAndWasher(
      bookingId: bookingId,
      bay: bay,
      washerId: washerId ?? 'stf-01',
      washerName: washerName ?? 'Team Washers',
    );

    logStaffAction(
      staffName: activeStaffFullName ?? currentRole.displayName,
      role: currentRole,
      category: StaffActionCategory.washStatusUpdate,
      title: 'Bay Assigned: ${bay.name.toUpperCase()} (#$bookingId)',
      stepTrail: [
        'Booking: $bookingId',
        'Assigned Bay: ${bay.name}',
        'Assigned Washer: ${washerName ?? "Team Washers"}',
      ],
      relatedEntityId: bookingId,
      metadata: {'bookingId': bookingId, 'bay': bay.name, 'washer': washerName},
    );

    await _refreshBookingsAndBays();
    // Record the assigned washers. When assigning the bay also starts the wash, the crew
    // present now is recorded too; otherwise it is recorded at Start Wash.
    final startedNow = _bookings.any((b) => b.id == bookingId && b.status == WashStatus.washing);
    await _saveWashTeam(bookingId, assigned: washers, recordCrew: startedNow);
  }

  /// Cashier or Operational Manager collects payment (Cash, Digital Money Transfer - Telebirr, CBE Birr, or Split Payment)
  Future<void> processPayment({
    required String bookingId,
    required PaymentMethod method,
    required double amount,
    double tipAmount = 0.0,
    String? transactionRef,
    String? receiptScreenshot,
    double? splitCashAmount,
    double? splitDigitalAmount,
    String? overpaymentAction,
    String? verificationStatus,
    String? collectedByRole,
    String? collectedByName,
    String? paidToPhone,
    PaymentMethod? splitDigitalMethod,
  }) async {
    // 0. Double-Payment Guard: strictly block any attempt to collect payment twice
    final existingIdx = _bookings.indexWhere((b) => b.id == bookingId);
    if (existingIdx != -1 && _bookings[existingIdx].payment.isPaid) {
      debugPrint('🚨 [Double-Payment Guard]: Booking $bookingId is already paid. Aborting duplicate collection.');
      return;
    }
    // A car booked by the other desk is paid only there (unless transferred).
    if (existingIdx != -1 && collectedByRole == null && !canCollectPayment(_bookings[existingIdx])) {
      debugPrint('Payment blocked: ${_bookings[existingIdx].licensePlate} belongs to the ${ownerDeskOf(_bookings[existingIdx])} desk.');
      return;
    }

    // A paid wash changes the car's loyalty counters: look them up again next time.
    if (existingIdx != -1) _loyaltyCache.remove(loyaltyPlateKey(_bookings[existingIdx].licensePlate));

    final effectiveRole = collectedByRole ?? (currentRole == UserRole.manager ? 'operationalManager' : 'cashier');
    final effectiveStaffName = collectedByName ?? (activeStaffFullName ?? (currentRole == UserRole.manager ? 'Operational Manager' : 'Cashier'));

    // If a transaction reference is provided, check if it already matches an incoming bank transaction
    String effectiveStatus = verificationStatus ?? 'unverified';
    if (transactionRef != null && transactionRef.trim().isNotEmpty) {
      await lookupBankSms(transactionRef);
      final cleanRef = transactionRef.trim().toLowerCase();
      final hasBankMatch = _bankIncomingTransactions.any((tx) => tx.refNo.trim().toLowerCase() == cleanRef);
      if (hasBankMatch) {
        effectiveStatus = 'verified';
      } else if (method.isDigital || (splitDigitalAmount != null && splitDigitalAmount > 0)) {
        effectiveStatus = 'pending_sms';
      }
    }

    // Immediate in-memory optimistic update so UI, queue card & dialog disable "Collect Payment" synchronously
    if (existingIdx != -1) {
      final b = _bookings[existingIdx];
      final optimisticPayment = b.payment.copyWith(
        isPaid: true,
        method: method,
        amount: amount,
        tipAmount: tipAmount,
        transactionRef: transactionRef,
        receiptScreenshot: receiptScreenshot,
        paidAt: DateTime.now(),
        splitCashAmount: splitCashAmount,
        splitDigitalAmount: splitDigitalAmount,
        overpaymentAction: overpaymentAction,
        verificationStatus: effectiveStatus,
        collectedByRole: effectiveRole,
        collectedByName: effectiveStaffName,
        paidToPhone: paidToPhone,
        splitDigitalMethod: splitDigitalMethod,
      );
      _deletedStationReceiptBookingIds.remove(bookingId);
      final updatedList = List<WashBooking>.from(_bookings);
      updatedList[existingIdx] = b.copyWith(payment: optimisticPayment);
      _bookings = updatedList;
      notifyListeners();
    }

    try {
      await _repository.processPayment(
        bookingId: bookingId,
        method: method,
        amount: amount,
        tipAmount: tipAmount,
        transactionRef: transactionRef,
        receiptScreenshot: receiptScreenshot,
        splitCashAmount: splitCashAmount,
        splitDigitalAmount: splitDigitalAmount,
        overpaymentAction: overpaymentAction,
        verificationStatus: effectiveStatus,
        collectedByRole: effectiveRole,
        collectedByName: effectiveStaffName,
        paidToPhone: paidToPhone,
        splitDigitalMethod: splitDigitalMethod,
      );
    } on PaymentAlreadyRecordedException catch (e) {
      // Another phone took this car's money first: show the server's record, not ours.
      final i = _bookings.indexWhere((b) => b.id == bookingId);
      if (i != -1) {
        final list = List<WashBooking>.from(_bookings);
        list[i] = e.booking;
        _bookings = list;
      }
      notifyListeners();
      throw StateError(tr('paymentAlreadyRecordedElsewhere'));
    }

    // This car's commission is recorded right away for the desk that took the money.
    autoRecordDeskCommission(_deskForRole(effectiveRole), by: effectiveStaffName);

    final stepList = [
      'Booking ID: $bookingId',
      'Method: ${method.name.toUpperCase()}',
      'Amount Collected: ${amount.toStringAsFixed(0)} ETB',
      if (tipAmount > 0) 'Tip: ${tipAmount.toStringAsFixed(0)} ETB',
      if (transactionRef != null && transactionRef.isNotEmpty) 'Transaction Ref: $transactionRef',
      if (receiptScreenshot != null) 'Proof photo attached',
      if (paidToPhone != null && paidToPhone.isNotEmpty) 'Paid to phone: $paidToPhone',
      'Reconciliation Status: $effectiveStatus',
    ];

    String? warning;
    bool isMistake = false;
    if (method != PaymentMethod.cash && (transactionRef == null || transactionRef.trim().isEmpty) && receiptScreenshot == null) {
      warning = 'Digital transfer collected without reference code or receipt screenshot';
      isMistake = true;
    } else if (amount <= 0) {
      warning = 'Zero payment amount recorded';
      isMistake = true;
    }

    logStaffAction(
      staffName: effectiveStaffName,
      role: currentRole,
      category: StaffActionCategory.paymentProcessing,
      title: 'Payment Collected • ${method.name.toUpperCase()} (${amount.toStringAsFixed(0)} ETB)',
      stepTrail: stepList,
      relatedEntityId: bookingId,
      anomalyWarning: warning,
      isPotentialMistake: isMistake,
      metadata: {'bookingId': bookingId, 'method': method.name, 'amount': amount, 'tip': tipAmount},
    );

    await _refreshBookingsAndBays();
    // Paid without a Start Wash (e.g. older cars): the washers present now share it.
    await _saveWashTeam(bookingId);
    await fetchBankIncomingTransactions();
  }

  /// Updates booking details (plate, customer name, phone, car type, package, negotiated custom price, carpet details, notes)
  Future<WashBooking> updateBookingDetails({
    required String bookingId,
    String? licensePlate,
    String? customerName,
    String? customerPhone,
    CarType? carType,
    WashPackage? package,
    double? customTotalPrice,
    String? carpetType,
    double? carpetAreaSqMeters,
    String? carpetDimensions,
    String? notes,
    String? adminReason,
  }) async {
    final existing = _bookings.where((b) => b.id == bookingId).firstOrNull;
    final priceChanged = existing != null &&
        customTotalPrice != null &&
        (customTotalPrice - FinancialTotalsService.bookingAmount(existing)).abs() > 0.5;
    if (priceChanged && isPriceLocked(existing!)) {
      throw StateError(tr('priceLockedAfterWashStart'));
    }
    final locked = existing != null && isBookingInClosedShift(existing);
    if (locked) {
      if (_currentRole != UserRole.admin) {
        throw StateError(tr('closedShiftEditLocked'));
      }
      if ((adminReason ?? '').trim().isEmpty) {
        throw StateError(tr('editReasonRequired'));
      }
    }
    final updated = await _repository.updateBookingDetails(
      bookingId: bookingId,
      licensePlate: licensePlate,
      customerName: customerName,
      customerPhone: customerPhone,
      carType: carType,
      package: package,
      customTotalPrice: customTotalPrice,
      carpetType: carpetType,
      carpetAreaSqMeters: carpetAreaSqMeters,
      carpetDimensions: carpetDimensions,
      notes: notes,
    );
    var result = updated;
    if (priceChanged) {
      // Keep who agreed the new price (and the standard price) on the booking.
      final std = existing!.standardPrice ?? standardPriceFor(existing);
      result = updated.copyWith(
        standardPrice: std,
        priceSetBy: _negotiatedBy(customTotalPrice, std) ?? '',
      );
      await _repository.saveBookingTeam(result);
    }
    if (locked && existing != null) {
      logStaffAction(
        staffName: activeStaffFullName ?? 'Admin',
        role: currentRole,
        category: StaffActionCategory.adminGovernance,
        title: 'Closed-shift booking changed • ${existing.licensePlate}',
        stepTrail: [
          'Reason: ${adminReason!.trim()}',
          'Before: ${existing.licensePlate} • ${existing.customerName} • ${FinancialTotalsService.bookingAmount(existing).toStringAsFixed(2)} ETB',
          'After: ${updated.licensePlate} • ${updated.customerName} • ${FinancialTotalsService.bookingAmount(updated).toStringAsFixed(2)} ETB',
        ],
        relatedEntityId: bookingId,
        mentorInsight: 'A paid booking from a closed shift was changed by the admin.',
        coachingScript: 'Check that the closing report for that day still matches the cash.',
        metadata: {'bookingId': bookingId, 'reason': adminReason.trim()},
      );
    }
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx != -1) {
      final list = List<WashBooking>.from(_bookings);
      list[idx] = result;
      _bookings = list;
      notifyListeners();
    }
    await _refreshBookingsAndBays();
    return result;
  }

  /// A paid booking whose shift has been closed (day closing for the cashier's cars,
  /// night closing for the manager's). Only the admin may change it, with a reason.
  bool isBookingInClosedShift(WashBooking b) {
    if (!b.payment.isPaid) return false;
    final paidMoment = FinancialTotalsService.revenueMoment(b);
    final isManagerCar = _isManagerBooking(b);
    for (final c in _dailyFinancialClosings) {
      if (!c.isConfirmed) continue;
      if (!StationTime.isSameDay(c.closingDate, paidMoment)) continue;
      final closesThisCar = isManagerCar ? c.shiftType == 'night' : c.shiftType == 'day';
      if (closesThisCar && !paidMoment.isAfter(c.closedAt)) return true;
    }
    return false;
  }

  // ---------------------------------------------------------------------------
  // Super Admin: delete a car wash, carpet, shower entry or retail sale recorded by mistake.
  // The record leaves the app and every total; related entries are undone; a note is kept
  // (who, when, what, how much, why, what was undone) for the Admin and the Accountant.
  // ---------------------------------------------------------------------------
  final List<DeletedRecord> _deletedRecords = [];
  List<DeletedRecord> get deletedRecords => List.unmodifiable(_deletedRecords);

  Future<void> _loadDeletedRecords() async {
    if (_currentRole != UserRole.admin && _currentRole != UserRole.accountant) return;
    try {
      final loaded = await _repository.getDeletedRecords();
      final known = loaded.map((e) => e.id).toSet();
      final localOnly = _deletedRecords.where((e) => !known.contains(e.id)).toList();
      _deletedRecords
        ..clear()
        ..addAll([...localOnly, ...loaded])
        ..sort((a, b) => b.deletedAt.compareTo(a.deletedAt));
    } catch (e) {
      debugPrint('Failed to load deleted records: $e');
    }
  }

  // --- Payroll: every staff member's salary; washers also their commission ---
  // Commission comes from the desks' daily payout records (commission_disbursements);
  // absences from the daily attendance list. Salaries are paid once a month: the
  // Accountant (or Super Admin) records each payment in salary_payments.
  // Any date range can be viewed; a payment is recorded when one calendar month is picked.
  DateTime _payrollFrom = SalaryPayment.monthStart(DateTime.now());
  // Pay months are Ethiopian months (1st to 30th; Pagume is part of Nehase).
  DateTime _payrollTo = EthiopianCalendar.payMonthEnd(DateTime.now());
  DateTime get payrollFrom => _payrollFrom;
  DateTime get payrollTo => _payrollTo;
  /// Month of the range start (the month a payment is recorded for).
  DateTime get payrollMonth => SalaryPayment.monthStart(_payrollFrom);
  final List<SalaryPayment> _salaryPayments = [];
  Map<String, int> _payrollAbsentDays = {};
  Map<String, double> _payrollCommission = {};
  Map<String, double> _payrollTips = {};
  Map<String, double> _payrollShares = {}; // new rules: washers' car shares
  bool _payrollLoading = false;
  bool get payrollLoading => _payrollLoading;
  String? _payrollLoadedKey;

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// True when the range is exactly one pay month (Ethiopian month; payments can be recorded).
  bool get payrollIsSingleMonth => EthiopianCalendar.isSinglePayMonth(_payrollFrom, _payrollTo);

  /// Pay months the range touches (monthly salary is counted once per month).
  int get payrollMonthsInRange => EthiopianCalendar.payMonthsBetween(_payrollFrom, _payrollTo);

  bool get canPaySalaries =>
      _currentRole == UserRole.accountant || (_currentRole == UserRole.admin && _isSuperAdmin);

  /// Loads one pay month (the Ethiopian month containing [month]).
  Future<void> loadPayrollMonth(DateTime month, {bool force = false}) {
    final start = SalaryPayment.monthStart(month);
    return loadPayrollRange(start, EthiopianCalendar.payMonthEnd(start), force: force);
  }

  /// Loads the pay month [delta] months from the current one (0 = this month, -1 = last).
  Future<void> loadPayrollMonthOffset(int delta, {bool force = false}) =>
      loadPayrollMonth(EthiopianCalendar.shiftPayMonth(DateTime.now(), delta), force: force);

  /// Loads the payroll for [from]..[to] (both days included).
  Future<void> loadPayrollRange(DateTime from, DateTime to, {bool force = false}) async {
    var a = _dayOnly(from);
    var b = _dayOnly(to);
    if (b.isBefore(a)) {
      final t = a;
      a = b;
      b = t;
    }
    final key = '${a.toIso8601String()}|${b.toIso8601String()}';
    if (!force && _payrollLoadedKey == key) return;
    _payrollFrom = a;
    _payrollTo = b;
    _payrollLoading = true;
    notifyListeners();
    final endExclusive = b.add(const Duration(days: 1));
    try {
      final payments = await _repository.getSalaryPayments(
          SalaryPayment.monthStart(a), SalaryPayment.monthStart(b));
      final absent = await _repository.getStaffAbsentDays(a, endExclusive);
      final payouts = await _repository.getCommissionDisbursementsInRange(a, endExclusive);
      if (_payrollFrom != a || _payrollTo != b) return; // another range was picked meanwhile
      final commission = <String, double>{};
      final tipsPaid = <String, double>{};
      final carShares = <String, double>{};
      for (final d in payouts) {
        // Before the new pay rules a desk payout held commission; from then on, car shares.
        final target = d.shiftDate.isBefore(FinancialTotalsService.payRulesV2From) ? commission : carShares;
        d.washerShares.forEach((id, amount) => target[id] = (target[id] ?? 0.0) + amount);
        d.washerTips.forEach((id, amount) => tipsPaid[id] = (tipsPaid[id] ?? 0.0) + amount);
      }
      _salaryPayments
        ..clear()
        ..addAll(payments);
      _payrollAbsentDays = absent;
      _payrollCommission = commission;
      _payrollTips = tipsPaid;
      _payrollShares = carShares;
      _payrollLoadedKey = key;
    } catch (e) {
      debugPrint('Payroll load failed: $e');
    } finally {
      _payrollLoading = false;
      notifyListeners();
    }
    // Washers' pay needs the month's expenses and VAT (loaded once per range).
    await loadMonthMoney();
  }

  /// A washer's commission for the picked range: the old-rules commission plus, under the
  /// new rules, (car shares − the washer's part of the expenses) × the washer's own rate.
  /// The expenses part is added with the Admin's monthly expenses (next step).
  double washerPayrollCommission(String washerId) {
    final old = _payrollCommission[washerId] ?? 0.0;
    final share = _payrollShares[washerId] ?? 0.0;
    final net = share - washerExpenseShare(washerId);
    return old + (net > 0 ? net : 0.0) * washerOwnRate(washerId);
  }

  /// The washer's part of the washers' 25% of the month's expenses (0 until the Admin
  /// enters the monthly expenses).
  double washerExpenseShare(String washerId) {
    final n = expenseSharingWasherCount;
    if (n <= 0 || !availableWashers.any((w) => w.id == washerId)) return 0.0;
    return washersExpensePart / n;
  }

  /// One line per staff member for the picked range (plus anyone already paid in
  /// the range who has since left the list).
  List<PayrollLine> get payrollLines {
    final months = payrollMonthsInRange;
    final single = payrollIsSingleMonth;
    final paidBy = <String, double>{};
    final byStaff = <String, SalaryPayment>{};
    for (final p in _salaryPayments) {
      paidBy[p.staffId] = (paidBy[p.staffId] ?? 0.0) + p.netPaid;
      byStaff[p.staffId] = p;
    }
    final lines = _staff
        .map((s) => PayrollLine(
              staffId: s.id,
              name: s.name,
              roleLabel: s.roleLabel(_currentLang),
              isWasher: s.isWasher,
              absentDays: _payrollAbsentDays[s.id] ?? 0,
              baseSalary: s.baseSalaryMonthlyETB * months,
              commission: s.isWasher ? washerPayrollCommission(s.id) : 0.0,
              payment: single ? byStaff[s.id] : null,
              paidAmount: paidBy[s.id] ?? 0.0,
              tipsPaidCash: s.isWasher ? (_payrollTips[s.id] ?? 0.0) : 0.0,
              carShares: s.isWasher ? (_payrollShares[s.id] ?? 0.0) : 0.0,
            ))
        .toList();
    final known = _staff.map((s) => s.id).toSet();
    final added = <String>{};
    for (final p in _salaryPayments) {
      if (known.contains(p.staffId) || !added.add(p.staffId)) continue;
      lines.add(PayrollLine(
        staffId: p.staffId,
        name: p.staffName,
        roleLabel: p.staffRole,
        isWasher: p.commission > 0,
        absentDays: _payrollAbsentDays[p.staffId] ?? 0,
        baseSalary: single ? p.baseSalary : 0.0,
        commission: single ? p.commission : 0.0,
        payment: single ? p : null,
        paidAmount: paidBy[p.staffId] ?? 0.0,
      ));
    }
    return lines;
  }

  /// Records (or corrects) one staff member's pay for the picked calendar month.
  /// Returns null when saved, otherwise a message key.
  Future<String?> recordSalaryPayment({
    required String staffId,
    required double deductions,
    String note = '',
    required String method,
  }) async {
    if (!canPaySalaries) return 'payrollPayNotAllowed';
    if (!payrollIsSingleMonth) return 'payrollPickOneMonth';
    final line = payrollLines.where((l) => l.staffId == staffId).firstOrNull;
    if (line == null) return 'payrollPayFailed';
    if (deductions < 0 || deductions > line.totalDue) return 'payrollDeductionInvalid';
    final month = payrollMonth;
    final payment = SalaryPayment(
      id: SalaryPayment.idFor(month, staffId),
      payMonth: month,
      staffId: staffId,
      staffName: line.name,
      staffRole: line.roleLabel,
      baseSalary: line.baseSalary,
      commission: line.commission,
      deductions: deductions,
      deductionNote: note.trim(),
      netPaid: line.totalDue - deductions,
      method: method == 'bank' ? 'bank' : 'cash',
      paidAt: DateTime.now(),
      paidBy: _activeStaffFullName ?? _currentRole.name,
    );
    var ok = false;
    try {
      ok = await _repository.saveSalaryPayment(payment);
    } catch (e) {
      debugPrint('Salary payment save failed: $e');
    }
    if (!ok) return 'payrollPayFailed';
    _salaryPayments
      ..removeWhere((p) => p.id == payment.id)
      ..add(payment);
    notifyListeners();
    return null;
  }

  /// Null when the Super Admin may delete with this reason, else the message key.
  String? _deleteBlockedReason(String reason) {
    if (_currentRole != UserRole.admin || !_isSuperAdmin) return 'deleteSuperAdminOnly';
    if (reason.trim().isEmpty) return 'deleteReasonRequired';
    return null;
  }

  /// The confirmed closing that already counted money taken at [moment] by this desk, if any.
  DailyFinancialClosing? _closingCovering(DateTime moment, {required bool manager}) {
    for (final c in _dailyFinancialClosings) {
      if (!c.isConfirmed) continue;
      if (c.shiftType != (manager ? 'night' : 'day')) continue;
      if (!StationTime.isSameDay(c.closingDate, moment)) continue;
      if (!moment.isAfter(c.closedAt)) return c;
    }
    return null;
  }

  /// Marks a closed shift "corrected after closing" with one line for the deleted record.
  Future<String?> _markClosingCorrected(DateTime moment, {required bool manager, required String line}) async {
    final c = _closingCovering(moment, manager: manager);
    if (c == null) return null;
    final updated = c.copyWith(adminCorrections: [...c.adminCorrections, line]);
    final i = _dailyFinancialClosings.indexWhere((x) => x.id == c.id);
    if (i != -1) _dailyFinancialClosings[i] = updated;
    try {
      await _repository.saveDailyFinancialClosing(updated);
    } catch (e) {
      debugPrint('Failed to mark closing corrected: $e');
    }
    return '${tr('deleteUndoneClosing')} (${c.cashierName}, ${StationTime.dayOf(c.closingDate).toIso8601String().substring(0, 10)})';
  }

  String _deskLabel(bool manager) => tr(manager ? 'byDeskManager' : 'byDeskCashier');

  Future<void> _saveDeletedRecord(DeletedRecord r) async {
    _deletedRecords.insert(0, r);
    try {
      await _repository.addDeletedRecord(r);
    } catch (e) {
      debugPrint('Failed to save deletion note: $e');
    }
    logStaffAction(
      staffName: r.deletedBy,
      role: UserRole.admin,
      category: StaffActionCategory.adminCorrection,
      title: 'Super Admin deleted ${r.kind} record: ${r.label} (${r.amount.toStringAsFixed(0)} ETB)',
      stepTrail: ['Reason: ${r.reason}', if (r.undone.isNotEmpty) 'Undone: ${r.undone}'],
      relatedEntityId: r.recordId,
      metadata: {'kind': r.kind, 'recordId': r.recordId, 'amount': r.amount, 'reason': r.reason},
    );
  }

  /// Deletes a car wash or carpet recorded by mistake. Returns null when done, else a message key.
  Future<String?> superAdminDeleteBooking(String bookingId, {required String reason}) async {
    final blocked = _deleteBlockedReason(reason);
    if (blocked != null) return blocked;
    final idx = _bookings.indexWhere((x) => x.id == bookingId);
    if (idx == -1) return 'deleteNotFound';
    final b = _bookings[idx];
    final manager = _isManagerBooking(b);
    final at = FinancialTotalsService.revenueMoment(b);
    final amount = b.payment.isPaid ? FinancialTotalsService.bookingAmount(b) + b.payment.tipAmount : 0.0;
    final who = activeStaffFullName ?? 'Super Admin';
    final undone = <String>[];

    // 1. Delete on the server first (with its commission entries). Nothing changes here
    //    unless the server confirms, so a refused delete never "comes back" later.
    final deleted = await _repository.deleteBookingCompletely(b.id);
    if (!deleted) return 'deleteFailed';
    _commissionLogs = _commissionLogs.where((l) => l.bookingId != b.id).toList();

    // Commission and tips of this car.
    if (b.payment.isPaid) {
      final shares = teamDividendsFor([b]);
      final names = shares.values.where((d) => d.earnedETB > 0.009).map((d) => d.washerName).toList();
      final carCommission = shares.values.fold<double>(0, (sum, d) => sum + d.earnedETB);
      if (StationTime.isToday(at)) {
        // Owed today: take this car's part back from each washer, then re-record the desk's day.
        for (final d in shares.values) {
          if (d.earnedETB <= 0.009) continue;
          final existing = getWasherAttendanceForDate(d.washerId, DateTime.now());
          if (existing == null) continue;
          final left = existing.commissionEarnedETB - d.earnedETB;
          recordWasherDailyAttendance(
            washerId: d.washerId,
            washerName: d.washerName,
            date: DateTime.now(),
            isPresent: existing.isPresent,
            carsWashedCount: existing.carsWashedCount,
            commissionEarnedETB: left < 0 ? 0.0 : left,
          );
        }
        undone.add('${tr('deleteUndoneCommissionToday')} ${carCommission.toStringAsFixed(0)} ETB'
            '${names.isEmpty ? '' : ' (${names.join(', ')})'}');
      } else if (carCommission > 0.009) {
        // Earlier day: possibly already paid on payroll — noted only (owner's decision).
        undone.add('${tr('deleteUndoneCommissionNoted')} ${carCommission.toStringAsFixed(0)} ETB'
            '${names.isEmpty ? '' : ' (${names.join(', ')})'}');
      }
    }

    // Closed shift that already counted this money.
    if (b.payment.isPaid) {
      final line = '${DateTime.now().toIso8601String().substring(0, 16)} $who: ${tr('deleteClosingLine')} '
          '${b.licensePlate} ${amount.toStringAsFixed(0)} ETB (${b.payment.method.name}) — $reason';
      final mark = await _markClosingCorrected(at, manager: manager, line: line);
      if (mark != null) undone.add(mark);
    }

    // A bank SMS matched to it becomes unmatched; a missed-car report it came from is noted.
    try {
      await _repository.unmatchBankSmsForBooking(b.id);
    } catch (_) {}
    if (b.payment.isPaid && b.payment.method != PaymentMethod.cash) undone.add(tr('deleteUndoneBankSms'));
    if (_missedCars.any((r) => r.bookingId == b.id)) undone.add(tr('deleteUndoneMissedCar'));
    if (b.assignedBay != null && !b.isCarpet && WashDispatcher.occupiesWashBay(b.status)) undone.add(tr('deleteUndoneBay'));

    _bookings.removeWhere((x) => x.id == b.id);
    _extraBookings.remove(b.id);
    notifyListeners();
    if (b.payment.isPaid && StationTime.isToday(at)) {
      autoRecordDeskCommission(manager ? managerDesk : cashierDesk, by: who);
    } else if (b.payment.isPaid) {
      // An earlier day: take the car out of that day's payout record too, so the payroll
      // does not pay the washers for a deleted car.
      await _removeFromDayPayout(b, at, manager ? managerDesk : cashierDesk);
    }

    await _saveDeletedRecord(DeletedRecord(
      id: _uid('DEL'),
      deletedAt: DateTime.now(),
      deletedBy: who,
      kind: b.isCarpet ? 'carpet' : 'car',
      recordId: b.id,
      label: b.licensePlate.trim().isNotEmpty ? b.licensePlate : b.customerName,
      amount: amount,
      paymentMethod: b.payment.isPaid ? b.payment.method.name : null,
      collectedByRole: b.payment.collectedByRole ?? (manager ? 'manager' : 'cashier'),
      recordAt: at,
      reason: reason.trim(),
      undone: [_deskLabel(manager), ...undone].join(' • '),
    ));
    notifyListeners();
    return null;
  }

  /// Deletes a retail sale recorded by mistake; its quantity goes back into stock.
  Future<String?> superAdminDeleteRetailSale(String saleId, {required String reason}) async {
    final blocked = _deleteBlockedReason(reason);
    if (blocked != null) return blocked;
    final sale = _retailSales.where((r) => r.id == saleId).firstOrNull;
    if (sale == null) return 'deleteNotFound';
    final manager = _isManagerRoleStr(sale.recordedByRole);
    final who = activeStaffFullName ?? 'Super Admin';
    // Delete on the server first; nothing changes here unless it confirms.
    if (!await _repository.deleteRetailSaleRecord(sale.id)) return 'deleteFailed';
    final undone = <String>['${tr('deleteUndoneStock')} +${sale.quantity}'];
    final line = '${DateTime.now().toIso8601String().substring(0, 16)} $who: ${tr('deleteClosingLine')} '
        '${sale.itemName} ×${sale.quantity} ${sale.totalAmount.toStringAsFixed(0)} ETB (${sale.paymentMethod.name}) — $reason';
    final mark = await _markClosingCorrected(sale.recordedAt, manager: manager, line: line);
    if (mark != null) undone.add(mark);
    await cancelRetailSale(saleId: saleId, reason: reason.trim(), cancelledByStaff: who, cancelledByRole: UserRole.admin);
    await _saveDeletedRecord(DeletedRecord(
      id: _uid('DEL'),
      deletedAt: DateTime.now(),
      deletedBy: who,
      kind: 'retail',
      recordId: sale.id,
      label: sale.quantity > 1 ? '${sale.itemName} ×${sale.quantity}' : sale.itemName,
      amount: sale.totalAmount,
      paymentMethod: sale.paymentMethod.name,
      collectedByRole: sale.recordedByRole,
      recordAt: sale.recordedAt,
      reason: reason.trim(),
      undone: [_deskLabel(manager), ...undone].join(' • '),
    ));
    notifyListeners();
    return null;
  }

  /// Deletes a shower entry recorded by mistake.
  Future<String?> superAdminDeleteShower(String recordId, {required String reason}) async {
    final blocked = _deleteBlockedReason(reason);
    if (blocked != null) return blocked;
    final sh = _showerRecords.where((r) => r.id == recordId).firstOrNull;
    if (sh == null) return 'deleteNotFound';
    final manager = _isManagerRoleStr(sh.recordedByRole);
    final who = activeStaffFullName ?? 'Super Admin';
    // Delete on the server first; nothing changes here unless it confirms.
    if (!await _repository.deleteShowerRecordById(sh.id)) return 'deleteFailed';
    final undone = <String>[];
    final line = '${DateTime.now().toIso8601String().substring(0, 16)} $who: ${tr('deleteClosingLine')} '
        '${tr('moneyKindShower')} ×${sh.userCount} ${sh.totalAmount.toStringAsFixed(0)} ETB (${sh.paymentMethod.name}) — $reason';
    final mark = await _markClosingCorrected(sh.recordedAt, manager: manager, line: line);
    if (mark != null) undone.add(mark);
    await deleteShowerRecord(recordId, deletedOnServer: true);
    await _saveDeletedRecord(DeletedRecord(
      id: _uid('DEL'),
      deletedAt: DateTime.now(),
      deletedBy: who,
      kind: 'shower',
      recordId: sh.id,
      label: '${tr('moneyKindShower')} ×${sh.userCount}',
      amount: sh.totalAmount,
      paymentMethod: sh.paymentMethod.name,
      collectedByRole: sh.recordedByRole,
      recordAt: sh.recordedAt,
      reason: reason.trim(),
      undone: [_deskLabel(manager), ...undone].join(' • '),
    ));
    notifyListeners();
    return null;
  }

  /// Cancels / deletes an unstarted or mistaken booking from the queue and frees any assigned bay immediately
  Future<void> cancelBooking(String bookingId) async {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx != -1) {
      final b = _bookings[idx];
      if (b.assignedBay != null && !b.isCarpet) {
        final bayIndex = _bays.indexWhere((bay) => bay.type == b.assignedBay);
        if (bayIndex != -1) {
          _bays[bayIndex] = _bays[bayIndex].copyWith(status: BayStatus.vacant, clearActive: true);
        }
      }
      _bookings.removeAt(idx);
      notifyListeners();
    }
    await _repository.deleteBooking(bookingId);
    await _refreshBookingsAndBays();
  }

  /// Alias for cancelling/deleting a booking when customer leaves or booking was created by mistake
  Future<void> deleteBooking(String bookingId) => cancelBooking(bookingId);

  /// Shows every bank SMS the server returns. (Earlier builds kept a hidden-list in the
  /// browser, so SMS whose server delete was refused vanished on that device only.)
  /// Looks a payment reference up on the server when it is not among the newest bank SMS this
  /// phone holds (an older SMS was missed and a paid transfer shown as pending).
  Future<void> lookupBankSms(String ref) async {
    final r = ref.trim().toLowerCase();
    if (r.isEmpty || _bankIncomingTransactions.any((t) => t.refNo.trim().toLowerCase() == r)) return;
    try {
      final tx = await _repository.getBankSmsByRef(ref);
      if (tx != null && !_bankIncomingTransactions.any((t) => t.id == tx.id)) {
        _bankIncomingTransactions = [..._bankIncomingTransactions, tx];
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> fetchBankIncomingTransactions() async {
    try {
      final txs = await _repository.getBankIncomingTransactions();
      _bankIncomingTransactions = List.from(txs);
      notifyListeners();
    } catch (_) {}
  }

  /// Reloads bank SMS, the payment settings and every PayGuard phone's status.
  Future<void> _refreshPayGuard() async {
    _bankIncomingTransactions = List.from(await _repository.getBankIncomingTransactions());
    _sentinelConfig = await _repository.getSentinelConfig();
    _payGuardPhones = List.from(await _repository.getPayGuardPhones());
    notifyListeners();
  }

  /// Manual refresh button on the PayGuard card.
  Future<void> refreshPayGuard() async {
    try {
      await _refreshPayGuard();
    } catch (e) {
      debugPrint('PayGuard refresh failed: $e');
    }
  }

  /// Admin sets a PayGuard phone's token. Returns null on success, else an error code.
  Future<String?> setPayGuardToken(String phoneId, String token) async {
    // A PayGuard token is a secret: never put in the approvals list. Super Admin only.
    if (_needsSuperApproval) return 'superAdminOnlyAction';
    final err = await _repository.setPayGuardToken(phoneId, token);
    if (err == null) {
      try {
        _payGuardPhones = List.from(await _repository.getPayGuardPhones());
        notifyListeners();
      } catch (_) {}
    }
    return err;
  }

  void _loadDeletedIdsFromStorage() {
    try {
      // Restore bank SMS hidden by earlier builds: drop the old browser hidden-list.
      if (LocalStorageHelper.getString(LocalStorageHelper.keyDeletedBankTxnIds) != null) {
        LocalStorageHelper.setString(LocalStorageHelper.keyDeletedBankTxnIds, null);
      }
      final savedReceipts = LocalStorageHelper.getString(LocalStorageHelper.keyDeletedStationReceiptBookingIds);
      if (savedReceipts != null && savedReceipts.isNotEmpty) {
        final List<dynamic> list = jsonDecode(savedReceipts);
        _deletedStationReceiptBookingIds.addAll(list.map((e) => e.toString()));
      }
    } catch (_) {}
  }

  void _persistDeletedStationReceiptBookingIds() {
    try {
      LocalStorageHelper.setString(
        LocalStorageHelper.keyDeletedStationReceiptBookingIds,
        jsonEncode(_deletedStationReceiptBookingIds.toList()),
      );
    } catch (_) {}
  }

  Future<void> deleteBankIncomingTransaction(String id) async {
    if (_deferToSuperAdmin('bankSmsDelete', '${tr('apprBankSmsDelete')}: $id', {'id': id})) return;
    _deletedBankTxnIds.add(id);
    _bankIncomingTransactions.removeWhere((tx) => tx.id == id || tx.refNo == id);
    notifyListeners();
    await _repository.deleteBankIncomingTransaction(id);
    await fetchBankIncomingTransactions();
  }

  Future<void> clearAllBankIncomingTransactions() async {
    for (final tx in _bankIncomingTransactions) {
      _deletedBankTxnIds.add(tx.id);
      _deletedBankTxnIds.add(tx.refNo);
    }
    _bankIncomingTransactions.clear();
    notifyListeners();
    await _repository.clearAllBankIncomingTransactions();
    await fetchBankIncomingTransactions();
  }

  Future<void> deleteStationReceipt(String bookingId) async {
    if (_deferToSuperAdmin('receiptDelete', '${tr('apprReceiptDelete')}: $bookingId', {'id': bookingId})) return;
    _deletedStationReceiptBookingIds.add(bookingId);
    _persistDeletedStationReceiptBookingIds();
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx != -1) {
      final b = _bookings[idx];
      _bookings[idx] = b.copyWith(
        payment: b.payment.copyWith(
          clearReceiptScreenshot: true,
          verificationStatus: 'unverified',
        ),
      );
      notifyListeners();
    }
    await _repository.deleteStationReceipt(bookingId);
    await _refreshBookingsAndBays();
  }

  Future<void> clearAllStationReceipts() async {
    if (_deferToSuperAdmin('receiptsClearAll', tr('apprReceiptsClear'), {})) return;
    for (int i = 0; i < _bookings.length; i++) {
      final b = _bookings[i];
      _deletedStationReceiptBookingIds.add(b.id);
      if (b.payment.receiptScreenshot != null) {
        _bookings[i] = b.copyWith(
          payment: b.payment.copyWith(
            clearReceiptScreenshot: true,
            verificationStatus: 'unverified',
          ),
        );
      }
    }
    _persistDeletedStationReceiptBookingIds();
    notifyListeners();
    await _repository.clearAllStationReceipts();
    await _refreshBookingsAndBays();
  }

  Future<void> setSentinelSecurityMode(String mode) async {
    if (_deferToSuperAdmin('sentinelMode', '${tr('apprSentinelMode')}: $mode', {'mode': mode})) return;
    _sentinelConfig = SentinelConfig(
      status: _sentinelConfig.status,
      batteryLevel: _sentinelConfig.batteryLevel,
      targetCbeAccount: _sentinelConfig.targetCbeAccount,
      targetCbeName: _sentinelConfig.targetCbeName,
      targetTelebirrPhone: _sentinelConfig.targetTelebirrPhone,
      targetTelebirrName: _sentinelConfig.targetTelebirrName,
      securityMode: mode,
      secretToken: _sentinelConfig.secretToken,
      lastHeartbeat: _sentinelConfig.lastHeartbeat,
    );
    await _repository.updateSentinelConfig(_sentinelConfig);
    notifyListeners();
  }

  Future<Map<String, dynamic>> ingestBankSms({
    required String provider,
    required String rawSms,
    String? secretToken,
  }) async {
    final res = await _repository.ingestBankSms(
      provider: provider,
      rawSms: rawSms,
      secretToken: secretToken,
    );
    await fetchBankIncomingTransactions();
    await _refreshBookingsAndBays();
    return res;
  }

  Future<void> updatePackagePrice({
    required String packageId,
    required CarType carType,
    required double newPrice,
  }) => updateServicePrice(packageId: packageId, carType: carType, newPrice: newPrice);

  Future<void> addStaffMember({
    required String name,
    required String phone,
    required StaffRole role,
    required double baseSalary,
    double commissionRate = AppConstants.defaultCommissionRate,
    int skillSeniorityLevel = 2,
    String? customTitle,
  }) => addNewStaff(
    name: name,
    phone: phone,
    role: role,
    baseSalary: baseSalary,
    commissionRate: commissionRate,
    skillSeniorityLevel: skillSeniorityLevel,
    customTitle: customTitle,
  );

  Future<WashBooking> registerWalkIn({
    String? customerName,
    required String licensePlate,
    required String customerPhone,
    required CarType carType,
    required WashPackage package,
    BayType? assignedBay,
    String? assignedWasherId,
    String? assignedWasherName,
    List<String>? assignedWasherIds,
    required PaymentMethod paymentMethod,
    bool markPaid = false,
    String? transactionRef,
    String? receiptScreenshot,
    bool isPhoneBooking = false,
    bool isCarpet = false,
    String? carpetType,
    double? carpetAreaSqMeters,
    String? carpetDimensions,
    double? customTotalPrice,
    List<String>? selectedServices,
    double tipAmount = 0.0,
    ServiceType? serviceType,
    double? standardPrice,
  }) => registerWalkInGate(
    customerName: customerName,
    licensePlate: licensePlate,
    customerPhone: customerPhone,
    carType: carType,
    package: package,
    assignedBay: assignedBay,
    washerId: assignedWasherId,
    washerName: assignedWasherName ?? 'Team Washers',
    washerIds: assignedWasherIds,
    paymentMethod: paymentMethod,
    markPaid: markPaid,
    transactionRef: transactionRef,
    receiptScreenshot: receiptScreenshot,
    isPhoneBooking: isPhoneBooking,
    isCarpet: isCarpet,
    carpetType: carpetType,
    carpetAreaSqMeters: carpetAreaSqMeters,
    carpetDimensions: carpetDimensions,
    customTotalPrice: customTotalPrice,
    selectedServices: selectedServices,
    tipAmount: tipAmount,
    serviceType: serviceType,
    standardPrice: standardPrice,
  );

  /// Admin edits service pricing by car type
  Future<void> updateServicePrice({
    required String packageId,
    required CarType carType,
    required double newPrice,
  }) async {
    if (!_isSuperAdmin) {
      submitPendingApproval(
        actionType: ApprovalActionType.updatePrice,
        title: 'Price Update for ${carType.displayName}',
        description: 'Update price of package $packageId to $newPrice ETB',
        payload: {
          'packageId': packageId,
          'carType': carType.name,
          'newPrice': newPrice,
        },
      );
      return;
    }
    await _repository.updatePackagePrice(packageId, carType, newPrice);
    await _refreshPricing();

    logStaffAction(
      staffName: activeStaffFullName ?? 'Super Admin',
      role: currentRole,
      category: StaffActionCategory.adminGovernance,
      title: 'Master Tariff Updated • ${carType.displayName} ($newPrice ETB)',
      stepTrail: [
        'Package ID: $packageId',
        'Vehicle Category: ${carType.displayName}',
        'New Master Tariff: ${newPrice.toStringAsFixed(0)} ETB',
        'Saved to remote database and synced live',
      ],
      relatedEntityId: packageId,
      actualCollectedPrice: newPrice,
      catalogStandardPrice: newPrice,
      mentorInsight: 'Master service tariff altered by admin. Cashiers will quote new rate immediately.',
      coachingScript: 'Notify desk cashiers of new ${carType.displayName} price (${newPrice.toStringAsFixed(0)} ETB).',
      metadata: {'packageId': packageId, 'carType': carType.name, 'price': newPrice},
    );
  }

  /// Admin or manager adds dynamic custom service item
  Future<void> addCustomServiceItem(CarWashServiceItem item) async {
    if (_deferToSuperAdmin('serviceItemAdd', '${tr('apprServiceAdd')}: ${item.name}', {'item': item.toMap()})) return;
    _serviceItems.add(item);
    notifyListeners();
    await _repository.saveServiceItems(_serviceItems);
  }

  /// Admin or manager updates custom service item
  Future<void> updateCustomServiceItem(CarWashServiceItem updated) async {
    if (_deferToSuperAdmin('serviceItemUpdate', '${tr('apprServiceUpdate')}: ${updated.name}', {'item': updated.toMap()})) return;
    final idx = _serviceItems.indexWhere((i) => i.id == updated.id);
    if (idx != -1) {
      _serviceItems[idx] = updated;
      notifyListeners();
      await _repository.saveServiceItems(_serviceItems);
    }
  }

  /// Admin deletes a custom service item
  Future<void> deleteCustomServiceItem(String itemId) async {
    if (_deferToSuperAdmin('serviceItemDelete', '${tr('apprServiceDelete')}: ${_serviceItems.where((i) => i.id == itemId).firstOrNull?.name ?? itemId}', {'id': itemId})) return;
    _serviceItems.removeWhere((i) => i.id == itemId);
    notifyListeners();
    await _repository.saveServiceItems(_serviceItems);
  }

  /// Admin toggles active state of custom service item
  Future<void> toggleServiceItemActive(String itemId) async {
    if (_deferToSuperAdmin('serviceItemToggle', '${tr('apprServiceToggle')}: ${_serviceItems.where((i) => i.id == itemId).firstOrNull?.name ?? itemId}', {'id': itemId})) return;
    final idx = _serviceItems.indexWhere((i) => i.id == itemId);
    if (idx != -1) {
      final current = _serviceItems[idx];
      _serviceItems[idx] = current.copyWith(isActive: !current.isActive);
      notifyListeners();
      await _repository.saveServiceItems(_serviceItems);
    }
  }

  /// Only washers have an own commission rate (new pay rules); anyone else is saved with 0,
  /// so an old rate cannot come back when a cashier's or manager's salary is edited.
  double _rateForStaff(String staffId, double commissionRate) {
    final st = _staff.where((s) => s.id == staffId).firstOrNull;
    return (st != null && !st.isWasher) ? 0.0 : commissionRate;
  }

  /// Admin manages staff base salaries and commission rates
  Future<void> updateStaffSalary({
    required String staffId,
    required double baseSalary,
    required double commissionRate,
  }) async {
    commissionRate = _rateForStaff(staffId, commissionRate);
    if (!_isSuperAdmin) {
      final staff = _staff.firstWhere((s) => s.id == staffId, orElse: () => StaffMember(id: staffId, name: 'Staff', phone: '', role: StaffRole.washer, baseSalaryMonthlyETB: baseSalary));
      submitPendingApproval(
        actionType: ApprovalActionType.updateSalary,
        title: 'Update Salary for ${staff.name}',
        description: 'Base: $baseSalary ETB, Commission: ${(commissionRate * 100).toInt()}%',
        payload: {
          'staffId': staffId,
          'baseSalary': baseSalary,
          'commissionRate': commissionRate,
        },
      );
      return;
    }
    await _repository.updateStaffSalary(staffId, baseSalary, commissionRate);
    await _refreshStaff();
  }

  /// Admin adds a new staff member (washer, cashier, or secondary admin)
  Future<void> addNewStaff({
    required String name,
    required String phone,
    required StaffRole role,
    required double baseSalary,
    double commissionRate = AppConstants.defaultCommissionRate,
    int skillSeniorityLevel = 2,
    String? customTitle,
  }) async {
    final newMember = StaffMember(
      id: 'stf-${(_staff.length + 1).toString().padLeft(2, '0')}',
      name: name,
      phone: phone,
      role: role,
      baseSalaryMonthlyETB: baseSalary,
      // Only washers earn commission.
      commissionRate: role == StaffRole.washer ? commissionRate : 0.0,
      skillSeniorityLevel: skillSeniorityLevel,
      customTitle: role == StaffRole.custom ? customTitle?.trim() : null,
    );

    if (!_isSuperAdmin) {
      submitPendingApproval(
        actionType: ApprovalActionType.addStaff,
        title: 'Add ${role.name.toUpperCase()}: $name',
        description: 'Phone: $phone, Salary: $baseSalary ETB',
        payload: {
          'staff': {
            'id': newMember.id,
            'name': newMember.name,
            'phone': newMember.phone,
            'role': newMember.roleDbValue,
            'baseSalary': newMember.baseSalaryMonthlyETB,
            'commissionRate': newMember.commissionRate,
            'seniority': newMember.skillSeniorityLevel,
          },
        },
      );
      return;
    }
    await _repository.addStaffMember(newMember);
    await _refreshStaff();
  }

  /// Delete a staff member (washer, cashier, or secondary admin)
  Future<void> deleteStaffMember(String staffId) async {
    final staff = _staff.firstWhere((s) => s.id == staffId, orElse: () => StaffMember(id: staffId, name: 'Staff', phone: '', role: StaffRole.washer, baseSalaryMonthlyETB: 0));
    if (!_isSuperAdmin) {
      submitPendingApproval(
        actionType: ApprovalActionType.deleteStaff,
        title: 'Delete ${staff.role.name.toUpperCase()}: ${staff.name}',
        description: 'Remove staff member from station personnel',
        payload: {'staffId': staffId},
      );
      return;
    }
    await _repository.deleteStaffMember(staffId);
    await _refreshStaff();
  }

  /// Admin updates staff login pin & name. Returns an error message, or null when saved.
  Future<String?> updateStaffCredential({
    required String id,
    required String pin,
    required String fullName,
  }) async {
    if (!_isSuperAdmin) {
      submitPendingApproval(
        actionType: ApprovalActionType.changePin,
        title: '${tr('pinChangeApprovalTitle')} $fullName',
        description: tr('pinChangeApprovalDesc'),
        payload: {
          'id': id,
          'pin': pin,
          'fullName': fullName,
        },
      );
      return null;
    }
    try {
      await _repository.updateStaffCredential(id, pin, fullName);
    } catch (e) {
      return e is StateError ? _trError(e.message) : e.toString();
    }
    await _refreshCredentials();

    logStaffAction(
      staffName: activeStaffFullName ?? 'Super Admin',
      role: currentRole,
      category: StaffActionCategory.adminGovernance,
      title: 'Staff Security PIN Updated • $fullName',
      stepTrail: [
        'Staff Member: $fullName',
        'Security PIN changed on the server (never stored on this device)',
        'Updated in credential management module',
      ],
      relatedEntityId: id,
      mentorInsight: 'Staff authentication PIN rotated by admin. Advise staff member of new credentials.',
      coachingScript: 'Provide $fullName with their new login PIN in a confidential manner.',
      metadata: {'credentialId': id, 'name': fullName},
    );
    return null;
  }

  /// Admin creates a new staff login credential. Live (Supabase) logins are created in
  /// the Supabase dashboard; then this returns the message to show. Null = done.
  Future<String?> addStaffCredential({
    required String username,
    required String pin,
    required UserRole role,
    required String fullName,
  }) async {
    final cred = StaffCredential(
      id: 'cred-${DateTime.now().millisecondsSinceEpoch}',
      username: username,
      pin: pin, // kept only by the in-memory test repository; Supabase never receives it here
      role: role,
      fullName: fullName,
      isActive: true,
    );
    if (!_isSuperAdmin) {
      submitPendingApproval(
        actionType: ApprovalActionType.changePin,
        title: '${tr('createLoginApprovalTitle')} ${role.name.toUpperCase()} • $fullName',
        description: 'Username: @$username',
        payload: {'cred': cred},
      );
      return null;
    }
    try {
      await _repository.addStaffCredential(cred);
    } catch (e) {
      return e is UnsupportedError ? _trError(e.message ?? e.toString()) : e.toString();
    }
    await _refreshCredentials();
    return null;
  }

  /// Delete staff credential (PIN)
  Future<void> deleteStaffCredential(String id) async {
    final cred = _credentials.firstWhere((c) => c.id == id, orElse: () => StaffCredential(id: id, username: '', pin: '', role: UserRole.cashier, fullName: 'Staff', isActive: true));
    if (!_isSuperAdmin) {
      submitPendingApproval(
        actionType: ApprovalActionType.changePin,
        title: 'Delete PIN for ${cred.fullName}',
        description: 'Remove login access for @${cred.username}',
        payload: {'id': id, 'action': 'delete'},
      );
      return;
    }
    await _repository.deleteStaffCredential(id);
    await _refreshCredentials();
  }

  /// Reads the cars: only the ones changed since the last read when the server can say
  /// which (saves egress), otherwise the whole working window (today, yesterday, unpaid).
  Future<void> _loadBookings({bool full = false}) async {
    // Changes made on this phone to an older kept car (e.g. a tip marked paid) are kept.
    for (final b in _bookings) {
      if (_extraBookings.containsKey(b.id)) _extraBookings[b.id] = b;
    }
    final delta = full ? null : await _repository.getBookingChanges();
    if (delta == null) {
      _bookings = List.from(await _repository.getBookings());
      _keepExtraBookings();
      return;
    }
    final byId = <String, WashBooking>{for (final b in _bookings) b.id: b};
    for (final b in delta.changed) {
      byId[b.id] = b;
      // An older car kept for a history range or its tips: keep its copy up to date too.
      if (_extraBookings.containsKey(b.id)) _extraBookings[b.id] = b;
    }
    // Cars no longer in the window were deleted or have left it. While saves made offline
    // are still waiting, keep everything (those cars are not on the server yet).
    if (_repository.pendingWriteCount == 0) {
      byId.removeWhere((id, _) => !delta.windowIds.contains(id));
    }
    _bookings = byId.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _keepExtraBookings();
  }

  // Cars, showers and shop sales fetched for an older history range (or "load older"):
  // kept through live updates, which only bring the working window.
  final Map<String, WashBooking> _extraBookings = {};
  final Map<String, ShowerRecord> _extraShowers = {};
  final Map<String, RetailSaleRecord> _extraRetail = {};

  void _keepExtraBookings() {
    if (_extraBookings.isEmpty) return;
    final have = {for (final b in _bookings) b.id};
    final add = _extraBookings.values.where((b) => !have.contains(b.id)).toList();
    if (add.isNotEmpty) _bookings = [..._bookings, ...add];
  }

  /// History of a period: its cars, carpets, showers and shop sales are read once (no
  /// photos) and kept on this phone until the app is reloaded.
  Future<void> fetchHistoryRange(DateTime start, DateTime end) async {
    await fetchBookingsForDateRange(start, end);
    try {
      for (final r in await _repository.getShowerRecordsInRange(start, end)) {
        _extraShowers[r.id] = r;
      }
    } catch (e) {
      debugPrint('History showers load failed: $e');
    }
    try {
      for (final r in await _repository.getRetailSalesInRange(start, end)) {
        _extraRetail[r.id] = r;
      }
    } catch (e) {
      debugPrint('History shop sales load failed: $e');
    }
    notifyListeners();
  }

  final Map<String, PettyCashExpense> _extraPetty = {};

  Future<void> _loadMonthSmallMoney(DateTime from, DateTime end) async {
    try {
      for (final r in await _repository.getShowerRecordsInRange(from, end)) {
        _extraShowers[r.id] = r;
      }
    } catch (e) {
      debugPrint('Month showers load failed: $e');
    }
    try {
      for (final r in await _repository.getRetailSalesInRange(from, end)) {
        _extraRetail[r.id] = r;
      }
    } catch (e) {
      debugPrint('Month shop sales load failed: $e');
    }
    try {
      for (final e in await _repository.getPettyCashInRange(from, end)) {
        _extraPetty[e.id] = e;
      }
    } catch (e) {
      debugPrint('Month petty cash load failed: $e');
    }
  }

  List<PettyCashExpense> get _moneyPetty {
    if (_extraPetty.isEmpty) return _pettyCashExpenses;
    final ids = {for (final e in _pettyCashExpenses) e.id};
    return [..._pettyCashExpenses, ..._extraPetty.values.where((e) => !ids.contains(e.id))];
  }

  /// Showers / shop sales counted for money: the kept lists plus any fetched for a range.
  List<ShowerRecord> get _moneyShowers {
    if (_extraShowers.isEmpty) return _showerRecords;
    final ids = {for (final r in _showerRecords) r.id};
    return [..._showerRecords, ..._extraShowers.values.where((r) => !ids.contains(r.id))];
  }

  List<RetailSaleRecord> get _moneyRetail {
    if (_extraRetail.isEmpty) return _retailSales;
    final ids = {for (final r in _retailSales) r.id};
    return [..._retailSales, ..._extraRetail.values.where((r) => !ids.contains(r.id))];
  }

  /// Showers and shop sales in a period, newest first (history lists).
  List<ShowerRecord> showerRecordsIn(bool Function(DateTime) inPeriod, {String? deskRole}) => _moneyShowers
      .where((r) => inPeriod(r.recordedAt) && (deskRole == null || ShowerBatch.deskOfRole(r.recordedByRole) == deskRole))
      .toList()
    ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

  List<RetailSaleRecord> retailSalesIn(bool Function(DateTime) inPeriod, {String? deskRole}) => _moneyRetail
      .where((r) => inPeriod(r.recordedAt) && (deskRole == null || ShowerBatch.deskOfRole(r.recordedByRole) == deskRole))
      .toList()
    ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

  Future<void> _refreshBookingsAndBays() async {
    _bays = await _repository.getBays();
    _publicQueueSnapshot = await _repository.getPublicQueueSnapshot();
    await _loadBookings();
    _bookings = _bookings.map((b) {
      if (_deletedStationReceiptBookingIds.contains(b.id)) {
        return b.copyWith(
          payment: b.payment.copyWith(
            clearReceiptScreenshot: true,
            verificationStatus: 'unverified',
          ),
        );
      }
      return b;
    }).toList();
    _syncOnlineBookingAlerts(_bookings);
    _commissionLogs = await _repository.getCommissionLogs();
    notifyListeners();
  }

  /// Lightweight silent poll used by Cashier & Operational Manager dashboards to detect new online bookings.
  Future<void> pollNewOnlineBookings() async {
    try {
      final alerts = await _repository.getPendingOnlineAlerts();
      if (alerts.isEmpty) {
        return;
      }
      bool hasNew = false;
      for (final a in alerts) {
        final existingIdx = _bookings.indexWhere((b) => b.id == a.id);
        if (existingIdx == -1) {
          _bookings.insert(0, a);
          hasNew = true;
        } else if (_bookings[existingIdx].status != a.status) {
          _bookings[existingIdx] = a;
          hasNew = true;
        }
      }
      _syncOnlineBookingAlerts(alerts, notify: true);
      if (hasNew) {
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Online booking poll error: $e');
    }
  }

  /// Real-time single-booking status refresher for customer LiveTrackingScreen
  /// Pulls the latest live status from repository without querying unbounded tables.
  Future<bool> refreshActiveBooking(String bookingId) async {
    try {
      final updated = await _repository.getBookingById(bookingId);
      if (updated != null) {
        final existingIdx = _bookings.indexWhere((b) => b.id == bookingId);
        if (existingIdx >= 0) {
          final current = _bookings[existingIdx];
          if (current.status != updated.status ||
              current.assignedBay != updated.assignedBay ||
              current.assignedWasherName != updated.assignedWasherName ||
              current.payment.isPaid != updated.payment.isPaid) {
            _bookings[existingIdx] = updated;
            notifyListeners();
          }
        } else {
          _bookings.insert(0, updated);
          notifyListeners();
        }
      }
      return true;
    } catch (e) {
      debugPrint('Real-time booking refresh error: $e');
      return false;
    }
  }

  /// On-demand pagination: fetches next batch of 50 older historical bookings from Supabase.
  Future<int> loadOlderBookings() async {
    if (_isLoadingOlderBookings || !_hasMoreOlderBookings) return 0;
    _isLoadingOlderBookings = true;
    notifyListeners();
    try {
      final older = await _repository.getOlderBookings(
        offset: _bookings.length,
        limit: 50,
      );
      if (older.isEmpty) {
        _hasMoreOlderBookings = false;
        _isLoadingOlderBookings = false;
        notifyListeners();
        return 0;
      }
      int addedCount = 0;
      for (final b in older) {
        _extraBookings[b.id] = b;
      }
      for (final b in older) {
        if (!_bookings.any((existing) => existing.id == b.id)) {
          _bookings.add(b);
          addedCount++;
        }
      }
      if (older.length < 50) {
        _hasMoreOlderBookings = false;
      }
      _isLoadingOlderBookings = false;
      notifyListeners();
      return addedCount;
    } catch (e) {
      debugPrint('Error loading older bookings: $e');
      _isLoadingOlderBookings = false;
      notifyListeners();
      return 0;
    }
  }

  /// On-demand date range lookup for Admin Dashboard: loads exact historical range without truncation.
  Future<List<WashBooking>> fetchBookingsForDateRange(DateTime start, DateTime end) async {
    try {
      final list = await _repository.getBookingsForDateRange(start, end);
      for (final b in list) {
        _extraBookings[b.id] = b;
      }
      bool anyAdded = false;
      for (final b in list) {
        if (!_bookings.any((existing) => existing.id == b.id)) {
          _bookings.add(b);
          anyAdded = true;
        }
      }
      if (anyAdded) notifyListeners();
      return list;
    } catch (e) {
      debugPrint('Error fetching date range bookings: $e');
      return [];
    }
  }

  // --- Inventory & Stock Management (Option B Audited) ---

  /// Only the Admin changes the asset list (the Storekeeper sends a repair request).
  Future<void> saveFixedAsset(FixedAsset asset) async {
    if (_currentRole != UserRole.admin && !_isSuperAdmin) return;
    final idx = _fixedAssets.indexWhere((a) => a.id == asset.id);
    if (idx != -1) {
      _fixedAssets[idx] = asset;
    } else {
      _fixedAssets.add(asset);
    }
    notifyListeners();
    await _repository.saveFixedAsset(asset);
  }

  Future<void> decommissionFixedAsset(String id, String reason) async {
    if (_currentRole != UserRole.admin && !_isSuperAdmin) return;
    final idx = _fixedAssets.indexWhere((a) => a.id == id);
    if (idx != -1) {
      final updated = _fixedAssets[idx].copyWith(
        condition: AssetCondition.decommissioned,
        decommissionReason: reason,
      );
      _fixedAssets[idx] = updated;
      notifyListeners();
      await _repository.saveFixedAsset(updated);
    }
  }

  Future<bool> deleteFixedAsset(String id) async {
    if (!isSuperAdmin) {
      return false; // Option B: Only Super Admin can permanently delete
    }
    _fixedAssets.removeWhere((a) => a.id == id);
    notifyListeners();
    await _repository.deleteFixedAsset(id);
    return true;
  }

  Future<void> saveConsumable(ConsumableItem item) async {
    final idx = _consumables.indexWhere((c) => c.id == item.id);
    // New store items are added by the Admin, not the Storekeeper.
    if (idx == -1 && _currentRole == UserRole.storekeeper) return;
    if (idx != -1) {
      _consumables[idx] = item;
    } else {
      _consumables.add(item);
    }
    notifyListeners();
    await _repository.saveConsumable(item);
  }

  Future<void> receiveStock({
    required String itemId,
    required double quantity,
    required double unitCostEtb,
    required String supplier,
    String? unit,
    String? invoiceScreenshot,
    String notes = '',
  }) async {
    // The Storekeeper adds stock only by signing for an Admin purchase.
    if (_currentRole == UserRole.storekeeper && !_receivingPurchase) return;
    final idx = _consumables.indexWhere((c) => c.id == itemId);
    if (idx != -1) {
      final item = _consumables[idx];
      final newStock = item.currentStock + quantity;
      final updated = item.copyWith(
        currentStock: newStock,
        unit: (unit != null && unit.isNotEmpty) ? unit : item.unit,
        unitCostEtb: unitCostEtb > 0 ? unitCostEtb : item.unitCostEtb,
      );
      _consumables[idx] = updated;

      final tx = StockTransaction(
        id: _uid('STX'),
        date: DateTime.now(),
        itemId: item.id,
        itemName: item.name,
        type: 'receiveStock',
        quantity: quantity,
        unit: unit ?? item.unit,
        unitCostEtb: unitCostEtb,
        totalCostEtb: quantity * unitCostEtb,
        supplier: supplier,
        invoiceScreenshot: invoiceScreenshot,
        notes: notes,
      );
      _stockTransactions.insert(0, tx);
      notifyListeners();

      await _repository.saveConsumable(updated);
      await _repository.recordStockTransaction(tx);
    }
  }

  Future<void> undoExchangeConsumable(String transactionId) =>
      _onlyOnce<void>('undoExchange:$transactionId', null, () => _undoExchangeConsumable(transactionId));

  Future<void> _undoExchangeConsumable(String transactionId) async {
    final txIdx = _stockTransactions.indexWhere((t) => t.id == transactionId);
    if (txIdx != -1) {
      final tx = _stockTransactions[txIdx];
      final cIdx = _consumables.indexWhere((c) => c.id == tx.itemId);
      if (cIdx != -1) {
        final item = _consumables[cIdx];
        final restoredStock = item.currentStock + tx.quantity;
        final updated = item.copyWith(currentStock: restoredStock);
        _consumables[cIdx] = updated;
        await _repository.saveConsumable(updated);
      }
      _stockTransactions.removeAt(txIdx);
      notifyListeners();
      // Saved as an undo row pointing at the exchange (earlier the undo stayed on this phone
      // and the exchange came back after a reload). Nothing is deleted.
      try {
        await _repository.recordStockTransaction(StockTransaction(
          id: _uid('UNDO'),
          date: DateTime.now(),
          itemId: tx.itemId,
          itemName: tx.itemName,
          type: 'undo',
          quantity: tx.quantity,
          unit: tx.unit,
          recordedBy: activeStaffFullName ?? 'Storekeeper',
          notes: 'Undo of ${tx.id}',
          reversesId: tx.id,
        ));
      } catch (e) {
        debugPrint('Undo save failed: $e');
      }
    }
  }

  Future<void> issueInitialFloat({
    required String itemId,
    required double quantity,
    required String receiverName,
    String? notes,
  }) async {
    final idx = _consumables.indexWhere((c) => c.id == itemId);
    if (idx != -1 && _consumables[idx].isMaintenance) return; // not a washing float item
    if (idx != -1) {
      final item = _consumables[idx];
      final newStock = (item.currentStock - quantity).clamp(0.0, double.infinity);
      final updated = item.copyWith(currentStock: newStock);
      _consumables[idx] = updated;

      final tx = StockTransaction(
        id: _uid('FLT'),
        date: DateTime.now(),
        itemId: item.id,
        itemName: item.name,
        type: 'initialFloatIssue',
        quantity: quantity,
        unit: item.unit,
        unitCostEtb: item.unitCostEtb,
        totalCostEtb: quantity * item.unitCostEtb,
        supplier: receiverName,
        notes: (notes != null && notes.isNotEmpty)
            ? 'Initial Working Float issued to $receiverName. $notes'
            : 'Initial Working Float issued to $receiverName.',
      );
      _stockTransactions.insert(0, tx);
      notifyListeners();

      await _repository.saveConsumable(updated);
      await _repository.recordStockTransaction(tx);
    }
  }

  /// A maintenance supply (not for washing) handed out on request: stock goes down and the
  /// cost is the Admin's own (not in the washers' 25%). [receiverName]: who asked for it.
  Future<bool> issueMaintenanceItem({
    required String itemId,
    required double quantity,
    required String receiverName,
    String? purpose,
  }) async {
    if (_currentRole != UserRole.storekeeper && _currentRole != UserRole.admin) return false;
    final idx = _consumables.indexWhere((c) => c.id == itemId);
    if (idx == -1 || quantity <= 0) return false;
    final item = _consumables[idx];
    if (!item.isMaintenance) return false;
    final updated = item.copyWith(currentStock: (item.currentStock - quantity).clamp(0.0, double.infinity));
    _consumables[idx] = updated;
    final why = (purpose ?? '').trim();
    final tx = StockTransaction(
      id: _uid('MNT'),
      date: DateTime.now(),
      itemId: item.id,
      itemName: item.name,
      type: 'maintenanceIssue',
      quantity: quantity,
      unit: item.unit,
      unitCostEtb: item.unitCostEtb,
      totalCostEtb: quantity * item.unitCostEtb,
      supplier: receiverName,
      notes: why.isEmpty ? 'Issued to $receiverName (maintenance).' : 'Issued to $receiverName (maintenance): $why',
    );
    _stockTransactions.insert(0, tx);
    notifyListeners();
    await _repository.saveConsumable(updated);
    await _repository.recordStockTransaction(tx);
    return true;
  }

  Future<void> exchangeConsumableEmptyForNew({
    required String itemId,
    required double quantity,
    required String washerTeamLeaderName,
    String? notes,
  }) async {
    final idx = _consumables.indexWhere((c) => c.id == itemId);
    // Maintenance supplies are issued on request, not exchanged with the head washer.
    if (idx != -1 && _consumables[idx].isMaintenance) return;
    if (idx != -1) {
      final item = _consumables[idx];
      final newStock = (item.currentStock - quantity).clamp(0.0, double.infinity);
      final updated = item.copyWith(currentStock: newStock);
      _consumables[idx] = updated;

      final tx = StockTransaction(
        id: _uid('EXCH'),
        date: DateTime.now(),
        itemId: item.id,
        itemName: item.name,
        type: 'emptyExchangeConsumption',
        quantity: quantity,
        unit: item.unit,
        unitCostEtb: item.unitCostEtb,
        totalCostEtb: quantity * item.unitCostEtb,
        supplier: washerTeamLeaderName,
        notes: (notes != null && notes.isNotEmpty)
            ? '$washerTeamLeaderName returned $quantity empty ${item.unit} & received fresh full container(s). $notes'
            : '$washerTeamLeaderName returned $quantity empty ${item.unit} & received fresh full container(s).',
      );
      _stockTransactions.insert(0, tx);
      notifyListeners();

      await _repository.saveConsumable(updated);
      await _repository.recordStockTransaction(tx);
    }
  }

  Future<void> decommissionConsumable(String id, String reason) async {
    // Out of use only by the Super Admin (or his approval of a write-off request).
    if (!_isSuperAdmin && !_applyingWriteOff) return;
    final idx = _consumables.indexWhere((c) => c.id == id);
    if (idx != -1) {
      final updated = _consumables[idx].copyWith(
        isDecommissioned: true,
        decommissionReason: reason,
      );
      _consumables[idx] = updated;
      notifyListeners();
      await _repository.saveConsumable(updated);
    }
  }

  Future<bool> deleteConsumable(String id) async {
    if (!isSuperAdmin) {
      return false; // Option B: Only Super Admin can permanently delete
    }
    _consumables.removeWhere((c) => c.id == id);
    notifyListeners();
    await _repository.deleteConsumable(id);
    return true;
  }

  Future<void> startDailyHandover({
    required String washerTeamLeaderName,
    required Map<String, double> issuedQuantities,
    String notes = '',
  }) async {
    final handover = DailyHandover(
      id: _uid('DHO'),
      date: DateTime.now(),
      washerTeamLeaderName: washerTeamLeaderName,
      issuedQuantities: issuedQuantities,
      status: HandoverStatus.active,
      checkedOutAt: DateTime.now(),
      notes: notes,
    );
    _dailyHandovers.insert(0, handover);
    notifyListeners();
    await _repository.saveDailyHandover(handover);
  }

  Future<void> completeDailyHandover({
    required String handoverId,
    required Map<String, double> returnedQuantities,
    String notes = '',
  }) async {
    final idx = _dailyHandovers.indexWhere((h) => h.id == handoverId);
    if (idx != -1) {
      final active = _dailyHandovers[idx];
      final consumed = <String, double>{};

      active.issuedQuantities.forEach((itemId, issued) {
        final returned = returnedQuantities[itemId] ?? 0.0;
        final netConsumed = (issued - returned).clamp(0.0, double.infinity);
        consumed[itemId] = netConsumed;

        // Decrement consumable stock
        final cIdx = _consumables.indexWhere((c) => c.id == itemId);
        if (cIdx != -1) {
          final cItem = _consumables[cIdx];
          final updatedStock = (cItem.currentStock - netConsumed).clamp(0.0, double.infinity);
          final updatedItem = cItem.copyWith(currentStock: updatedStock);
          _consumables[cIdx] = updatedItem;
          _repository.saveConsumable(updatedItem);

          if (netConsumed > 0) {
            final tx = StockTransaction(
              id: 'STX-${DateTime.now().millisecondsSinceEpoch}-$itemId',
              date: DateTime.now(),
              itemId: itemId,
              itemName: cItem.name,
              type: 'dailyConsumption',
              quantity: netConsumed,
              unitCostEtb: cItem.unitCostEtb,
              totalCostEtb: netConsumed * cItem.unitCostEtb,
              notes: 'Daily Handover consumed by ${active.washerTeamLeaderName} team',
            );
            _stockTransactions.insert(0, tx);
            _repository.recordStockTransaction(tx);
          }
        }
      });

      final todayWashes = _bookings.where((b) => b.status == WashStatus.completed).length;

      final completed = active.copyWith(
        returnedQuantities: returnedQuantities,
        consumedQuantities: consumed,
        status: HandoverStatus.completed,
        checkedInAt: DateTime.now(),
        carsWashedDuringShift: todayWashes,
        notes: notes.isNotEmpty ? notes : active.notes,
      );

      _dailyHandovers[idx] = completed;
      notifyListeners();
      await _repository.saveDailyHandover(completed);
    }
  }

  Future<void> _refreshPricing() async {
    _packages = await _repository.getPackages();
    _serviceItems = await _repository.getServiceItems();
    notifyListeners();
  }

  Future<void> _refreshStaff() async {
    _staff = await _repository.getStaffMembers();
    _commissionLogs = await _repository.getCommissionLogs();
    notifyListeners();
  }

  Future<void> _refreshCredentials() async {
    final raw = await _repository.getStaffCredentials();
    _credentials = _deduplicateCredentials(raw);
    notifyListeners();
  }

  static List<StaffCredential> _deduplicateCredentials(List<StaffCredential> raw) {
    final Map<String, StaffCredential> uniqueMap = {};
    for (final c in raw) {
      if (c.role == UserRole.admin &&
          c.username.toLowerCase() != 'admin' &&
          (c.fullName.toLowerCase() == 'bishe super admin' ||
              c.username.toLowerCase() == 'tare' ||
              c.username.toLowerCase() == 'dawit')) {
        continue;
      }
      final key = (c.role == UserRole.admin || c.fullName.toLowerCase() == 'bishe super admin')
          ? 'role_admin'
          : '${c.role.name}_${c.username.toLowerCase()}';
      uniqueMap.putIfAbsent(key, () => c);
    }
    return uniqueMap.values.toList();
  }
}

/// What changed in a car's order during the wash, at standard prices.
class OrderChangeQuote {
  final bool isChecklist;
  final List<String> added;
  final List<String> removed;
  final WashPackage? fromPackage;
  final WashPackage? toPackage;
  final double standardDelta;
  final Map<String, double> addedPrices;
  final Map<String, double> removedPrices;

  const OrderChangeQuote({
    required this.isChecklist,
    required this.added,
    required this.removed,
    required this.fromPackage,
    required this.toPackage,
    required this.standardDelta,
    this.addedPrices = const {},
    this.removedPrices = const {},
  });

  bool get hasChange => added.isNotEmpty || removed.isNotEmpty || toPackage != null;

  String describe() {
    final parts = <String>[
      if (toPackage != null) '${fromPackage!.name} → ${toPackage!.name}',
      for (final a in added) '+$a',
      for (final r in removed) '-$r',
    ];
    return parts.join(', ');
  }
}

/// Calls [onResume] when the app comes back to the front (phone woken, tab shown again).
class _AppResumeWatcher with WidgetsBindingObserver {
  final VoidCallback onResume;
  _AppResumeWatcher(this.onResume);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) onResume();
  }
}
