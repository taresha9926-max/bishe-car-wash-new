import 'package:bishe_car_wash/core/utils/ethiopian_calendar.dart';
/// One staff member's monthly pay, recorded by the Accountant (or the Super Admin)
/// when it is paid. One row per staff member per month (table salary_payments).
class SalaryPayment {
  final String id; // e.g. 2026-12-<staffId>
  final DateTime payMonth; // first day of the month
  final String staffId;
  final String staffName;
  final String staffRole; // role shown on screen when paid
  final double baseSalary;
  final double commission; // washers only
  final double deductions; // absences, advances (entered by the Accountant)
  final String deductionNote;
  final double netPaid;
  final String method; // 'cash' or 'bank'
  final DateTime paidAt;
  final String paidBy;

  const SalaryPayment({
    required this.id,
    required this.payMonth,
    required this.staffId,
    required this.staffName,
    required this.staffRole,
    required this.baseSalary,
    required this.commission,
    required this.deductions,
    required this.deductionNote,
    required this.netPaid,
    required this.method,
    required this.paidAt,
    required this.paidBy,
  });

  /// First day of the pay month (Ethiopian month; Pagume belongs to Nehase).
  static DateTime monthStart(DateTime d) => EthiopianCalendar.payMonthStart(d);

  static String monthKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

  static String idFor(DateTime month, String staffId) => '${monthKey(month)}-$staffId';

  static String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toDbRow() => {
        'id': id,
        'pay_month': _dateKey(monthStart(payMonth)),
        'staff_id': staffId,
        'staff_name': staffName,
        'staff_role': staffRole,
        'base_salary': baseSalary,
        'commission': commission,
        'deductions': deductions,
        'deduction_note': deductionNote.isEmpty ? null : deductionNote,
        'net_paid': netPaid,
        'method': method,
        'paid_at': paidAt.toUtc().toIso8601String(),
        'paid_by': paidBy,
      };

  static double _d(dynamic v) => v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0.0;

  static SalaryPayment? fromDbRow(dynamic json) {
    if (json is! Map) return null;
    final id = json['id']?.toString() ?? '';
    final staffId = json['staff_id']?.toString() ?? '';
    if (id.isEmpty || staffId.isEmpty) return null;
    return SalaryPayment(
      id: id,
      payMonth: DateTime.tryParse(json['pay_month']?.toString() ?? '') ?? DateTime.now(),
      staffId: staffId,
      staffName: json['staff_name']?.toString() ?? '',
      staffRole: json['staff_role']?.toString() ?? '',
      baseSalary: _d(json['base_salary']),
      commission: _d(json['commission']),
      deductions: _d(json['deductions']),
      deductionNote: json['deduction_note']?.toString() ?? '',
      netPaid: _d(json['net_paid']),
      method: json['method']?.toString() == 'bank' ? 'bank' : 'cash',
      paidAt: (DateTime.tryParse(json['paid_at']?.toString() ?? '') ?? DateTime.now()).toLocal(),
      paidBy: json['paid_by']?.toString() ?? '',
    );
  }
}

/// One row of the monthly payroll: what a staff member is due and whether it was paid.
class PayrollLine {
  final String staffId;
  final String name;
  final String roleLabel;
  final bool isWasher;
  final int absentDays;
  final double baseSalary;
  final double commission;
  final SalaryPayment? payment; // the payment of the picked month (one-month range only)
  final double paidAmount; // net paid in the picked range
  final double tipsPaidCash; // tips the desks already paid in cash at closing (not in totalDue)
  final double carShares; // new rules: the washer's share of the cars' prices in the range

  const PayrollLine({
    required this.staffId,
    required this.name,
    required this.roleLabel,
    required this.isWasher,
    required this.absentDays,
    required this.baseSalary,
    required this.commission,
    this.payment,
    this.paidAmount = 0.0,
    this.tipsPaidCash = 0.0,
    this.carShares = 0.0,
  });

  double get totalDue => baseSalary + commission;
  bool get isPaid => payment != null;
}
