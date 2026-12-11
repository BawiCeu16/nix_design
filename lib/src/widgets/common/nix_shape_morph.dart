import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

import '../../theme/nix_motion.dart';
import '../../theme/nix_size.dart';
import '../../theme/nix_theme_data.dart';

/// Internal mixin consolidating `motor`-driven Material 3 Expressive
/// pill-to-squircle shape morphing state across Nix button widgets.
mixin NixShapeMorphMixin<T extends StatefulWidget> on State<T>, TickerProvider {
  late final BoundedSingleMotionController shapeController;

  bool _isPressed = false;
  bool _isHovered = false;
  bool _isFocused = false;

  ShapeBorder? _startShape;
  ShapeBorder? _targetShape;
  BorderSide _activeBorderSide = BorderSide.none;
  bool _lastShouldMorph = true;

  /// Whether the control is currently pressed.
  bool get isShapePressed => _isPressed;

  /// Whether the control is currently hovered.
  bool get isShapeHovered => _isHovered;

  /// Whether the control currently has focus.
  bool get isShapeFocused => _isFocused;

  /// `motor`-powered animation driving shape interpolation between [_startShape] and [_targetShape].
  Animation<double> get shapeAnimation => shapeController;

  /// Default pressed squircle radius for [size].
  static double defaultPressedRadius(NixSize size) {
    switch (size) {
      case NixSize.small:
        return 6.0;
      case NixSize.medium:
        return 8.0;
      case NixSize.large:
        return 10.0;
    }
  }

  /// Default hovered/focused squircle radius for [size].
  static double defaultHoveredRadius(NixSize size) {
    switch (size) {
      case NixSize.small:
        return 11.0;
      case NixSize.medium:
        return 15.0;
      case NixSize.large:
        return 19.0;
    }
  }

  /// Initializes [shapeController] backed by `motor`.
  void initShapeMorph({Duration? initialDuration}) {
    final initialMotion = initialDuration != null
        ? NixMotion.shapeMorph.scaleTo(initialDuration)
        : NixMotion.shapeMorph;
    shapeController = BoundedSingleMotionController(
      vsync: this,
      motion: initialMotion,
      initialValue: 1.0,
      lowerBound: 0.0,
      upperBound: 1.0,
      velocityTracking: const VelocityTracking.off(),
    );
  }

  /// Disposes [shapeController].
  void disposeShapeMorph() {
    shapeController.dispose();
  }

  ShapeBorder _defaultResting(
    BorderSide side,
    ShapeBorder Function(BorderSide side)? restingShapeBuilder,
  ) {
    return restingShapeBuilder != null
        ? restingShapeBuilder(side)
        : StadiumBorder(side: side);
  }

  /// Resolves the target shape for the current press/hover/focus flags.
  ShapeBorder resolveMorphTargetShape({
    required bool shouldMorph,
    required NixThemeData? nixTheme,
    required BorderSide borderSide,
    required Color primaryColor,
    NixSize size = NixSize.medium,
    double? pressedRadius,
    ShapeBorder? pressedShape,
    double? hoveredRadius,
    ShapeBorder? hoveredShape,
    ShapeBorder Function(BorderSide side)? restingShapeBuilder,
  }) {
    final restingShape = _defaultResting(borderSide, restingShapeBuilder);
    if (!shouldMorph) {
      return restingShape;
    }

    if (_isPressed) {
      if (pressedShape != null) return pressedShape;
      final pr =
          pressedRadius ??
          nixTheme?.buttonPressedRadius ??
          defaultPressedRadius(size);
      return RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(pr),
        side: borderSide,
      );
    }

    if (_isHovered || _isFocused) {
      if (hoveredShape != null) return hoveredShape;
      final hr =
          hoveredRadius ??
          nixTheme?.buttonHoveredRadius ??
          defaultHoveredRadius(size);
      final effectiveFocusSide = _isFocused
          ? BorderSide(color: primaryColor, width: 2.0)
          : borderSide;
      return RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(hr),
        side: effectiveFocusSide,
      );
    }

    return restingShape;
  }

  /// Clears cached start/target shapes so the next [syncShapeMorph] re-evaluates
  /// resting or active shapes after property updates.
  void invalidateShapeMorphTargets() {
    _startShape = null;
    _targetShape = null;
    if (shapeController.isAnimating || shapeController.value != 1.0) {
      shapeController.value = 1.0;
    }
  }

  /// Synchronizes cached shapes and clears stuck interaction flags if morphing is disabled.
  void syncShapeMorph({
    required bool shouldMorph,
    required NixThemeData? nixTheme,
    required BorderSide borderSide,
    required Color primaryColor,
    NixSize size = NixSize.medium,
    double? pressedRadius,
    ShapeBorder? pressedShape,
    double? hoveredRadius,
    ShapeBorder? hoveredShape,
    ShapeBorder Function(BorderSide side)? restingShapeBuilder,
  }) {
    final resting = _defaultResting(borderSide, restingShapeBuilder);

    if (!shouldMorph) {
      final hadActiveState =
          _isPressed || _isHovered || _isFocused || _lastShouldMorph;
      _isPressed = false;
      _isHovered = false;
      _isFocused = false;
      _lastShouldMorph = false;
      if (_targetShape == null ||
          hadActiveState ||
          _activeBorderSide != borderSide) {
        _activeBorderSide = borderSide;
        _startShape = resting;
        _targetShape = resting;
        if (shapeController.isAnimating || shapeController.value != 1.0) {
          shapeController.value = 1.0;
        }
      }
      return;
    }

    _lastShouldMorph = true;
    if (_targetShape == null) {
      _activeBorderSide = borderSide;
      _startShape = resting;
      _targetShape = resting;
      return;
    }

    if (_activeBorderSide != borderSide) {
      _activeBorderSide = borderSide;
      final updated = resolveMorphTargetShape(
        shouldMorph: shouldMorph,
        nixTheme: nixTheme,
        borderSide: borderSide,
        primaryColor: primaryColor,
        size: size,
        pressedRadius: pressedRadius,
        pressedShape: pressedShape,
        hoveredRadius: hoveredRadius,
        hoveredShape: hoveredShape,
        restingShapeBuilder: restingShapeBuilder,
      );
      _targetShape = updated;
      if (!shapeController.isAnimating) {
        _startShape = updated;
      }
    }
  }

  /// Updates press/hover/focus flags and animates cleanly via `motor` physics.
  void updateShapeMorphState({
    bool? pressed,
    bool? hovered,
    bool? focused,
    required bool shouldMorph,
    required NixThemeData? nixTheme,
    required BorderSide borderSide,
    required Color primaryColor,
    NixSize size = NixSize.medium,
    double? pressedRadius,
    ShapeBorder? pressedShape,
    double? hoveredRadius,
    ShapeBorder? hoveredShape,
    Duration? morphDuration,
    ShapeBorder Function(BorderSide side)? restingShapeBuilder,
  }) {
    final wasPressed = _isPressed;
    final wasHovered = _isHovered;
    final wasFocused = _isFocused;

    if (pressed != null) _isPressed = pressed;
    if (hovered != null) _isHovered = hovered;
    if (focused != null) _isFocused = focused;

    if (wasPressed == _isPressed &&
        wasHovered == _isHovered &&
        wasFocused == _isFocused) {
      return;
    }

    final newTarget = resolveMorphTargetShape(
      shouldMorph: shouldMorph,
      nixTheme: nixTheme,
      borderSide: borderSide,
      primaryColor: primaryColor,
      size: size,
      pressedRadius: pressedRadius,
      pressedShape: pressedShape,
      hoveredRadius: hoveredRadius,
      hoveredShape: hoveredShape,
      restingShapeBuilder: restingShapeBuilder,
    );

    _startShape = getCurrentMorphShape(
      borderSide,
      restingShapeBuilder: restingShapeBuilder,
    );
    _targetShape = newTarget;
    _activeBorderSide = borderSide;

    final Motion targetMotion;
    if (_isPressed) {
      if (morphDuration != null) {
        targetMotion = CurvedMotion(morphDuration, NixMotion.standardCurve);
      } else {
        targetMotion = nixTheme?.shapeMorphMotion ?? NixMotion.shapeMorph;
      }
    } else {
      targetMotion = nixTheme?.shapeReleaseMotion ?? NixMotion.shapeRelease;
    }

    shapeController.motion = targetMotion;
    shapeController.forward(from: 0.0);
  }

  /// Returns the current interpolated [ShapeBorder].
  ShapeBorder getCurrentMorphShape(
    BorderSide borderSide, {
    ShapeBorder Function(BorderSide side)? restingShapeBuilder,
  }) {
    final resting = _defaultResting(borderSide, restingShapeBuilder);
    final from = _startShape ?? resting;
    final to = _targetShape ?? resting;

    final t = shapeController.value.clamp(0.0, 1.0);
    if (t == 0.0) return from;
    if (t == 1.0) return to;
    return ShapeBorder.lerp(from, to, t) ?? to;
  }

  /// Wraps [child] in a translucent pointer [Listener] that drives press state
  /// only for primary mouse clicks or non-mouse pointers when [shouldMorph] is true.
  Widget wrapShapeMorphListener({
    required bool shouldMorph,
    required ValueChanged<bool> onPressedChanged,
    required Widget child,
  }) {
    if (!shouldMorph) return child;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        if (event.kind != PointerDeviceKind.mouse ||
            (event.buttons & kPrimaryButton) != 0) {
          onPressedChanged(true);
        }
      },
      onPointerUp: (_) => onPressedChanged(false),
      onPointerCancel: (_) => onPressedChanged(false),
      child: child,
    );
  }
}
