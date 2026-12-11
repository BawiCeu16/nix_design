import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

import '../../theme/nix_motion.dart';

/// Visual transition preset for [NixListView] and [NixSwitchList] items
/// appearing and disappearing.
enum NixListTransitionStyle {
  /// Signature Nix Design pill emergence: fade + delicate micro-scale +
  /// directional glide driven by critically-damped spring physics.
  nix,

  /// Centered pill bloom and dissolve without directional translation.
  fadeScale,

  /// Directional slide and fade along the list axis.
  slide,

  /// Disables item appear and disappear transitions.
  none,
}

/// Physics and geometry calculations for [NixListView] and [NixListItem].
///
/// Implements:
/// - Dynamic segmented corner radii (16px container, 12px outer, 6px inner/neighbour).
/// - Dynamic corner radius morphing (14px detached pill on swipe, selection, or playback).
/// - Dynamic neighbor sealing (adjacent cards morph to 12px when a card detaches or swipes).
/// - Critically-damped spring physics for smooth snap-backs.
class NixListPhysics {
  const NixListPhysics._();

  /// Default container border radius (20px).
  static const double containerRadius = 20.0;

  /// Default vertical gap between list items (2px).
  static const double defaultGap = 2.0;

  /// Default vertical gap between list items (2px).
  static const double itemGap = 2.0;

  /// Default outer corner radius for top-of-first, bottom-of-last, or isolated items (12px).
  static const double outerItemRadius = 12.0;

  /// Default inner corner radius between adjacent items (6px).
  static const double innerItemRadius = 6.0;

  /// Default radius for detached items (e.g. active/playing or selected) (12px).
  static const double detachedItemRadius = 12.0;

  /// Proximity reach distance (in logical pixels) within which a dragged card
  /// begins squishing and displacing adjacent neighbor cards.
  static const double defaultReachDistance = 80.0;

  /// Default duration for list item appear and disappear transitions.
  static const Duration defaultTransitionDuration = Duration(milliseconds: 280);

  /// Default per-item stagger delay during initial list appearance.
  static const Duration defaultStaggerDelay = Duration(milliseconds: 36);

  /// Default `motor`-powered spring motion for list item appear and disappear transitions.
  static const Motion appearMotion = NixMotion.listAppear;

  /// Smooth, near-critically-damped spring curve distributed evenly across
  /// list item appear/disappear durations with virtually zero bounce.
  static const NixSpringCurve appearSpringCurve = NixSpringCurve(
    damping: 14.0,
    stiffness: 52.0,
  );

  static const BorderRadius _outerAllRadius = BorderRadius.all(
    Radius.circular(outerItemRadius),
  );
  static const BorderRadius _innerAllRadius = BorderRadius.all(
    Radius.circular(innerItemRadius),
  );
  static const BorderRadius _topOuterRadius = BorderRadius.only(
    topLeft: Radius.circular(outerItemRadius),
    topRight: Radius.circular(outerItemRadius),
    bottomLeft: Radius.circular(innerItemRadius),
    bottomRight: Radius.circular(innerItemRadius),
  );
  static const BorderRadius _bottomOuterRadius = BorderRadius.only(
    topLeft: Radius.circular(innerItemRadius),
    topRight: Radius.circular(innerItemRadius),
    bottomLeft: Radius.circular(outerItemRadius),
    bottomRight: Radius.circular(outerItemRadius),
  );

  /// Computes the dynamic segmented [BorderRadius] for an item in [NixListView].
  ///
  /// - If [isDragged] is true, the item detaches into an isolated pill card
  ///   with [detachedRadius] on all 4 corners.
  /// - If [totalCount] <= 1: all corners are [outerRadius] (12px).
  /// - Top corners: [outerRadius] (12px) if first item (index 0) or if the
  ///   previous neighbor is detached or not in the same state;
  ///   otherwise [innerRadius] (6px) when sharing contiguous selected/playing state.
  /// - Bottom corners: [outerRadius] (12px) if last item (index count - 1)
  ///   or if the next neighbor is detached or not in the same state;
  ///   otherwise [innerRadius] (6px) when sharing contiguous selected/playing state.
  /// - Dynamically applies neighbor reach shape deformation via [squishTopReach]
  ///   and [squishBottomReach].
  static BorderRadius computeSegmentedRadius({
    required int index,
    required int totalCount,
    bool isSelected = false,
    bool isPlaying = false,
    bool isDragged = false,
    bool prevDetached = false,
    bool nextDetached = false,
    bool prevSameState = false,
    bool nextSameState = false,
    double squishTopReach = 0.0,
    double squishBottomReach = 0.0,
    double outerRadius = outerItemRadius,
    double innerRadius = innerItemRadius,
    double detachedRadius = outerItemRadius,
  }) {
    if (squishTopReach == 0.0 &&
        squishBottomReach == 0.0 &&
        outerRadius == outerItemRadius &&
        innerRadius == innerItemRadius &&
        detachedRadius == outerItemRadius) {
      if (isDragged || totalCount <= 1) {
        return _outerAllRadius;
      }
      final bool isTopOuter = (isSelected || isPlaying)
          ? (index == 0 || !prevSameState)
          : (index == 0 || prevDetached);
      final bool isBottomOuter = (isSelected || isPlaying)
          ? (index == totalCount - 1 || !nextSameState)
          : (index == totalCount - 1 || nextDetached);
      if (isTopOuter && isBottomOuter) return _outerAllRadius;
      if (isTopOuter) return _topOuterRadius;
      if (isBottomOuter) return _bottomOuterRadius;
      return _innerAllRadius;
    }

    if (isDragged) {
      return BorderRadius.all(Radius.circular(detachedRadius));
    }

    if (totalCount <= 1) {
      return BorderRadius.all(Radius.circular(outerRadius));
    }

    // Top corners: 12px if first or previous neighbor detached / different state, else 6px
    final double baseTop;
    if (isSelected || isPlaying) {
      baseTop = (index == 0 || !prevSameState) ? outerRadius : innerRadius;
    } else {
      baseTop = (index == 0 || prevDetached) ? outerRadius : innerRadius;
    }

    // Bottom corners: 12px if last or next neighbor detached / different state, else 6px
    final double baseBottom;
    if (isSelected || isPlaying) {
      baseBottom = (index == totalCount - 1 || !nextSameState)
          ? outerRadius
          : innerRadius;
    } else {
      baseBottom = (index == totalCount - 1 || nextDetached)
          ? outerRadius
          : innerRadius;
    }

    // Shape morphing under reach compression (squish)
    final effectiveTop = (baseTop - (squishTopReach * 3.0)).clamp(3.0, 16.0);
    final effectiveBottom = (baseBottom - (squishBottomReach * 3.0)).clamp(
      3.0,
      16.0,
    );

    return BorderRadius.only(
      topLeft: Radius.circular(effectiveTop),
      topRight: Radius.circular(effectiveTop),
      bottomLeft: Radius.circular(effectiveBottom),
      bottomRight: Radius.circular(effectiveBottom),
    );
  }

  /// Calculates the reach factor (0.0 to 1.0) of an item affecting
  /// an adjacent neighbor card.
  ///
  /// Can be calculated from horizontal swipe drag progress ([swipeOffset] and [threshold])
  /// or from vertical spatial proximity ([dragCenterY] and [neighborCenterY]).
  static double computeReachFactor({
    double? swipeOffset,
    double? threshold,
    double? dragCenterY,
    double? neighborCenterY,
    double reachDistance = defaultReachDistance,
  }) {
    if (swipeOffset != null) {
      final t = threshold ?? 110.0;
      if (t <= 0.0) return 0.0;
      return (swipeOffset.abs() / t).clamp(0.0, 1.0);
    }
    if (dragCenterY != null && neighborCenterY != null) {
      final distance = (dragCenterY - neighborCenterY).abs();
      if (distance >= reachDistance) return 0.0;
      return (1.0 - (distance / reachDistance)).clamp(0.0, 1.0);
    }
    return 0.0;
  }

  /// Computes the spring-driven vertical displacement offset of an adjacent card
  /// during swipe drag.
  static double computeDisplacementOffset({
    required double reachFactor,
    required bool isDraggedAbove,
    double maxDisplacement = 6.0,
  }) {
    // If dragged card is above neighbor, displace neighbor down (+Y).
    // If dragged card is below neighbor, displace neighbor up (-Y).
    final direction = isDraggedAbove ? 1.0 : -1.0;
    return direction * reachFactor * maxDisplacement;
  }

  /// Computes volume-preserving squish scale factors for an adjacent card.
  ///
  /// Compresses along the displacement axis (Y) while subtly expanding
  /// along the orthogonal axis (X) to simulate physical squish elasticity.
  static ({double scaleX, double scaleY}) computeSquishScale({
    required double reachFactor,
    double maxCompression = 0.07,
    double maxStretch = 0.035,
  }) {
    final scaleY = 1.0 - (reachFactor * maxCompression);
    final scaleX = 1.0 + (reachFactor * maxStretch);
    return (scaleX: scaleX, scaleY: scaleY);
  }

  /// Computes the subtle horizontal pull offset & vertical squish imparted
  /// onto adjacent neighbors when an item is swiped horizontally.
  static ({double offsetX, double offsetY, double scaleY})
  computeSwipeNeighborPull({
    required double swipeOffset,
    required double itemWidth,
    required bool isNeighborAbove,
  }) {
    if (itemWidth <= 0 || swipeOffset == 0.0) {
      return (offsetX: 0.0, offsetY: 0.0, scaleY: 1.0);
    }

    final ratio = (swipeOffset / itemWidth).clamp(-1.0, 1.0);
    final magnitude = ratio.abs();

    // Subtle elastic horizontal follow-through
    final offsetX = ratio * 6.0;

    // Vertical pull towards the swiped item
    final offsetY = isNeighborAbove ? (magnitude * 3.0) : -(magnitude * 3.0);

    // Subtle compression
    final scaleY = 1.0 - (magnitude * 0.025);

    return (offsetX: offsetX, offsetY: offsetY, scaleY: scaleY);
  }
}

/// A smooth near-critically-damped spring curve used for aesthetic,
/// low-bounce physical motion.
class NixSpringCurve extends Curve {
  const NixSpringCurve({
    this.damping = 34.0,
    this.stiffness = 310.0,
    this.mass = 1.0,
  });

  final double damping;
  final double stiffness;
  final double mass;

  @override
  double transformInternal(double t) {
    if (t <= 0.0) return 0.0;
    if (t >= 1.0) return 1.0;

    final omega = math.sqrt(stiffness / mass);
    final zeta = damping / (2.0 * math.sqrt(stiffness * mass));
    final raw = _evaluate(t, omega, zeta);
    final end = _evaluate(1.0, omega, zeta);
    if (end.abs() < 1e-6) return raw;
    return raw / end;
  }

  static double _evaluate(double t, double omega, double zeta) {
    if ((zeta - 1.0).abs() < 1e-4) {
      // Critically damped: smooth deceleration with zero overshoot/bounce
      final decay = math.exp(-omega * t);
      return 1.0 - decay * (1.0 + omega * t);
    }
    if (zeta < 1.0) {
      final sqrtTerm = math.sqrt(1.0 - zeta * zeta);
      final omegaD = omega * sqrtTerm;
      final decay = math.exp(-zeta * omega * t);
      return 1.0 -
          decay *
              (math.cos(omegaD * t) + (zeta / sqrtTerm) * math.sin(omegaD * t));
    }
    // Overdamped: pure monotonic exponential settle
    final sqrtTerm = math.sqrt(zeta * zeta - 1.0);
    final r1 = -omega * (zeta - sqrtTerm);
    final r2 = -omega * (zeta + sqrtTerm);
    final c1 = r2 / (r2 - r1);
    final c2 = -r1 / (r2 - r1);
    return 1.0 - (c1 * math.exp(r1 * t) + c2 * math.exp(r2 * t));
  }
}
