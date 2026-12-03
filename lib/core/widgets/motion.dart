import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Small, finite animation helpers used across the app.
/// Every animation is short and ends on its own (so screens settle quickly),
/// and is skipped when the device asks for reduced motion.
bool _reduceMotion(BuildContext context) => MediaQuery.maybeOf(context)?.disableAnimations ?? false;

/// Fades a child in while sliding it up a little. [index] staggers lists:
/// each next item starts a little later (capped so long lists stay quick).
class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final int index;
  final Duration duration;
  final double offsetY;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.duration = const Duration(milliseconds: 380),
    this.offsetY = 14,
  });

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion(context)) return child;
    final steps = math.min(index, 8);
    final delayFraction = steps * 0.06;
    final total = duration + Duration(milliseconds: (duration.inMilliseconds * delayFraction).round());
    final start = 1 - duration.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(start.clamp(0.0, 0.95), 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * offsetY), child: child),
      ),
    );
  }
}

/// Animates a number from its previous value to the new one (e.g. money totals).
class CountUpText extends StatelessWidget {
  final double value;
  final String Function(double) format;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final Duration duration;

  const CountUpText({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.maxLines,
    this.overflow,
    this.duration = const Duration(milliseconds: 700),
  });

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion(context)) {
      return Text(format(value), style: style, maxLines: maxLines, overflow: overflow);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(
        // Land exactly on the real value at the end.
        format(v == value ? value : v),
        style: style,
        maxLines: maxLines,
        overflow: overflow,
      ),
    );
  }
}

/// Draws a soft glow ring that pulses a few times to draw the eye to a main action,
/// then stops.
class PulseGlow extends StatelessWidget {
  final Widget child;
  final Color color;
  final double radius;
  final int pulses;

  const PulseGlow({
    super.key,
    required this.child,
    required this.color,
    this.radius = 14,
    this.pulses = 3,
  });

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 1500 * pulses),
      child: child,
      builder: (context, t, child) {
        final phase = (t * pulses) % 1.0;
        final strength = t >= 1 ? 0.0 : (1 - phase);
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.45 * strength),
                blurRadius: 4 + 18 * phase,
                spreadRadius: 10 * phase,
              ),
            ],
          ),
          child: child,
        );
      },
    );
  }
}

/// Scales a child down slightly while it is pressed — a gentle "squeeze".
class PressScale extends StatefulWidget {
  final Widget child;
  final double scale;

  const PressScale({super.key, required this.child, this.scale = 0.96});

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Cross-fades (with a small rise) when [childKey] changes, e.g. switching tabs.
class SoftSwitcher extends StatelessWidget {
  final Object childKey;
  final Widget child;

  const SoftSwitcher({super.key, required this.childKey, required this.child});

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion(context)) return child;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        fit: StackFit.passthrough,
        children: [...previous, if (current != null) current],
      ),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.015), end: Offset.zero).animate(animation),
          child: child,
        ),
      ),
      child: KeyedSubtree(key: ValueKey(childKey), child: child),
    );
  }
}
