import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';

enum StaffActionCategory {
  vehicleBooking,
  carpetBooking,
  paymentProcessing,
  washStatusUpdate,
  retailSale,
  showerService,
  inventoryAction,
  shiftHandover,
  adminGovernance,
  adminCorrection,
}

/// Real-time staff & admin telemetry event recording every click, choice, input,
/// and state change across Cashier, Operational Manager, Storekeeper, Accountant,
/// and Super Admin roles.
class StaffActionEvent {
  final String id;
  final DateTime timestamp;
  final String staffName;
  final UserRole role;
  final StaffActionCategory category;
  final String title;
  final List<String> stepTrail;
  final String? relatedEntityId; // Booking ID, Retail Sale ID, Shower ID, Config ID
  final String? anomalyWarning; // Flags potential mistakes for admin coaching
  final bool isPotentialMistake;
  final double? catalogStandardPrice; // Standard catalog/master tariff price
  final double? actualCollectedPrice; // Actual price charged or negotiated
  final double? discountAmount; // Discount variance if negotiated
  final bool isNegotiatedPrice;
  final String? mentorInsight; // Autonomous AI Operational evaluation
  final String? coachingScript; // Ready-to-send coaching message for the staff member
  final Map<String, dynamic> metadata;
  final Map<String, dynamic>? devStatePayload; // Raw state diff for developer lens

  const StaffActionEvent({
    required this.id,
    required this.timestamp,
    required this.staffName,
    required this.role,
    required this.category,
    required this.title,
    required this.stepTrail,
    this.relatedEntityId,
    this.anomalyWarning,
    this.isPotentialMistake = false,
    this.catalogStandardPrice,
    this.actualCollectedPrice,
    this.discountAmount,
    this.isNegotiatedPrice = false,
    this.mentorInsight,
    this.coachingScript,
    this.metadata = const {},
    this.devStatePayload,
  });

  double get effectiveDiscount {
    if (discountAmount != null && discountAmount! > 0) return discountAmount!;
    if (catalogStandardPrice != null && actualCollectedPrice != null) {
      final diff = catalogStandardPrice! - actualCollectedPrice!;
      if (diff > 0.01) return diff;
    }
    return 0.0;
  }

  StaffActionEvent copyWith({
    String? id,
    DateTime? timestamp,
    String? staffName,
    UserRole? role,
    StaffActionCategory? category,
    String? title,
    List<String>? stepTrail,
    String? relatedEntityId,
    String? anomalyWarning,
    bool? isPotentialMistake,
    double? catalogStandardPrice,
    double? actualCollectedPrice,
    double? discountAmount,
    bool? isNegotiatedPrice,
    String? mentorInsight,
    String? coachingScript,
    Map<String, dynamic>? metadata,
    Map<String, dynamic>? devStatePayload,
  }) {
    return StaffActionEvent(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      staffName: staffName ?? this.staffName,
      role: role ?? this.role,
      category: category ?? this.category,
      title: title ?? this.title,
      stepTrail: stepTrail ?? this.stepTrail,
      relatedEntityId: relatedEntityId ?? this.relatedEntityId,
      anomalyWarning: anomalyWarning ?? this.anomalyWarning,
      isPotentialMistake: isPotentialMistake ?? this.isPotentialMistake,
      catalogStandardPrice: catalogStandardPrice ?? this.catalogStandardPrice,
      actualCollectedPrice: actualCollectedPrice ?? this.actualCollectedPrice,
      discountAmount: discountAmount ?? this.discountAmount,
      isNegotiatedPrice: isNegotiatedPrice ?? this.isNegotiatedPrice,
      mentorInsight: mentorInsight ?? this.mentorInsight,
      coachingScript: coachingScript ?? this.coachingScript,
      metadata: metadata ?? this.metadata,
      devStatePayload: devStatePayload ?? this.devStatePayload,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'timestamp': timestamp.toIso8601String(),
    'staffName': staffName,
    'role': role.name,
    'category': category.name,
    'title': title,
    'stepTrail': stepTrail,
    'relatedEntityId': relatedEntityId,
    'anomalyWarning': anomalyWarning,
    'isPotentialMistake': isPotentialMistake,
    'catalogStandardPrice': catalogStandardPrice,
    'actualCollectedPrice': actualCollectedPrice,
    'discountAmount': discountAmount,
    'isNegotiatedPrice': isNegotiatedPrice,
    'mentorInsight': mentorInsight,
    'coachingScript': coachingScript,
    'metadata': metadata,
    'devStatePayload': devStatePayload,
  };

  factory StaffActionEvent.fromMap(Map<String, dynamic> map) {
    return StaffActionEvent(
      id: map['id']?.toString() ?? '',
      timestamp: DateTime.tryParse(map['timestamp']?.toString() ?? '') ?? DateTime.now(),
      staffName: map['staffName']?.toString() ?? 'Staff',
      role: UserRole.values.firstWhere(
        (r) => r.name == map['role'],
        orElse: () => UserRole.cashier,
      ),
      category: StaffActionCategory.values.firstWhere(
        (c) => c.name == map['category'],
        orElse: () => StaffActionCategory.vehicleBooking,
      ),
      title: map['title']?.toString() ?? '',
      stepTrail: (map['stepTrail'] as List<dynamic>?)?.map((s) => s.toString()).toList() ?? [],
      relatedEntityId: map['relatedEntityId']?.toString(),
      anomalyWarning: map['anomalyWarning']?.toString(),
      isPotentialMistake: map['isPotentialMistake'] as bool? ?? false,
      catalogStandardPrice: (map['catalogStandardPrice'] as num?)?.toDouble(),
      actualCollectedPrice: (map['actualCollectedPrice'] as num?)?.toDouble(),
      discountAmount: (map['discountAmount'] as num?)?.toDouble(),
      isNegotiatedPrice: map['isNegotiatedPrice'] as bool? ?? false,
      mentorInsight: map['mentorInsight']?.toString(),
      coachingScript: map['coachingScript']?.toString(),
      metadata: (map['metadata'] as Map<dynamic, dynamic>?)?.map((k, v) => MapEntry(k.toString(), v)) ?? {},
      devStatePayload: (map['devStatePayload'] as Map<dynamic, dynamic>?)?.map((k, v) => MapEntry(k.toString(), v)),
    );
  }
}
