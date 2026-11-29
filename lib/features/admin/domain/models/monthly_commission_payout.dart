class MonthlyCommissionPayout {
  final String id;
  final DateTime periodStartDate;
  final DateTime periodEndDate;
  final String periodLabel; // e.g. "November 2026" or "01/11/2026 - 29/11/2026"
  final DateTime disbursedAt;
  final String disbursedBy;
  final double totalAmountETB;
  final Map<String, double> washerPayouts; // washerName -> amountETB
  final String? notes;

  const MonthlyCommissionPayout({
    required this.id,
    required this.periodStartDate,
    required this.periodEndDate,
    required this.periodLabel,
    required this.disbursedAt,
    required this.disbursedBy,
    required this.totalAmountETB,
    required this.washerPayouts,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'periodStartDate': periodStartDate.toIso8601String(),
    'periodEndDate': periodEndDate.toIso8601String(),
    'periodLabel': periodLabel,
    'disbursedAt': disbursedAt.toIso8601String(),
    'disbursedBy': disbursedBy,
    'totalAmountETB': totalAmountETB,
    'washerPayouts': washerPayouts,
    'notes': notes,
  };

  factory MonthlyCommissionPayout.fromMap(Map<String, dynamic> map) => MonthlyCommissionPayout(
    id: map['id']?.toString() ?? '',
    periodStartDate: DateTime.tryParse(map['periodStartDate']?.toString() ?? '') ?? DateTime.now(),
    periodEndDate: DateTime.tryParse(map['periodEndDate']?.toString() ?? '') ?? DateTime.now(),
    periodLabel: map['periodLabel']?.toString() ?? '',
    disbursedAt: DateTime.tryParse(map['disbursedAt']?.toString() ?? '') ?? DateTime.now(),
    disbursedBy: map['disbursedBy']?.toString() ?? 'Admin',
    totalAmountETB: (map['totalAmountETB'] as num?)?.toDouble() ?? 0.0,
    washerPayouts: (map['washerPayouts'] as Map<dynamic, dynamic>?)?.map(
      (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
    ) ?? {},
    notes: map['notes']?.toString(),
  );
}
