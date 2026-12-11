import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

import '../../theme/nix_motion.dart';

/// A `motor`-powered animated container replacing Flutter's curve-based
/// `AnimatedContainer` across the Nix Design System.
class NixMotionContainer extends StatefulWidget {
  const NixMotionContainer({
    super.key,
    this.alignment,
    this.padding,
    this.color,
    this.decoration,
    this.foregroundDecoration,
    this.width,
    this.height,
    this.constraints,
    this.margin,
    this.transform,
    this.transformAlignment,
    this.clipBehavior = Clip.none,
    this.motion = NixMotion.smooth,
    this.child,
  }) : assert(
         color == null || decoration == null,
         'Cannot provide both a color and a decoration.\n'
         'To provide both, use "decoration: BoxDecoration(color: color)".',
       );

  final AlignmentGeometry? alignment;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Decoration? decoration;
  final Decoration? foregroundDecoration;
  final double? width;
  final double? height;
  final BoxConstraints? constraints;
  final EdgeInsetsGeometry? margin;
  final Matrix4? transform;
  final AlignmentGeometry? transformAlignment;
  final Clip clipBehavior;
  final Motion motion;
  final Widget? child;

  @override
  State<NixMotionContainer> createState() => _NixMotionContainerState();
}

class _NixMotionContainerState extends State<NixMotionContainer>
    with SingleTickerProviderStateMixin {
  late final BoundedSingleMotionController _controller;

  Decoration? _fromDecoration;
  Decoration? _toDecoration;
  Decoration? _fromForegroundDecoration;
  Decoration? _toForegroundDecoration;
  EdgeInsetsGeometry? _fromPadding;
  EdgeInsetsGeometry? _toPadding;
  EdgeInsetsGeometry? _fromMargin;
  EdgeInsetsGeometry? _toMargin;
  AlignmentGeometry? _fromAlignment;
  AlignmentGeometry? _toAlignment;
  BoxConstraints? _fromConstraints;
  BoxConstraints? _toConstraints;
  Matrix4? _fromTransform;
  Matrix4? _toTransform;
  AlignmentGeometry? _fromTransformAlignment;
  AlignmentGeometry? _toTransformAlignment;
  double? _fromWidth;
  double? _toWidth;
  double? _fromHeight;
  double? _toHeight;

  Decoration? _resolveDecoration(NixMotionContainer w) {
    if (w.color != null) return BoxDecoration(color: w.color);
    return w.decoration;
  }

  @override
  void initState() {
    super.initState();
    _controller = BoundedSingleMotionController(
      vsync: this,
      motion: widget.motion,
      initialValue: 1.0,
      lowerBound: 0.0,
      upperBound: 1.0,
      velocityTracking: const VelocityTracking.off(),
    );
    _captureEndValues(widget);
    _syncFromToEnd();
  }

  void _captureEndValues(NixMotionContainer w) {
    _toDecoration = _resolveDecoration(w);
    _toForegroundDecoration = w.foregroundDecoration;
    _toPadding = w.padding;
    _toMargin = w.margin;
    _toAlignment = w.alignment;
    _toConstraints = w.constraints;
    _toTransform = w.transform;
    _toTransformAlignment = w.transformAlignment;
    _toWidth = w.width;
    _toHeight = w.height;
  }

  void _syncFromToEnd() {
    _fromDecoration = _toDecoration;
    _fromForegroundDecoration = _toForegroundDecoration;
    _fromPadding = _toPadding;
    _fromMargin = _toMargin;
    _fromAlignment = _toAlignment;
    _fromConstraints = _toConstraints;
    _fromTransform = _toTransform;
    _fromTransformAlignment = _toTransformAlignment;
    _fromWidth = _toWidth;
    _fromHeight = _toHeight;
  }

  void _snapshotCurrentAt(double t) {
    _fromDecoration = Decoration.lerp(_fromDecoration, _toDecoration, t);
    _fromForegroundDecoration = Decoration.lerp(
      _fromForegroundDecoration,
      _toForegroundDecoration,
      t,
    );
    _fromPadding = EdgeInsetsGeometry.lerp(_fromPadding, _toPadding, t);
    _fromMargin = EdgeInsetsGeometry.lerp(_fromMargin, _toMargin, t);
    _fromAlignment = AlignmentGeometry.lerp(_fromAlignment, _toAlignment, t);
    _fromConstraints = BoxConstraints.lerp(_fromConstraints, _toConstraints, t);
    _fromTransform = (_fromTransform == null && _toTransform == null)
        ? null
        : Matrix4Tween(
            begin: _fromTransform ?? Matrix4.identity(),
            end: _toTransform ?? Matrix4.identity(),
          ).lerp(t);
    _fromTransformAlignment = AlignmentGeometry.lerp(
      _fromTransformAlignment,
      _toTransformAlignment,
      t,
    );
    _fromWidth = _lerpNullableDouble(_fromWidth, _toWidth, t);
    _fromHeight = _lerpNullableDouble(_fromHeight, _toHeight, t);
  }

  static double? _lerpNullableDouble(double? a, double? b, double t) {
    if (a == null && b == null) return null;
    if (a == null || b == null) return t < 0.5 ? a : b;
    return ui.lerpDouble(a, b, t);
  }

  @override
  void didUpdateWidget(covariant NixMotionContainer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.motion != oldWidget.motion) {
      _controller.motion = widget.motion;
    }

    final nextDecoration = _resolveDecoration(widget);
    final bool changed =
        nextDecoration != _toDecoration ||
        widget.foregroundDecoration != _toForegroundDecoration ||
        widget.padding != _toPadding ||
        widget.margin != _toMargin ||
        widget.alignment != _toAlignment ||
        widget.constraints != _toConstraints ||
        widget.transform != _toTransform ||
        widget.transformAlignment != _toTransformAlignment ||
        widget.width != _toWidth ||
        widget.height != _toHeight;

    if (!changed) return;

    final t = _controller.value.clamp(0.0, 1.0);
    _snapshotCurrentAt(t);
    _captureEndValues(widget);

    final bool isInstant =
        widget.motion == const Motion.instant() ||
        widget.motion.duration == Duration.zero;
    if (isInstant) {
      _syncFromToEnd();
      _controller.value = 1.0;
    } else {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final double t = _controller.value.clamp(0.0, 1.0);
        if (!_controller.isAnimating && t >= 1.0) {
          return Container(
            alignment: _toAlignment,
            padding: _toPadding,
            decoration: _toDecoration,
            foregroundDecoration: _toForegroundDecoration,
            width: _toWidth,
            height: _toHeight,
            constraints: _toConstraints,
            margin: _toMargin,
            transform: _toTransform,
            transformAlignment: _toTransformAlignment,
            clipBehavior: widget.clipBehavior,
            child: child,
          );
        }

        final Matrix4? currentTransform =
            (_fromTransform == null && _toTransform == null)
            ? null
            : Matrix4Tween(
                begin: _fromTransform ?? Matrix4.identity(),
                end: _toTransform ?? Matrix4.identity(),
              ).lerp(t);

        return Container(
          alignment: AlignmentGeometry.lerp(_fromAlignment, _toAlignment, t),
          padding: EdgeInsetsGeometry.lerp(_fromPadding, _toPadding, t),
          decoration: Decoration.lerp(_fromDecoration, _toDecoration, t),
          foregroundDecoration: Decoration.lerp(
            _fromForegroundDecoration,
            _toForegroundDecoration,
            t,
          ),
          width: _lerpNullableDouble(_fromWidth, _toWidth, t),
          height: _lerpNullableDouble(_fromHeight, _toHeight, t),
          constraints: BoxConstraints.lerp(_fromConstraints, _toConstraints, t),
          margin: EdgeInsetsGeometry.lerp(_fromMargin, _toMargin, t),
          transform: currentTransform,
          transformAlignment: AlignmentGeometry.lerp(
            _fromTransformAlignment,
            _toTransformAlignment,
            t,
          ),
          clipBehavior: widget.clipBehavior,
          child: child,
        );
      },
    );
  }
}

/// A `motor`-powered scale transition replacing Flutter's `AnimatedScale`.
class NixMotionScale extends StatelessWidget {
  const NixMotionScale({
    super.key,
    required this.scale,
    this.motion = NixMotion.snappy,
    this.alignment = Alignment.center,
    this.filterQuality,
    this.child,
  });

  final double scale;
  final Motion motion;
  final Alignment alignment;
  final FilterQuality? filterQuality;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SingleMotionBuilder(
      value: scale,
      motion: motion,
      velocityTracking: const VelocityTracking.off(),
      child: child,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          alignment: alignment,
          filterQuality: filterQuality,
          child: child,
        );
      },
    );
  }
}

/// A `motor`-powered rotation transition replacing Flutter's `AnimatedRotation`.
class NixMotionRotation extends StatelessWidget {
  const NixMotionRotation({
    super.key,
    required this.turns,
    this.motion = NixMotion.snappy,
    this.alignment = Alignment.center,
    this.filterQuality,
    this.child,
  });

  final double turns;
  final Motion motion;
  final Alignment alignment;
  final FilterQuality? filterQuality;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SingleMotionBuilder(
      value: turns,
      motion: motion,
      velocityTracking: const VelocityTracking.off(),
      child: child,
      builder: (context, value, child) {
        return Transform.rotate(
          angle: value * math.pi * 2.0,
          alignment: alignment,
          filterQuality: filterQuality,
          child: child,
        );
      },
    );
  }
}

/// A `motor`-powered fractional slide transition replacing Flutter's `AnimatedSlide`.
class NixMotionSlide extends StatelessWidget {
  const NixMotionSlide({
    super.key,
    required this.offset,
    this.motion = NixMotion.smooth,
    this.child,
  });

  final Offset offset;
  final Motion motion;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return MotionBuilder<Offset>(
      value: offset,
      converter: MotionConverter.offset,
      motion: motion,
      velocityTracking: const VelocityTracking.off(),
      child: child,
      builder: (context, value, child) {
        return FractionalTranslation(translation: value, child: child);
      },
    );
  }
}

/// A `motor`-powered animated text style transition replacing Flutter's
/// `AnimatedDefaultTextStyle`.
class NixMotionDefaultTextStyle extends StatefulWidget {
  const NixMotionDefaultTextStyle({
    super.key,
    required this.style,
    this.motion = NixMotion.effects,
    this.textAlign,
    this.softWrap = true,
    this.overflow = TextOverflow.clip,
    this.maxLines,
    this.textWidthBasis = TextWidthBasis.parent,
    this.textHeightBehavior,
    required this.child,
  });

  final TextStyle style;
  final Motion motion;
  final TextAlign? textAlign;
  final bool softWrap;
  final TextOverflow overflow;
  final int? maxLines;
  final TextWidthBasis textWidthBasis;
  final ui.TextHeightBehavior? textHeightBehavior;
  final Widget child;

  @override
  State<NixMotionDefaultTextStyle> createState() =>
      _NixMotionDefaultTextStyleState();
}

class _NixMotionDefaultTextStyleState extends State<NixMotionDefaultTextStyle>
    with SingleTickerProviderStateMixin {
  late final BoundedSingleMotionController _controller;
  late TextStyle _fromStyle;
  late TextStyle _toStyle;

  @override
  void initState() {
    super.initState();
    _fromStyle = widget.style;
    _toStyle = widget.style;
    _controller = BoundedSingleMotionController(
      vsync: this,
      motion: widget.motion,
      initialValue: 1.0,
      lowerBound: 0.0,
      upperBound: 1.0,
      velocityTracking: const VelocityTracking.off(),
    );
  }

  @override
  void didUpdateWidget(covariant NixMotionDefaultTextStyle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.motion != oldWidget.motion) {
      _controller.motion = widget.motion;
    }
    if (widget.style != _toStyle) {
      final t = _controller.value.clamp(0.0, 1.0);
      _fromStyle = TextStyle.lerp(_fromStyle, _toStyle, t) ?? _toStyle;
      _toStyle = widget.style;
      if (widget.motion == const Motion.instant() ||
          widget.motion.duration == Duration.zero) {
        _fromStyle = _toStyle;
        _controller.value = 1.0;
      } else {
        _controller.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final double t = _controller.value.clamp(0.0, 1.0);
        final TextStyle effectiveStyle = (!_controller.isAnimating && t >= 1.0)
            ? _toStyle
            : (TextStyle.lerp(_fromStyle, _toStyle, t) ?? _toStyle);
        return DefaultTextStyle(
          style: effectiveStyle,
          textAlign: widget.textAlign,
          softWrap: widget.softWrap,
          overflow: widget.overflow,
          maxLines: widget.maxLines,
          textWidthBasis: widget.textWidthBasis,
          textHeightBehavior: widget.textHeightBehavior,
          child: child!,
        );
      },
    );
  }
}

/// A `motor`-powered size/reveal transition replacing `AnimatedSize` for
/// collapsing or expanding a leading/trailing slot along [axis].
class NixMotionSize extends StatefulWidget {
  const NixMotionSize({
    super.key,
    required this.expanded,
    required this.child,
    this.axis = Axis.horizontal,
    this.alignment = AlignmentDirectional.centerStart,
    this.motion = NixMotion.smooth,
  });

  final bool expanded;
  final Widget child;
  final Axis axis;
  final AlignmentGeometry alignment;
  final Motion motion;

  @override
  State<NixMotionSize> createState() => _NixMotionSizeState();
}

class _NixMotionSizeState extends State<NixMotionSize>
    with SingleTickerProviderStateMixin {
  late final BoundedSingleMotionController _controller;

  @override
  void initState() {
    super.initState();
    _controller = BoundedSingleMotionController(
      vsync: this,
      motion: widget.motion,
      initialValue: widget.expanded ? 1.0 : 0.0,
      lowerBound: 0.0,
      upperBound: 1.0,
      velocityTracking: const VelocityTracking.off(),
    );
  }

  @override
  void didUpdateWidget(covariant NixMotionSize oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.motion != oldWidget.motion) {
      _controller.motion = widget.motion;
    }
    if (widget.expanded != oldWidget.expanded) {
      if (widget.expanded) {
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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final double rawFactor = _controller.value;
        final double clampedFactor = rawFactor.clamp(0.0, 1.0);
        final double sizeFactor = math.max(0.0, rawFactor);
        if (!widget.expanded && sizeFactor <= 0.001 && !_controller.isAnimating) {
          return const SizedBox.shrink();
        }
        return ClipRect(
          child: Align(
            alignment: widget.alignment,
            widthFactor: widget.axis == Axis.horizontal ? sizeFactor : null,
            heightFactor: widget.axis == Axis.vertical ? sizeFactor : null,
            child: Opacity(opacity: clampedFactor, child: child),
          ),
        );
      },
    );
  }
}

/// A `motor`-powered keyed child switcher replacing Flutter's `AnimatedSwitcher`
/// with spring-driven appear/disappear transitions.
class NixMotionSwitcher extends StatefulWidget {
  const NixMotionSwitcher({
    super.key,
    required this.child,
    this.motion = NixMotion.listAppear,
  });

  final Widget child;
  final Motion motion;

  @override
  State<NixMotionSwitcher> createState() => _NixMotionSwitcherState();
}

class _NixMotionSwitcherState extends State<NixMotionSwitcher>
    with TickerProviderStateMixin {
  BoundedSingleMotionController? _inController;
  BoundedSingleMotionController? _outController;
  late Widget _currentChild;
  Widget? _outgoingChild;

  @override
  void initState() {
    super.initState();
    _currentChild = widget.child;
  }

  @override
  void didUpdateWidget(covariant NixMotionSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!Widget.canUpdate(_currentChild, widget.child)) {
      _outgoingChild = _currentChild;
      _currentChild = widget.child;

      _inController?.dispose();
      _outController?.dispose();

      final outMotion = widget.motion.scaleTo(
        const Duration(milliseconds: 200),
      );
      _outController = BoundedSingleMotionController(
        vsync: this,
        motion: outMotion,
        initialValue: 1.0,
        lowerBound: 0.0,
        upperBound: 1.0,
        velocityTracking: const VelocityTracking.off(),
      );
      _outController!.reverse().whenCompleteOrCancel(() {
        if (mounted && _outController?.value == 0.0) {
          setState(() => _outgoingChild = null);
        }
      });

      _inController = BoundedSingleMotionController(
        vsync: this,
        motion: widget.motion,
        initialValue: 0.0,
        lowerBound: 0.0,
        upperBound: 1.0,
        velocityTracking: const VelocityTracking.off(),
      )..forward();
    } else {
      _currentChild = widget.child;
      if (_inController != null && widget.motion != oldWidget.motion) {
        _inController!.motion = widget.motion;
      }
    }
  }

  @override
  void dispose() {
    _inController?.dispose();
    _outController?.dispose();
    super.dispose();
  }

  Widget _buildTransition(
    Widget child,
    BoundedSingleMotionController? controller,
  ) {
    if (controller == null) return child;
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, childWidget) {
        final double v = controller.value.clamp(0.0, 1.0);
        if (!controller.isAnimating && v >= 0.999) {
          return childWidget!;
        }
        final opacity = (v * 1.35).clamp(0.0, 1.0);
        final scale = 0.965 + (0.035 * v);
        final dy = (1.0 - v) * 8.0;
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0.0, dy),
            child: Transform.scale(scale: scale, child: childWidget),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final incoming = _buildTransition(_currentChild, _inController);
    final outgoing = _outgoingChild;
    if (outgoing == null) return incoming;
    return Stack(
      alignment: Alignment.topCenter,
      children: [_buildTransition(outgoing, _outController), incoming],
    );
  }
}

