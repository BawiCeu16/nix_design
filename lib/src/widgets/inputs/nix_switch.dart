import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:motor/motor.dart';

import '../../theme/nix_geometry.dart';
import '../../theme/nix_motion.dart';
import '../../theme/nix_theme_data.dart';

/// A stadium/pill toggle switch following Flutter's native [Switch] ergonomics
/// with animated color transitions and an accessible 48x48 tap target area.
class NixSwitch extends StatefulWidget {
  const NixSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
    this.inactiveColor,
    this.activeTrackColor,
    this.inactiveTrackColor,
    this.thumbColor,
    this.materialTapTargetSize,
    this.focusNode,
    this.autofocus = false,
    this.enableFeedback = true,
    this.duration,
    this.curve,
    this.motion,
  });

  /// Whether this switch is turned on.
  final bool value;

  /// Called when the user toggles the switch.
  final ValueChanged<bool>? onChanged;

  /// Custom active thumb color.
  final Color? activeColor;

  /// Custom inactive thumb color.
  final Color? inactiveColor;

  /// Custom active track color.
  final Color? activeTrackColor;

  /// Custom inactive track color.
  final Color? inactiveTrackColor;

  /// Static thumb color override.
  final Color? thumbColor;

  /// Configures the minimum size of the tap target.
  ///
  /// Defaults to [MaterialTapTargetSize.padded], which expands the interactive
  /// area to at least 48x48 dp ([kMinInteractiveDimension]) without changing
  /// the visual dimensions of the switch.
  final MaterialTapTargetSize? materialTapTargetSize;

  /// Focus node for keyboard navigation.
  final FocusNode? focusNode;

  /// Whether to autofocus this switch.
  final bool autofocus;

  /// Whether to provide haptic feedback when toggled or when dragged across the threshold.
  ///
  /// Defaults to `true`. Provides real-time haptic feedback as the user holds and drags
  /// the thumb past the on/off threshold.
  final bool enableFeedback;

  /// Duration of the toggle and color change animation.
  ///
  /// Defaults to [NixThemeData.animationDuration] (200ms).
  final Duration? duration;

  /// Curve of the toggle and color change animation.
  ///
  /// Defaults to [NixThemeData.animationCurve].
  final Curve? curve;

  /// Optional `motor` motion override driving track and thumb transitions.
  final Motion? motion;

  bool get enabled => onChanged != null;

  @override
  State<NixSwitch> createState() => _NixSwitchState();
}

class _NixSwitchState extends State<NixSwitch>
    with SingleTickerProviderStateMixin {
  late final BoundedSingleMotionController _controller;
  bool? _lastVibratedEnd;
  Motion _resolvedMotion = NixMotion.expressive;

  @override
  void initState() {
    super.initState();
    _lastVibratedEnd = widget.value;
    _resolvedMotion = NixMotion.resolve(
      motion: widget.motion,
      duration: widget.duration,
      curve: widget.curve,
      fallback: NixMotion.expressive,
    );
    _controller = BoundedSingleMotionController(
      vsync: this,
      motion: _resolvedMotion,
      initialValue: widget.value ? 1.0 : 0.0,
      lowerBound: 0.0,
      upperBound: 1.0,
      velocityTracking: const VelocityTracking.off(),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && _controller.value >= 0.999) {
        _triggerHapticIfFullySlid(true);
      } else if (status == AnimationStatus.dismissed &&
          _controller.value <= 0.001) {
        _triggerHapticIfFullySlid(false);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimationTiming(NixThemeData.of(context));
  }

  void _syncAnimationTiming(NixThemeData nixTheme) {
    final targetMotion = NixMotion.resolve(
      motion: widget.motion,
      duration: widget.duration,
      curve: widget.curve,
      fallback: nixTheme.defaultMotion,
    );
    if (_resolvedMotion != targetMotion) {
      _resolvedMotion = targetMotion;
      _controller.motion = targetMotion;
    }
  }

  void _triggerHapticIfFullySlid(bool isOn) {
    if (_lastVibratedEnd != isOn) {
      _lastVibratedEnd = isOn;
      if (widget.enableFeedback && widget.enabled) {
        HapticFeedback.lightImpact();
      }
    }
  }

  @override
  void didUpdateWidget(NixSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.motion != oldWidget.motion ||
        widget.duration != oldWidget.duration ||
        widget.curve != oldWidget.curve) {
      _syncAnimationTiming(NixThemeData.of(context));
    }
    if (widget.value != oldWidget.value) {
      if (widget.value) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.enabled) {
      // Haptics will trigger when indicator is fully slid via status listener
      widget.onChanged!(!widget.value);
    }
  }

  void _handleDragStart(DragStartDetails details) {
    if (!widget.enabled) return;
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!widget.enabled) return;
    const travelDistance = 18.0;
    _controller.value =
        (_controller.value + details.primaryDelta! / travelDistance).clamp(
          0.0,
          1.0,
        );

    // Only vibrate when indicator is fully slid to the end (1.0 or 0.0)
    if (_controller.value >= 1.0) {
      _triggerHapticIfFullySlid(true);
    } else if (_controller.value <= 0.0) {
      _triggerHapticIfFullySlid(false);
    } else if (_controller.value > 0.05 && _controller.value < 0.95) {
      _lastVibratedEnd = null;
    }
  }

  void _handleDragEnd(DragEndDetails details) {
    if (!widget.enabled) return;
    final velocity = details.primaryVelocity ?? 0.0;
    final bool target = velocity.abs() > 300.0
        ? velocity > 0
        : _controller.value >= 0.5;

    final normalizedVelocity = (velocity / 18.0).clamp(-30.0, 30.0);
    if (target != widget.value) {
      widget.onChanged!(target);
    } else {
      if (target) {
        _controller.forward(withVelocity: normalizedVelocity);
      } else {
        _controller.reverse(withVelocity: normalizedVelocity);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nixTheme = NixThemeData.of(context);
    final colors = theme.colorScheme;

    const trackWidth = 50.0;
    const trackHeight = 28.0;
    const thumbHeight = 22.0;
    const thumbWidth = 32.0;
    const padding = 3.0;

    final effectiveActiveTrack =
        widget.activeTrackColor ?? (nixTheme.primary ?? colors.primary);
    final effectiveInactiveTrack =
        widget.inactiveTrackColor ??
        (nixTheme.surfaceContainerHigh ?? colors.surfaceContainerHighest);

    final effectiveActiveThumb =
        widget.thumbColor ??
        widget.activeColor ??
        (nixTheme.onPrimary ?? colors.onPrimary);
    final effectiveInactiveThumb =
        widget.thumbColor ?? widget.inactiveColor ?? colors.outline;

    final effectiveTapTargetSize =
        widget.materialTapTargetSize ?? theme.materialTapTargetSize;
    final bool isPadded =
        effectiveTapTargetSize == MaterialTapTargetSize.padded;
    final minTapWidth = isPadded ? kMinInteractiveDimension : 0.0;
    final minTapHeight = isPadded ? kMinInteractiveDimension : 0.0;

    return Focus(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onKeyEvent: (node, event) {
        if (!widget.enabled) return KeyEventResult.ignored;
        if (event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.space ||
                event.logicalKey == LogicalKeyboardKey.enter)) {
          _handleTap();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Semantics(
        toggled: widget.value,
        enabled: widget.enabled,
        child: MouseRegion(
          cursor: widget.enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          child: GestureDetector(
            onTap: widget.enabled ? _handleTap : null,
            onHorizontalDragStart: widget.enabled ? _handleDragStart : null,
            onHorizontalDragUpdate: widget.enabled ? _handleDragUpdate : null,
            onHorizontalDragEnd: widget.enabled ? _handleDragEnd : null,
            behavior: HitTestBehavior.opaque,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: minTapWidth,
                minHeight: minTapHeight,
              ),
              child: Center(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final double rawT = _controller.value;
                    final double t = rawT.clamp(0.0, 1.0);
                    final double slideT = rawT.clamp(-0.18, 1.18);
                    final currentTrackColor = t <= 0.0
                        ? effectiveInactiveTrack
                        : (t >= 1.0
                              ? effectiveActiveTrack
                              : (Color.lerp(
                                      effectiveInactiveTrack,
                                      effectiveActiveTrack,
                                      t,
                                    ) ??
                                    effectiveActiveTrack));
                    final currentThumbColor = t <= 0.0
                        ? effectiveInactiveThumb
                        : (t >= 1.0
                              ? effectiveActiveThumb
                              : (Color.lerp(
                                      effectiveInactiveThumb,
                                      effectiveActiveThumb,
                                      t,
                                    ) ??
                                    effectiveActiveThumb));
                    final currentAlignment =
                        Alignment.lerp(
                          Alignment.centerLeft,
                          Alignment.centerRight,
                          slideT,
                        ) ??
                        Alignment.centerLeft;

                    final displayTrackColor = widget.enabled
                        ? currentTrackColor
                        : currentTrackColor.withValues(alpha: 0.38);
                    final displayThumbColor = widget.enabled
                        ? currentThumbColor
                        : currentThumbColor.withValues(alpha: 0.38);

                    return Container(
                      width: trackWidth,
                      height: trackHeight,
                      decoration: ShapeDecoration(
                        color: displayTrackColor,
                        shape: NixGeometry.stadiumBorder,
                      ),
                      padding: const EdgeInsets.all(padding),
                      child: Align(
                        alignment: currentAlignment,
                        child: Container(
                          width: thumbWidth,
                          height: thumbHeight,
                          decoration: ShapeDecoration(
                            color: displayThumbColor,
                            shape: NixGeometry.stadiumBorder,
                            shadows: const [
                              BoxShadow(
                                color: Color(0x26000000),
                                blurRadius: 2,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
