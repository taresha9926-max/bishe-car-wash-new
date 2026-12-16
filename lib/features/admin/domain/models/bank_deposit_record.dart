class BankDepositRecord {
  final String id;
  final double amount;
  final String accountKey; // 'account_a' or 'account_b'
  final String accountName;
  final String accountNumber;
  final String bankName;
  final String referenceSlipNumber;
  final String? receiptScreenshot; // Base64 data URL or receipt URL
  final DateTime depositedAt;
  final String cashierName;
  final String? notes;
  /// 'cashier' or 'manager' (who took the cash to the bank). Null on old records.
  final String? depositedByRole;
  /// A slip photo exists on the server (lists don't load it; it is read when opened).
  final bool hasPhoto;

  const BankDepositRecord({
    required this.id,
    required this.amount,
    required this.accountKey,
    required this.accountName,
    required this.accountNumber,
    required this.bankName,
    required this.referenceSlipNumber,
    this.receiptScreenshot,
    required this.depositedAt,
    required this.cashierName,
    this.notes,
    this.depositedByRole,
    bool? hasPhoto,
  }) : hasPhoto = hasPhoto ?? (receiptScreenshot != null && receiptScreenshot != '');

  String get targetAccount => '$bankName ($accountName)';
  String get bankSlipNumber => referenceSlipNumber;
  String? get receiptImageUrl => receiptScreenshot;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'accountKey': accountKey,
      'accountName': accountName,
      'accountNumber': accountNumber,
      'bankName': bankName,
      'referenceSlipNumber': referenceSlipNumber,
      'receiptScreenshot': receiptScreenshot,
      'depositedAt': depositedAt.toIso8601String(),
      'cashierName': cashierName,
      'notes': notes,
      'depositedByRole': depositedByRole,
    };
  }

  factory BankDepositRecord.fromMap(Map<String, dynamic> map) {
    return BankDepositRecord(
      id: map['id'] ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      accountKey: map['accountKey'] ?? 'account_a',
      accountName: map['accountName'] ?? 'Owner Account A',
      accountNumber: map['accountNumber'] ?? '',
      bankName: map['bankName'] ?? 'CBE',
      referenceSlipNumber: map['referenceSlipNumber'] ?? '',
      receiptScreenshot: map['receiptScreenshot'],
      depositedAt: DateTime.tryParse(map['depositedAt'] ?? '') ?? DateTime.now(),
      cashierName: map['cashierName'] ?? 'Cashier',
      notes: map['notes'],
      depositedByRole: map['depositedByRole']?.toString(),
    );
  }

  // ---- bank_deposits table row (times saved in UTC) ----
  Map<String, dynamic> toDbRow() => {
        'id': id,
        'deposited_by_name': cashierName,
        'deposited_by_role': (depositedByRole == null || depositedByRole!.isEmpty) ? 'cashier' : depositedByRole,
        'amount_deposited': amount,
        'bank_name': bankName,
        'account_number': accountNumber,
        'account_key': accountKey,
        'account_name': accountName,
        'bank_slip_photo_url': (receiptScreenshot == null || receiptScreenshot!.isEmpty) ? null : receiptScreenshot,
        'has_photo': hasPhoto,
        'bank_reference_number': referenceSlipNumber,
        'notes': notes,
        'created_at': depositedAt.toUtc().toIso8601String(),
      };

  static BankDepositRecord fromDbRow(Map<String, dynamic> r) {
    final a = r['amount_deposited'];
    final photo = r['bank_slip_photo_url']?.toString();
    return BankDepositRecord(
      id: r['id']?.toString() ?? '',
      amount: a is num ? a.toDouble() : (double.tryParse(a?.toString() ?? '') ?? 0.0),
      accountKey: r['account_key']?.toString() ?? 'account_a',
      accountName: r['account_name']?.toString() ?? '',
      accountNumber: r['account_number']?.toString() ?? '',
      bankName: r['bank_name']?.toString() ?? 'CBE',
      referenceSlipNumber: r['bank_reference_number']?.toString() ?? '',
      receiptScreenshot: (photo == null || photo.isEmpty) ? null : photo,
      depositedAt: DateTime.tryParse(r['created_at']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
      cashierName: r['deposited_by_name']?.toString() ?? 'Cashier',
      notes: r['notes']?.toString(),
      depositedByRole: r['deposited_by_role']?.toString(),
      hasPhoto: r['has_photo'] == true || (photo != null && photo.isNotEmpty),
    );
  }
}
