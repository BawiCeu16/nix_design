import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:motor/motor.dart';

import '../../theme/nix_geometry.dart';
import '../../theme/nix_motion.dart';
import '../../theme/nix_theme_data.dart';
import '../common/nix_motion_widgets.dart';

/// Position of a separate companion action widget relative to [NixBottomBar].
enum NixBarActionPosition {
  /// Place the separate action widget to the left of the navigation bar.
  left,

  /// Place the separate action widget to the right of the navigation bar.
  right,
}

/// Visual layout style for [NixBottomBar].
enum NixBottomBarStyle {
  /// Default unified style: the navigation bar and side companion action button
  /// sit together as a unified cluster (centered or filling the allocated width).
  standard,

  /// Dynamic separated style: the navigation bar pill and the action button are separated.
  /// When items are few (e.g. 2, 3 items) or dynamically sized, the navigation bar pill
  /// hugs its items at the bottom-left, while the action button floats at the bottom-right
  /// with dynamic spacing between them.
  separated,
}

/// Label visibility behavior for [NixBottomBar].
enum NixNavigationLabelBehavior {
  /// Always display labels alongside or under icons.
  alwaysShow,

  /// Display labels only when the item is currently selected.
  onlySelected,

  /// Always hide labels and show only icons.
  alwaysHide,
}

/// Navigation item for [NixBottomBar].
///
/// Supports:
/// - Both icon and text (label placed vertically under the icon)
/// - Only icon (no label)
/// - Only text (pure text with no icon)
/// - Or custom arbitrary [child] widgets with dynamic widths.
class NixBottomBarItem {
  const NixBottomBarItem({
    this.icon,
    this.activeIcon,
    this.label,
    this.child,
    this.badge,
    this.tooltip,
    this.padding,
    this.onLongPress,
  }) : assert(
         icon != null || child != null || label != null,
         'NixBottomBarItem must provide at least an icon, label, or custom child widget',
       );

  /// The default icon widget shown for this item.
  final Widget? icon;

  /// Optional active icon shown when this item is currently selected.
  final Widget? activeIcon;

  /// Optional text label for this item (rendered underneath the icon, or as standalone text).
  final String? label;

  /// Optional arbitrary widget content supporting dynamic width and layout.
  /// If provided, this is rendered inside the item slot.
  final Widget? child;

  /// Optional badge widget attached to the top-right corner of the icon or child.
  final Widget? badge;

  /// Optional tooltip displayed on mouse hover or long press.
  final String? tooltip;

  /// Optional custom padding for this item.
  final EdgeInsetsGeometry? padding;

  /// Optional callback invoked when this item is long-pressed.
  ///
  /// Can be used to trigger dialogs, popups, bottom sheets, or custom actions.
  final VoidCallback? onLongPress;
}

/// A floating companion action button designed for [NixBottomBar] with built-in
/// transparent background support, frosted glass blur (acrylic effect), adaptive dimming,
/// badge support, tooltips, and smooth spring press animations.
class NixBarActionButton extends StatefulWidget {
  const NixBarActionButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.onLongPress,
    this.label,
    this.tooltip,
    this.badge,
    this.blur = 18.0,
    this.enableFrostedBlur = true,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.enableDim = false,
    this.dim,
    this.dimColor,
    this.adaptDim = true,
    this.elevation = 0.0,
    this.size = 52.0,
    this.padding,
  });

  /// The icon widget displayed inside the button.
  final Widget icon;

  /// Callback when pressed.
  final VoidCallback? onPressed;

  /// Optional callback when long-pressed.
  final VoidCallback? onLongPress;

  /// Optional text label (turns button into an expressive pill with icon + label).
  final String? label;

  /// Optional tooltip message displayed on long-press or mouse hover.
  final String? tooltip;

  /// Optional badge widget displayed in the top-right corner.
  final Widget? badge;

  /// Blur sigma for frosted glass effect. Defaults to 18.0.
  final double blur;

  /// Whether frosted glass blur is enabled. Defaults to `true`.
  final bool enableFrostedBlur;

  /// Optional background color. Defaults to translucent surface container when frosted.
  final Color? backgroundColor;

  /// Optional foreground color for icon and text.
  final Color? foregroundColor;

  /// Optional border color. If null and frosted blur is active, a subtle highlight border is applied.
  final Color? borderColor;

  /// Whether dimming tint is enabled.
  final bool enableDim;

  /// Dim intensity between 0.0 and 1.0. If null and [enableDim] is true, adapts to theme brightness.
  final double? dim;

  /// Custom dim tint color.
  final Color? dimColor;

  /// Whether dim adapts to theme brightness. Defaults to `true`.
  final bool adaptDim;

  /// Drop shadow elevation. Defaults to 0.0.
  final double elevation;

  /// Diameter of circular action button, or height if [label] is provided. Defaults to 52.0.
  final double size;

  /// Inner padding.
  final EdgeInsetsGeometry? padding;

  @override
  State<NixBarActionButton> createState() => _NixBarActionButtonState();
}

class _FrostedStadiumSurface extends StatelessWidget {
  const _FrostedStadiumSurface({
    required this.isFrosted,
    required this.blur,
    required this.color,
    required this.borderSide,
    required this.elevation,
    required this.isTransparent,
    required this.dimAmount,
    required this.dimColor,
    required this.child,
  });

  final bool isFrosted;
  final double blur;
  final Color color;
  final BorderSide borderSide;
  final double elevation;
  final bool isTransparent;
  final double dimAmount;
  final Color dimColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    Widget content = child;
    if (dimAmount > 0) {
      content = DecoratedBox(
        decoration: BoxDecoration(color: dimColor),
        child: content,
      );
    }

    if (isFrosted) {
      Widget surface = ClipRRect(
        borderRadius: NixGeometry.pillBorderRadius,
        clipBehavior: Clip.antiAlias,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: color,
              shape: StadiumBorder(side: borderSide),
            ),
            child: content,
          ),
        ),
      );
      if (elevation > 0) {
        surface = Material(
          color: Colors.transparent,
          elevation: elevation,
          shadowColor: Colors.black.withValues(alpha: 0.18),
          shape: NixGeometry.stadiumBorder,
          child: surface,
        );
      }
      return surface;
    }

    return Material(
      color: color,
      elevation: elevation,
      shadowColor: isTransparent
          ? Colors.transparent
          : Colors.black.withValues(alpha: 0.18),
      shape: StadiumBorder(side: borderSide),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }
}

class _NixBarActionButtonState extends State<NixBarActionButton> {
  final ValueNotifier<bool> _isPressedNotifier = ValueNotifier<bool>(false);
  bool _isHovered = false;

  bool get _isInteractive => widget.onPressed != null || widget.onLongPress != null;

  @override
  void didUpdateWidget(covariant NixBarActionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isInteractive) {
      _isHovered = false;
      _isPressedNotifier.value = false;
    }
  }

  @override
  void dispose() {
    _isPressedNotifier.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    if (widget.onPressed == null) return;
    _isPressedNotifier.value = true;
  }

  void _handleTapUp(TapUpDetails _) {
    _isPressedNotifier.value = false;
  }

  void _handleTapCancel() {
    _isPressedNotifier.value = false;
  }

  void _handleTap() {
    if (widget.onPressed == null) return;
    HapticFeedback.lightImpact();
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nixOverride = NixThemeData.maybeOverrideOf(context, theme);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final effectiveBlur = widget.blur > 0.0
        ? widget.blur
        : (widget.enableFrostedBlur ? 18.0 : 0.0);
    final isFrosted = effectiveBlur > 0.0;

    // Background color:
    final baseSurface = nixOverride?.surfaceContainer ?? colors.surfaceContainer;
    Color bg;
    if (widget.backgroundColor != null) {
      bg = widget.backgroundColor!;
    } else if (isFrosted) {
      bg = baseSurface.withValues(alpha: isDark ? 0.65 : 0.72);
    } else {
      bg = baseSurface;
    }

    final isTransparent = bg == Colors.transparent || bg.a == 0.0;
    final isTranslucent = isTransparent || bg.a < 1.0 || isFrosted;
    final effectiveElevation = isTranslucent ? 0.0 : widget.elevation;

    // Dim calculation:
    final bool isDimActive =
        widget.enableDim || (widget.dim != null && widget.dim! > 0);
    double effectiveDimAmount = 0.0;
    if (isDimActive) {
      if (widget.dim != null) {
        effectiveDimAmount = widget.dim!.clamp(0.0, 1.0);
      } else if (widget.adaptDim) {
        effectiveDimAmount = isDark ? 0.22 : 0.08;
      } else {
        effectiveDimAmount = 0.15;
      }
    }
    final Color effectiveDimColor = (widget.dimColor ?? Colors.black)
        .withValues(alpha: effectiveDimAmount);

    // Border:
    BorderSide effectiveBorderSide;
    if (widget.borderColor != null) {
      effectiveBorderSide = BorderSide(color: widget.borderColor!);
    } else if (isFrosted) {
      final highlightColor = isDark
          ? Colors.white.withValues(alpha: 0.14)
          : Colors.black.withValues(alpha: 0.08);
      effectiveBorderSide = BorderSide(color: highlightColor, width: 0.8);
    } else {
      effectiveBorderSide = BorderSide.none;
    }

    // Foreground color:
    final Color fg =
        widget.foregroundColor ?? (nixOverride?.primary ?? colors.primary);

    // Icon + Badge:
    Widget iconWidget = widget.icon;
    if (widget.badge != null) {
      iconWidget = Stack(
        clipBehavior: Clip.none,
        children: [
          iconWidget,
          Positioned(top: -4, right: -6, child: widget.badge!),
        ],
      );
    }

    Widget content;
    if (widget.label != null) {
      content = Padding(
        padding:
            widget.padding ??
            const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            IconTheme(
              data: IconThemeData(color: fg, size: 22.0),
              child: iconWidget,
            ),
            const SizedBox(width: 8.0),
            Text(
              widget.label!,
              style: TextStyle(
                color: fg,
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      );
    } else {
      content = SizedBox(
        width: widget.size,
        height: widget.size,
        child: Center(
          child: IconTheme(
            data: IconThemeData(color: fg, size: 24.0),
            child: iconWidget,
          ),
        ),
      );
    }

    final surfaceColor = _isHovered
        ? bg.withValues(alpha: math.min(1.0, bg.a + 0.1))
        : bg;

    final buttonSurface = _FrostedStadiumSurface(
      isFrosted: isFrosted,
      blur: effectiveBlur,
      color: surfaceColor,
      borderSide: effectiveBorderSide,
      elevation: effectiveElevation,
      isTransparent: isTransparent,
      dimAmount: effectiveDimAmount,
      dimColor: effectiveDimColor,
      child: content,
    );

    Widget result = MouseRegion(
      cursor: _isInteractive
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: _isInteractive ? (_) => setState(() => _isHovered = true) : null,
      onExit: _isInteractive ? (_) => setState(() => _isHovered = false) : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onTap: _handleTap,
        onLongPress: widget.onLongPress,
        child: ValueListenableBuilder<bool>(
          valueListenable: _isPressedNotifier,
          child: buttonSurface,
          builder: (context, isPressed, child) {
            return NixMotionScale(
              scale: isPressed ? 0.93 : (_isHovered ? 1.04 : 1.0),
              motion: NixMotion.shapeMorph,
              child: child,
            );
          },
        ),
      ),
    );

    if (widget.tooltip != null) {
      result = Tooltip(message: widget.tooltip!, child: result);
    }

    return result;
  }
}

/// A floating stadium/pill bottom navigation bar with an interactive sliding indicator,
/// dynamic item widths, responsive screen-size scaling, separate companion action buttons
/// (left or right), and scroll-to-hide/shrink support.
///
/// ### Scaffold & Suggestion:
/// When using [NixBottomBar] as the `bottomNavigationBar` in a [Scaffold],
/// always set `extendBody: true` on the [Scaffold].
class NixBottomBar extends StatefulWidget {
  const NixBottomBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.onLongPress,
    this.equalWidth = true,
    this.itemWidth,
    this.maxWidth,
    this.height,
    this.action,
    this.actionPosition = NixBarActionPosition.right,
    this.leading,
    this.trailing,
    this.actionSpacing = 10.0,
    this.scrollController,
    this.hideOnScroll = true,
    this.enableShrink = true,
    this.shrinkOnScroll = true,
    this.shrinkScale = 0.92,
    this.labelBehavior = NixNavigationLabelBehavior.alwaysShow,
    this.enableGestureSliding = true,
    this.backgroundColor,
    this.borderColor,
    this.selectedItemColor,
    this.unselectedItemColor,
    this.indicatorColor,
    this.adaptIndicatorTransparency = true,
    this.blur = 0.0,
    this.enableFrostedBlur = false,
    this.blurAction = true,
    this.actionBackgroundColor,
    this.actionBorderColor,
    this.enableDim = false,
    this.dim,
    this.dimColor,
    this.adaptDim = true,
    this.elevation = 0.0,
    this.margin = const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 14.0),
    this.padding = const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
    this.itemPadding = const EdgeInsets.symmetric(
      horizontal: 6.0,
      vertical: 6.0,
    ),
    this.animationDuration = const Duration(milliseconds: 250),
    this.animationCurve = NixMotion.standardCurve,
    this.motion,
    this.mainAxisSize = MainAxisSize.min,
    this.alignment = Alignment.bottomCenter,
    this.style = NixBottomBarStyle.standard,
  });

  /// Creates a separated [NixBottomBar] where the navigation bar pill sits at the bottom-left
  /// and its companion action button sits at the bottom-right.
  ///
  /// Specially optimized for 2, 3, or dynamic items where the navigation bar hugs its items
  /// as a compact floating pill, separated from the action button with dynamic spacing.
  const NixBottomBar.separated({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.onLongPress,
    this.equalWidth = true,
    this.itemWidth,
    this.maxWidth,
    this.height,
    this.action,
    this.actionPosition = NixBarActionPosition.right,
    this.leading,
    this.trailing,
    this.actionSpacing = 10.0,
    this.scrollController,
    this.hideOnScroll = true,
    this.enableShrink = true,
    this.shrinkOnScroll = true,
    this.shrinkScale = 0.92,
    this.labelBehavior = NixNavigationLabelBehavior.alwaysShow,
    this.enableGestureSliding = true,
    this.backgroundColor,
    this.borderColor,
    this.selectedItemColor,
    this.unselectedItemColor,
    this.indicatorColor,
    this.adaptIndicatorTransparency = true,
    this.blur = 0.0,
    this.enableFrostedBlur = false,
    this.blurAction = true,
    this.actionBackgroundColor,
    this.actionBorderColor,
    this.enableDim = false,
    this.dim,
    this.dimColor,
    this.adaptDim = true,
    this.elevation = 0.0,
    this.margin = const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 14.0),
    this.padding = const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
    this.itemPadding = const EdgeInsets.symmetric(
      horizontal: 6.0,
      vertical: 6.0,
    ),
    this.animationDuration = const Duration(milliseconds: 250),
    this.animationCurve = NixMotion.standardCurve,
    this.motion,
    this.mainAxisSize = MainAxisSize.min,
    this.alignment = Alignment.bottomCenter,
  }) : style = NixBottomBarStyle.separated;

  /// The list of navigation items.
  final List<NixBottomBarItem> items;

  /// The currently active index.
  final int currentIndex;

  /// Callback when an item is selected by tap or gesture sliding.
  final ValueChanged<int> onTap;

  /// Optional callback invoked when any navigation item is long-pressed.
  /// Receives the index of the long-pressed item.
  final ValueChanged<int>? onLongPress;

  /// Whether all navigation bar items should have equal dynamic width.
  /// Defaults to `true`.
  ///
  /// When `true`, all items dynamically adapt to the same uniform width
  /// (sized to fit the widest item's content or distributed across available space).
  /// When `false`, each item dynamically sizes strictly to its own individual content.
  final bool equalWidth;

  /// Optional fixed width override for each item.
  /// If null (default), items dynamically compute equal widths based on content and layout.
  final double? itemWidth;

  /// Maximum width constraint for the floating navigation bar.
  ///
  /// Defaults to 560.0, ensuring the floating pill maintains an elegant,
  /// proportional size on wide screens (tablets, desktop, and landscape orientation)
  /// while expanding naturally on mobile phone screens.
  /// Set to [double.infinity] if you want the bar to stretch across the full width.
  final double? maxWidth;

  /// Optional fixed height for the navigation items inside the bar.
  ///
  /// If null (default), the height is determined dynamically by item contents and padding.
  final double? height;

  /// Optional separate companion action widget placed beside the floating navigation bar
  /// (e.g. search button, FAB, avatar, or any custom widget).
  final Widget? action;

  /// Whether the [action] widget is placed to the [left] or [right] of the navigation bar.
  /// Defaults to [NixBarActionPosition.right].
  final NixBarActionPosition actionPosition;

  /// Optional separate widget placed to the left of the navigation bar.
  final Widget? leading;

  /// Optional separate widget placed to the right of the navigation bar.
  final Widget? trailing;

  /// Spacing between the navigation bar pill and the separate side action widgets.
  /// Defaults to 10.0.
  final double actionSpacing;

  /// Optional [ScrollController] to automatically hide or shrink the bar on scroll.
  final ScrollController? scrollController;

  /// Whether to slide the bar down off-screen when scrolling downwards.
  final bool hideOnScroll;

  /// Whether shrinking the navigation bar on scroll is enabled. Defaults to `true`.
  /// Set to `false` to disable all scale shrinking and margin reduction when scrolling.
  final bool enableShrink;

  /// Whether to shrink the bar scale/size when scrolling downwards.
  final bool shrinkOnScroll;

  /// Scale factor applied to the navigation bar when fully shrunk on scroll.
  /// Defaults to 0.92 (a subtle ~8% shrink, rather than an aggressive reduction).
  final double shrinkScale;

  /// Visibility behavior of text labels.
  final NixNavigationLabelBehavior labelBehavior;

  /// Whether to enable sliding the active indicator by hand gestures across items.
  final bool enableGestureSliding;

  /// Background color of the floating pill.
  /// Defaults to app theme [ColorScheme.surfaceContainer].
  final Color? backgroundColor;

  /// Optional border color for the floating navigation bar pill.
  /// Defaults to null (no border).
  final Color? borderColor;

  /// Color for the selected item's icon and label.
  final Color? selectedItemColor;

  /// Color for unselected items' icons and labels.
  final Color? unselectedItemColor;

  /// Color of the sliding pill indicator.
  final Color? indicatorColor;

  /// Whether the sliding indicator's transparency automatically adapts to the navigation bar's
  /// transparency, frosted glass blur, and dim level.
  ///
  /// Defaults to `true`. When `true`, the indicator remains elegantly translucent and readable
  /// over frosted glass and transparent surfaces rather than being an opaque solid block.
  final bool adaptIndicatorTransparency;

  /// The Gaussian blur sigma applied behind the navigation bar and its companion action button
  /// for a frosted glass / glassmorphic effect.
  ///
  /// When greater than 0, a [BackdropFilter] with [ui.ImageFilter.blur] is applied.
  /// Defaults to 0.0 (blur disabled). Set e.g. to 16.0 or 20.0 to enable frosted blur.
  final double blur;

  /// Convenience toggle to enable frosted glass blur.
  ///
  /// If `true` and [blur] is 0, [blur] defaults to 18.0.
  final bool enableFrostedBlur;

  /// Whether companion action widgets (such as [action], [leading], [trailing])
  /// automatically inherit the frosted glass blur and translucent styling of the navigation bar.
  /// Defaults to `true`.
  final bool blurAction;

  /// Optional background color override for companion action widgets when frosted or translucent.
  /// If null, matches the navigation bar's background color.
  final Color? actionBackgroundColor;

  /// Optional border color override for companion action widgets.
  final Color? actionBorderColor;

  /// Whether a dimming tint layer is applied behind the frosted surface of the navigation bar
  /// and companion action widgets to enhance contrast and legibility over bright or colorful content.
  final bool enableDim;

  /// Custom dim intensity (between 0.0 and 1.0).
  ///
  /// When specified (> 0), enables dimming with this explicit opacity.
  /// If null and [enableDim] is `true`, dim intensity adapts automatically based on
  /// theme brightness and translucency.
  final double? dim;

  /// Custom color used for the dim tint layer.
  /// Defaults to black with adapted alpha in dark mode, and a soft dark tint in light mode.
  final Color? dimColor;

  /// Whether the dim intensity automatically adapts to the current theme brightness
  /// (e.g. deeper dim in dark mode for OLED contrast, subtler dim in light mode).
  /// Defaults to `true`.
  final bool adaptDim;

  /// Elevation / drop shadow of the floating pill (rendered when background is not transparent).
  final double elevation;

  /// Outer margin around the floating pill bar.
  final EdgeInsetsGeometry margin;

  /// Inner padding inside the floating pill bar.
  final EdgeInsetsGeometry padding;

  /// Inner padding for each item.
  final EdgeInsetsGeometry itemPadding;

  /// Duration for sliding indicator and scroll transitions.
  final Duration animationDuration;

  /// Animation curve for sliding transitions.
  final Curve animationCurve;

  /// Optional `motor` motion override for the active pill indicator slide.
  final Motion? motion;

  /// Main axis sizing of the bar row (`MainAxisSize.min` for compact pill, `MainAxisSize.max` for full-width).
  final MainAxisSize mainAxisSize;

  /// Alignment of the floating bar in its container (defaults to `Alignment.bottomCenter`).
  final AlignmentGeometry alignment;

  /// Layout and visual style for the navigation bar and its companion action button.
  ///
  /// - [NixBottomBarStyle.standard]: Clustered/unified bar and action button (default).
  /// - [NixBottomBarStyle.separated]: Separated navigation bar pill at bottom-left
  ///   and companion action button at bottom-right.
  final NixBottomBarStyle style;

  @override
  State<NixBottomBar> createState() => _NixBottomBarState();
}

class _NixBottomBarState extends State<NixBottomBar>
    with TickerProviderStateMixin {
  final GlobalKey _itemsContainerKey = GlobalKey();

  late final SingleMotionController _indicatorController;
  late final BoundedSingleMotionController _hideController;
  Motion _indicatorMotion = NixMotion.navIndicator;

  bool _isDragging = false;
  double _dragStartX = 0.0;
  double _dragStartPosition = 0.0;
  int? _dragActiveIndex;
  int? _pendingTargetIndex;
  int? _lastHapticIndex;
  ScrollController? _scrollController;
  DateTime? _lastUnshrinkTime;
  bool get _effectiveShrink => widget.enableShrink && widget.shrinkOnScroll;

  Motion _resolveIndicatorMotion() {
    return NixMotion.resolve(
      motion: widget.motion,
      duration: widget.animationDuration == const Duration(milliseconds: 250)
          ? null
          : widget.animationDuration,
      curve: widget.animationCurve == NixMotion.standardCurve
          ? null
          : widget.animationCurve,
      fallback: NixMotion.navIndicator,
    );
  }

  @override
  void initState() {
    super.initState();
    _indicatorMotion = _resolveIndicatorMotion();

    _indicatorController = SingleMotionController(
      vsync: this,
      motion: _indicatorMotion,
      initialValue: widget.currentIndex.toDouble(),
      velocityTracking: const VelocityTracking.off(),
    )..addStatusListener(_onIndicatorStatusChanged);

    _hideController = BoundedSingleMotionController(
      vsync: this,
      motion: NixMotion.smooth,
      initialValue: 0.0,
      lowerBound: 0.0,
      upperBound: 1.0,
      velocityTracking: const VelocityTracking.off(),
    );

    _updateScrollController();
  }

  void _onIndicatorStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed) {
      if (!_isDragging &&
          _pendingTargetIndex != null &&
          mounted &&
          _pendingTargetIndex != widget.currentIndex) {
        // Parent ignored onTap and kept currentIndex: cleanly clear pending flag
        setState(() => _pendingTargetIndex = null);
      } else {
        _pendingTargetIndex = null;
      }
    }
  }

  @override
  void didUpdateWidget(covariant NixBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.motion != oldWidget.motion ||
        widget.animationDuration != oldWidget.animationDuration ||
        widget.animationCurve != oldWidget.animationCurve) {
      final nextMotion = _resolveIndicatorMotion();
      if (_indicatorMotion != nextMotion) {
        _indicatorMotion = nextMotion;
        _indicatorController.motion = nextMotion;
      }
    }

    if (oldWidget.items.length != widget.items.length &&
        widget.items.isNotEmpty) {
      final maxPos = (widget.items.length - 1).toDouble();
      if (_indicatorController.value > maxPos) {
        _indicatorController.value = maxPos.clamp(0.0, double.infinity);
      }
      _pendingTargetIndex = null;
    }

    if (oldWidget.currentIndex != widget.currentIndex && !_isDragging) {
      final target = widget.currentIndex.toDouble();
      final bool alreadyAnimatingToTarget =
          _pendingTargetIndex == widget.currentIndex &&
          _indicatorController.isAnimating;
      _pendingTargetIndex = null;
      if (!alreadyAnimatingToTarget) {
        _animateTo(target);
      }
    } else if (_pendingTargetIndex == widget.currentIndex) {
      _pendingTargetIndex = null;
    }

    if (oldWidget.scrollController != widget.scrollController) {
      _scrollController?.removeListener(_onScroll);
      _updateScrollController();
    }

    if (widget.scrollController == null ||
        (!widget.hideOnScroll && !_effectiveShrink)) {
      if (_hideController.value != 0.0) {
        _hideController.value = 0.0;
      }
    }
  }

  @override
  void dispose() {
    _scrollController?.removeListener(_onScroll);
    _indicatorController.removeStatusListener(_onIndicatorStatusChanged);
    _indicatorController.dispose();
    _hideController.dispose();
    super.dispose();
  }

  void _updateScrollController() {
    _scrollController = widget.scrollController;
    _scrollController?.addListener(_onScroll);
  }

  void _unshrink() {
    if (_hideController.value > 0.0 ||
        _hideController.status == AnimationStatus.forward) {
      _lastUnshrinkTime = DateTime.now();
      _hideController.reverse();
    }
  }

  EdgeInsetsGeometry _getReducedMargin(
    EdgeInsetsGeometry margin,
    double factor,
  ) {
    if (margin is EdgeInsets) {
      return EdgeInsets.only(
        left: margin.left * factor,
        right: margin.right * factor,
        top: margin.top * factor,
        bottom: margin.bottom * factor,
      );
    } else if (margin is EdgeInsetsDirectional) {
      return EdgeInsetsDirectional.only(
        start: margin.start * factor,
        end: margin.end * factor,
        top: margin.top * factor,
        bottom: margin.bottom * factor,
      );
    }
    return margin;
  }

  void _onScroll() {
    if (_scrollController == null || _scrollController!.positions.length != 1) {
      return;
    }
    if (_lastUnshrinkTime != null &&
        DateTime.now().difference(_lastUnshrinkTime!) <
            const Duration(milliseconds: 500)) {
      return;
    }
    final position = _scrollController!.position;

    if (position.userScrollDirection == ScrollDirection.reverse) {
      if ((widget.hideOnScroll || _effectiveShrink) &&
          _hideController.status != AnimationStatus.forward &&
          _hideController.value < 1.0) {
        _hideController.forward();
      }
    } else if (position.userScrollDirection == ScrollDirection.forward ||
        position.pixels <= 0) {
      if (_hideController.status != AnimationStatus.reverse &&
          _hideController.value > 0.0) {
        _hideController.reverse();
      }
    }
  }

  void _animateTo(double targetPosition, {double? withVelocity}) {
    if ((_indicatorController.value - targetPosition).abs() <= 0.0001 &&
        !_indicatorController.isAnimating) {
      return;
    }
    _indicatorController.animateTo(targetPosition, withVelocity: withVelocity);
  }

  void _handleItemTap(int index) {
    _unshrink();
    HapticFeedback.selectionClick();
    if (_pendingTargetIndex != index) {
      setState(() => _pendingTargetIndex = index);
    }
    _animateTo(index.toDouble());
    if (index != widget.currentIndex) {
      widget.onTap(index);
    }
  }

  void _handleItemLongPress(int index) {
    _unshrink();
    if (index >= 0 && index < widget.items.length) {
      HapticFeedback.selectionClick();
      widget.items[index].onLongPress?.call();
      widget.onLongPress?.call(index);
    }
  }

  void _onDragStart(DragStartDetails details) {
    _unshrink();
    if (widget.items.isEmpty) return;
    _isDragging = true;
    _indicatorController.stop(canceled: true);
    _dragStartX = details.localPosition.dx;
    _dragStartPosition = _indicatorController.value;
    _lastHapticIndex = _dragStartPosition.round();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_isDragging || widget.items.isEmpty) return;
    final box =
        _itemsContainerKey.currentContext?.findRenderObject() as _RenderNixBar?;
    final totalWidth = (box != null && box.hasSize) ? box.size.width : 300.0;
    if (totalWidth <= 0.0) return;

    final itemCount = widget.items.length;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final deltaX = details.localPosition.dx - _dragStartX;
    final maxPos = (itemCount - 1).toDouble();

    double newPos;
    if (!widget.equalWidth && box != null && box._childRects.length == itemCount) {
      final startCenter = box.centerXAt(_dragStartPosition);
      final targetCenter = startCenter + deltaX;
      newPos = box.positionFromCenterX(targetCenter).clamp(0.0, maxPos);
    } else {
      final itemWidth = totalWidth / itemCount;
      if (itemWidth <= 0.0) return;
      final deltaPos = isRtl ? (-deltaX / itemWidth) : (deltaX / itemWidth);
      newPos = (_dragStartPosition + deltaPos).clamp(0.0, maxPos);
    }

    final closestIndex = newPos.round();
    if (closestIndex != _lastHapticIndex) {
      HapticFeedback.selectionClick();
      _lastHapticIndex = closestIndex;
    }

    _indicatorController.value = newPos;
    if (_dragActiveIndex != closestIndex) {
      setState(() {
        _dragActiveIndex = closestIndex;
      });
    }
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_isDragging) return;
    _isDragging = false;
    final itemCount = widget.items.length;
    if (itemCount == 0) return;

    final currentPos = _indicatorController.value;
    int targetIndex = currentPos.round().clamp(0, itemCount - 1);
    final velocity = details.primaryVelocity;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    if (velocity != null && velocity.abs() > 300) {
      final forward = isRtl ? velocity < 0 : velocity > 0;
      if (forward && targetIndex < itemCount - 1) {
        targetIndex = (currentPos.floor() + 1).clamp(0, itemCount - 1);
      } else if (!forward && targetIndex > 0) {
        targetIndex = (currentPos.ceil() - 1).clamp(0, itemCount - 1);
      }
    }

    if (_dragActiveIndex != null) {
      setState(() {
        _dragActiveIndex = null;
      });
    }

    final box =
        _itemsContainerKey.currentContext?.findRenderObject() as RenderBox?;
    final totalWidth = (box != null && box.hasSize) ? box.size.width : 300.0;
    final avgItemWidth = totalWidth > 0 ? totalWidth / itemCount : 60.0;
    final double? itemVelocity = velocity != null && avgItemWidth > 0
        ? ((isRtl ? -velocity : velocity) / avgItemWidth).clamp(-24.0, 24.0)
        : null;

    _pendingTargetIndex = targetIndex;
    _animateTo(targetIndex.toDouble(), withVelocity: itemVelocity);
    if (targetIndex != widget.currentIndex) {
      widget.onTap(targetIndex);
    }
  }

  void _onDragCancel() {
    _isDragging = false;
    if (_dragActiveIndex != null) {
      setState(() {
        _dragActiveIndex = null;
      });
    }
    _pendingTargetIndex = widget.currentIndex;
    _animateTo(widget.currentIndex.toDouble());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nixOverride = NixThemeData.maybeOverrideOf(context, theme);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final effectiveBlur = widget.blur > 0.0
        ? widget.blur
        : (widget.enableFrostedBlur ? 18.0 : 0.0);
    final isFrosted = effectiveBlur > 0.0;

    // Background color resolution:
    final baseSurface = nixOverride?.surfaceContainer ?? colors.surfaceContainer;
    final Color bg;
    if (widget.backgroundColor != null) {
      bg = widget.backgroundColor!;
    } else if (isFrosted) {
      bg = baseSurface.withValues(alpha: isDark ? 0.65 : 0.72);
    } else {
      bg = baseSurface;
    }

    final isTransparent = bg == Colors.transparent || bg.a == 0.0;
    final isTranslucent = isTransparent || bg.a < 1.0 || isFrosted;
    final effectiveElevation = isTranslucent ? 0.0 : widget.elevation;

    // Dim calculation:
    final bool isDimActive =
        widget.enableDim || (widget.dim != null && widget.dim! > 0);
    double effectiveDimAmount = 0.0;
    if (isDimActive) {
      if (widget.dim != null) {
        effectiveDimAmount = widget.dim!.clamp(0.0, 1.0);
      } else if (widget.adaptDim) {
        effectiveDimAmount = isDark ? 0.22 : 0.08;
      } else {
        effectiveDimAmount = 0.15;
      }
    }
    final Color effectiveDimColor = (widget.dimColor ?? Colors.black)
        .withValues(alpha: effectiveDimAmount);

    // Border:
    BorderSide effectiveBorderSide;
    if (widget.borderColor != null) {
      effectiveBorderSide = BorderSide(color: widget.borderColor!);
    } else if (isFrosted) {
      final highlightColor = isDark
          ? Colors.white.withValues(alpha: 0.14)
          : Colors.black.withValues(alpha: 0.08);
      effectiveBorderSide = BorderSide(color: highlightColor, width: 0.8);
    } else {
      effectiveBorderSide = BorderSide.none;
    }

    final resolvedPrimary = nixOverride?.primary ?? colors.primary;
    final activeFg = widget.selectedItemColor ?? resolvedPrimary;
    final inactiveFg = widget.unselectedItemColor ?? colors.onSurfaceVariant;

    // Adaptive Indicator Transparency:
    final baseIndColor = widget.indicatorColor ?? resolvedPrimary;
    Color indBg;
    if (widget.indicatorColor != null && !widget.adaptIndicatorTransparency) {
      indBg = widget.indicatorColor!;
    } else if (widget.indicatorColor != null &&
        widget.indicatorColor!.a < 1.0 &&
        !isFrosted &&
        !isTransparent) {
      indBg = widget.indicatorColor!;
    } else if (isFrosted) {
      // Frosted blur active: indicator adapts its alpha based on theme brightness, blur & dim
      final double baseAlpha = isDark ? 0.28 : 0.22;
      final double adaptedAlpha = (baseAlpha + (effectiveDimAmount * 0.15))
          .clamp(0.14, 0.48);
      indBg = baseIndColor.withValues(alpha: adaptedAlpha);
    } else if (isTranslucent) {
      // Translucent or transparent bar without blur:
      final double adaptedAlpha = (bg.a * 0.25 + 0.15).clamp(0.12, 0.40);
      indBg = baseIndColor.withValues(alpha: adaptedAlpha);
    } else {
      // Standard opaque bar default
      indBg = widget.indicatorColor ?? resolvedPrimary.withValues(alpha: 0.16);
    }

    final effectiveActiveIndex = widget.items.isEmpty
        ? -1
        : (_isDragging
              ? (_dragActiveIndex ?? _indicatorController.value.round()).clamp(
                  0,
                  widget.items.length - 1,
                )
              : (_pendingTargetIndex ?? widget.currentIndex).clamp(
                  0,
                  widget.items.length - 1,
                ));

    final effectiveMainAxisSize =
        widget.style == NixBottomBarStyle.separated &&
            widget.mainAxisSize == MainAxisSize.max
        ? MainAxisSize.min
        : widget.mainAxisSize;

    // 1. Navigation items layout with integrated sliding indicator:
    Widget itemsSection = RepaintBoundary(
      child: _NixBarLayout(
        key: _itemsContainerKey,
        mainAxisSize: effectiveMainAxisSize,
        equalWidth: widget.equalWidth,
        indicatorListenable: _indicatorController,
        indicatorColor: indBg,
        itemWidth: widget.itemWidth,
        barHeight: widget.height,
        children: [
          for (int i = 0; i < widget.items.length; i++)
            KeyedSubtree(
              key: ValueKey<int>(i),
              child: _buildItem(
                index: i,
                item: widget.items[i],
                isSelected: i == effectiveActiveIndex,
                activeColor: activeFg,
                inactiveColor: inactiveFg,
                onTap: () => _handleItemTap(i),
              ),
            ),
        ],
      ),
    );

    if (widget.enableGestureSliding) {
      itemsSection = GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragStart: _onDragStart,
        onHorizontalDragUpdate: _onDragUpdate,
        onHorizontalDragEnd: _onDragEnd,
        onHorizontalDragCancel: _onDragCancel,
        child: itemsSection,
      );
    }

    // 2. The main navigation bar stadium pill:
    final Widget navBarPill = _FrostedStadiumSurface(
      isFrosted: isFrosted,
      blur: effectiveBlur,
      color: bg,
      borderSide: effectiveBorderSide,
      elevation: effectiveElevation,
      isTransparent: isTransparent,
      dimAmount: effectiveDimAmount,
      dimColor: effectiveDimColor,
      child: Padding(padding: widget.padding, child: itemsSection),
    );

    // 3. Resolve separate companion side actions (beside the navigation bar on left or right):
    Widget? leftAction = widget.leading;
    Widget? rightAction = widget.trailing;

    if (widget.action != null) {
      if (widget.actionPosition == NixBarActionPosition.left) {
        leftAction ??= widget.action;
      } else {
        rightAction ??= widget.action;
      }
    }

    if (leftAction != null) {
      leftAction = _wrapAction(
        leftAction,
        isFrosted: isFrosted,
        effectiveBlur: effectiveBlur,
        bg: bg,
        effectiveBorderSide: effectiveBorderSide,
        effectiveDimColor: effectiveDimColor,
        effectiveDimAmount: effectiveDimAmount,
      );
    }

    if (rightAction != null) {
      rightAction = _wrapAction(
        rightAction,
        isFrosted: isFrosted,
        effectiveBlur: effectiveBlur,
        bg: bg,
        effectiveBorderSide: effectiveBorderSide,
        effectiveDimColor: effectiveDimColor,
        effectiveDimAmount: effectiveDimAmount,
      );
    }

    // 4. Assemble the complete floating bar group:
    Widget fullBar;
    if (widget.style == NixBottomBarStyle.separated) {
      if (leftAction != null && rightAction != null) {
        fullBar = Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.only(right: widget.actionSpacing),
              child: leftAction,
            ),
            Flexible(fit: FlexFit.loose, child: navBarPill),
            Padding(
              padding: EdgeInsets.only(left: widget.actionSpacing),
              child: rightAction,
            ),
          ],
        );
      } else if (rightAction != null) {
        // Navigation bar at BottomLeft, Action button at BottomRight!
        fullBar = Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(fit: FlexFit.loose, child: navBarPill),
            Padding(
              padding: EdgeInsets.only(left: widget.actionSpacing),
              child: rightAction,
            ),
          ],
        );
      } else if (leftAction != null) {
        // Action button at BottomLeft, Navigation bar at BottomRight!
        fullBar = Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.only(right: widget.actionSpacing),
              child: leftAction,
            ),
            Flexible(fit: FlexFit.loose, child: navBarPill),
          ],
        );
      } else {
        // No companion action: navigation bar pill hugs items at BottomLeft!
        fullBar = Align(alignment: Alignment.bottomLeft, child: navBarPill);
      }
    } else {
      if (leftAction == null && rightAction == null) {
        fullBar = navBarPill;
      } else {
        fullBar = Row(
          mainAxisSize: widget.mainAxisSize,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (leftAction != null)
              Padding(
                padding: EdgeInsets.only(right: widget.actionSpacing),
                child: leftAction,
              ),
            if (widget.mainAxisSize == MainAxisSize.max)
              Expanded(child: navBarPill)
            else
              Flexible(fit: FlexFit.loose, child: navBarPill),
            if (rightAction != null)
              Padding(
                padding: EdgeInsets.only(left: widget.actionSpacing),
                child: rightAction,
              ),
          ],
        );
      }
    }

    // Dynamic width constraint: ensures the floating bar maintains an elegant,
    // proportional width when an explicit maxWidth constraint is specified.
    final double? effectiveMaxWidth = widget.maxWidth;
    if (effectiveMaxWidth != null && effectiveMaxWidth.isFinite) {
      fullBar = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: effectiveMaxWidth),
        child: fullBar,
      );
    }

    // 5. When pressed anywhere while shrunk or hiding, unshrink back to normal size:
    fullBar = GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: _unshrink,
      child: fullBar,
    );

    // 6. Scroll to hide & shrink animations:
    if (widget.scrollController != null &&
        (widget.hideOnScroll || _effectiveShrink)) {
      final reducedMargin = _effectiveShrink
          ? _getReducedMargin(widget.margin, 0.65)
          : widget.margin;

      return AnimatedBuilder(
        animation: _hideController,
        child: RepaintBoundary(child: fullBar),
        builder: (context, child) {
          final t = _hideController.value.clamp(0.0, 1.0);
          final bool offstage = t == 1.0 && widget.hideOnScroll;

          final minScale = widget.shrinkScale.clamp(0.5, 1.0);
          final scale = _effectiveShrink ? (1.0 - ((1.0 - minScale) * t)) : 1.0;
          final translateY = widget.hideOnScroll ? (120.0 * t) : 0.0;
          final opacity = widget.hideOnScroll ? (1.0 - t).clamp(0.0, 1.0) : 1.0;

          final currentMargin = _effectiveShrink
              ? (EdgeInsetsGeometry.lerp(widget.margin, reducedMargin, t) ??
                    widget.margin)
              : widget.margin;

          return Offstage(
            offstage: offstage,
            child: SafeArea(
              bottom: true,
              child: Align(
                alignment: widget.alignment,
                heightFactor: 1.0,
                child: Padding(
                  padding: currentMargin,
                  child: Transform.translate(
                    offset: Offset(0, translateY),
                    child: Transform.scale(
                      scale: scale,
                      alignment: Alignment.bottomCenter,
                      child: opacity < 1.0
                          ? Opacity(opacity: opacity, child: child)
                          : child,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    return SafeArea(
      bottom: true,
      child: Align(
        alignment: widget.alignment,
        heightFactor: 1.0,
        child: Padding(padding: widget.margin, child: fullBar),
      ),
    );
  }

  Widget _wrapAction(
    Widget actionWidget, {
    required bool isFrosted,
    required double effectiveBlur,
    required Color bg,
    required BorderSide effectiveBorderSide,
    required Color effectiveDimColor,
    required double effectiveDimAmount,
  }) {
    if (actionWidget is NixBarActionButton) {
      return actionWidget;
    }

    if (!widget.blurAction) {
      return actionWidget;
    }

    if (!isFrosted && bg.a == 1.0 && effectiveDimAmount == 0) {
      return actionWidget;
    }

    final actionBg =
        widget.actionBackgroundColor ??
        (isFrosted ? bg : (bg.a < 1.0 ? bg : Colors.transparent));

    final actionBorder = widget.actionBorderColor != null
        ? BorderSide(color: widget.actionBorderColor!)
        : effectiveBorderSide;

    if ((isFrosted && effectiveBlur > 0) ||
        actionBg.a < 1.0 ||
        actionBorder != BorderSide.none ||
        effectiveDimAmount > 0) {
      return _FrostedStadiumSurface(
        isFrosted: isFrosted && effectiveBlur > 0,
        blur: effectiveBlur,
        color: actionBg,
        borderSide: actionBorder,
        elevation: 0.0,
        isTransparent: actionBg.a == 0.0,
        dimAmount: effectiveDimAmount,
        dimColor: effectiveDimColor,
        child: actionWidget,
      );
    }

    return actionWidget;
  }

  Widget _buildItem({
    required int index,
    required NixBottomBarItem item,
    required bool isSelected,
    required Color activeColor,
    required Color inactiveColor,
    required VoidCallback onTap,
  }) {
    final fg = isSelected ? activeColor : inactiveColor;
    final padding = item.padding ?? widget.itemPadding;

    Widget content;
    if (item.child != null) {
      Widget customChild = item.child!;
      if (item.badge != null) {
        customChild = Stack(
          clipBehavior: Clip.none,
          children: [
            customChild,
            Positioned(top: -3, right: -6, child: item.badge!),
          ],
        );
      }
      content = DefaultTextStyle(
        style: TextStyle(
          color: fg,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          fontSize: 12.0,
        ),
        child: IconTheme(
          data: IconThemeData(color: fg, size: 22.0),
          child: customChild,
        ),
      );
    } else {
      Widget? iconWidget;
      if (item.icon != null) {
        iconWidget = isSelected && item.activeIcon != null
            ? item.activeIcon!
            : item.icon!;
        if (item.badge != null) {
          iconWidget = Stack(
            clipBehavior: Clip.none,
            children: [
              iconWidget,
              Positioned(top: -3, right: -6, child: item.badge!),
            ],
          );
        }
      }

      final hasIcon = iconWidget != null;
      final canShowLabel =
          item.label != null &&
          widget.labelBehavior != NixNavigationLabelBehavior.alwaysHide;
      final showLabel =
          canShowLabel &&
          (widget.labelBehavior == NixNavigationLabelBehavior.alwaysShow ||
              isSelected);

      if (hasIcon && showLabel) {
        // Label placed UNDER the icon
        content = Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            IconTheme(
              data: IconThemeData(color: fg, size: 22.0),
              child: iconWidget,
            ),
            const SizedBox(height: 3.0),
            Text(
              item.label!,
              style: TextStyle(
                color: fg,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 11.5,
                height: 1.1,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        );
      } else if (hasIcon) {
        // ONLY ICON (no label)
        content = IconTheme(
          data: IconThemeData(color: fg, size: 24.0),
          child: iconWidget,
        );
      } else if (item.label != null) {
        // ONLY TEXT (if text is used, no extra icon or duplicate label)
        content = Text(
          item.label!,
          style: TextStyle(
            color: fg,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 13.5,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      } else {
        content = const SizedBox.shrink();
      }
    }

    // Compute dynamic width constraint based on child content type (icon+text, icon only, text only):
    double minItemWidth = 58.0;
    if (item.child != null) {
      minItemWidth = 64.0;
    } else {
      final hasIcon = item.icon != null;
      final canShowLabel =
          item.label != null &&
          widget.labelBehavior != NixNavigationLabelBehavior.alwaysHide;
      if (hasIcon && canShowLabel) {
        // Icon + Text: dynamic width proportional to label length with comfortable breathing room
        final labelLen = item.label!.length;
        minItemWidth = math.max(76.0, labelLen * 8.0 + 32.0);
      } else if (!hasIcon && item.label != null) {
        // Text only: dynamic width proportional to label text
        final labelLen = item.label!.length;
        minItemWidth = math.max(72.0, labelLen * 8.5 + 32.0);
      } else if (hasIcon) {
        // Icon only: comfortable touch target
        minItemWidth = 58.0;
      }
    }

    final hasLongPress = item.onLongPress != null || widget.onLongPress != null;

    // Pure gesture detector with no InkWell press/ripple effect:
    Widget itemWidget = ConstrainedBox(
      constraints: BoxConstraints(minWidth: minItemWidth),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: hasLongPress ? () => _handleItemLongPress(index) : null,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            padding: padding,
            child: Center(widthFactor: 1.0, heightFactor: 1.0, child: content),
          ),
        ),
      ),
    );

    if (item.tooltip != null) {
      itemWidget = Tooltip(
        message: item.tooltip!,
        triggerMode: hasLongPress
            ? TooltipTriggerMode.manual
            : TooltipTriggerMode.longPress,
        child: itemWidget,
      );
    }

    return itemWidget;
  }
}

/// Multi-child layout widget that arranges navigation items and paints the sliding indicator.
class _NixBarLayout extends MultiChildRenderObjectWidget {
  const _NixBarLayout({
    super.key,
    required super.children,
    required this.mainAxisSize,
    required this.equalWidth,
    required this.indicatorListenable,
    required this.indicatorColor,
    this.itemWidth,
    this.barHeight,
  });

  final MainAxisSize mainAxisSize;
  final bool equalWidth;
  final ValueListenable<double> indicatorListenable;
  final Color indicatorColor;
  final double? itemWidth;
  final double? barHeight;

  @override
  _RenderNixBar createRenderObject(BuildContext context) {
    return _RenderNixBar(
      mainAxisSize: mainAxisSize,
      equalWidth: equalWidth,
      indicatorListenable: indicatorListenable,
      indicatorColor: indicatorColor,
      itemWidth: itemWidth,
      barHeight: barHeight,
      textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
    );
  }

  @override
  void updateRenderObject(BuildContext context, _RenderNixBar renderObject) {
    renderObject
      ..mainAxisSize = mainAxisSize
      ..equalWidth = equalWidth
      ..indicatorListenable = indicatorListenable
      ..indicatorColor = indicatorColor
      ..itemWidth = itemWidth
      ..barHeight = barHeight
      ..textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
  }
}

class _NixBarParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderNixBar extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _NixBarParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _NixBarParentData> {
  _RenderNixBar({
    required this._mainAxisSize,
    this._itemWidth,
    required this._equalWidth,
    required this._indicatorListenable,
    required this._indicatorColor,
    this._barHeight,
    required this._textDirection,
  });

  final Paint _indicatorPaint = Paint()..style = PaintingStyle.fill;

  MainAxisSize get mainAxisSize => _mainAxisSize;
  MainAxisSize _mainAxisSize;
  set mainAxisSize(MainAxisSize value) {
    if (_mainAxisSize == value) return;
    _mainAxisSize = value;
    markNeedsLayout();
  }

  double? get itemWidth => _itemWidth;
  double? _itemWidth;
  set itemWidth(double? value) {
    if (_itemWidth == value) return;
    _itemWidth = value;
    markNeedsLayout();
  }

  bool get equalWidth => _equalWidth;
  bool _equalWidth;
  set equalWidth(bool value) {
    if (_equalWidth == value) return;
    _equalWidth = value;
    markNeedsLayout();
  }

  ValueListenable<double> get indicatorListenable => _indicatorListenable;
  ValueListenable<double> _indicatorListenable;
  set indicatorListenable(ValueListenable<double> value) {
    if (_indicatorListenable == value) return;
    if (attached) {
      _indicatorListenable.removeListener(markNeedsPaint);
    }
    _indicatorListenable = value;
    if (attached) {
      _indicatorListenable.addListener(markNeedsPaint);
    }
    markNeedsPaint();
  }

  Color get indicatorColor => _indicatorColor;
  Color _indicatorColor;
  set indicatorColor(Color value) {
    if (_indicatorColor == value) return;
    _indicatorColor = value;
    markNeedsPaint();
  }

  double? get barHeight => _barHeight;
  double? _barHeight;
  set barHeight(double? value) {
    if (_barHeight == value) return;
    _barHeight = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  final List<Rect> _childRects = [];

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _indicatorListenable.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _indicatorListenable.removeListener(markNeedsPaint);
    super.detach();
  }

  double centerXAt(double position) {
    if (_childRects.isEmpty) return 0.0;
    final clamped = position.clamp(0.0, (_childRects.length - 1).toDouble());
    final idxA = clamped.floor();
    final idxB = clamped.ceil();
    final t = clamped - idxA;
    final rA = _childRects[idxA];
    final rB = _childRects[idxB];
    return ui.lerpDouble(rA.center.dx, rB.center.dx, t) ?? rA.center.dx;
  }

  double positionFromCenterX(double targetX) {
    if (_childRects.length <= 1) return 0.0;
    for (int i = 0; i < _childRects.length - 1; i++) {
      final c0 = _childRects[i].center.dx;
      final c1 = _childRects[i + 1].center.dx;
      final bool between = _textDirection == TextDirection.rtl
          ? (targetX <= c0 && targetX >= c1)
          : (targetX >= c0 && targetX <= c1);
      if (between) {
        final span = (c1 - c0).abs();
        if (span <= 0.001) return i.toDouble();
        return i + ((targetX - c0).abs() / span);
      }
    }
    final firstC = _childRects.first.center.dx;
    final lastC = _childRects.last.center.dx;
    if (_textDirection == TextDirection.rtl) {
      return targetX >= firstC ? 0.0 : (_childRects.length - 1).toDouble();
    }
    return targetX <= firstC
        ? 0.0
        : (targetX >= lastC ? (_childRects.length - 1).toDouble() : 0.0);
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _NixBarParentData) {
      child.parentData = _NixBarParentData();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    if (childCount == 0) return 0.0;
    if (_itemWidth != null) return _itemWidth! * childCount;
    if (_equalWidth) {
      double maxMin = 0.0;
      RenderBox? child = firstChild;
      while (child != null) {
        final childParentData = child.parentData! as _NixBarParentData;
        maxMin = math.max(maxMin, child.getMinIntrinsicWidth(height));
        child = childParentData.nextSibling;
      }
      return maxMin * childCount;
    } else {
      double total = 0.0;
      RenderBox? child = firstChild;
      while (child != null) {
        final childParentData = child.parentData! as _NixBarParentData;
        total += child.getMinIntrinsicWidth(height);
        child = childParentData.nextSibling;
      }
      return total;
    }
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    if (childCount == 0) return 0.0;
    if (_itemWidth != null) return _itemWidth! * childCount;
    if (_equalWidth) {
      double maxMax = 0.0;
      RenderBox? child = firstChild;
      while (child != null) {
        final childParentData = child.parentData! as _NixBarParentData;
        maxMax = math.max(maxMax, child.getMaxIntrinsicWidth(height));
        child = childParentData.nextSibling;
      }
      return maxMax * childCount;
    } else {
      double total = 0.0;
      RenderBox? child = firstChild;
      while (child != null) {
        final childParentData = child.parentData! as _NixBarParentData;
        total += child.getMaxIntrinsicWidth(height);
        child = childParentData.nextSibling;
      }
      return total;
    }
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    if (childCount == 0) return 0.0;
    if (_barHeight != null) return _barHeight!;
    final childW = _equalWidth ? (width / childCount) : width;
    double maxMinH = 0.0;
    RenderBox? child = firstChild;
    while (child != null) {
      final childParentData = child.parentData! as _NixBarParentData;
      maxMinH = math.max(maxMinH, child.getMinIntrinsicHeight(childW));
      child = childParentData.nextSibling;
    }
    return maxMinH;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    if (childCount == 0) return 0.0;
    if (_barHeight != null) return _barHeight!;
    final childW = _equalWidth ? (width / childCount) : width;
    double maxMaxH = 0.0;
    RenderBox? child = firstChild;
    while (child != null) {
      final childParentData = child.parentData! as _NixBarParentData;
      maxMaxH = math.max(maxMaxH, child.getMaxIntrinsicHeight(childW));
      child = childParentData.nextSibling;
    }
    return maxMaxH;
  }

  double _computeBarHeight(BoxConstraints constraints) {
    double maxHeight = _barHeight ?? 0.0;
    if (_barHeight == null) {
      RenderBox? child = firstChild;
      while (child != null) {
        final h = child.getMaxIntrinsicHeight(double.infinity);
        if (h.isFinite && h > maxHeight) maxHeight = h;
        child = (child.parentData! as _NixBarParentData).nextSibling;
      }
      if (constraints.hasBoundedHeight) {
        maxHeight = math.min(maxHeight, constraints.maxHeight);
      }
      maxHeight = math.max(maxHeight, constraints.minHeight);
      maxHeight = math.max(maxHeight, 40.0);
    }
    return maxHeight;
  }

  double _computeEqualChildWidth(
    BoxConstraints constraints,
    double maxHeight,
  ) {
    double childWidth;
    if (_itemWidth != null) {
      childWidth = _itemWidth!;
    } else if (constraints.hasBoundedWidth &&
        _mainAxisSize == MainAxisSize.max) {
      childWidth = constraints.maxWidth / childCount;
    } else {
      double maxIntrinsic = constraints.minWidth / childCount;
      RenderBox? child = firstChild;
      while (child != null) {
        final w = child.getMaxIntrinsicWidth(maxHeight);
        if (w.isFinite && w > maxIntrinsic) maxIntrinsic = w;
        child = (child.parentData! as _NixBarParentData).nextSibling;
      }
      if (maxIntrinsic < 56.0) maxIntrinsic = 56.0;
      if (constraints.hasBoundedWidth) {
        childWidth = math.min(
          maxIntrinsic,
          constraints.maxWidth / childCount,
        );
      } else {
        childWidth = maxIntrinsic;
      }
    }
    childWidth = math.max(childWidth, constraints.minWidth / childCount);
    return math.max(0.0, childWidth);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    if (childCount == 0) return constraints.constrain(Size.zero);

    final maxHeight = _computeBarHeight(constraints);
    if (_equalWidth) {
      final childWidth = _computeEqualChildWidth(constraints, maxHeight);
      return constraints.constrain(Size(childWidth * childCount, maxHeight));
    }

    double totalWidth = 0.0;
    RenderBox? child = firstChild;
    while (child != null) {
      final double remaining = constraints.hasBoundedWidth
          ? math.max(0.0, constraints.maxWidth - totalWidth)
          : double.infinity;
      final childSize = child.getDryLayout(
        BoxConstraints(
          minWidth: 0.0,
          maxWidth: remaining,
          minHeight: maxHeight,
          maxHeight: maxHeight,
        ),
      );
      totalWidth += childSize.width;
      child = (child.parentData! as _NixBarParentData).nextSibling;
    }
    return constraints.constrain(Size(totalWidth, maxHeight));
  }

  @override
  void performLayout() {
    _childRects.clear();
    if (childCount == 0) {
      size = constraints.constrain(Size.zero);
      return;
    }

    final maxHeight = _computeBarHeight(constraints);

    if (_equalWidth) {
      final childWidth = _computeEqualChildWidth(constraints, maxHeight);
      final childConstraints = BoxConstraints.tightFor(
        width: childWidth,
        height: maxHeight,
      );

      RenderBox? child = firstChild;
      while (child != null) {
        child.layout(childConstraints, parentUsesSize: true);
        child = (child.parentData! as _NixBarParentData).nextSibling;
      }

      final totalW = childWidth * childCount;
      size = constraints.constrain(Size(totalW, maxHeight));

      final double slotWidth = size.width / childCount;
      double start = _textDirection == TextDirection.rtl
          ? size.width - slotWidth
          : 0.0;

      child = firstChild;
      while (child != null) {
        final childParentData = child.parentData! as _NixBarParentData;
        childParentData.offset = Offset(start, 0.0);
        _childRects.add(Rect.fromLTWH(start, 0.0, slotWidth, maxHeight));
        start += _textDirection == TextDirection.rtl ? -slotWidth : slotWidth;
        child = childParentData.nextSibling;
      }
    } else {
      double totalWidth = 0.0;
      RenderBox? child = firstChild;
      while (child != null) {
        final double remaining = constraints.hasBoundedWidth
            ? math.max(0.0, constraints.maxWidth - totalWidth)
            : double.infinity;
        final childConstraints = BoxConstraints(
          minWidth: 0.0,
          maxWidth: remaining,
          minHeight: maxHeight,
          maxHeight: maxHeight,
        );
        child.layout(childConstraints, parentUsesSize: true);
        totalWidth += child.size.width;
        child = (child.parentData! as _NixBarParentData).nextSibling;
      }

      size = constraints.constrain(Size(totalWidth, maxHeight));

      double start = 0.0;
      if (_textDirection == TextDirection.rtl) {
        start = size.width;
        child = firstChild;
        while (child != null) {
          final childParentData = child.parentData! as _NixBarParentData;
          start -= child.size.width;
          childParentData.offset = Offset(start, 0.0);
          _childRects.add(
            Rect.fromLTWH(start, 0.0, child.size.width, maxHeight),
          );
          child = childParentData.nextSibling;
        }
      } else {
        child = firstChild;
        while (child != null) {
          final childParentData = child.parentData! as _NixBarParentData;
          childParentData.offset = Offset(start, 0.0);
          _childRects.add(
            Rect.fromLTWH(start, 0.0, child.size.width, maxHeight),
          );
          start += child.size.width;
          child = childParentData.nextSibling;
        }
      }
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (childCount > 0 &&
        _indicatorColor.a > 0 &&
        _childRects.isNotEmpty &&
        size.height > 0) {
      Rect indRect;
      final clampedPos = _indicatorListenable.value.clamp(
        0.0,
        (childCount - 1).toDouble(),
      );

      if (_equalWidth) {
        final childWidth = size.width / childCount;
        final indLeft = _textDirection == TextDirection.rtl
            ? (size.width - (clampedPos + 1.0) * childWidth)
            : (clampedPos * childWidth);
        indRect = Rect.fromLTWH(
          offset.dx + indLeft,
          offset.dy,
          childWidth,
          size.height,
        );
      } else {
        final idxA = clampedPos.floor().clamp(0, _childRects.length - 1);
        final idxB = clampedPos.ceil().clamp(0, _childRects.length - 1);
        final t = clampedPos - idxA;
        final rA = _childRects[idxA];
        final rB = _childRects[idxB];
        final left = ui.lerpDouble(rA.left, rB.left, t) ?? rA.left;
        final width = ui.lerpDouble(rA.width, rB.width, t) ?? rA.width;
        indRect = Rect.fromLTWH(
          offset.dx + left,
          offset.dy,
          width,
          size.height,
        );
      }

      final rrect = RRect.fromRectAndRadius(
        indRect,
        Radius.circular(size.height / 2),
      );
      _indicatorPaint.color = _indicatorColor;
      context.canvas.drawRRect(rrect, _indicatorPaint);
    }

    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }
}
