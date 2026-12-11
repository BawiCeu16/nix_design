import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/nix_motion.dart';
import '../../theme/nix_theme_data.dart';
import '../buttons/nix_button.dart';
import '../common/nix_motion_widgets.dart';
import '../common/nix_shape_morph.dart';
import 'nix_swipe_action.dart';

/// A full-height action button with a `2 : 3` width-to-height ratio
/// (`width = height * (2 / 3)` by default) designed for [NixListItem] swipe
/// action reveals and standalone use.
///
/// Supports all [NixButtonVariant] styles (`filled`, `tonal`, `outlined`, `text`,
/// `ghost`), arbitrary custom [child] widgets, optional [icon], [label], and
/// [tooltip], plus Material 3 Expressive corner shape morphing on hover, focus,
/// and press/hold.
class NixSwipeActionButton extends StatefulWidget {
  /// Creates a swipe action button.
  const NixSwipeActionButton({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.child,
    this.icon,
    this.label,
    this.tooltip,
    this.variant = NixButtonVariant.filled,
    this.shape = NixSwipeButtonShape.pill,
    this.labelPosition = NixSwipeLabelPosition.inside,
    this.height,
    this.size = 56.0,
    this.width,
    this.contentWidth,
    this.contentScale = 1.0,
    this.contentOpacity = 1.0,
    this.widthRatio = 2.0 / 3.0,
    this.iconSize,
    this.backgroundColor,
    this.foregroundColor,
    this.accentColor,
    this.labelColor,
    this.borderColor,
    this.elevation = 0.0,
    this.isDestructive = false,
    this.hapticFeedback = true,
    this.enableShapeMorph = true,
    this.shapeMorphDuration,
    this.pressedRadius,
    this.hoveredRadius,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : assert(
         child != null || icon != null || label != null,
         'NixSwipeActionButton requires child, icon, or label',
       );

  /// Creates a solid filled swipe action button.
  const NixSwipeActionButton.filled({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.child,
    this.icon,
    this.label,
    this.tooltip,
    this.shape = NixSwipeButtonShape.pill,
    this.labelPosition = NixSwipeLabelPosition.inside,
    this.height,
    this.size = 56.0,
    this.width,
    this.contentWidth,
    this.contentScale = 1.0,
    this.contentOpacity = 1.0,
    this.widthRatio = 2.0 / 3.0,
    this.iconSize,
    this.backgroundColor,
    this.foregroundColor,
    this.accentColor,
    this.labelColor,
    this.borderColor,
    this.elevation = 0.0,
    this.isDestructive = false,
    this.hapticFeedback = true,
    this.enableShapeMorph = true,
    this.shapeMorphDuration,
    this.pressedRadius,
    this.hoveredRadius,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : variant = NixButtonVariant.filled,
       assert(
         child != null || icon != null || label != null,
         'NixSwipeActionButton requires child, icon, or label',
       );

  /// Creates a soft tonal swipe action button.
  const NixSwipeActionButton.tonal({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.child,
    this.icon,
    this.label,
    this.tooltip,
    this.shape = NixSwipeButtonShape.pill,
    this.labelPosition = NixSwipeLabelPosition.inside,
    this.height,
    this.size = 56.0,
    this.width,
    this.contentWidth,
    this.contentScale = 1.0,
    this.contentOpacity = 1.0,
    this.widthRatio = 2.0 / 3.0,
    this.iconSize,
    this.backgroundColor,
    this.foregroundColor,
    this.accentColor,
    this.labelColor,
    this.borderColor,
    this.elevation = 0.0,
    this.isDestructive = false,
    this.hapticFeedback = true,
    this.enableShapeMorph = true,
    this.shapeMorphDuration,
    this.pressedRadius,
    this.hoveredRadius,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : variant = NixButtonVariant.tonal,
       assert(
         child != null || icon != null || label != null,
         'NixSwipeActionButton requires child, icon, or label',
       );

  /// Creates an outlined swipe action button.
  const NixSwipeActionButton.outlined({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.child,
    this.icon,
    this.label,
    this.tooltip,
    this.shape = NixSwipeButtonShape.pill,
    this.labelPosition = NixSwipeLabelPosition.inside,
    this.height,
    this.size = 56.0,
    this.width,
    this.contentWidth,
    this.contentScale = 1.0,
    this.contentOpacity = 1.0,
    this.widthRatio = 2.0 / 3.0,
    this.iconSize,
    this.backgroundColor,
    this.foregroundColor,
    this.accentColor,
    this.labelColor,
    this.borderColor,
    this.elevation = 0.0,
    this.isDestructive = false,
    this.hapticFeedback = true,
    this.enableShapeMorph = true,
    this.shapeMorphDuration,
    this.pressedRadius,
    this.hoveredRadius,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : variant = NixButtonVariant.outlined,
       assert(
         child != null || icon != null || label != null,
         'NixSwipeActionButton requires child, icon, or label',
       );

  /// Creates a borderless text-styled swipe action button.
  const NixSwipeActionButton.text({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.child,
    this.icon,
    this.label,
    this.tooltip,
    this.shape = NixSwipeButtonShape.pill,
    this.labelPosition = NixSwipeLabelPosition.inside,
    this.height,
    this.size = 56.0,
    this.width,
    this.contentWidth,
    this.contentScale = 1.0,
    this.contentOpacity = 1.0,
    this.widthRatio = 2.0 / 3.0,
    this.iconSize,
    this.backgroundColor,
    this.foregroundColor,
    this.accentColor,
    this.labelColor,
    this.borderColor,
    this.elevation = 0.0,
    this.isDestructive = false,
    this.hapticFeedback = true,
    this.enableShapeMorph = true,
    this.shapeMorphDuration,
    this.pressedRadius,
    this.hoveredRadius,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : variant = NixButtonVariant.text,
       assert(
         child != null || icon != null || label != null,
         'NixSwipeActionButton requires child, icon, or label',
       );

  /// Creates a minimal ghost swipe action button.
  const NixSwipeActionButton.ghost({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.child,
    this.icon,
    this.label,
    this.tooltip,
    this.shape = NixSwipeButtonShape.pill,
    this.labelPosition = NixSwipeLabelPosition.inside,
    this.height,
    this.size = 56.0,
    this.width,
    this.contentWidth,
    this.contentScale = 1.0,
    this.contentOpacity = 1.0,
    this.widthRatio = 2.0 / 3.0,
    this.iconSize,
    this.backgroundColor,
    this.foregroundColor,
    this.accentColor,
    this.labelColor,
    this.borderColor,
    this.elevation = 0.0,
    this.isDestructive = false,
    this.hapticFeedback = true,
    this.enableShapeMorph = true,
    this.shapeMorphDuration,
    this.pressedRadius,
    this.hoveredRadius,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : variant = NixButtonVariant.ghost,
       assert(
         child != null || icon != null || label != null,
         'NixSwipeActionButton requires child, icon, or label',
       );

  /// Builds a [NixSwipeActionButton] configured from a [NixSwipeAction].
  factory NixSwipeActionButton.fromAction({
    Key? key,
    required NixSwipeAction action,
    required VoidCallback? onPressed,
    double height = 56.0,
    double? width,
    double? contentWidth,
    double contentScale = 1.0,
    double contentOpacity = 1.0,
    double widthRatio = 2.0 / 3.0,
    double? iconSize,
    Color? defaultBackgroundColor,
    Color? defaultForegroundColor,
    Color? labelColor,
    NixSwipeButtonShape? shape,
    NixButtonVariant? variant,
    NixSwipeLabelPosition? labelPosition,
  }) {
    final effectiveLabel = action.showLabel ? action.label : null;
    final effectiveLabelPosition = effectiveLabel == null
        ? NixSwipeLabelPosition.hidden
        : (labelPosition ?? action.labelPosition);

    return NixSwipeActionButton(
      key: key,
      onPressed: onPressed,
      icon: action.icon,
      label: effectiveLabel,
      tooltip: action.tooltip,
      variant: variant ?? action.buttonVariant,
      shape: shape ?? action.buttonShape,
      labelPosition: effectiveLabelPosition,
      height: height,
      size: height,
      width: width ?? action.width,
      contentWidth: contentWidth,
      contentScale: contentScale,
      contentOpacity: contentOpacity,
      widthRatio: action.widthRatio ?? widthRatio,
      iconSize: iconSize,
      backgroundColor: action.backgroundColor ?? defaultBackgroundColor,
      foregroundColor: action.foregroundColor ?? defaultForegroundColor,
      accentColor: action.accentColor,
      labelColor: labelColor ?? action.labelColor,
      borderColor: action.borderColor,
      isDestructive: action.actionType == NixSwipeActionType.dismiss,
      hapticFeedback: action.hapticFeedback,
      enableShapeMorph: action.enableShapeMorph,
      child: action.child,
    );
  }

  /// Callback when tapped. If null, the button is rendered disabled.
  final VoidCallback? onPressed;

  /// Optional callback when long-pressed.
  final VoidCallback? onLongPress;

  /// Optional arbitrary widget rendered inside the button surface.
  final Widget? child;

  /// Primary icon rendered inside the button.
  final Widget? icon;

  /// Optional label rendered inside or below the button according to [labelPosition].
  final Widget? label;

  /// Optional tooltip displayed on hover or long-press.
  final String? tooltip;

  /// Visual variant (`filled`, `tonal`, `outlined`, `text`, `ghost`).
  final NixButtonVariant variant;

  /// Resting shape of the button (`pill`, `circle`, `squircle`).
  final NixSwipeButtonShape shape;

  /// Where [label] is rendered relative to the button (`inside`, `below`, `hidden`).
  final NixSwipeLabelPosition labelPosition;

  /// Explicit height of the button. Falls back to [size].
  final double? height;

  /// Default height when [height] is null. Defaults to `56.0`.
  final double size;

  /// Explicit width of the button. When null, defaults to
  /// `effectiveHeight * widthRatio` (`2 / 3` of height by default).
  final double? width;

  /// Reference layout width used to keep inner icon/label uncrushed inside an
  /// [OverflowBox] while [width] smoothly expands/collapses beside a swipeable card.
  final double? contentWidth;

  /// Scale factor applied to the inner icon/content (used to smoothly grow/shrink
  /// icons like Gmail style as the button pill expands/collapses). Defaults to `1.0`.
  final double contentScale;

  /// Opacity factor applied to the inner icon/content during reveal/collapse.
  /// Defaults to `1.0`.
  final double contentOpacity;

  /// Width-to-height ratio used when [width] is null. Defaults to `2 / 3`.
  final double widthRatio;

  /// Optional explicit icon size. Scales cleanly from button dimensions when omitted.
  final double? iconSize;

  /// Background color override.
  final Color? backgroundColor;

  /// Foreground color override for [icon], [child], and inside-[label].
  final Color? foregroundColor;

  /// Semantic accent color used to derive light/dark contrast-safe colors for
  /// `tonal`, `outlined`, and `text` variants when [foregroundColor] is null.
  final Color? accentColor;

  /// Text color override for [label] when rendered below the button.
  final Color? labelColor;

  /// Border color override when [variant] is [NixButtonVariant.outlined].
  final Color? borderColor;

  /// Elevation of the button surface. Defaults to `0.0`.
  final double elevation;

  /// Whether this action represents a destructive dismiss operation.
  final bool isDestructive;

  /// Whether to trigger subtle haptic feedback on tap.
  final bool hapticFeedback;

  /// Whether to morph corners on hover/focus/press using Material 3 Expressive timing.
  final bool enableShapeMorph;

  /// Optional shape morph animation duration. Defaults to 90ms.
  final Duration? shapeMorphDuration;

  /// Custom corner radius when pressed/held.
  final double? pressedRadius;

  /// Custom corner radius when hovered/focused.
  final double? hoveredRadius;

  /// Focus node for keyboard navigation.
  final FocusNode? focusNode;

  /// Whether to autofocus this button.
  final bool autofocus;

  /// Accessibility label override.
  final String? semanticLabel;

  /// Effective vertical height of the button.
  double get effectiveHeight => height ?? size;

  /// Effective horizontal width of the button (defaults to `2 / 3` of height).
  double get effectiveWidth => width ?? (effectiveHeight * widthRatio);

  /// Whether the button is interactive.
  bool get enabled => onPressed != null;

  @override
  State<NixSwipeActionButton> createState() => _NixSwipeActionButtonState();
}

class _NixSwipeActionButtonState extends State<NixSwipeActionButton>
    with SingleTickerProviderStateMixin, NixShapeMorphMixin {
  @override
  void initState() {
    super.initState();
    initShapeMorph(initialDuration: widget.shapeMorphDuration);
  }

  @override
  void didUpdateWidget(covariant NixSwipeActionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shape != oldWidget.shape ||
        widget.variant != oldWidget.variant ||
        widget.height != oldWidget.height ||
        widget.size != oldWidget.size ||
        widget.width != oldWidget.width ||
        widget.widthRatio != oldWidget.widthRatio ||
        widget.borderColor != oldWidget.borderColor ||
        widget.pressedRadius != oldWidget.pressedRadius ||
        widget.hoveredRadius != oldWidget.hoveredRadius) {
      invalidateShapeMorphTargets();
    }
  }

  @override
  void dispose() {
    disposeShapeMorph();
    super.dispose();
  }

  double get _minDimension =>
      math.min(widget.effectiveWidth, widget.effectiveHeight);

  double _defaultSquircleRadius() =>
      (_minDimension * 0.30).clamp(math.min(10.0, _minDimension * 0.5), 20.0);

  double _defaultHoveredRadius() {
    if (widget.shape == NixSwipeButtonShape.squircle) {
      return (_minDimension * 0.24)
          .clamp(math.min(7.0, _minDimension * 0.5), 14.0);
    }
    return (_minDimension * 0.26)
        .clamp(math.min(8.0, _minDimension * 0.5), 16.0);
  }

  double _defaultPressedRadius() =>
      (_minDimension * 0.16).clamp(math.min(6.0, _minDimension * 0.5), 11.0);

  ShapeBorder _restingShape(BorderSide borderSide) {
    return switch (widget.shape) {
      NixSwipeButtonShape.circle || NixSwipeButtonShape.pill => StadiumBorder(
        side: borderSide,
      ),
      NixSwipeButtonShape.squircle => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_defaultSquircleRadius()),
        side: borderSide,
      ),
    };
  }

  void _handleTap() {
    if (!widget.enabled) return;
    if (widget.hapticFeedback) {
      HapticFeedback.lightImpact();
    }
    widget.onPressed?.call();
  }

  Color _adaptAccentForBrightness(Color accent, bool isDark) {
    final opaque = accent.withValues(alpha: 1.0);
    if (isDark) {
      return opaque.computeLuminance() < 0.35
          ? (Color.lerp(opaque, Colors.white, 0.50) ?? opaque)
          : opaque;
    }
    return opaque.computeLuminance() > 0.65
        ? (Color.lerp(opaque, Colors.black, 0.25) ?? opaque)
        : opaque;
  }

  ({Color bg, Color fg, Color? border}) _resolveColors(
    ThemeData theme,
    NixThemeData? nix,
    ColorScheme colors,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    final primaryAccent = widget.isDestructive
        ? (nix?.error ?? colors.error)
        : (widget.accentColor ?? (nix?.primary ?? colors.primary));
    final onPrimaryAccent = widget.isDestructive
        ? (nix?.onError ?? colors.onError)
        : (nix?.onPrimary ?? colors.onPrimary);

    switch (widget.variant) {
      case NixButtonVariant.filled:
        return (
          bg: widget.backgroundColor ?? primaryAccent,
          fg: widget.foregroundColor ?? onPrimaryAccent,
          border: widget.borderColor,
        );
      case NixButtonVariant.tonal:
        final bg =
            widget.backgroundColor ??
            (widget.isDestructive
                ? colors.errorContainer
                : (widget.accentColor != null
                      ? widget.accentColor!.withValues(alpha: 0.18)
                      : colors.secondaryContainer));
        final Color fg;
        if (widget.foregroundColor != null) {
          fg = widget.foregroundColor!;
        } else if (widget.accentColor != null) {
          fg = _adaptAccentForBrightness(widget.accentColor!, isDark);
        } else if (widget.backgroundColor != null) {
          fg = _adaptAccentForBrightness(widget.backgroundColor!, isDark);
        } else {
          fg = widget.isDestructive
              ? colors.onErrorContainer
              : colors.onSecondaryContainer;
        }
        return (bg: bg, fg: fg, border: widget.borderColor);
      case NixButtonVariant.outlined:
        final adaptedFg = widget.accentColor != null
            ? _adaptAccentForBrightness(widget.accentColor!, isDark)
            : primaryAccent;
        return (
          bg: widget.backgroundColor ?? Colors.transparent,
          fg: widget.foregroundColor ?? adaptedFg,
          border:
              widget.borderColor ??
              (widget.accentColor != null
                  ? adaptedFg.withValues(alpha: 0.72)
                  : (nix?.outline ?? colors.outline)),
        );
      case NixButtonVariant.text:
        final adaptedFg = widget.accentColor != null
            ? _adaptAccentForBrightness(widget.accentColor!, isDark)
            : primaryAccent;
        return (
          bg: widget.backgroundColor ?? Colors.transparent,
          fg: widget.foregroundColor ?? adaptedFg,
          border: widget.borderColor,
        );
      case NixButtonVariant.ghost:
        return (
          bg: widget.backgroundColor ?? Colors.transparent,
          fg: widget.foregroundColor ?? (nix?.onSurface ?? colors.onSurface),
          border: widget.borderColor,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nixTheme = NixThemeData.maybeOverrideOf(context);
    final colors = theme.colorScheme;

    final resolved = _resolveColors(theme, nixTheme, colors);
    final disabledFg = colors.onSurface.withValues(alpha: 0.38);
    final disabledBg = colors.onSurface.withValues(alpha: 0.12);

    final finalBg = widget.enabled
        ? resolved.bg
        : (widget.variant == NixButtonVariant.filled ||
                  widget.variant == NixButtonVariant.tonal
              ? disabledBg
              : Colors.transparent);
    final finalFg = widget.enabled ? resolved.fg : disabledFg;

    final borderSide = resolved.border != null && widget.enabled
        ? BorderSide(color: resolved.border!, width: 1.2)
        : BorderSide.none;

    final primaryColor = nixTheme?.primary ?? colors.primary;
    final shouldMorph =
        widget.enableShapeMorph &&
        (nixTheme?.enableExpressiveShapeMorph ?? true) &&
        widget.enabled;

    final double? effectivePressedRadius = shouldMorph
        ? (widget.pressedRadius ??
              nixTheme?.buttonPressedRadius ??
              _defaultPressedRadius())
        : null;
    final double? effectiveHoveredRadius = shouldMorph
        ? (widget.hoveredRadius ??
              nixTheme?.buttonHoveredRadius ??
              _defaultHoveredRadius())
        : null;

    syncShapeMorph(
      shouldMorph: shouldMorph,
      nixTheme: nixTheme,
      borderSide: borderSide,
      primaryColor: primaryColor,
      pressedRadius: effectivePressedRadius,
      hoveredRadius: effectiveHoveredRadius,
      restingShapeBuilder: _restingShape,
    );

    void updateMorph({bool? pressed, bool? hovered, bool? focused}) {
      updateShapeMorphState(
        pressed: pressed,
        hovered: hovered,
        focused: focused,
        shouldMorph: shouldMorph,
        nixTheme: nixTheme,
        borderSide: borderSide,
        primaryColor: primaryColor,
        pressedRadius: effectivePressedRadius,
        hoveredRadius: effectiveHoveredRadius,
        morphDuration:
            widget.shapeMorphDuration ?? const Duration(milliseconds: 90),
        restingShapeBuilder: _restingShape,
      );
    }

    final double buttonHeight = widget.effectiveHeight;
    final double buttonWidth = widget.effectiveWidth;
    final showBelowLabel =
        widget.child == null &&
        widget.label != null &&
        widget.labelPosition == NixSwipeLabelPosition.below;
    final showInsideLabel =
        widget.child == null &&
        widget.label != null &&
        widget.labelPosition == NixSwipeLabelPosition.inside;

    final double layoutWidth = math.max(
      buttonWidth,
      widget.contentWidth ?? buttonWidth,
    );
    final double iconRefDim = math.min(layoutWidth, buttonHeight);
    final effectiveIconSize =
        widget.iconSize ?? (iconRefDim * 0.54).clamp(14.0, 22.0);

    final Widget? iconWidget = widget.icon != null
        ? IconTheme(
            data: IconThemeData(color: finalFg, size: effectiveIconSize),
            child: widget.icon!,
          )
        : null;

    Widget innerContent;
    if (widget.child != null) {
      innerContent = IconTheme(
        data: IconThemeData(color: finalFg, size: effectiveIconSize),
        child: DefaultTextStyle(
          style: (theme.textTheme.labelMedium ?? const TextStyle()).copyWith(
            color: finalFg,
            fontWeight: FontWeight.w600,
          ),
          child: Center(child: widget.child!),
        ),
      );
    } else if (showInsideLabel) {
      final insideStyle = (theme.textTheme.labelSmall ?? const TextStyle())
          .copyWith(
            color: finalFg,
            fontWeight: FontWeight.w600,
            fontSize: iconRefDim < 32.0 ? 9.5 : 10.5,
            letterSpacing: 0.1,
            height: 1.1,
          );
      final Widget styledInsideLabel = DefaultTextStyle(
        style: insideStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        child: widget.label!,
      );

      final bool horizontalLayout = layoutWidth > buttonHeight * 0.9;
      innerContent = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3.0, vertical: 4.0),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: horizontalLayout
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (iconWidget != null) ...[
                      iconWidget,
                      const SizedBox(width: 4.0),
                    ],
                    styledInsideLabel,
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (iconWidget != null) ...[
                      iconWidget,
                      const SizedBox(height: 2.0),
                    ],
                    styledInsideLabel,
                  ],
                ),
        ),
      );
    } else if (iconWidget != null) {
      innerContent = Center(child: iconWidget);
    } else {
      innerContent = Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3.0),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: DefaultTextStyle(
              style: TextStyle(
                color: finalFg,
                fontWeight: FontWeight.w600,
                fontSize: 11.0,
              ),
              child: widget.label!,
            ),
          ),
        ),
      );
    }

    Widget centeredInner = Center(child: innerContent);
    if (widget.contentScale != 1.0) {
      centeredInner = Transform.scale(
        scale: widget.contentScale,
        child: centeredInner,
      );
    }
    if (widget.contentOpacity < 1.0) {
      centeredInner = Opacity(
        opacity: widget.contentOpacity.clamp(0.0, 1.0),
        child: centeredInner,
      );
    }

    final Widget sizedChild = SizedBox(
      width: buttonWidth,
      height: buttonHeight,
      child: (widget.contentWidth != null && widget.contentWidth! > buttonWidth)
          ? ClipRect(
              child: OverflowBox(
                minWidth: 0.0,
                maxWidth: widget.contentWidth!,
                maxHeight: buttonHeight,
                child: centeredInner,
              ),
            )
          : centeredInner,
    );

    Widget buttonSurface = AnimatedBuilder(
      animation: shapeAnimation,
      child: sizedChild,
      builder: (context, child) {
        final currentShape = getCurrentMorphShape(
          borderSide,
          restingShapeBuilder: _restingShape,
        );
        return Material(
          color: finalBg,
          elevation: widget.enabled ? widget.elevation : 0.0,
          shape: currentShape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: currentShape,
            onTap: widget.enabled ? _handleTap : null,
            onLongPress: widget.enabled ? widget.onLongPress : null,
            onTapDown: shouldMorph ? (_) => updateMorph(pressed: true) : null,
            onTapUp: shouldMorph ? (_) => updateMorph(pressed: false) : null,
            onTapCancel: shouldMorph ? () => updateMorph(pressed: false) : null,
            onHover: shouldMorph
                ? (hovered) => updateMorph(hovered: hovered)
                : null,
            onFocusChange: shouldMorph
                ? (focused) => updateMorph(focused: focused)
                : null,
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            child: child,
          ),
        );
      },
    );

    if (shouldMorph) {
      buttonSurface = wrapShapeMorphListener(
        shouldMorph: shouldMorph,
        onPressedChanged: (pressed) => updateMorph(pressed: pressed),
        child: NixMotionScale(
          scale: isShapePressed ? 0.965 : 1.0,
          motion: NixMotion.resolve(
            duration: widget.shapeMorphDuration,
            fallback: nixTheme?.shapeMorphMotion ?? NixMotion.shapeMorph,
          ),
          child: buttonSurface,
        ),
      );
    }

    Widget result = buttonSurface;

    if (showBelowLabel) {
      final effectiveLabelColor =
          widget.labelColor ??
          (widget.enabled
              ? colors.onSurfaceVariant
              : colors.onSurface.withValues(alpha: 0.38));

      result = FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            buttonSurface,
            const SizedBox(height: 3.0),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.enabled ? _handleTap : null,
              onLongPress: widget.enabled ? widget.onLongPress : null,
              child: DefaultTextStyle(
                style: (theme.textTheme.labelSmall ?? const TextStyle())
                    .copyWith(
                      color: effectiveLabelColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 10.5,
                      height: 1.15,
                      letterSpacing: 0.1,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                child: widget.label!,
              ),
            ),
          ],
        ),
      );
    }

    if (widget.tooltip != null && widget.tooltip!.isNotEmpty) {
      result = Tooltip(message: widget.tooltip!, child: result);
    }

    final a11yLabel = widget.semanticLabel ?? widget.tooltip;
    if (a11yLabel != null && a11yLabel.isNotEmpty) {
      result = Semantics(
        button: true,
        enabled: widget.enabled,
        label: a11yLabel,
        child: result,
      );
    }

    return result;
  }
}
