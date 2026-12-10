import 'dart:math';
import 'bay_station.dart';
import 'wash_booking.dart';
import 'wash_status.dart';

/// Deep dispatch module encapsulating station concurrency, queue wait-time
/// estimation, and wash lifecycle state machine transitions.
class WashDispatcher {
  /// A car holds a wash bay only while it is assigned to the bay or washing.
  /// Drying happens outside the bays, so a drying car frees its bay.
  static bool occupiesWashBay(WashStatus s) => s == WashStatus.assignedToBay || s == WashStatus.washing;

  /// Cars that still need a wash bay: waiting, assigned or washing.
  static bool needsWashBay(WashStatus s) =>
      s == WashStatus.pending || s == WashStatus.confirmed || occupiesWashBay(s);

  /// Minutes until a new car can enter a wash bay.
  ///
  /// The two bays wash side by side: each car in a bay finishes after its remaining
  /// time (from when its wash started), and each waiting car takes the bay that frees
  /// first. So cars 1-2 start now, cars 3-4 wait about one wash, cars 5-6 two washes.
  static int estimateStationWaitMinutes({
    required int availableBaysCount,
    required List<WashBooking> queue,
    DateTime? now,
    int washBayCount = 2,
  }) {
    final cars = queue.where((b) => needsWashBay(b.status)).toList();
    if (cars.isEmpty) return 0;

    final currentTime = now ?? DateTime.now();
    int duration(WashBooking b) => b.package.durationMinutes > 0 ? b.package.durationMinutes : 25;

    final inBay = cars.where((b) => occupiesWashBay(b.status)).toList();
    final waiting = cars.where((b) => !occupiesWashBay(b.status)).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    // More cars marked in a bay than there are bays: the extra ones wait.
    if (inBay.length > washBayCount) {
      waiting.insertAll(0, inBay.sublist(washBayCount));
      inBay.removeRange(washBayCount, inBay.length);
    }

    // Minutes until each bay is free.
    final bayFreeIn = List<int>.filled(washBayCount, 0);
    for (var i = 0; i < inBay.length; i++) {
      final b = inBay[i];
      final elapsed = currentTime.difference(b.washStartedAt ?? b.createdAt).inMinutes;
      bayFreeIn[i] = max(5, duration(b) - elapsed);
    }
    for (final b in waiting) {
      var first = 0;
      for (var i = 1; i < washBayCount; i++) {
        if (bayFreeIn[i] < bayFreeIn[first]) first = i;
      }
      bayFreeIn[first] += duration(b);
    }

    final wait = bayFreeIn.reduce(min);
    return wait <= 0 ? 0 : max(5, wait);
  }

  /// Calculates estimated start time for a mobile doorstep service order.
  static int estimateMobileVanWaitMinutes({
    required bool isVanAvailable,
    required List<WashBooking> queue,
    DateTime? now,
  }) {
    if (isVanAvailable && queue.isEmpty) {
      return 0;
    }
    if (queue.isEmpty) {
      return 0;
    }

    final currentTime = now ?? DateTime.now();
    int totalMinutes = 0;
    for (final b in queue) {
      final elapsed = currentTime.difference(b.createdAt).inMinutes;
      final pkgDuration = b.package.durationMinutes > 0 ? b.package.durationMinutes : 40;
      final remaining = max(10, pkgDuration - elapsed);
      totalMinutes += remaining;
    }

    return max(15, totalMinutes);
  }

  /// Evaluates next wash lifecycle transition.
  static WashStatus? nextStatus(WashStatus current) {
    switch (current) {
      case WashStatus.pending:
      case WashStatus.confirmed:
      case WashStatus.assignedToBay:
        return WashStatus.washing;
      case WashStatus.washing:
        return WashStatus.drying;
      case WashStatus.drying:
        return WashStatus.readyForPickup;
      case WashStatus.readyForPickup:
        return WashStatus.completed;
      case WashStatus.completed:
      case WashStatus.cancelled:
        return null;
    }
  }

  /// Correlates a station bay to its active booking.
  static WashBooking? findBookingForBay(StationBay bay, List<WashBooking> bookings) {
    if (bay.activeBookingId == null) return null;
    try {
      return bookings.firstWhere((b) => b.id == bay.activeBookingId);
    } catch (_) {
      return null;
    }
  }

  /// Returns current wash status for a station bay.
  static WashStatus? getBayWashStatus(StationBay bay, List<WashBooking> bookings) {
    return findBookingForBay(bay, bookings)?.status;
  }
}
