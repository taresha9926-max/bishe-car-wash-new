enum ApprovalActionType {
  changePin,
  addStaff,
  deleteStaff,
  updateSalary,
  updatePrice,
  updateSeniorityShare,
  // Any other Admin change (price list, shop items, missed cars, recipes, ...):
  // payload {'action': <name>, 'args': {...}}.
  otherChange;

  String get displayName {
    switch (this) {
      case ApprovalActionType.changePin:
        return 'PIN Code Change';
      case ApprovalActionType.addStaff:
        return 'Add Staff Member';
      case ApprovalActionType.deleteStaff:
        return 'Delete Staff Member';
      case ApprovalActionType.updateSalary:
        return 'Salary / Commission Change';
      case ApprovalActionType.updatePrice:
        return 'Service Price Update';
      case ApprovalActionType.updateSeniorityShare:
        return 'Seniority Pool Distribution';
      case ApprovalActionType.otherChange:
        return 'Admin Change';
    }
  }
}

class PendingApprovalRequest {
  final String id;
  final ApprovalActionType actionType;
  final String title;
  final String description;
  final Map<String, dynamic> payload;
  final DateTime requestedAt;
  final String requestedBy;

  const PendingApprovalRequest({
    required this.id,
    required this.actionType,
    required this.title,
    required this.description,
    required this.payload,
    required this.requestedAt,
    this.requestedBy = 'Secondary Admin',
  });

  /// Login / PIN requests stay on this device only: a PIN is never saved in the
  /// shared approvals list (table pending_approvals).
  bool get isShared => actionType != ApprovalActionType.changePin;

  Map<String, dynamic> toDbRow() => {
        'id': id,
        'created_at': requestedAt.toUtc().toIso8601String(),
        'action_type': actionType.name,
        'title': title,
        'description': description,
        'payload': payload,
        'requested_by': requestedBy,
        'status': 'pending',
      };

  static PendingApprovalRequest? fromDbRow(dynamic json) {
    if (json is! Map) return null;
    final id = json['id']?.toString() ?? '';
    final type = ApprovalActionType.values.where((t) => t.name == json['action_type']?.toString()).firstOrNull;
    if (id.isEmpty || type == null || type == ApprovalActionType.changePin) return null;
    final raw = json['payload'];
    return PendingApprovalRequest(
      id: id,
      actionType: type,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      payload: raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{},
      requestedAt: (DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now()).toLocal(),
      requestedBy: json['requested_by']?.toString() ?? 'Secondary Admin',
    );
  }
}

/// One line of what a request changes, shown to the Super Admin before deciding:
/// [label], the value now ([before]) and the requested value ([after]).
/// Only [after] for something new; only [before] for something removed.
class ApprovalDetailLine {
  final String label;
  final String? before;
  final String? after;

  const ApprovalDetailLine(this.label, {this.before, this.after});

  bool get isChange => before != null && after != null && before != after;
}
