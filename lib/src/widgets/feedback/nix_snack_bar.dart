import 'dart:async';

import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

import '../../theme/nix_geometry.dart';
import '../../theme/nix_motion.dart';
import '../../theme/nix_size.dart';
import '../../theme/nix_theme.dart';
import '../../theme/nix_theme_data.dart';
import '../buttons/nix_button.dart';

/// Position where [NixSnackBar] floats on the screen.
enum NixSnackBarPosition {
  /// Floats at the top of the screen (slides down from top to enter, slides up to exit).
  top,

  /// Floats at the bottom of the screen (slides up from bottom to enter, slides down to exit).
  bottom,
}

/// Controller handle returned by [NixSnackBar.show] to manage an active snackbar.
class NixSnackBarController {
  NixSnackBarController._();

  OverlayEntry? _overlayEntry;
  _NixSnackBarWidgetState? _state;
  bool _isDismissed = false;

  /// The underlying [OverlayEntry] displaying the snackbar.
  OverlayEntry? get overlayEntry => _overlayEntry;

  /// Dismisses this snackbar with its slide-out animation.
  void dismiss({bool immediately = false}) {
    if (_isDismissed) return;
    final state = _state;
    if (state != null) {
      state.dismiss(immediately: immediately);
    } else if (immediately) {
      _removeEntry();
    }
  }

  void _removeEntry() {
    if (_isDismissed) return;
    _isDismissed = true;
    final entry = _overlayEntry;
    if (entry != null) {
      if (entry.mounted) {
        entry.remove();
      }
      entry.dispose();
    }
    _overlayEntry = null;
    _state = null;
    if (identical(NixSnackBar._activeController, this)) {
      NixSnackBar._activeController = null;
    }
  }
}

/// A stadium/pill-shaped floating snackbar that floats over all layers in the root overlay
/// with dynamic width and physical slide in/out animations.
class NixSnackBar {
  NixSnackBar._();

  static NixSnackBarController? _activeController;

  /// Shows a stadium/pill [NixSnackBar] floating over all layers with slide in and out animations.
  ///
  /// Supports:
  /// - Floating over any layer (including bottom navigation bars, sheets, and dialogs) via the root [Overlay].
  /// - Dynamic width: hugs its content rather than stretching across the entire screen.
  /// - Slide in / slide out from [NixSnackBarPosition.bottom] (slides up to enter, slides down to exit)
  ///   or [NixSnackBarPosition.top] (slides down to enter, slides up to exit).
  /// - Vertical and horizontal swipe-to-dismiss gestures.
  static NixSnackBarController show(
    BuildContext context, {
    String? message,
    Widget? content,
    Widget? icon,
    String? actionLabel,
    VoidCallback? onAction,
    Widget? action,
    Duration duration = const Duration(seconds: 4),
    NixSnackBarPosition position = NixSnackBarPosition.bottom,
    double maxWidth = 560.0,
    Color? backgroundColor,
    Color? textColor,
    Color? actionColor,
    EdgeInsetsGeometry? margin,
    EdgeInsetsGeometry? padding,
    double elevation = 8.0,
    Motion? motion,
    VoidCallback? onDismissed,
  }) {
    assert(
      message != null || content != null,
      'NixSnackBar must provide either message text or content widget',
    );

    // Immediately tear down any active snackbar synchronously before inserting.
    final previous = _activeController;
    _activeController = null;
    previous?.dismiss(immediately: true);

    final overlay =
        Overlay.maybeOf(context, rootOverlay: true) ?? Overlay.of(context);
    final capturedThemes = InheritedTheme.capture(
      from: context,
      to: overlay.context,
    );
    final capturedNixTheme = context.getInheritedWidgetOfExactType<NixTheme>();
    final controller = NixSnackBarController._();
    _activeController = controller;

    final snackBarKey = UniqueKey();
    final overlayEntry = OverlayEntry(
      builder: (ctx) {
        Widget child = _NixSnackBarWidget(
          key: snackBarKey,
          message: message,
          content: content,
          icon: icon,
          actionLabel: actionLabel,
          onAction: onAction,
          action: action,
          duration: duration,
          position: position,
          maxWidth: maxWidth,
          backgroundColor: backgroundColor,
          textColor: textColor,
          actionColor: actionColor,
          margin: margin,
          padding: padding,
          elevation: elevation,
          motion: motion,
          onDismissed: () {
            controller._removeEntry();
            onDismissed?.call();
          },
          onStateCreated: (state) {
            if (!controller._isDismissed) {
              controller._state = state;
            }
          },
        );
        if (capturedNixTheme != null) {
          child = NixTheme(data: capturedNixTheme.data, child: child);
        }
        return capturedThemes.wrap(child);
      },
    );

    controller._overlayEntry = overlayEntry;
    overlay.insert(overlayEntry);
    return controller;
  }

  /// Dismisses any currently visible [NixSnackBar].
  static void dismiss({bool immediately = false}) {
    final active = _activeController;
    if (immediately) {
      _activeController = null;
    }
    active?.dismiss(immediately: immediately);
  }

  /// Builds a raw [SnackBar] instance configured with stadium pill borders.
  ///
  /// Useful for standard [ScaffoldMessenger] integration where native [SnackBar] widgets are required.
  static SnackBar create({
    required Widget content,
    Color? backgroundColor,
    SnackBarAction? action,
    Duration duration = const Duration(seconds: 4),
    EdgeInsetsGeometry? margin,
  }) {
    return SnackBar(
      behavior: SnackBarBehavior.floating,
      shape: NixGeometry.stadiumBorder,
      backgroundColor: backgroundColor,
      margin: margin ?? const EdgeInsets.all(16.0),
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
      duration: duration,
      content: content,
      action: action,
    );
  }
}

class _NixSnackBarWidget extends StatefulWidget {
  const _NixSnackBarWidget({
    super.key,
    this.message,
    this.content,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.action,
    required this.duration,
    required this.position,
    required this.maxWidth,
    this.backgroundColor,
    this.textColor,
    this.actionColor,
    this.margin,
    this.padding,
    required this.elevation,
    this.motion,
    required this.onDismissed,
    required this.onStateCreated,
  });

  final String? message;
  final Widget? content;
  final Widget? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? action;
  final Duration duration;
  final NixSnackBarPosition position;
  final double maxWidth;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? actionColor;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final double elevation;
  final Motion? motion;
  final VoidCallback onDismissed;
  final ValueChanged<_NixSnackBarWidgetState> onStateCreated;

  @override
  State<_NixSnackBarWidget> createState() => _NixSnackBarWidgetState();
}

class _NixSnackBarWidgetState extends State<_NixSnackBarWidget>
    with SingleTickerProviderStateMixin {
  late final BoundedSingleMotionController _controller;
  late final Animation<Offset> _slideAnimation;
  Timer? _dismissTimer;
  bool _isDismissing = false;

  @override
  void initState() {
    super.initState();
    widget.onStateCreated(this);

    final effectiveMotion = widget.motion ?? NixMotion.snackBarEnter;
    _controller = BoundedSingleMotionController(
      vsync: this,
      motion: effectiveMotion,
      initialValue: 0.0,
      velocityTracking: const VelocityTracking.off(),
    );

    // Physical slide in/out from off-screen:
    // If bottom: begins below screen (y = 3.0), slides up into place.
    // If top: begins above screen (y = -3.0), slides down into place.
    final beginOffset = widget.position == NixSnackBarPosition.top
        ? const Offset(0.0, -3.0)
        : const Offset(0.0, 3.0);

    _slideAnimation = Tween<Offset>(
      begin: beginOffset,
      end: Offset.zero,
    ).animate(_controller);

    _controller.forward();

    if (widget.duration > Duration.zero) {
      _dismissTimer = Timer(widget.duration, dismiss);
    }
  }

  void dismiss({bool immediately = false}) {
    if (_isDismissing) return;
    _isDismissing = true;
    _dismissTimer?.cancel();

    if (immediately || !mounted) {
      widget.onDismissed();
      return;
    }

    setState(() {});
    _controller.motion = NixMotion.snackBarExit;
    _controller.animateTo(0.0).then((_) {
      if (mounted) {
        widget.onDismissed();
      }
    });
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _controller.dispose();
    if (identical(NixSnackBar._activeController?._state, this)) {
      NixSnackBar._activeController?._state = null;
      NixSnackBar._activeController = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nixTheme = NixThemeData.maybeOverrideOf(context);
    final colors = theme.colorScheme;
    final isDark = colors.brightness == Brightness.dark;

    final bg =
        widget.backgroundColor ??
        nixTheme?.surfaceContainerHigh ??
        (isDark ? colors.surfaceContainerHighest : colors.inverseSurface);

    final fg =
        widget.textColor ??
        nixTheme?.onSurface ??
        (isDark ? colors.onSurface : colors.onInverseSurface);

    final actColor =
        widget.actionColor ??
        nixTheme?.primary ??
        (isDark ? colors.primary : colors.inversePrimary);

    final isTop = widget.position == NixSnackBarPosition.top;
    final effectiveMargin =
        widget.margin ??
        (isTop
            ? const EdgeInsets.only(top: 4.0, left: 16.0, right: 16.0)
            : const EdgeInsets.only(bottom: 12.0, left: 16.0, right: 16.0));

    final pillContent = Row(
      mainAxisSize: MainAxisSize.min, // Dynamic width! Hugs content.
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          IconTheme(
            data: IconThemeData(color: fg, size: 20.0),
            child: widget.icon!,
          ),
          const SizedBox(width: 10.0),
        ],
        if (widget.content != null)
          Flexible(child: widget.content!)
        else if (widget.message != null)
          Flexible(
            child: Text(
              widget.message!,
              style: TextStyle(
                color: fg,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                height: 1.25,
              ),
            ),
          ),
        if (widget.actionLabel != null && widget.onAction != null) ...[
          const SizedBox(width: 10.0),
          NixButton.text(
            size: NixSize.small,
            foregroundColor: actColor,
            label: Text(widget.actionLabel!),
            onPressed: () {
              dismiss();
              widget.onAction!();
            },
          ),
        ] else if (widget.action != null) ...[
          const SizedBox(width: 10.0),
          widget.action!,
        ],
      ],
    );

    final materialPill = Material(
      key: const Key('nix_snack_bar_pill'),
      color: bg,
      shape: const StadiumBorder(),
      elevation: widget.elevation,
      shadowColor: colors.shadow.withValues(alpha: 0.22),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding:
            widget.padding ??
            const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
        child: pillContent,
      ),
    );

    // Swipe-to-dismiss gesture handling (dismiss in natural direction)
    final gesturePill = IgnorePointer(
      ignoring: _isDismissing,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onVerticalDragUpdate: (details) {
          final delta = details.primaryDelta;
          if (delta == null) return;
          if ((isTop && delta < -3.0) || (!isTop && delta > 3.0)) {
            dismiss();
          }
        },
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity;
          if (velocity != null && velocity.abs() > 250.0) {
            dismiss();
          }
        },
        child: RepaintBoundary(child: materialPill),
      ),
    );

    return SafeArea(
      top: isTop,
      bottom: !isTop,
      child: Align(
        alignment: isTop ? Alignment.topCenter : Alignment.bottomCenter,
        child: Padding(
          padding: effectiveMargin,
          child: SlideTransition(
            key: const Key('nix_snack_bar_slide'),
            position: _slideAnimation,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: widget.maxWidth,
                minWidth: 80.0,
              ),
              child: gesturePill,
            ),
          ),
        ),
      ),
    );
  }
}
