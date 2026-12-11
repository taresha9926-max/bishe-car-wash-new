import 'package:bishe_car_wash/core/localization/app_strings.dart';

enum StaffRole {
  washer,
  cashier,
  operationalManager,
  secondaryAdmin,
  storekeeper,
  accountant,
  security,
  cleaner,
  secretary,
  custom;

  String get _key {
    switch (this) {
      case StaffRole.washer:
        return 'roleWasher';
      case StaffRole.cashier:
        return 'roleCashier';
      case StaffRole.operationalManager:
        return 'roleOperationalManager';
      case StaffRole.secondaryAdmin:
        return 'roleSecondaryAdmin';
      case StaffRole.storekeeper:
        return 'roleStorekeeperStaff';
      case StaffRole.accountant:
        return 'roleAccountantStaff';
      case StaffRole.security:
        return 'roleSecurity';
      case StaffRole.cleaner:
        return 'roleCleaner';
      case StaffRole.secretary:
        return 'roleSecretary';
      case StaffRole.custom:
        return 'roleCustomStaff';
    }
  }

  String localizedName(String langCode) => AppStrings.get(_key, AppLanguage.fromCode(langCode));

  String get displayName => localizedName('EN');

  /// Reads the text saved in staff_members.role. Older values are kept readable:
  /// 'leadDetailer' is a washer and 'admin' is an Operational Manager.
  /// A custom role is saved as 'custom:<title>'; any other unknown text is a custom title.
  static StaffRole fromDb(String? raw) {
    final text = (raw ?? '').trim();
    final key = text.toLowerCase().replaceAll(RegExp(r'[\s_\-/]'), '');
    if (key.isEmpty) return StaffRole.washer;
    if (key.startsWith('custom')) return StaffRole.custom;
    if (key == 'washer' || key.contains('lead') || key.contains('detailer') || key.contains('washer')) return StaffRole.washer;
    if (key.contains('cashier')) return StaffRole.cashier;
    if (key.contains('secondaryadmin')) return StaffRole.secondaryAdmin;
    if (key.contains('operationalmanager') || key == 'manager' || key.contains('admin')) return StaffRole.operationalManager;
    if (key.contains('storekeeper')) return StaffRole.storekeeper;
    if (key.contains('accountant')) return StaffRole.accountant;
    if (key.contains('security')) return StaffRole.security;
    if (key.contains('cleaner')) return StaffRole.cleaner;
    if (key.contains('secretar')) return StaffRole.secretary;
    return StaffRole.custom;
  }

  /// The custom title saved with a custom role ('custom:Driver' -> 'Driver').
  static String? customTitleFromDb(String? raw) {
    final text = (raw ?? '').trim();
    if (fromDb(text) != StaffRole.custom) return null;
    final colon = text.indexOf(':');
    final title = colon >= 0 ? text.substring(colon + 1).trim() : text;
    return title.isEmpty ? null : title;
  }
}

class StaffMember {
  final String id;
  final String name;
  final String phone;
  final StaffRole role;
  final double baseSalaryMonthlyETB; // Staff base salary managed by admin
  final double commissionRate;        // e.g. 0.15 for 15%
  final bool isAvailable;
  final int completedWashesCount;
  final double totalCommissionEarnedETB;
  final int skillSeniorityLevel; // 1: Junior, 2: Standard, 3: Senior, 4: Lead Specialist
  final String? customTitle; // job title typed by the Admin for StaffRole.custom

  const StaffMember({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    required this.baseSalaryMonthlyETB,
    this.commissionRate = 0.15,
    this.isAvailable = true,
    this.completedWashesCount = 0,
    this.totalCommissionEarnedETB = 0.0,
    this.skillSeniorityLevel = 2,
    this.customTitle,
  });

  /// Only staff saved as Washer are washers (washer lists, attendance on cars, commission).
  bool get isWasher => role == StaffRole.washer;

  /// Role shown on screen: the custom title for custom staff.
  String roleLabel(String langCode) {
    final title = customTitle?.trim() ?? '';
    if (role == StaffRole.custom && title.isNotEmpty) return title;
    return role.localizedName(langCode);
  }

  /// Text saved in staff_members.role.
  String get roleDbValue {
    if (role != StaffRole.custom) return role.name;
    return 'custom:${customTitle?.trim() ?? ''}';
  }

  String get seniorityTierName {
    switch (skillSeniorityLevel) {
      case 4:
        return 'Lead Specialist (Tier 1)';
      case 3:
        return 'Senior Washer (Tier 2)';
      case 1:
        return 'Junior Washer (Tier 4)';
      case 2:
      default:
        return 'Washer (Tier 3)';
    }
  }

  StaffMember copyWith({
    String? id,
    String? name,
    String? phone,
    StaffRole? role,
    double? baseSalaryMonthlyETB,
    double? commissionRate,
    bool? isAvailable,
    int? completedWashesCount,
    double? totalCommissionEarnedETB,
    int? skillSeniorityLevel,
    String? customTitle,
  }) {
    return StaffMember(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      baseSalaryMonthlyETB: baseSalaryMonthlyETB ?? this.baseSalaryMonthlyETB,
      commissionRate: commissionRate ?? this.commissionRate,
      isAvailable: isAvailable ?? this.isAvailable,
      completedWashesCount: completedWashesCount ?? this.completedWashesCount,
      totalCommissionEarnedETB: totalCommissionEarnedETB ?? this.totalCommissionEarnedETB,
      skillSeniorityLevel: skillSeniorityLevel ?? this.skillSeniorityLevel,
      customTitle: customTitle ?? this.customTitle,
    );
  }
}
