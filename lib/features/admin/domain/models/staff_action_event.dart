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
  adminCorrection,
}

/// Real-time staff telemetry event recording every click, choice, and input
/// across Cashier, Operational Manager, Storekeeper, and Accountant desks.
class StaffActionEvent {
  final String id;
  final DateTime timestamp;
  final String staffName;
  final UserRole role;
  final StaffActionCategory category;
  final String title;
  final List<String> stepTrail;
  final String? relatedEntityId; // Booking ID, Retail Sale ID, Shower ID, etc.
  final String? anomalyWarning; // Flags potential mistakes for admin coaching
  final bool isPotentialMistake;
  final Map<String, dynamic> metadata;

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
    this.metadata = const {},
  });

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
    Map<String, dynamic>? metadata,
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
      metadata: metadata ?? this.metadata,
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
    'metadata': metadata,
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
      metadata: (map['metadata'] as Map<dynamic, dynamic>?)?.map((k, v) => MapEntry(k.toString(), v)) ?? {},
    );
  }
}
