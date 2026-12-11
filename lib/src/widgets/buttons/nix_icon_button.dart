import 'package:flutter/material.dart';

import '../../theme/nix_size.dart';
import '../../theme/nix_theme_data.dart';
import '../common/nix_shape_morph.dart';
import 'nix_button.dart';

/// A stadium/circular pill icon button with Material 3 Expressive shape morphing
/// across hover, focus, and press/hold states.
///
/// In idle state, the button is circular/stadium. When hovered or focused, it softens into
/// an intermediate squircle. When pressed or held, it snaps into a crisp squircle.
class NixIconButton extends StatefulWidget {
  const NixIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.onLongPress,
    this.variant = NixButtonVariant.ghost,
    this.size = NixSize.medium,
    this.tooltip,
    this.badge,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.focusNode,
    this.autofocus = false,
    this.pressedRadius,
    this.pressedShape,
    this.hoveredRadius,
    this.hoveredShape,
    this.enableShapeMorph = true,
    this.shapeMorphDuration,
  });

  const NixIconButton.filled({
    super.key,
    required this.icon,
    required this.onPressed,
    this.onLongPress,
    this.size = NixSize.medium,
    this.tooltip,
    this.badge,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.focusNode,
    this.autofocus = false,
    this.pressedRadius,
    this.pressedShape,
    this.hoveredRadius,
    this.hoveredShape,
    this.enableShapeMorph = true,
    this.shapeMorphDuration,
  }) : variant = NixButtonVariant.filled;

  const NixIconButton.tonal({
    super.key,
    required this.icon,
    required this.onPressed,
    this.onLongPress,
    this.size = NixSize.medium,
    this.tooltip,
    this.badge,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.focusNode,
    this.autofocus = false,
    this.pressedRadius,
    this.pressedShape,
    this.hoveredRadius,
    this.hoveredShape,
    this.enableShapeMorph = true,
    this.shapeMorphDuration,
  }) : variant = NixButtonVariant.tonal;

  const NixIconButton.outlined({
    super.key,
    required this.icon,
    required this.onPressed,
    this.onLongPress,
    this.size = NixSize.medium,
    this.tooltip,
    this.badge,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.focusNode,
    this.autofocus = false,
    this.pressedRadius,
    this.pressedShape,
    this.hoveredRadius,
    this.hoveredShape,
    this.enableShapeMorph = true,
    this.shapeMorphDuration,
  }) : variant = NixButtonVariant.outlined;

  final Widget icon;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final NixButtonVariant variant;
  final NixSize size;
  final String? tooltip;
  final Widget? badge;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final FocusNode? focusNode;
  final bool autofocus;
  final double? pressedRadius;
  final ShapeBorder? pressedShape;
  final double? hoveredRadius;
  final ShapeBorder? hoveredShape;
  final bool enableShapeMorph;
  final Duration? shapeMorphDuration;

  bool get enabled => onPressed != null;

  @override
  State<NixIconButton> createState() => _NixIconButtonState();
}

class _NixIconButtonState extends State<NixIconButton>
    with SingleTickerProviderStateMixin, NixShapeMorphMixin<NixIconButton> {
  @override
  void initState() {
    super.initState();
    initShapeMorph(initialDuration: widget.shapeMorphDuration);
  }

  @override
  void didUpdateWidget(covariant NixIconButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled || !widget.enableShapeMorph) {
      syncShapeMorph(
        shouldMorph: false,
        nixTheme: null,
        borderSide: BorderSide.none,
        primaryColor: Colors.transparent,
      );
    } else if (widget.size != oldWidget.size ||
        widget.pressedRadius != oldWidget.pressedRadius ||
        widget.pressedShape != oldWidget.pressedShape ||
        widget.hoveredRadius != oldWidget.hoveredRadius ||
        widget.hoveredShape != oldWidget.hoveredShape) {
      invalidateShapeMorphTargets();
    }
  }

  @override
  void dispose() {
    disposeShapeMorph();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nixTheme = NixThemeData.of(context);
    final colors = theme.colorScheme;

    Color bg;
    Color fg;
    Color? border;

    switch (widget.variant) {
      case NixButtonVariant.filled:
        bg = widget.backgroundColor ?? (nixTheme.primary ?? colors.primary);
        fg = widget.foregroundColor ?? (nixTheme.onPrimary ?? colors.onPrimary);
        border = null;
        break;
      case NixButtonVariant.tonal:
        bg =
            widget.backgroundColor ??
            (nixTheme.surfaceContainer ?? colors.surfaceContainerHighest);
        fg =
            widget.foregroundColor ??
            (nixTheme.onSurface ?? colors.onSurfaceVariant);
        border = null;
        break;
      case NixButtonVariant.outlined:
        bg = widget.backgroundColor ?? Colors.transparent;
        fg = widget.foregroundColor ?? (nixTheme.primary ?? colors.primary);
        border = widget.borderColor ?? (nixTheme.outline ?? colors.outline);
        break;
      case NixButtonVariant.text:
      case NixButtonVariant.ghost:
        bg = widget.backgroundColor ?? Colors.transparent;
        fg = widget.foregroundColor ?? (nixTheme.onSurface ?? colors.onSurface);
        border = null;
        break;
    }

    final disabledFg = colors.onSurface.withValues(alpha: 0.38);
    final disabledBg = colors.onSurface.withValues(alpha: 0.12);

    final finalBg = widget.enabled
        ? bg
        : (widget.variant == NixButtonVariant.filled ||
                  widget.variant == NixButtonVariant.tonal
              ? disabledBg
              : Colors.transparent);
    final finalFg = widget.enabled ? fg : disabledFg;

    final borderSide = border != null && widget.enabled
        ? BorderSide(color: border, width: 1.2)
        : BorderSide.none;

    final primaryColor = nixTheme.primary ?? colors.primary;
    final shouldMorph =
        widget.enableShapeMorph &&
        nixTheme.enableExpressiveShapeMorph &&
        widget.enabled;

    syncShapeMorph(
      shouldMorph: shouldMorph,
      nixTheme: nixTheme,
      borderSide: borderSide,
      primaryColor: primaryColor,
      size: widget.size,
      pressedRadius: widget.pressedRadius,
      pressedShape: widget.pressedShape,
      hoveredRadius: widget.hoveredRadius,
      hoveredShape: widget.hoveredShape,
    );

    final dimension = widget.size.height;

    final iconContent = Center(
      child: IconTheme(
        data: IconThemeData(color: finalFg, size: widget.size.iconSize),
        child: widget.icon,
      ),
    );

    final Widget content = widget.badge != null
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              iconContent,
              Positioned(top: 4.0, right: 4.0, child: widget.badge!),
            ],
          )
        : iconContent;

    final sizedContent = SizedBox(
      width: dimension,
      height: dimension,
      child: content,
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
        size: widget.size,
        pressedRadius: widget.pressedRadius,
        pressedShape: widget.pressedShape,
        hoveredRadius: widget.hoveredRadius,
        hoveredShape: widget.hoveredShape,
        morphDuration: widget.shapeMorphDuration,
      );
    }

    Widget button = AnimatedBuilder(
      animation: shapeAnimation,
      child: sizedContent,
      builder: (context, child) {
        final currentShape = getCurrentMorphShape(borderSide);

        return Material(
          color: finalBg,
          shape: currentShape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: currentShape,
            onTap: widget.enabled ? widget.onPressed : null,
            onLongPress: widget.enabled ? widget.onLongPress : null,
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

    button = wrapShapeMorphListener(
      shouldMorph: shouldMorph,
      onPressedChanged: (pressed) => updateMorph(pressed: pressed),
      child: button,
    );

    if (widget.tooltip != null) {
      button = Tooltip(message: widget.tooltip!, child: button);
    }

    return button;
  }
}
