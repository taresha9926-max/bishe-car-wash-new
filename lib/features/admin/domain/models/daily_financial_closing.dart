class DailyFinancialClosing {
  final String id;
  final DateTime closingDate;
  final DateTime closedAt;
  final String cashierName;
  final double grossRevenue;
  final double cashRevenue;
  final double digitalRevenue;
  final Map<String, double> providerBreakdown;
  final int carsWashedCount;
  final double commissionPool;
  final double netStationProfit;
  final double cashDeposited;
  final double pettyCashExpenses;
  final double cashRemaining;
  final Map<String, double> washerDividends;
  final String? notes;
  final bool isConfirmed;
  final String shiftType; // 'day' or 'night'
  final String closedByRole; // 'cashier' or 'manager'
  final String handoverTo; // 'Operational Manager' or 'Admin / Owner'
  final double handoverCashAmount;
  final bool isHandoverAccepted;
  final String? acceptedByName;
  final DateTime? acceptedAt;
  final double carriedCashAmount;
  final String handoverMethod; // 'manager_otp', 'bank_deposit', 'admin_otp'
  final String? handoverOtp; // 4-digit verification code
  final String? bankAccountName;
  final String? bankAccountNumber;
  final String? depositSlipRef;
  final int carpetsCleanedCount;
  final double carpetRevenue;
  final int showerUsersCount;
  final double showerRevenue;
  final int retailSalesCount;
  final double retailRevenue;
  final double retailCogs;
  final double totalTipsAmount;
  /// Set when the desk closed with digital payments not yet confirmed, marked not received
  /// or without an account: what was wrong and the reason given. The Admin is alerted.
  final String? digitalCheckWarning;
  /// "Corrected after closing": one line per record the Super Admin deleted from this
  /// shift after it was closed (what, how much, why). The closing totals stay as saved.
  final List<String> adminCorrections;
  /// Cash count at closing: what the drawer should hold, what was counted, the float
  /// the Cashier keeps (1000 ETB), and the reason for any difference.
  final double? expectedCash;
  final double? countedCash;
  final double floatKept;
  final String? varianceReason;

  double? get cashVariance => (countedCash == null || expectedCash == null) ? null : countedCash! - expectedCash!;

  const DailyFinancialClosing({
    required this.id,
    required this.closingDate,
    required this.closedAt,
    required this.cashierName,
    required this.grossRevenue,
    required this.cashRevenue,
    required this.digitalRevenue,
    required this.providerBreakdown,
    required this.carsWashedCount,
    required this.commissionPool,
    required this.netStationProfit,
    required this.cashDeposited,
    this.pettyCashExpenses = 0.0,
    required this.cashRemaining,
    required this.washerDividends,
    this.notes,
    this.isConfirmed = true,
    this.shiftType = 'day',
    this.closedByRole = 'cashier',
    this.handoverTo = 'Operational Manager',
    this.handoverCashAmount = 0.0,
    this.isHandoverAccepted = false,
    this.acceptedByName,
    this.acceptedAt,
    this.carriedCashAmount = 0.0,
    this.handoverMethod = 'manager_otp',
    this.handoverOtp,
    this.bankAccountName,
    this.bankAccountNumber,
    this.depositSlipRef,
    this.carpetsCleanedCount = 0,
    this.carpetRevenue = 0.0,
    this.showerUsersCount = 0,
    this.showerRevenue = 0.0,
    this.retailSalesCount = 0,
    this.retailRevenue = 0.0,
    this.retailCogs = 0.0,
    this.totalTipsAmount = 0.0,
    this.digitalCheckWarning,
    this.adminCorrections = const [],
    this.expectedCash,
    this.countedCash,
    this.floatKept = 0.0,
    this.varianceReason,
  });

  DailyFinancialClosing copyWith({
    bool? isHandoverAccepted,
    String? acceptedByName,
    DateTime? acceptedAt,
    bool? isConfirmed,
    String? handoverTo,
    String? handoverMethod,
    String? handoverOtp,
    String? bankAccountName,
    String? bankAccountNumber,
    String? depositSlipRef,
    int? carpetsCleanedCount,
    double? carpetRevenue,
    int? showerUsersCount,
    double? showerRevenue,
    int? retailSalesCount,
    double? retailRevenue,
    double? retailCogs,
    double? totalTipsAmount,
    String? digitalCheckWarning,
    List<String>? adminCorrections,
    double? expectedCash,
    double? countedCash,
    double? floatKept,
    String? varianceReason,
  }) {
    return DailyFinancialClosing(
      id: id,
      closingDate: closingDate,
      closedAt: closedAt,
      cashierName: cashierName,
      grossRevenue: grossRevenue,
      cashRevenue: cashRevenue,
      digitalRevenue: digitalRevenue,
      providerBreakdown: providerBreakdown,
      carsWashedCount: carsWashedCount,
      commissionPool: commissionPool,
      netStationProfit: netStationProfit,
      cashDeposited: cashDeposited,
      pettyCashExpenses: pettyCashExpenses,
      cashRemaining: cashRemaining,
      washerDividends: washerDividends,
      notes: notes,
      isConfirmed: isConfirmed ?? this.isConfirmed,
      shiftType: shiftType,
      closedByRole: closedByRole,
      handoverTo: handoverTo ?? this.handoverTo,
      handoverCashAmount: handoverCashAmount,
      isHandoverAccepted: isHandoverAccepted ?? this.isHandoverAccepted,
      acceptedByName: acceptedByName ?? this.acceptedByName,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      carriedCashAmount: carriedCashAmount,
      handoverMethod: handoverMethod ?? this.handoverMethod,
      handoverOtp: handoverOtp ?? this.handoverOtp,
      bankAccountName: bankAccountName ?? this.bankAccountName,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      depositSlipRef: depositSlipRef ?? this.depositSlipRef,
      carpetsCleanedCount: carpetsCleanedCount ?? this.carpetsCleanedCount,
      carpetRevenue: carpetRevenue ?? this.carpetRevenue,
      showerUsersCount: showerUsersCount ?? this.showerUsersCount,
      showerRevenue: showerRevenue ?? this.showerRevenue,
      retailSalesCount: retailSalesCount ?? this.retailSalesCount,
      retailRevenue: retailRevenue ?? this.retailRevenue,
      retailCogs: retailCogs ?? this.retailCogs,
      totalTipsAmount: totalTipsAmount ?? this.totalTipsAmount,
      digitalCheckWarning: digitalCheckWarning ?? this.digitalCheckWarning,
      adminCorrections: adminCorrections ?? this.adminCorrections,
      expectedCash: expectedCash ?? this.expectedCash,
      countedCash: countedCash ?? this.countedCash,
      floatKept: floatKept ?? this.floatKept,
      varianceReason: varianceReason ?? this.varianceReason,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'closingDate': closingDate.toIso8601String(),
      'closedAt': closedAt.toIso8601String(),
      'cashierName': cashierName,
      'grossRevenue': grossRevenue,
      'cashRevenue': cashRevenue,
      'digitalRevenue': digitalRevenue,
      'providerBreakdown': providerBreakdown,
      'carsWashedCount': carsWashedCount,
      'commissionPool': commissionPool,
      'netStationProfit': netStationProfit,
      'cashDeposited': cashDeposited,
      'pettyCashExpenses': pettyCashExpenses,
      'cashRemaining': cashRemaining,
      'washerDividends': washerDividends,
      'notes': notes,
      'isConfirmed': isConfirmed,
      'shiftType': shiftType,
      'closedByRole': closedByRole,
      'handoverTo': handoverTo,
      'handoverCashAmount': handoverCashAmount,
      'isHandoverAccepted': isHandoverAccepted,
      'acceptedByName': acceptedByName,
      'acceptedAt': acceptedAt?.toIso8601String(),
      'carriedCashAmount': carriedCashAmount,
      'handoverMethod': handoverMethod,
      'handoverOtp': handoverOtp,
      'bankAccountName': bankAccountName,
      'bankAccountNumber': bankAccountNumber,
      'depositSlipRef': depositSlipRef,
      'retailSalesCount': retailSalesCount,
      'retailRevenue': retailRevenue,
      'retailCogs': retailCogs,
      'digitalCheckWarning': digitalCheckWarning,
      'adminCorrections': adminCorrections,
      'expectedCash': expectedCash,
      'countedCash': countedCash,
      'floatKept': floatKept,
      'varianceReason': varianceReason,
    };
  }

  static double _safeDouble(dynamic val, [double fallback = 0.0]) {
    if (val == null) return fallback;
    if (val is num) return val.toDouble();
    if (val is String) return double.tryParse(val) ?? fallback;
    return fallback;
  }

  static int _safeInt(dynamic val, [int fallback = 0]) {
    if (val == null) return fallback;
    if (val is num) return val.toInt();
    if (val is String) return int.tryParse(val) ?? fallback;
    return fallback;
  }

  factory DailyFinancialClosing.fromMap(Map<String, dynamic> map) {
    return DailyFinancialClosing(
      id: map['id'] ?? '',
      closingDate: DateTime.tryParse(map['closingDate'] ?? '')?.toLocal() ?? DateTime.now(),
      closedAt: DateTime.tryParse(map['closedAt'] ?? '')?.toLocal() ?? DateTime.now(),
      cashierName: map['cashierName'] ?? 'Cashier',
      grossRevenue: _safeDouble(map['grossRevenue']),
      cashRevenue: _safeDouble(map['cashRevenue']),
      digitalRevenue: _safeDouble(map['digitalRevenue']),
      providerBreakdown: map['providerBreakdown'] is Map
          ? (map['providerBreakdown'] as Map).map((k, v) => MapEntry(k.toString(), _safeDouble(v)))
          : {},
      carsWashedCount: _safeInt(map['carsWashedCount']),
      commissionPool: _safeDouble(map['commissionPool']),
      netStationProfit: _safeDouble(map['netStationProfit']),
      cashDeposited: _safeDouble(map['cashDeposited']),
      pettyCashExpenses: _safeDouble(map['pettyCashExpenses']),
      cashRemaining: _safeDouble(map['cashRemaining']),
      washerDividends: map['washerDividends'] is Map
          ? (map['washerDividends'] as Map).map((k, v) => MapEntry(k.toString(), _safeDouble(v)))
          : {},
      notes: map['notes'],
      isConfirmed: map['isConfirmed'] ?? true,
      shiftType: map['shiftType'] ?? 'day',
      closedByRole: map['closedByRole'] ?? 'cashier',
      handoverTo: map['handoverTo'] ?? 'Operational Manager',
      handoverCashAmount: _safeDouble(map['handoverCashAmount']),
      isHandoverAccepted: map['isHandoverAccepted'] ?? false,
      acceptedByName: map['acceptedByName'],
      acceptedAt: map['acceptedAt'] != null ? DateTime.tryParse(map['acceptedAt'])?.toLocal() : null,
      carriedCashAmount: _safeDouble(map['carriedCashAmount']),
      handoverMethod: map['handoverMethod'] ?? 'manager_otp',
      handoverOtp: map['handoverOtp'],
      bankAccountName: map['bankAccountName'],
      bankAccountNumber: map['bankAccountNumber'],
      depositSlipRef: map['depositSlipRef'],
      retailSalesCount: _safeInt(map['retailSalesCount']),
      retailRevenue: _safeDouble(map['retailRevenue']),
      retailCogs: _safeDouble(map['retailCogs']),
      digitalCheckWarning: map['digitalCheckWarning']?.toString(),
      adminCorrections: (map['adminCorrections'] is List)
          ? (map['adminCorrections'] as List).map((e) => e.toString()).toList()
          : const [],
      expectedCash: map['expectedCash'] == null ? null : _safeDouble(map['expectedCash']),
      countedCash: map['countedCash'] == null ? null : _safeDouble(map['countedCash']),
      floatKept: _safeDouble(map['floatKept']),
      varianceReason: map['varianceReason']?.toString(),
    );
  }
}
