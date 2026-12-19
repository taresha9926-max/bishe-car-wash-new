import 'dart:convert';

import 'package:bishe_car_wash/core/utils/local_storage_helper.dart';

/// Saves that could not reach Supabase (no internet) are kept here, in order,
/// and sent again when the connection is back. Kept in browser storage so a
/// page reload does not lose them.
class PendingWrite {
  final String method; // POST, PATCH, DELETE
  final String endpoint; // e.g. wash_bookings?id=eq.<uuid>
  final Map<String, dynamic>? body;
  final String? prefer;
  final DateTime queuedAt;

  const PendingWrite({
    required this.method,
    required this.endpoint,
    this.body,
    this.prefer,
    required this.queuedAt,
  });

  Map<String, dynamic> toJson() => {
        'm': method,
        'e': endpoint,
        'b': body,
        'p': prefer,
        't': queuedAt.toUtc().toIso8601String(),
      };

  static PendingWrite? fromJson(dynamic j) {
    if (j is! Map) return null;
    final m = j['m']?.toString() ?? '';
    final e = j['e']?.toString() ?? '';
    if (m.isEmpty || e.isEmpty) return null;
    return PendingWrite(
      method: m,
      endpoint: e,
      body: j['b'] is Map ? Map<String, dynamic>.from(j['b'] as Map) : null,
      prefer: j['p']?.toString(),
      queuedAt: DateTime.tryParse(j['t']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class PendingWriteQueue {
  static const String storageKey = 'bishe_pending_writes_v1';
  static const String failedKey = 'bishe_failed_writes_v1';
  static const int maxEntries = 400;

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

  static List<PendingWrite> load([String key = storageKey]) {
    try {
      final raw = _read(key);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.map(PendingWrite.fromJson).whereType<PendingWrite>().toList();
    } catch (_) {
      return [];
    }
  }

  static void _save(List<PendingWrite> items, [String key = storageKey]) {
    _write(key, items.isEmpty ? null : jsonEncode(items.map((w) => w.toJson()).toList()));
  }

  static int get length => load().length;

  /// True when no more saves can be kept offline.
  static bool get isFull => length >= maxEntries;

  /// Returns false when the queue is full (the caller should warn the user).
  static bool add(PendingWrite w) {
    final items = load();
    if (items.length >= maxEntries) return false;
    items.add(w);
    _save(items);
    return true;
  }

  static void replaceAll(List<PendingWrite> items) => _save(items);

  /// Saves the server refused, oldest first (shown to staff as "not saved").
  static List<PendingWrite> get failed => load(failedKey);

  static void removeFailedAt(int index) {
    final failed = load(failedKey);
    if (index < 0 || index >= failed.length) return;
    failed.removeAt(index);
    _save(failed, failedKey);
  }

  /// A save the server refused (not a network problem). Kept for the Sentinel /
  /// developer to inspect instead of being retried forever.
  static void moveToFailed(PendingWrite w, String reason) {
    final failed = load(failedKey);
    failed.add(PendingWrite(
      method: w.method,
      endpoint: w.endpoint,
      body: {...?w.body, '__error': reason},
      prefer: w.prefer,
      queuedAt: w.queuedAt,
    ));
    while (failed.length > 100) {
      failed.removeAt(0);
    }
    _save(failed, failedKey);
  }
}
