class PettyCashExpense {
  final String id;
  final double amount;
  final String category;
  final String reason;
  final String? receiptScreenshot;
  final String loggedByCashier;
  final DateTime loggedAt;
  /// 'cashier' or 'manager' (who paid it from their cash). Null on old records.
  final String? loggedByRole;

  const PettyCashExpense({
    required this.id,
    required this.amount,
    required this.category,
    required this.reason,
    this.receiptScreenshot,
    required this.loggedByCashier,
    required this.loggedAt,
    this.loggedByRole,
  });

  String get cashierName => loggedByCashier;
  String? get voucherScreenshot => receiptScreenshot;

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'category': category,
    'reason': reason,
    'receipt_screenshot': receiptScreenshot,
    'logged_by_cashier': loggedByCashier,
    'logged_at': loggedAt.toIso8601String(),
    'logged_by_role': loggedByRole,
  };

  factory PettyCashExpense.fromJson(Map<String, dynamic> json) => PettyCashExpense(
    id: json['id'] as String,
    amount: (json['amount'] as num).toDouble(),
    category: json['category'] as String? ?? 'General Expense',
    reason: json['reason'] as String? ?? '',
    receiptScreenshot: json['receipt_screenshot'] as String?,
    loggedByCashier: json['logged_by_cashier'] as String? ?? 'Cashier',
    loggedAt: json['logged_at'] != null
        ? DateTime.parse(json['logged_at'] as String)
        : DateTime.now(),
    loggedByRole: json['logged_by_role'] as String?,
  );

  // ---- petty_cash_expenses table row (times saved in UTC) ----
  /// Desk that paid it: 'cashier' or 'manager' (the table allows only these two).
  String get deskRole {
    final r = (loggedByRole ?? '').toLowerCase();
    return (r == 'manager' || r == 'operationalmanager') ? 'manager' : 'cashier';
  }

  Map<String, dynamic> toDbRow() => {
    'id': id,
    'amount': amount,
    'category': category,
    'reason': reason,
    'receipt_screenshot': receiptScreenshot,
    'logged_by': loggedByCashier,
    'logged_by_role': deskRole,
    'logged_at': loggedAt.toUtc().toIso8601String(),
  };

  static PettyCashExpense fromDbRow(Map<String, dynamic> r) {
    final a = r['amount'];
    return PettyCashExpense(
      id: r['id']?.toString() ?? '',
      amount: a is num ? a.toDouble() : (double.tryParse(a?.toString() ?? '') ?? 0.0),
      category: r['category']?.toString() ?? 'General Expense',
      reason: r['reason']?.toString() ?? '',
      receiptScreenshot: r['receipt_screenshot']?.toString(),
      loggedByCashier: r['logged_by']?.toString() ?? 'Cashier',
      loggedAt: DateTime.tryParse(r['logged_at']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
      loggedByRole: r['logged_by_role']?.toString(),
    );
  }
}
