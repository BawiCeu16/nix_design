import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

/// Default `motor`-powered motions, spring tokens, and curves for the Nix Design System.
///
/// Centralizes unified physics-based motion tokens backed by `package:motor`,
/// while keeping clean compatibility with Flutter `Duration` and `Curve` APIs.
abstract final class NixMotion {
  /// Standard responsive spatial spring for interactive controls, segmented thumbs,
  /// expandable panels, and general Nix UI transitions.
  static const Motion standard = CupertinoMotion(
    duration: Duration(milliseconds: 260),
    bounce: 0.04,
  );

  /// Critically damped smooth spring (zero overshoot) ideal for switches,
  /// sliding containers, and size/bounds transitions.
  static const Motion smooth = CupertinoMotion.smooth(
    duration: Duration(milliseconds: 260),
  );

  /// Crisp, fast interactive spring with restrained bounce for taps, popups,
  /// chips, and seek transitions.
  static const Motion snappy = CupertinoMotion.snappy(
    duration: Duration(milliseconds: 220),
    extraBounce: -0.07,
  );

  /// Material 3 standard spatial spring for positioning and navigation indicators.
  static const Motion spatial = MaterialSpringMotion.standardSpatialDefault();

  /// Material 3 fast spatial spring for compact indicator slides and scroll bars.
  static const Motion spatialFast = MaterialSpringMotion.standardSpatialFast();

  /// Material 3 expressive spatial spring for playful entrances and overlays.
  static const Motion expressive =
      MaterialSpringMotion.expressiveSpatialDefault();

  /// Material 3 effects spring (critically damped) for color, alpha, and fades.
  static const Motion effects = MaterialSpringMotion.standardEffectsDefault();

  /// Fast pill-to-squircle press morphing spring for Expressive button feedback.
  static const Motion shapeMorph = MaterialSpringMotion.standardSpatialFast();

  /// Smooth release spring restoring morphed squircles back to full stadium pills.
  static const Motion shapeRelease = CupertinoMotion.smooth(
    duration: Duration(milliseconds: 140),
  );

  /// Low-bounce swipe settle spring when opening action buttons cleanly.
  static final SpringMotion swipeOpen = SpringMotion(
    SpringDescription.withDampingRatio(mass: 1.0, ratio: 0.98, stiffness: 380.0),
  );

  /// Critically damped swipe settle spring when snapping closed without bounce.
  static final SpringMotion swipeClose = SpringMotion(
    SpringDescription.withDampingRatio(mass: 1.0, ratio: 1.0, stiffness: 420.0),
  );

  /// Crisp dismiss/slide-out motion when completing a swipe dismissal.
  static const Motion swipeDismissSlide = CurvedMotion(
    Duration(milliseconds: 220),
    spatialCurve,
  );

  /// Crisp normalized dismiss/expand/collapse motion (`[0.0, 1.0]`).
  static const Motion swipeDismiss = CurvedMotion(
    Duration(milliseconds: 220),
    standardCurve,
  );

  /// Expressive drag-drop settle motion for reorderable list items.
  static final Motion reorderSettle = expressive.scaleTo(
    const Duration(milliseconds: 240),
  );

  /// Expressive staggered appear/disappear spring for Nix list transitions.
  static const Motion listAppear = expressive;

  /// Silky, critically damped spring for sliding navigation bar indicators
  /// across any number of destinations without edge clipping or wobble.
  static const Motion navIndicator = CupertinoMotion.smooth(
    duration: Duration(milliseconds: 280),
  );

  /// Expressive spring slide-in enter motion for floating [NixSnackBar] pills.
  static final Motion snackBarEnter = expressive.scaleTo(
    const Duration(milliseconds: 210),
  );

  /// Expressive spring slide-out exit motion for floating [NixSnackBar] pills.
  static final Motion snackBarExit = expressive.scaleTo(
    const Duration(milliseconds: 200),
  );

  /// Default normalized Flutter [Curve] backed by [NixMotion.smooth].
  static const Curve standardCurve = NixMotionCurve(
    motion: smooth,
    durationSeconds: 0.42,
  );

  /// Spatial normalized Flutter [Curve] backed by [NixMotion.spatial].
  static const Curve spatialCurve = NixMotionCurve(
    motion: spatial,
    durationSeconds: 0.36,
  );

  /// Crisp normalized Flutter [Curve] backed by [NixMotion.snappy].
  static const Curve snappyCurve = NixMotionCurve(
    motion: snappy,
    durationSeconds: 0.34,
  );

  /// Expressive normalized Flutter [Curve] backed by [NixMotion.expressive].
  static const Curve expressiveCurve = NixMotionCurve(
    motion: expressive,
    durationSeconds: 0.44,
    clamp: false,
  );

  /// Resolves an effective [Motion] honoring an explicit [motion] first, then
  /// custom [duration]/[curve] overrides, falling back to [fallback].
  static Motion resolve({
    Motion? motion,
    Duration? duration,
    Curve? curve,
    Motion fallback = standard,
  }) {
    if (motion != null) return motion;
    if (curve != null) {
      return CurvedMotion(
        duration ?? const Duration(milliseconds: 220),
        curve,
      );
    }
    if (duration != null) {
      if (duration <= Duration.zero) return const Motion.instant();
      return fallback.scaleTo(duration);
    }
    return fallback;
  }
}

/// A normalized Flutter [Curve] driven by any `motor` [Motion] simulation.
///
/// Samples [motion]'s underlying [Simulation] across `[0, durationSeconds]` and
/// returns normalized progress so Flutter's implicit animations and
/// [CurvedAnimation] receive physics-shaped curves while satisfying [Curve]
/// endpoint contracts (`0.0` at `t == 0`, `1.0` at `t == 1`).
class NixMotionCurve extends Curve {
  /// Creates a normalized [Curve] backed by [motion].
  const NixMotionCurve({
    this.motion = NixMotion.smooth,
    this.durationSeconds = 0.42,
    this.clamp = true,
  }) : assert(durationSeconds > 0.0);

  /// The underlying `motor` physics motion sampled by this curve.
  final Motion motion;

  /// Time horizon in seconds mapped to `t = 1.0`.
  final double durationSeconds;

  /// Whether sampled values are clamped to `[0.0, 1.0]`.
  ///
  /// Set to `false` when underdamped spring overshoot (e.g. expressive pops)
  /// should be preserved for transforms.
  final bool clamp;

  static final Map<Motion, Simulation> _simulationCache = {};

  static Simulation _simulationFor(Motion motion) {
    final cached = _simulationCache[motion];
    if (cached != null) return cached;
    if (_simulationCache.length >= 24) {
      _simulationCache.clear();
    }
    return _simulationCache[motion] = motion.createSimulation(
      start: 0.0,
      end: 1.0,
      velocity: 0.0,
    );
  }

  @override
  double transformInternal(double t) {
    final simulation = _simulationFor(motion);
    final end = simulation.x(durationSeconds);
    final raw = simulation.x(t * durationSeconds);
    final double normalized = end.abs() < 1e-6 ? raw : (raw / end);
    return clamp ? normalized.clamp(0.0, 1.0) : normalized;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NixMotionCurve &&
          other.motion == motion &&
          other.durationSeconds == durationSeconds &&
          other.clamp == clamp;

  @override
  int get hashCode => Object.hash(motion, durationSeconds, clamp);
}

