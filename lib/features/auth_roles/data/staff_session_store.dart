import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:bishe_car_wash/core/utils/local_storage_helper.dart';

/// Signed-in staff session (Supabase Auth) plus the offline unlock record.
///
/// Online: the app signs in with `<role>@staff.bishe.app` + PIN and keeps the
/// access and refresh tokens here, so a page reload does not log the cashier out.
///
/// Offline (Ethio Telecom drop): a desk role that signed in ONLINE on this device
/// in the last [offlineValidity] can unlock again with the same PIN. The PIN itself
/// is never stored: only a salted PBKDF2 hash. Work done offline is queued and sent
/// when the internet returns.
class StaffSession {
  final String role; // server role: cashier, manager, accountant, storekeeper, admin, super_admin
  final String username;
  final String fullName;
  final String? userId;
  final String? accessToken;
  final String? refreshToken;
  final DateTime? expiresAt;
  final bool isOffline;

  const StaffSession({
    required this.role,
    required this.username,
    required this.fullName,
    this.userId,
    this.accessToken,
    this.refreshToken,
    this.expiresAt,
    this.isOffline = false,
  });

  bool get isSuperAdmin => role == 'super_admin';

  bool get needsRefresh =>
      accessToken == null ||
      expiresAt == null ||
      DateTime.now().isAfter(expiresAt!.subtract(const Duration(seconds: 90)));

  StaffSession copyWith({
    String? accessToken,
    String? refreshToken,
    DateTime? expiresAt,
    bool? isOffline,
    String? fullName,
    String? role,
    String? userId,
  }) {
    return StaffSession(
      role: role ?? this.role,
      username: username,
      fullName: fullName ?? this.fullName,
      userId: userId ?? this.userId,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      expiresAt: expiresAt ?? this.expiresAt,
      isOffline: isOffline ?? this.isOffline,
    );
  }

  Map<String, dynamic> toJson() => {
        'role': role,
        'username': username,
        'fullName': fullName,
        'userId': userId,
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'expiresAt': expiresAt?.toIso8601String(),
        'isOffline': isOffline,
      };

  static StaffSession? fromJson(dynamic json) {
    if (json is! Map) return null;
    final role = json['role']?.toString() ?? '';
    final username = json['username']?.toString() ?? '';
    if (role.isEmpty || username.isEmpty) return null;
    return StaffSession(
      role: role,
      username: username,
      fullName: json['fullName']?.toString() ?? username,
      userId: json['userId']?.toString(),
      accessToken: json['accessToken']?.toString(),
      refreshToken: json['refreshToken']?.toString(),
      expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? ''),
      isOffline: json['isOffline'] == true,
    );
  }
}

class OfflineUnlockResult {
  final StaffSession? session;
  final String? failure; // 'no_offline_record', 'expired', 'wrong_pin', 'locked'
  const OfflineUnlockResult({this.session, this.failure});
}

class StaffSessionStore {
  StaffSessionStore._();

  static const String keySession = 'bishe_staff_session_v1';
  static const String keyOffline = 'bishe_staff_offline_unlock_v1';
  static const String legacyPlainPinCacheKey = 'bishe_staff_credentials_cache';

  /// Desk roles that may keep working through an internet drop.
  static const Set<String> offlineRoles = {'cashier', 'manager'};
  static const Duration offlineValidity = Duration(days: 3);
  static const int maxOfflineAttempts = 5;
  static const int _pbkdf2Iterations = 20000;

  /// Test hook: replaces browser localStorage.
  static Map<String, String>? memoryStorageForTests;

  static String? _read(String key) {
    final mem = memoryStorageForTests;
    if (mem != null) return mem[key];
    return LocalStorageHelper.getString(key);
  }

  static void _write(String key, String? value) {
    final mem = memoryStorageForTests;
    if (mem != null) {
      if (value == null) {
        mem.remove(key);
      } else {
        mem[key] = value;
      }
      return;
    }
    LocalStorageHelper.setString(key, value);
  }

  /// Older builds kept staff PINs in plain text in the browser. Remove them.
  static void purgeLegacyPlainPins() => _write(legacyPlainPinCacheKey, null);

  // ---------------- current session ----------------
  static StaffSession? loadSession() {
    try {
      final raw = _read(keySession);
      if (raw == null || raw.isEmpty) return null;
      return StaffSession.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  static void saveSession(StaffSession? session) {
    _write(keySession, session == null ? null : jsonEncode(session.toJson()));
  }

  // ---------------- offline unlock ----------------
  static Map<String, dynamic> _loadOfflineMap() {
    try {
      final raw = _read(keyOffline);
      if (raw == null || raw.isEmpty) return {};
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : {};
    } catch (_) {
      return {};
    }
  }

  static void _saveOfflineMap(Map<String, dynamic> map) {
    _write(keyOffline, map.isEmpty ? null : jsonEncode(map));
  }

  /// Called after every successful ONLINE sign-in.
  static void rememberForOffline({
    required String appRole,
    required String pin,
    required StaffSession session,
  }) {
    if (!offlineRoles.contains(session.role)) return;
    final salt = _randomSalt();
    final map = _loadOfflineMap();
    map[appRole] = {
      'username': session.username,
      'fullName': session.fullName,
      'role': session.role,
      'userId': session.userId,
      'salt': salt,
      'hash': hashPin(pin, salt),
      'verifiedAt': DateTime.now().toUtc().toIso8601String(),
      'failedAttempts': 0,
    };
    _saveOfflineMap(map);
  }

  static OfflineUnlockResult unlockOffline({required String appRole, required String pin, DateTime? now}) {
    final map = _loadOfflineMap();
    final entry = map[appRole];
    if (entry is! Map) return const OfflineUnlockResult(failure: 'no_offline_record');

    final verifiedAt = DateTime.tryParse(entry['verifiedAt']?.toString() ?? '');
    final current = (now ?? DateTime.now()).toUtc();
    if (verifiedAt == null || current.difference(verifiedAt) > offlineValidity) {
      map.remove(appRole);
      _saveOfflineMap(map);
      return const OfflineUnlockResult(failure: 'expired');
    }

    final attempts = int.tryParse(entry['failedAttempts']?.toString() ?? '0') ?? 0;
    if (attempts >= maxOfflineAttempts) {
      map.remove(appRole);
      _saveOfflineMap(map);
      return const OfflineUnlockResult(failure: 'locked');
    }

    final ok = _constantTimeEquals(hashPin(pin, entry['salt']?.toString() ?? ''), entry['hash']?.toString() ?? '');
    if (!ok) {
      final next = Map<String, dynamic>.from(entry)..['failedAttempts'] = attempts + 1;
      if (attempts + 1 >= maxOfflineAttempts) {
        map.remove(appRole);
      } else {
        map[appRole] = next;
      }
      _saveOfflineMap(map);
      return OfflineUnlockResult(failure: attempts + 1 >= maxOfflineAttempts ? 'locked' : 'wrong_pin');
    }

    final reset = Map<String, dynamic>.from(entry)..['failedAttempts'] = 0;
    map[appRole] = reset;
    _saveOfflineMap(map);
    return OfflineUnlockResult(
      session: StaffSession(
        role: entry['role']?.toString() ?? appRole,
        username: entry['username']?.toString() ?? appRole,
        fullName: entry['fullName']?.toString() ?? appRole,
        userId: entry['userId']?.toString(),
        isOffline: true,
      ),
    );
  }

  static void forgetOffline(String appRole) {
    final map = _loadOfflineMap()..remove(appRole);
    _saveOfflineMap(map);
  }

  // ---------------- hashing ----------------
  static String hashPin(String pin, String salt) {
    final hmac = Hmac(sha256, utf8.encode(pin));
    // PBKDF2-HMAC-SHA256, one 32-byte block.
    var u = hmac.convert([...utf8.encode(salt), 0, 0, 0, 1]).bytes;
    final out = List<int>.from(u);
    for (var i = 1; i < _pbkdf2Iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < out.length; j++) {
        out[j] ^= u[j];
      }
    }
    return base64Encode(out);
  }

  static String _randomSalt() {
    final rnd = Random.secure();
    return base64Encode(List<int>.generate(16, (_) => rnd.nextInt(256)));
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var r = 0;
    for (var i = 0; i < a.length; i++) {
      r |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return r == 0;
  }

  /// Random v4 UUID (used so offline bookings keep the same id on the server).
  static String newUuid() {
    final rnd = Random.secure();
    final b = List<int>.generate(16, (_) => rnd.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    String h(int i) => b[i].toRadixString(16).padLeft(2, '0');
    final s = List.generate(16, h).join();
    return '${s.substring(0, 8)}-${s.substring(8, 12)}-${s.substring(12, 16)}-${s.substring(16, 20)}-${s.substring(20)}';
  }
}
