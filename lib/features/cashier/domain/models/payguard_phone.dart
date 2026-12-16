/// How a PayGuard phone looks right now, judged only by what it really reported.
enum PayGuardPhoneStatus { online, offline, neverReported }

/// One phone running the PayGuard APK (e.g. the Manager's phone, the Brighten phone).
class PayGuardPhone {
  /// The APK reports every 5 minutes; three missed reports in a row means offline.
  static const Duration onlineWindow = Duration(minutes: 15);

  final String id;
  final String displayName;
  final String? telebirrPhone;
  final String? cbeAccount;
  final String? reportedName;
  final int? batteryLevel;
  final String? appVersion;
  final DateTime? lastHeartbeat;
  final DateTime? lastSmsAt;
  final String? tokenHint;

  const PayGuardPhone({
    required this.id,
    required this.displayName,
    this.telebirrPhone,
    this.cbeAccount,
    this.reportedName,
    this.batteryLevel,
    this.appVersion,
    this.lastHeartbeat,
    this.lastSmsAt,
    this.tokenHint,
  });

  bool get hasToken => tokenHint != null && tokenHint!.isNotEmpty;

  PayGuardPhoneStatus statusAt(DateTime now) {
    final beat = lastHeartbeat;
    if (beat == null) return PayGuardPhoneStatus.neverReported;
    return now.difference(beat) <= onlineWindow ? PayGuardPhoneStatus.online : PayGuardPhoneStatus.offline;
  }

  PayGuardPhoneStatus get status => statusAt(DateTime.now());

  static DateTime? _date(dynamic v) => v == null ? null : DateTime.tryParse(v.toString())?.toLocal();

  static String? _text(dynamic v) {
    final s = v?.toString().trim();
    return (s == null || s.isEmpty) ? null : s;
  }

  factory PayGuardPhone.fromJson(Map<String, dynamic> json) {
    return PayGuardPhone(
      id: json['id']?.toString() ?? '',
      displayName: _text(json['display_name']) ?? json['id']?.toString() ?? '',
      telebirrPhone: _text(json['telebirr_phone']),
      cbeAccount: _text(json['cbe_account']),
      reportedName: _text(json['reported_name']),
      batteryLevel: int.tryParse(json['battery_level']?.toString() ?? ''),
      appVersion: _text(json['app_version']),
      lastHeartbeat: _date(json['last_heartbeat']),
      lastSmsAt: _date(json['last_sms_at']),
      tokenHint: _text(json['token_hint']),
    );
  }

  /// The owner's personal account: only the Manager sends money to it, never customers.
  static const String ownerId = 'owner';

  /// The accounts customers may pay to (Manager, Brighten; not the owner's personal
  /// account), with the number to show for [telebirr] (Telebirr phone) or CBE (account).
  /// Phones with no number set are skipped. Stored order is kept.
  static List<PayGuardTarget> customerTargets(Iterable<PayGuardPhone> phones, {required bool telebirr}) {
    final out = <PayGuardTarget>[];
    for (final p in phones) {
      if (p.id == ownerId) continue;
      final number = telebirr ? p.telebirrPhone : p.cbeAccount;
      if (number == null || number.isEmpty) continue;
      out.add(PayGuardTarget(id: p.id, label: p.displayName, number: number));
    }
    return out;
  }
}

/// One "pay to this number" line: which phone (label) and its number.
class PayGuardTarget {
  final String id;
  final String label;
  final String number;
  const PayGuardTarget({required this.id, required this.label, required this.number});
}
