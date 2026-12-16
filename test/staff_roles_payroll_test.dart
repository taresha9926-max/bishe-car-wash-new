import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/features/admin/domain/models/commission_disbursement.dart';
import 'package:bishe_car_wash/features/admin/domain/models/pending_approval_request.dart';
import 'package:bishe_car_wash/features/admin/domain/models/staff_member.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';

/// Every employee is in the staff & payroll list; only Washers are washers; daily
/// attendance for all; the Accountant records monthly pay (salary + washer commission).
void main() {
  late WashRepositoryImpl repo;

  Future<AppStateNotifier> newState() async {
    repo = WashRepositoryImpl();
    final state = AppStateNotifier(repository: repo);
    await state.loadData();
    state.switchRole(UserRole.cashier);
    return state;
  }

  void asAdmin(AppStateNotifier s, {bool superAdmin = true}) {
    s.switchRole(UserRole.admin);
    s.setSuperAdminStatus(superAdmin);
  }

  test('roles saved as text are read back, old values included', () {
    expect(StaffRole.fromDb('washer'), StaffRole.washer);
    expect(StaffRole.fromDb('leadDetailer'), StaffRole.washer);
    expect(StaffRole.fromDb('admin'), StaffRole.operationalManager);
    expect(StaffRole.fromDb('operationalManager'), StaffRole.operationalManager);
    expect(StaffRole.fromDb('secondaryAdmin'), StaffRole.secondaryAdmin);
    expect(StaffRole.fromDb('cashier'), StaffRole.cashier);
    expect(StaffRole.fromDb('security'), StaffRole.security);
    expect(StaffRole.fromDb('custom:Driver'), StaffRole.custom);
    expect(StaffRole.customTitleFromDb('custom:Driver'), 'Driver');
    expect(StaffRole.customTitleFromDb('washer'), isNull);

    const driver = StaffMember(
      id: 'x', name: 'Bekele', phone: '', role: StaffRole.custom, baseSalaryMonthlyETB: 3000, customTitle: 'Driver',
    );
    expect(driver.roleDbValue, 'custom:Driver');
    expect(driver.roleLabel('EN'), 'Driver');
    expect(driver.isWasher, isFalse);
    expect(StaffRole.secretary.localizedName('EN'), 'Secretary');
  });

  test('only staff saved as Washer are washers; other staff have no commission', () async {
    final state = await newState();
    final washersBefore = state.availableWashers.length;
    asAdmin(state);
    await state.addStaffMember(
      name: 'Gemechu', phone: '0911', role: StaffRole.security, baseSalary: 3500, commissionRate: 0.2,
    );
    await state.addStaffMember(
      name: 'Bekele', phone: '0912', role: StaffRole.custom, baseSalary: 3000, customTitle: 'Driver',
    );
    expect(state.availableWashers.length, washersBefore);
    expect(state.availableWashers.every((w) => w.role == StaffRole.washer), isTrue);
    final guard = state.nonWasherStaff.firstWhere((s) => s.name == 'Gemechu');
    expect(guard.commissionRate, 0.0);
    final driver = state.nonWasherStaff.firstWhere((s) => s.name == 'Bekele');
    expect(driver.roleLabel('EN'), 'Driver');
    // Salaries of everyone count, not only washers.
    expect(state.monthlyTotalBaseSalary,
        closeTo(state.staff.fold<double>(0.0, (sum, s) => sum + s.baseSalaryMonthlyETB), 0.01));
  });

  test('daily attendance for non-washers; absent days show on the payroll', () async {
    final state = await newState();
    asAdmin(state);
    await state.addStaffMember(name: 'Almaz', phone: '0913', role: StaffRole.cleaner, baseSalary: 2500);
    final cleaner = state.nonWasherStaff.firstWhere((s) => s.name == 'Almaz');
    expect(state.isStaffPresentToday(cleaner.id), isTrue);
    state.setStaffAttendance(cleaner.id, false);
    expect(state.isStaffPresentToday(cleaner.id), isFalse);
    await Future<void>.delayed(Duration.zero);
    state.switchRole(UserRole.accountant);
    await state.loadPayrollMonth(DateTime.now(), force: true);
    final line = state.payrollLines.firstWhere((l) => l.staffId == cleaner.id);
    expect(line.absentDays, 1);
    expect(line.commission, 0.0);
    expect(line.totalDue, 2500);
  });

  test('washer commission comes from the desks car shares; only Accountant / Super Admin pay', () async {
    final state = await newState();
    final washer = state.availableWashers.first;
    final today = DateTime.now();
    await repo.saveCommissionDisbursement(CommissionDisbursement(
      id: CommissionDisbursement.idFor(today, 'cashier'),
      shiftDate: today,
      desk: 'cashier',
      poolAmount: 300,
      washerShares: {washer.id: 300},
      disbursedBy: 'Chaltu',
      disbursedByRole: 'cashier',
      disbursedAt: today,
    ));
    await state.loadPayrollMonth(today, force: true);
    final line = state.payrollLines.firstWhere((l) => l.staffId == washer.id);
    // New pay rules: the desks record car shares; commission = share × the washer's own rate.
    expect(line.carShares, 300);
    expect(line.commission, closeTo(300 * state.washerOwnRate(washer.id), 0.01));
    expect(line.totalDue, closeTo(washer.baseSalaryMonthlyETB + 300 * state.washerOwnRate(washer.id), 0.01));

    // Cashier and a secondary admin cannot record pay.
    expect(await state.recordSalaryPayment(staffId: washer.id, deductions: 0, method: 'cash'), 'payrollPayNotAllowed');
    asAdmin(state, superAdmin: false);
    expect(await state.recordSalaryPayment(staffId: washer.id, deductions: 0, method: 'cash'), 'payrollPayNotAllowed');

    state.switchRole(UserRole.accountant);
    state.setSuperAdminStatus(false);
    expect(await state.recordSalaryPayment(staffId: washer.id, deductions: line.totalDue + 1, method: 'cash'),
        'payrollDeductionInvalid');
    expect(await state.recordSalaryPayment(staffId: washer.id, deductions: 200, note: 'advance', method: 'bank'), isNull);
    final paid = state.payrollLines.firstWhere((l) => l.staffId == washer.id).payment!;
    expect(paid.netPaid, closeTo(line.totalDue - 200, 0.01));
    expect(paid.method, 'bank');
    expect(paid.deductionNote, 'advance');

    // Reloading the month keeps the payment.
    await state.loadPayrollMonth(today, force: true);
    expect(state.payrollLines.firstWhere((l) => l.staffId == washer.id).isPaid, isTrue);
  });

  test('a Secondary Admin change is saved for the Super Admin on another device', () async {
    final first = await newState();
    final rateBefore = first.teamCommissionRate;
    asAdmin(first, superAdmin: false);
    await first.setTeamCommissionRate(0.20);
    expect(first.teamCommissionRate, rateBefore); // not changed yet
    expect(first.pendingApprovals.single.actionType, ApprovalActionType.otherChange);
    expect((await repo.getPendingApprovals()).length, 1); // saved, not only on this device

    // The Super Admin on another device (same database) sees it and approves it.
    final other = AppStateNotifier(repository: repo);
    await other.loadData();
    asAdmin(other);
    await other.refreshPendingApprovals();
    expect(other.pendingApprovals.length, 1);
    await other.approveRequest(other.pendingApprovals.single.id);
    expect(other.teamCommissionRate, closeTo(0.20, 0.0001));
    expect(await repo.getPendingApprovals(), isEmpty);

    // The first device still shows it; approving there again changes nothing twice.
    first.setSuperAdminStatus(true);
    await first.approveRequest(first.pendingApprovals.single.id);
    expect(first.pendingApprovals, isEmpty);
    expect(first.teamCommissionRate, rateBefore);
  });

  test('a Secondary Admin cannot set a PayGuard token or decide requests', () async {
    final state = await newState();
    asAdmin(state, superAdmin: false);
    expect(await state.setPayGuardToken('phone-1', 'secret'), 'superAdminOnlyAction');
    await state.setTeamCommissionRate(0.18);
    final id = state.pendingApprovals.single.id;
    await state.approveRequest(id); // ignored: not the Super Admin
    state.rejectRequest(id); // ignored
    expect(state.pendingApprovals.length, 1);
    state.setSuperAdminStatus(true);
    state.rejectRequest(id);
    expect(state.pendingApprovals, isEmpty);
    expect(await repo.getPendingApprovals(), isEmpty);
  });

  test('the Super Admin sees each request in detail: now and requested values', () async {
    final state = await newState();
    final washer = state.availableWashers.first;
    asAdmin(state, superAdmin: false);
    await state.updateStaffSalary(staffId: washer.id, baseSalary: washer.baseSalaryMonthlyETB + 500, commissionRate: washer.commissionRate);
    await state.setTeamCommissionRate(0.20);
    state.setSuperAdminStatus(true);

    final salaryReq = state.pendingApprovals.firstWhere((r) => r.actionType == ApprovalActionType.updateSalary);
    final salary = state.approvalDetails(salaryReq);
    expect(salary.first.after, washer.name);
    final pay = salary.firstWhere((d) => d.label == state.tr('apprSalary'));
    expect(pay.isChange, isTrue);
    expect(pay.before, isNot(pay.after));

    final rateReq = state.pendingApprovals.firstWhere((r) => r.actionType == ApprovalActionType.otherChange);
    final rate = state.approvalDetails(rateReq).single;
    expect(rate.after, '20.0%');
    expect(rate.isChange, isTrue);
  });
}
