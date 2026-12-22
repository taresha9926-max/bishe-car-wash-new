import 'dart:async';

import 'package:flutter/material.dart';

/// Every message at the bottom of the screen (snack bar) closes by itself after its time
/// (at most [maxShown]), also when the browser has its accessibility mode on or the
/// message has a button (Flutter would otherwise keep those until dragged away).
/// Placed above the app's pages, so every ScaffoldMessenger.of(context) finds it.
class AutoHideSnackBars extends ScaffoldMessenger {
  static const Duration maxShown = Duration(seconds: 6);
  const AutoHideSnackBars({super.key, required super.child});

  @override
  ScaffoldMessengerState createState() => _AutoHideSnackBarsState();
}

class _AutoHideSnackBarsState extends ScaffoldMessengerState {
  // Messages show one after another: each one's time starts when the one before closes.
  Future<void> _previousClosed = Future.value();
  final Set<Timer> _timers = {};
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
    super.dispose();
  }

  @override
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSnackBar(
    SnackBar snackBar, {
    AnimationStyle? snackBarAnimationStyle,
  }) {
    final controller = super.showSnackBar(snackBar, snackBarAnimationStyle: snackBarAnimationStyle);
    var closed = false;
    final done = controller.closed.then((_) => closed = true);
    final shown = snackBar.duration > AutoHideSnackBars.maxShown ? AutoHideSnackBars.maxShown : snackBar.duration;
    final before = _previousClosed;
    _previousClosed = done.then((_) {});
    before.then((_) {
      if (_disposed || closed) return;
      late final Timer timer;
      timer = Timer(shown, () {
        _timers.remove(timer);
        if (closed || !mounted) return;
        try {
          controller.close();
        } catch (_) {}
      });
      _timers.add(timer);
    });
    return controller;
  }
}
