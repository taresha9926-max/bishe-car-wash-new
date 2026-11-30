import 'package:bishe_car_wash/features/admin/domain/models/staff_credential.dart';
import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';

/// Deep authentication module encapsulating staff credential verification
/// and role access policies. Strictly enforces authoritative credentials with zero hard-coded PINs.
class StaffAuthenticator {
  /// Verifies entered PIN against active credentials. Fail-closed: returns false if unconfigured.
  static bool authenticate({
    required UserRole role,
    required String enteredPin,
    required List<StaffCredential> credentials,
  }) {
    if (role == UserRole.customer) return true;
    final pin = enteredPin.trim();
    if (pin.isEmpty) return false;

    final roleCredentials = credentials.where((c) => c.role == role && c.isActive).toList();

    // Only active credentials configured in the system for this role are valid.
    // Zero hard-coded default PINs allowed in the codebase.
    if (roleCredentials.isNotEmpty) {
      return roleCredentials.any((c) => c.pin.isNotEmpty && _secureCompare(c.pin.trim(), pin));
    }

    return false;
  }

  /// Constant-time comparison to prevent timing analysis attacks on PIN verification.
  static bool _secureCompare(String a, String b) {
    if (a.length != b.length) return false;
    int result = 0;
    for (int i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return result == 0;
  }
}
