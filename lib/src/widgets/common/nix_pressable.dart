import 'package:flutter/material.dart';

import '../../theme/nix_geometry.dart';

/// A wrapper that applies native Flutter ripple and interaction to pill components
/// without any scale, shrink, or size-altering animations.
class NixPressable extends StatelessWidget {
  const NixPressable({
    super.key,
    required this.child,
    this.onPressed,
    this.onLongPress,
    this.shape = const StadiumBorder(),
    this.borderRadius,
    this.clip = true,
    this.cursor,
    this.focusNode,
    this.autofocus = false,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final ShapeBorder shape;
  final BorderRadius? borderRadius;

  /// Whether to wrap the [InkWell] in a clip widget.
  ///
  /// Set to `false` when the parent [Material] already clips to the same shape.
  final bool clip;

  final MouseCursor? cursor;
  final FocusNode? focusNode;
  final bool autofocus;

  bool get enabled => onPressed != null || onLongPress != null;

  @override
  Widget build(BuildContext context) {
    final content = InkWell(
      customBorder: borderRadius != null ? null : shape,
      borderRadius: borderRadius,
      onTap: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      mouseCursor: cursor,
      child: child,
    );

    if (!clip) {
      return content;
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: content,
      );
    }

    if (shape is StadiumBorder) {
      return ClipRRect(
        borderRadius: NixGeometry.pillBorderRadius,
        child: content,
      );
    }

    return ClipPath(
      clipper: ShapeBorderClipper(
        shape: shape,
        textDirection: Directionality.maybeOf(context),
      ),
      child: content,
    );
  }
}
