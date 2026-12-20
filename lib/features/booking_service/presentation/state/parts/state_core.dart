part of '../app_state_notifier.dart';

/// What the parts of the app state (retail desk cards, store) use from the main class.
/// Declared here so the parts can live in their own files without changing any code:
/// AppStateNotifier provides every one of these.
abstract class _StateCore extends ChangeNotifier {
  IWashRepository get _repository;
  abstract UserRole _currentRole;
  UserRole get currentRole;
  abstract String? _activeStaffFullName;
  String? get activeStaffFullName;
  abstract bool _isSuperAdmin;
  abstract List<ConsumableItem> _consumables;
  abstract List<RetailItem> _retailItems;
  abstract List<StockTransaction> _stockTransactions;

  String tr(String key);
  Future<bool> verifyPinWithoutSignIn(UserRole role, String pin);

  /// Actions already running (a second tap on the same button waits for nothing and does nothing).
  final Set<String> _busyActions = {};

  /// Runs [run] unless the same [key] is still running; then returns [whenBusy].
  Future<T> _onlyOnce<T>(String key, T whenBusy, Future<T> Function() run) async {
    if (!_busyActions.add(key)) return whenBusy;
    try {
      return await run();
    } finally {
      _busyActions.remove(key);
    }
  }
  bool _verifyHandoverOtp(String? expectedOtp, String? enteredOtp);
  Future<void> _saveRetailStock(String itemId, int delta, {double? unitCost});

  void logStaffAction({
    required String staffName,
    required UserRole role,
    required StaffActionCategory category,
    required String title,
    required List<String> stepTrail,
    String? relatedEntityId,
    String? anomalyWarning,
    bool isPotentialMistake = false,
    double? catalogStandardPrice,
    double? actualCollectedPrice,
    double? discountAmount,
    bool isNegotiatedPrice = false,
    String? mentorInsight,
    String? coachingScript,
    Map<String, dynamic> metadata = const {},
    Map<String, dynamic>? devStatePayload,
  });

  Future<void> receiveStock({
    required String itemId,
    required double quantity,
    required double unitCostEtb,
    required String supplier,
    String? unit,
    String? invoiceScreenshot,
    String notes = '',
  });

  Future<void> restockRetailItem({
    required String itemId,
    required int addedQuantity,
    double? unitCostEtb,
    String supplier = '',
    String recordedBy = 'Storekeeper',
    String notes = '',
  });

  Future<void> decommissionConsumable(String id, String reason);
}
