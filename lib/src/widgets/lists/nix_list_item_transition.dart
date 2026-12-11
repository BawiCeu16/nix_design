import 'dart:async';

import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

import '../../theme/nix_motion.dart';
import 'nix_list_physics.dart';

/// Aesthetic, low-bounce physics-driven entrance and exit transition wrapper
/// matching the Nix Design System pill language.
///
/// Used automatically by [NixListView] and [NixSwitchList] for staggered
/// initial appearance, dynamic item insertion, and smooth row removal, and
/// available for standalone item animations.
class NixListItemTransition extends StatefulWidget {
  /// Creates a [NixListItemTransition].
  const NixListItemTransition({
    super.key,
    this.style = NixListTransitionStyle.nix,
    this.duration = NixListPhysics.defaultTransitionDuration,
    this.staggerDelay = Duration.zero,
    this.motion,
    this.axis = Axis.vertical,
    this.animateSize = false,
    this.isExiting = false,
    this.onExitCompleted,
    this.enabled = true,
    required this.child,
  });

  /// Visual transition preset matching Nix aesthetics.
  final NixListTransitionStyle style;

  /// Core transition duration per item (excluding [staggerDelay]).
  final Duration duration;

  /// Stagger delay before this item starts appearing.
  final Duration staggerDelay;

  /// Optional explicit `motor` [Motion] override for appear/disappear physics.
  final Motion? motion;

  /// Main list axis (`Axis.vertical` or `Axis.horizontal`).
  final Axis axis;

  /// Whether layout extent smoothly expands (`0 -> 1`) while entering.
  ///
  /// Keep `false` during initial list mount to preserve frame-0 layout metrics
  /// and scroll extents, and `true` for dynamic insertions.
  final bool animateSize;

  /// When `true`, collapses and dissolves the item cleanly and calls
  /// [onExitCompleted] once finished.
  final bool isExiting;

  /// Called when an exit transition finishes collapsing to zero extent.
  final VoidCallback? onExitCompleted;

  /// Whether transitions are active.
  final bool enabled;

  /// The list item widget to animate.
  final Widget child;

  @override
  State<NixListItemTransition> createState() => _NixListItemTransitionState();
}

class _NixListItemTransitionState extends State<NixListItemTransition>
    with SingleTickerProviderStateMixin {
  final GlobalKey _contentKey = GlobalKey();
  late final BoundedSingleMotionController _controller;
  Timer? _staggerTimer;
  bool _exitNotified = false;

  bool get _isTransitionActive =>
      widget.enabled && widget.style != NixListTransitionStyle.none;

  Motion _resolveMotion({required bool exiting}) {
    if (widget.motion != null) return widget.motion!;
    final base = exiting
        ? Duration(milliseconds: (widget.duration.inMilliseconds * 0.72).round())
        : Duration(milliseconds: (widget.duration.inMilliseconds * 0.86).round());
    return NixMotion.expressive.scaleTo(
      base > Duration.zero ? base : const Duration(milliseconds: 1),
    );
  }

  @override
  void initState() {
    super.initState();
    _controller = BoundedSingleMotionController(
      vsync: this,
      motion: _resolveMotion(exiting: widget.isExiting),
      initialValue: (!_isTransitionActive || widget.isExiting) ? 1.0 : 0.0,
      velocityTracking: const VelocityTracking.off(),
    );

    if (_isTransitionActive) {
      if (widget.isExiting) {
        _startExit();
      } else {
        _startEnter();
      }
    } else if (widget.isExiting) {
      _scheduleImmediateExitCompletion();
    }
  }

  void _startEnter() {
    _staggerTimer?.cancel();
    _staggerTimer = null;
    if (widget.staggerDelay > Duration.zero) {
      _staggerTimer = Timer(widget.staggerDelay, () {
        if (!mounted || widget.isExiting || !_isTransitionActive) return;
        _animateEnter();
      });
    } else {
      _animateEnter();
    }
  }

  void _animateEnter() {
    _controller.motion = _resolveMotion(exiting: false);
    _controller.animateTo(1.0);
  }

  void _startExit() {
    _staggerTimer?.cancel();
    _staggerTimer = null;
    if (_controller.value <= 0.005) {
      _controller.value = 0.0;
      _scheduleImmediateExitCompletion();
      return;
    }
    _controller.motion = _resolveMotion(exiting: true);
    _controller.animateTo(0.0).then((_) {
      if (mounted &&
          widget.isExiting &&
          !_exitNotified &&
          _controller.value <= 0.005) {
        _exitNotified = true;
        widget.onExitCompleted?.call();
      }
    });
  }

  void _scheduleImmediateExitCompletion() {
    if (_exitNotified) return;
    _exitNotified = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onExitCompleted?.call();
      }
    });
  }

  @override
  void didUpdateWidget(covariant NixListItemTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isTransitionActive) {
      _staggerTimer?.cancel();
      _staggerTimer = null;
      _controller.value = widget.isExiting ? 0.0 : 1.0;
      if (widget.isExiting) {
        _scheduleImmediateExitCompletion();
      }
      return;
    }

    if (widget.isExiting != oldWidget.isExiting) {
      _exitNotified = false;
      if (widget.isExiting) {
        _startExit();
      } else {
        _animateEnter();
      }
    } else if (widget.duration != oldWidget.duration ||
        widget.motion != oldWidget.motion) {
      _controller.motion = _resolveMotion(exiting: widget.isExiting);
    }
  }

  @override
  void dispose() {
    _staggerTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  ({double opacity, double scale, double slide, double? sizeFactor})
  _computeMetrics() {
    final double rawP = _controller.value;
    final double p = rawP.clamp(0.0, 1.0);
    if (widget.isExiting) {
      final double exitProgress = (1.0 - p).clamp(0.0, 1.0);
      return switch (widget.style) {
        NixListTransitionStyle.nix => (
          opacity: (1.0 - (exitProgress * 1.45)).clamp(0.0, 1.0),
          scale: 1.0 - (0.06 * exitProgress),
          slide: -10.0 * exitProgress,
          sizeFactor: p,
        ),
        NixListTransitionStyle.fadeScale => (
          opacity: (1.0 - (exitProgress * 1.35)).clamp(0.0, 1.0),
          scale: 1.0 - (0.08 * exitProgress),
          slide: 0.0,
          sizeFactor: p,
        ),
        NixListTransitionStyle.slide => (
          opacity: (1.0 - (exitProgress * 1.3)).clamp(0.0, 1.0),
          scale: 1.0,
          slide: -22.0 * exitProgress,
          sizeFactor: p,
        ),
        NixListTransitionStyle.none => (
          opacity: 0.0,
          scale: 1.0,
          slide: 0.0,
          sizeFactor: 0.0,
        ),
      };
    }

    final double? sizeFactor = widget.animateSize ? p : null;
    return switch (widget.style) {
      NixListTransitionStyle.nix => (
        opacity: (p * 1.35).clamp(0.0, 1.0),
        scale: 0.95 + (0.05 * rawP),
        slide: (1.0 - rawP) * 14.0,
        sizeFactor: sizeFactor,
      ),
      NixListTransitionStyle.fadeScale => (
        opacity: (p * 1.3).clamp(0.0, 1.0),
        scale: 0.92 + (0.08 * rawP),
        slide: 0.0,
        sizeFactor: sizeFactor,
      ),
      NixListTransitionStyle.slide => (
        opacity: (p * 1.25).clamp(0.0, 1.0),
        scale: 1.0,
        slide: (1.0 - rawP) * 24.0,
        sizeFactor: sizeFactor,
      ),
      NixListTransitionStyle.none => (
        opacity: 1.0,
        scale: 1.0,
        slide: 0.0,
        sizeFactor: null,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final keyedChild = KeyedSubtree(key: _contentKey, child: widget.child);
    if (!_isTransitionActive) {
      return widget.isExiting ? const SizedBox.shrink() : keyedChild;
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, childWidget) {
        final double p = _controller.value.clamp(0.0, 1.0);
        if (!widget.isExiting && !_controller.isAnimating && p >= 0.995) {
          return childWidget!;
        }
        if (widget.isExiting && !_controller.isAnimating && p <= 0.005) {
          return const SizedBox.shrink();
        }

        final metrics = _computeMetrics();
        Widget current = childWidget!;

        if (metrics.scale != 1.0) {
          current = Transform.scale(scale: metrics.scale, child: current);
        }

        if (metrics.slide.abs() > 0.01) {
          current = Transform.translate(
            offset: widget.axis == Axis.vertical
                ? Offset(0.0, metrics.slide)
                : Offset(metrics.slide, 0.0),
            child: current,
          );
        }

        if (metrics.opacity < 1.0) {
          current = Opacity(opacity: metrics.opacity, child: current);
        }

        if (metrics.sizeFactor != null) {
          current = ClipRect(
            child: Align(
              alignment: widget.axis == Axis.vertical
                  ? Alignment.topCenter
                  : Alignment.centerLeft,
              heightFactor: widget.axis == Axis.vertical
                  ? metrics.sizeFactor
                  : null,
              widthFactor: widget.axis == Axis.horizontal
                  ? metrics.sizeFactor
                  : null,
              child: current,
            ),
          );
        }

        return RepaintBoundary(child: current);
      },
      child: keyedChild,
    );
  }
}

