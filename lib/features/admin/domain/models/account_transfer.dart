/// Money the Manager sent on from his own CBE/Telebirr account: to the owner's personal
/// account (no VAT) or to Brighten's account (15% VAT on what Brighten receives).
class AccountTransfer {
  static const String toOwner = 'owner';
  static const String toBrighten = 'brighten';

  final String id;
  final DateTime at;
  final String toAccount; // 'owner' or 'brighten'
  final double amount;
  final String method; // 'telebirr' or 'cbe'
  final String? reference;
  final String recordedBy;
  final String recordedByRole;

  const AccountTransfer({
    required this.id,
    required this.at,
    required this.toAccount,
    required this.amount,
    required this.method,
    this.reference,
    required this.recordedBy,
    required this.recordedByRole,
  });

  Map<String, dynamic> toDbRow() => {
        'id': id,
        'transfer_at': at.toUtc().toIso8601String(),
        'from_account': 'manager',
        'to_account': toAccount,
        'amount': amount,
        'method': method,
        if (reference != null && reference!.isNotEmpty) 'reference': reference,
        'recorded_by': recordedBy,
        'recorded_by_role': recordedByRole,
      };

  static AccountTransfer fromDbRow(Map<String, dynamic> r) {
    final a = r['amount'];
    return AccountTransfer(
      id: r['id']?.toString() ?? '',
      at: DateTime.tryParse(r['transfer_at']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
      toAccount: r['to_account']?.toString() == toBrighten ? toBrighten : toOwner,
      amount: a is num ? a.toDouble() : (double.tryParse(a?.toString() ?? '') ?? 0.0),
      method: r['method']?.toString() ?? 'telebirr',
      reference: r['reference']?.toString(),
      recordedBy: r['recorded_by']?.toString() ?? 'Manager',
      recordedByRole: r['recorded_by_role']?.toString() ?? 'manager',
    );
  }
}

/// The month's money in the Manager's and Brighten's accounts, and the VAT.
class AccountMoneySummary {
  /// Customers' payments into the Manager's account (prices) and the tips in them.
  final double managerReceived;
  final double managerTips;
  final double sentToOwner;
  final double sentToBrighten;

  /// Customers' payments into Brighten's account (cars, carpets, showers, shop; tips not
  /// included: they are the washers' money, not station income).
  final double brightenFromCustomers;
  final double brightenTips;

  const AccountMoneySummary({
    this.managerReceived = 0,
    this.managerTips = 0,
    this.sentToOwner = 0,
    this.sentToBrighten = 0,
    this.brightenFromCustomers = 0,
    this.brightenTips = 0,
  });

  static const double vatRate = 0.15;

  /// Everything that came into the Manager's account (tips too: he sends it all on).
  double get managerTotalIn => managerReceived + managerTips;
  double get managerNotSent {
    final left = managerTotalIn - sentToOwner - sentToBrighten;
    return left > 0 ? left : 0.0;
  }

  /// Station money that reached Brighten's accounts this period: the VAT base.
  double get brightenVatBase => brightenFromCustomers + sentToBrighten;
  double get vat => brightenVatBase * vatRate;
}
