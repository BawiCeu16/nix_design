import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:motor/motor.dart';

import '../../theme/nix_motion.dart';
import '../../theme/nix_theme_data.dart';
import '../common/nix_motion_widgets.dart';
import 'nix_list_physics.dart';
import 'nix_swipe_action.dart';
import 'nix_swipe_action_button.dart';

/// Communication scope between [NixListView] and its descendant [NixListItem]s.
class NixListScope extends InheritedWidget {
  const NixListScope({
    super.key,
    required this.index,
    required this.totalCount,
    required this.isSelected,
    required this.isSelectable,
    required this.isPlaying,
    required this.prevDetached,
    required this.nextDetached,
    this.prevSameState = false,
    this.nextSameState = false,
    this.squishTopReach = 0.0,
    this.squishBottomReach = 0.0,
    this.displacementOffsetY = 0.0,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.swipePullOffsetX = 0.0,
    this.swipePullOffsetY = 0.0,
    this.swipePullScaleY = 1.0,
    required this.isDragged,
    required this.isReordering,
    this.startItemDragReorder,
    this.onStartReorder,
    this.onStartDelayedReorder,
    required this.onCancelReorder,
    this.onSwipeUpdate,
    this.onSwipeEnd,
    this.onItemDismissed,
    this.onItemSelect,
    this.onActionOpenChanged,
    this.swipeMode = NixSwipeMode.dismiss,
    this.swipeDirection = NixSwipeDirection.both,
    this.actionButtonWidthRatio = 2.0 / 3.0,
    this.swipePullLimit,
    this.swipeOverPullLimit = 84.0,
    this.buildDefaultDragHandles = false,
    this.canReorderHandle = false,
    this.outerItemRadius,
    required super.child,
  });

  final int index;
  final int totalCount;
  final bool isSelected;
  final bool isSelectable;
  final bool isPlaying;
  final bool prevDetached;
  final bool nextDetached;
  final bool prevSameState;
  final bool nextSameState;
  final double squishTopReach;
  final double squishBottomReach;
  final double displacementOffsetY;
  final double scaleX;
  final double scaleY;
  final double swipePullOffsetX;
  final double swipePullOffsetY;
  final double swipePullScaleY;
  final bool isDragged;
  final bool isReordering;
  final void Function({
    required int index,
    required PointerDownEvent event,
    required MultiDragGestureRecognizer recognizer,
  })?
  startItemDragReorder;
  final void Function(int index, PointerDownEvent event)? onStartReorder;
  final void Function(int index, PointerDownEvent event)? onStartDelayedReorder;
  final VoidCallback? onCancelReorder;
  final void Function(int index, double offset)? onSwipeUpdate;
  final void Function(int index)? onSwipeEnd;
  final void Function(int index)? onItemDismissed;
  final void Function(int index, bool selected)? onItemSelect;
  final void Function(int index, bool isOpen)? onActionOpenChanged;
  final NixSwipeMode swipeMode;
  final NixSwipeDirection swipeDirection;
  final double actionButtonWidthRatio;
  final double? swipePullLimit;
  final double swipeOverPullLimit;
  final bool buildDefaultDragHandles;
  final bool canReorderHandle;
  final double? outerItemRadius;

  static NixListScope? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<NixListScope>();
  }

  @override
  bool updateShouldNotify(NixListScope oldWidget) {
    return index != oldWidget.index ||
        totalCount != oldWidget.totalCount ||
        isSelected != oldWidget.isSelected ||
        isSelectable != oldWidget.isSelectable ||
        isPlaying != oldWidget.isPlaying ||
        prevDetached != oldWidget.prevDetached ||
        nextDetached != oldWidget.nextDetached ||
        prevSameState != oldWidget.prevSameState ||
        nextSameState != oldWidget.nextSameState ||
        squishTopReach != oldWidget.squishTopReach ||
        squishBottomReach != oldWidget.squishBottomReach ||
        displacementOffsetY != oldWidget.displacementOffsetY ||
        scaleX != oldWidget.scaleX ||
        scaleY != oldWidget.scaleY ||
        swipePullOffsetX != oldWidget.swipePullOffsetX ||
        swipePullOffsetY != oldWidget.swipePullOffsetY ||
        swipePullScaleY != oldWidget.swipePullScaleY ||
        isDragged != oldWidget.isDragged ||
        isReordering != oldWidget.isReordering ||
        swipeMode != oldWidget.swipeMode ||
        swipeDirection != oldWidget.swipeDirection ||
        actionButtonWidthRatio != oldWidget.actionButtonWidthRatio ||
        swipePullLimit != oldWidget.swipePullLimit ||
        swipeOverPullLimit != oldWidget.swipeOverPullLimit ||
        buildDefaultDragHandles != oldWidget.buildDefaultDragHandles ||
        canReorderHandle != oldWidget.canReorderHandle ||
        outerItemRadius != oldWidget.outerItemRadius ||
        onActionOpenChanged != oldWidget.onActionOpenChanged;
  }
}

/// Internal communication between [NixListItem] and its child [NixReorderDragListener]s.
class _NixItemInternalScope extends InheritedWidget {
  const _NixItemInternalScope({
    required this.onHandlePointerDown,
    required this.onHandlePointerUp,
    required super.child,
  });

  final VoidCallback onHandlePointerDown;
  final VoidCallback onHandlePointerUp;

  static _NixItemInternalScope? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_NixItemInternalScope>();
  }

  @override
  bool updateShouldNotify(_NixItemInternalScope oldWidget) => false;
}

/// An immediate drag listener widget modeled after Flutter's native [ReorderableDragStartListener].
///
/// Wrap any custom icon or widget with this to allow immediate drag-to-reorder on pointer down.
class NixReorderDragListener extends StatelessWidget {
  /// Creates a [NixReorderDragListener].
  const NixReorderDragListener({
    super.key,
    required this.child,
    this.index,
    this.enabled = true,
  });

  /// The widget for which dragging should initiate on pointer down.
  final Widget child;

  /// The index of the associated item in the list. If null, resolves from the enclosing [NixListScope].
  final int? index;

  /// Whether drag reordering is enabled.
  final bool enabled;

  @protected
  MultiDragGestureRecognizer createRecognizer() {
    return ImmediateMultiDragGestureRecognizer(debugOwner: this);
  }

  void _startDragging(BuildContext context, PointerDownEvent event) {
    final scope = NixListScope.of(context);
    final targetIndex = index ?? scope?.index;
    if (targetIndex == null) return;
    if (scope?.startItemDragReorder != null) {
      final gestureSettings = MediaQuery.maybeGestureSettingsOf(context);
      final recognizer = createRecognizer()..gestureSettings = gestureSettings;
      scope!.startItemDragReorder!(
        index: targetIndex,
        event: event,
        recognizer: recognizer,
      );
    } else {
      scope?.onStartReorder?.call(targetIndex, event);
    }
  }

  @override
  Widget build(BuildContext context) {
    final internalScope = _NixItemInternalScope.of(context);

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) {
        if (this is! NixReorderDelayedDragListener) {
          internalScope?.onHandlePointerDown();
        }
        if (enabled) {
          _startDragging(context, event);
        }
      },
      onPointerUp: (_) {
        if (this is! NixReorderDelayedDragListener) {
          internalScope?.onHandlePointerUp();
        }
      },
      onPointerCancel: (_) {
        if (this is! NixReorderDelayedDragListener) {
          internalScope?.onHandlePointerUp();
        }
      },
      child: child,
    );
  }
}

/// A delayed drag listener widget modeled after Flutter's native [ReorderableDelayedDragStartListener].
///
/// Wrap any custom widget with this to allow drag-to-reorder after a long-press.
class NixReorderDelayedDragListener extends NixReorderDragListener {
  /// Creates a [NixReorderDelayedDragListener].
  const NixReorderDelayedDragListener({
    super.key,
    required super.child,
    super.index,
    super.enabled,
    this.delay = const Duration(milliseconds: 200),
  });

  /// The duration of the long press required to start the drag.
  final Duration delay;

  @override
  MultiDragGestureRecognizer createRecognizer() {
    return DelayedMultiDragGestureRecognizer(delay: delay, debugOwner: this);
  }
}

/// An ergonomic reorder handle widget for [NixListItem].
///
/// Place this in [NixListItem.trailing] or [NixListItem.leading] to allow
/// immediate drag-to-reorder on pointer down. Developers can supply any custom
/// icon (e.g. `Icons.drag_indicator`, `Icons.reorder`, etc.) or arbitrary widget via [child].
class NixReorderHandle extends StatelessWidget {
  /// Creates a [NixReorderHandle].
  ///
  /// Developers can customize the appearance by providing [icon] or a full [child] widget.
  const NixReorderHandle({
    super.key,
    this.icon,
    this.child,
    this.index,
    this.enabled = true,
    this.padding = const EdgeInsets.all(8.0),
  });

  /// Optional custom icon widget. Defaults to [Icons.drag_handle_rounded]
  /// if both [icon] and [child] are null.
  final Widget? icon;

  /// Optional custom child widget that completely overrides the handle representation.
  final Widget? child;

  /// Optional item index. If null, automatically resolves from the enclosing [NixListScope].
  final int? index;

  /// Whether this handle is active.
  final bool enabled;

  /// Touch padding around the handle.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final Widget handleContent =
        child ??
        IconTheme(
          data: IconThemeData(
            color: Theme.of(
              context,
            ).colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
            size: 20.0,
          ),
          child: icon ?? const Icon(Icons.drag_handle_rounded),
        );

    return NixReorderDragListener(
      index: index,
      enabled: enabled,
      child: Padding(padding: padding, child: handleContent),
    );
  }
}

/// A premium, interactive list item designed for [NixListView].
///
/// Features:
/// - **Dynamic Segmented Corner Radii**: Seamlessly fits into 16px container
///   with 12px outer corners, 6px inner/neighbor corners, and dynamically morphs
///   into an isolated 14px card when selected, active, playing, or swiped.
/// - **Swipe Mode & Direction**: Supports full swipe-to-dismiss (Gmail style)
///   as well as action buttons reveal mode (Primary: Share, Archive; Secondary: Collaborator, Edit).
/// - **Direction Filtering**: Restrict swipe to Both, RightOnly, LeftOnly, or Disabled.
/// - **Independent Left/Right Dismiss**: Supports different actions, colors,
///   icons, and thresholds for left and right swipes.
/// - **Multi-Select & Active/Playing States**: Supports batch selection mode
///   and active track states with dynamic segmented corner morphing.
class NixListItem extends StatefulWidget {
  /// Creates a standard [NixListItem].
  const NixListItem({
    super.key,
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.enabled = true,
    this.isSelected = false,
    this.isSelectable = false,
    this.onSelectionChanged,
    this.isPlaying = false,
    this.isActive = false,
    this.canReorder = true,
    this.onSwipeRight,
    this.onSwipeLeft,
    this.confirmSwipeRight,
    this.confirmSwipeLeft,
    this.leftAction,
    this.rightAction,
    this.primaryActions,
    this.secondaryActions,
    this.swipeMode,
    this.swipeDirection,
    this.actionButtonWidthRatio,
    this.swipePullLimit,
    this.swipeOverPullLimit,
    this.backgroundColor,
    this.selectedBackgroundColor,
    this.activeBackgroundColor,
    this.borderRadius,
    this.selectedBorderRadius,
    this.activeBorderRadius,
    this.border,
    this.selectedBorder,
    this.activeBorder,
    this.elevation,
    this.selectedElevation,
    this.activeElevation,
    this.padding = const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
    this.contentPadding,
    this.splashColor,
    this.highlightColor,
    this.hoverColor,
    this.child,
    this.reorderHandle,
    this.customEqualizer,
    this.showEqualizerWhenPlaying = true,
    this.showSelectionIndicator = true,
  });

  /// Creates a [NixListItem] styled with Gmail's signature swipe presets:
  /// - Green archive background on swipe right (start-to-end) with centered archive icon.
  /// - Red delete background on swipe left (end-to-start) with centered delete icon.
  /// - Full swipe-to-dismiss mode sliding all the way through and collapsing.
  factory NixListItem.gmailStyle({
    Key? key,
    Widget? leading,
    Widget? title,
    Widget? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    VoidCallback? onLongPress,
    bool enabled = true,
    bool isSelected = false,
    bool isSelectable = false,
    ValueChanged<bool>? onSelectionChanged,
    bool isPlaying = false,
    bool isActive = false,
    bool canReorder = true,
    VoidCallback? onSwipeRight,
    VoidCallback? onSwipeLeft,
    VoidCallback? onArchive,
    VoidCallback? onDelete,
    Future<bool> Function()? confirmSwipeRight,
    Future<bool> Function()? confirmSwipeLeft,
    Future<bool> Function()? confirmArchive,
    Future<bool> Function()? confirmDelete,
    Widget? swipeRightIcon,
    Widget? swipeLeftIcon,
    Widget? swipeRightLabel,
    Widget? swipeLeftLabel,
    Color? swipeRightColor,
    Color? swipeLeftColor,
    Color? swipeRightForegroundColor,
    Color? swipeLeftForegroundColor,
    NixSwipeDirection? swipeDirection,
    Color? backgroundColor,
    Color? selectedBackgroundColor,
    Color? activeBackgroundColor,
    BorderRadius? borderRadius,
    BorderRadius? selectedBorderRadius,
    BorderRadius? activeBorderRadius,
    BoxBorder? border,
    BoxBorder? selectedBorder,
    BoxBorder? activeBorder,
    double? elevation,
    double? selectedElevation,
    double? activeElevation,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
      horizontal: 16.0,
      vertical: 12.0,
    ),
    EdgeInsetsGeometry? contentPadding,
    Color? splashColor,
    Color? highlightColor,
    Color? hoverColor,
    Widget? child,
    Widget? reorderHandle,
    Widget? customEqualizer,
    bool showEqualizerWhenPlaying = true,
    bool showSelectionIndicator = true,
  }) {
    final effectiveSwipeRight = onSwipeRight ?? onArchive;
    final effectiveSwipeLeft = onSwipeLeft ?? onDelete;
    final effectiveConfirmRight = confirmSwipeRight ?? confirmArchive;
    final effectiveConfirmLeft = confirmSwipeLeft ?? confirmDelete;

    return NixListItem(
      key: key,
      leading: leading,
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      onTap: onTap,
      onLongPress: onLongPress,
      enabled: enabled,
      isSelected: isSelected,
      isSelectable: isSelectable,
      onSelectionChanged: onSelectionChanged,
      isPlaying: isPlaying,
      isActive: isActive,
      canReorder: canReorder,
      swipeMode: NixSwipeMode.dismiss,
      swipeDirection: swipeDirection,
      leftAction: NixSwipeAction.gmailArchive(
        onTriggered: effectiveSwipeRight,
        confirmDismiss: effectiveConfirmRight,
        icon: swipeRightIcon,
        label: swipeRightLabel,
        backgroundColor: swipeRightColor,
        foregroundColor: swipeRightForegroundColor,
      ),
      rightAction: NixSwipeAction.gmailDelete(
        onTriggered: effectiveSwipeLeft,
        confirmDismiss: effectiveConfirmLeft,
        icon: swipeLeftIcon,
        label: swipeLeftLabel,
        backgroundColor: swipeLeftColor,
        foregroundColor: swipeLeftForegroundColor,
      ),
      backgroundColor: backgroundColor,
      selectedBackgroundColor: selectedBackgroundColor,
      activeBackgroundColor: activeBackgroundColor,
      borderRadius: borderRadius,
      selectedBorderRadius: selectedBorderRadius,
      activeBorderRadius: activeBorderRadius,
      border: border,
      selectedBorder: selectedBorder,
      activeBorder: activeBorder,
      elevation: elevation,
      selectedElevation: selectedElevation,
      activeElevation: activeElevation,
      padding: padding,
      contentPadding: contentPadding,
      splashColor: splashColor,
      highlightColor: highlightColor,
      hoverColor: hoverColor,
      reorderHandle: reorderHandle,
      customEqualizer: customEqualizer,
      showEqualizerWhenPlaying: showEqualizerWhenPlaying,
      showSelectionIndicator: showSelectionIndicator,
      child: child,
    );
  }

  /// Widget placed at the start of the item (e.g. icon, avatar, checkbox).
  final Widget? leading;

  /// Primary text or widget.
  final Widget? title;

  /// Secondary descriptive text or widget.
  final Widget? subtitle;

  /// Widget placed at the end of the item (e.g. trailing action, chevron, duration).
  final Widget? trailing;

  /// Called when the item is tapped.
  final VoidCallback? onTap;

  /// Called when the item is pressed and held.
  final VoidCallback? onLongPress;

  /// Whether the item is interactive.
  final bool enabled;

  /// Whether this item is currently selected in a selection mode.
  final bool isSelected;

  /// Whether selection mode is enabled for this item.
  final bool isSelectable;

  /// Called when the selection state is toggled.
  final ValueChanged<bool>? onSelectionChanged;

  /// Whether this item represents an active playing track or media item.
  final bool isPlaying;

  /// Alias for active highlight state.
  final bool isActive;

  /// Whether this item can be reordered in a reorderable [NixListView].
  /// Defaults to true. If false, reordering is completely disabled for this item.
  final bool canReorder;

  /// Callback invoked on swipe right (start-to-end swipe).
  ///
  /// Convenience alternative to providing [leftAction].
  final VoidCallback? onSwipeRight;

  /// Callback invoked on swipe left (end-to-start swipe).
  ///
  /// Convenience alternative to providing [rightAction].
  final VoidCallback? onSwipeLeft;

  /// Optional confirmation callback for [onSwipeRight].
  final Future<bool> Function()? confirmSwipeRight;

  /// Optional confirmation callback for [onSwipeLeft].
  final Future<bool> Function()? confirmSwipeLeft;

  /// Independent action triggered by swiping right (from left edge).
  ///
  /// Convenience property alias for a single [primaryActions] item.
  final NixSwipeAction? leftAction;

  /// Independent action triggered by swiping left (from right edge).
  ///
  /// Convenience property alias for a single [secondaryActions] item.
  final NixSwipeAction? rightAction;

  /// List of swipe actions revealed when swiping right (start-to-end).
  ///
  /// Commonly used for Primary Actions such as Share or Archive.
  final List<NixSwipeAction>? primaryActions;

  /// List of swipe actions revealed when swiping left (end-to-start).
  ///
  /// Commonly used for Secondary Actions such as Collaborator or Edit.
  final List<NixSwipeAction>? secondaryActions;

  /// The swipe interaction mode (full dismiss or action buttons reveal).
  ///
  /// If null, falls back to [NixListScope.swipeMode] or [NixSwipeMode.dismiss].
  final NixSwipeMode? swipeMode;

  /// Permitted swipe directions.
  ///
  /// If null, falls back to [NixListScope.swipeDirection] or [NixSwipeDirection.both].
  final NixSwipeDirection? swipeDirection;

  /// Width-to-height ratio for built-in swipe action buttons in
  /// [NixSwipeMode.actions].
  ///
  /// If null, falls back to [NixListScope.actionButtonWidthRatio] or `2 / 3`.
  final double? actionButtonWidthRatio;

  /// Optional maximum horizontal swipe pull distance (in logical pixels) when
  /// swiping in [NixSwipeMode.actions].
  ///
  /// If null, falls back to [NixListScope.swipePullLimit].
  final double? swipePullLimit;

  /// Maximum elastic over-pull distance beyond the resting action buttons width
  /// in [NixSwipeMode.actions].
  ///
  /// If null, falls back to [NixListScope.swipeOverPullLimit] or `84.0`.
  final double? swipeOverPullLimit;

  /// Normal background color. Defaults to [ColorScheme.surfaceContainerLow].
  final Color? backgroundColor;

  /// Background color when [isSelected] is true.
  final Color? selectedBackgroundColor;

  /// Background color when [isPlaying] or [isActive] is true.
  final Color? activeBackgroundColor;

  /// Custom corner radius. If null, automatically computes dynamic segmented radius.
  final BorderRadius? borderRadius;

  /// Custom corner radius when [isSelected] is true.
  final BorderRadius? selectedBorderRadius;

  /// Custom corner radius when [isPlaying] or [isActive] is true.
  final BorderRadius? activeBorderRadius;

  /// Normal border side/decoration.
  final BoxBorder? border;

  /// Border side when [isSelected] is true.
  final BoxBorder? selectedBorder;

  /// Border side when [isPlaying] or [isActive] is true.
  final BoxBorder? activeBorder;

  /// Normal elevation. Defaults to 0.0.
  final double? elevation;

  /// Elevation when [isSelected] is true.
  final double? selectedElevation;

  /// Elevation when [isPlaying] or [isActive] is true.
  final double? activeElevation;

  /// Inner padding around the item content.
  final EdgeInsetsGeometry padding;

  /// Inner padding around the main horizontal content row.
  final EdgeInsetsGeometry? contentPadding;

  /// Splash color for Flutter's native ink ripple effect on tap.
  final Color? splashColor;

  /// Highlight color for Flutter's native ink reaction while pressed or long-pressed.
  final Color? highlightColor;

  /// Hover color when pointer hovers over the item.
  final Color? hoverColor;

  /// Custom full-width child. If provided, replaces standard leading/title/subtitle/trailing.
  final Widget? child;

  /// Optional reorder handle widget (e.g. [NixReorderHandle]).
  final Widget? reorderHandle;

  /// Optional custom widget displayed when item is playing.
  final Widget? customEqualizer;

  /// Whether to automatically show the equalizer indicator when [isPlaying] is true.
  final bool showEqualizerWhenPlaying;

  /// Whether to render a selection indicator when [isSelectable] is true.
  final bool showSelectionIndicator;

  @override
  State<NixListItem> createState() => _NixListItemState();
}

class _NixListItemState extends State<NixListItem>
    with TickerProviderStateMixin {
  final ValueNotifier<double> _swipeOffsetNotifier = ValueNotifier<double>(0.0);
  double get _swipeOffset => _swipeOffsetNotifier.value;
  set _swipeOffset(double value) {
    _swipeOffsetNotifier.value = value;
  }

  int _dragInitialSign = 0;
  double _peakSwipeMagnitude = 0.0;
  bool _isHorizontalDragging = false;
  bool _thresholdTriggered = false;
  bool _hasVibratedForSwipe = false;
  bool _isDismissed = false;
  int? _dismissingActionIndex;
  bool _isDismissAnimating = false;
  bool _isActionInFlight = false;
  bool _isOpen = false;
  bool _isActionSwiping = false;
  bool _isReorderHandleTouched = false;
  bool _wasSelectable = false;
  NixListScope? _cachedScope;
  bool _isElementActive = true;
  int _resetMotionGeneration = 0;

  double _resetTargetOffset = 0.0;
  SingleMotionController? _resetController;
  BoundedSingleMotionController? _dismissExpandController;
  BoundedSingleMotionController? _collapseController;

  late List<NixSwipeAction> _cachedPrimaryActions;
  late List<NixSwipeAction> _cachedSecondaryActions;

  List<NixSwipeAction> _computePrimaryActions() {
    if (widget.primaryActions != null && widget.primaryActions!.isNotEmpty) {
      return widget.primaryActions!;
    }
    if (widget.leftAction != null) {
      return [widget.leftAction!];
    }
    if (widget.onSwipeRight != null) {
      return [
        NixSwipeAction(
          onTriggered: widget.onSwipeRight!,
          confirmDismiss: widget.confirmSwipeRight,
          actionType: NixSwipeActionType.dismiss,
          emailStyle: true,
          centeredIcon: true,
        ),
      ];
    }
    return const [];
  }

  List<NixSwipeAction> _computeSecondaryActions() {
    if (widget.secondaryActions != null &&
        widget.secondaryActions!.isNotEmpty) {
      return widget.secondaryActions!;
    }
    if (widget.rightAction != null) {
      return [widget.rightAction!];
    }
    if (widget.onSwipeLeft != null) {
      return [
        NixSwipeAction(
          onTriggered: widget.onSwipeLeft!,
          confirmDismiss: widget.confirmSwipeLeft,
          actionType: NixSwipeActionType.dismiss,
          emailStyle: true,
          centeredIcon: true,
        ),
      ];
    }
    return const [];
  }

  List<NixSwipeAction> get _effectivePrimaryActions => _cachedPrimaryActions;

  List<NixSwipeAction> get _effectiveSecondaryActions => _cachedSecondaryActions;

  static const double _actionOuterMargin = 4.0;
  static const double _actionCardGap = 6.0;
  static const double _actionButtonSpacing = 4.0;

  bool _actionShowsLabel(NixSwipeAction action) {
    return action.label != null &&
        action.showLabel &&
        action.labelPosition != NixSwipeLabelPosition.hidden;
  }

  NixListScope? get _safeScope => _cachedScope;

  double _effectiveWidthRatio([NixListScope? scope]) {
    final s = scope ?? _safeScope;
    return widget.actionButtonWidthRatio ??
        s?.actionButtonWidthRatio ??
        (2.0 / 3.0);
  }

  double? _effectiveSwipePullLimit([NixListScope? scope]) {
    final s = scope ?? _safeScope;
    return widget.swipePullLimit ?? s?.swipePullLimit;
  }

  double _effectiveSwipeOverPullLimit([NixListScope? scope]) {
    final s = scope ?? _safeScope;
    return widget.swipeOverPullLimit ?? s?.swipeOverPullLimit ?? 84.0;
  }

  double get _currentItemHeight {
    if (!mounted || !_isElementActive) return 56.0;
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox != null && renderBox.hasSize && renderBox.size.height > 0) {
      return renderBox.size.height;
    }
    return 56.0;
  }

  List<double> _getRestingButtonWidths(
    List<NixSwipeAction> actions,
    double itemWidth,
    double itemHeight,
  ) {
    if (actions.isEmpty) return const [];
    final double ratio = _effectiveWidthRatio();
    final double defaultBuiltInWidth = (itemHeight * ratio)
        .clamp(24.0, math.max(24.0, itemWidth * 0.72))
        .toDouble();
    final List<double> rawWidths = actions.map<double>((action) {
      if (action.width != null) return action.width!;
      if (action.widthRatio != null) {
        return (itemHeight * action.widthRatio!)
            .clamp(24.0, math.max(24.0, itemWidth * 0.72))
            .toDouble();
      }
      if (action.child != null || action.builder != null) {
        return math.max(defaultBuiltInWidth, 48.0);
      }
      return defaultBuiltInWidth;
    }).toList();

    final double fixedOverhead =
        _actionOuterMargin +
        _actionCardGap +
        (_actionButtonSpacing * (actions.length - 1));
    final double? customPullLimit = _effectiveSwipePullLimit();
    final double maxTotal = customPullLimit != null
        ? math.min(itemWidth * 0.85, customPullLimit)
        : (itemWidth * 0.82);
    final double maxAllowedButtonsWidth = math.max(
      24.0,
      maxTotal - fixedOverhead,
    );
    final double sumRaw = rawWidths.fold(0.0, (a, b) => a + b);
    if (sumRaw > maxAllowedButtonsWidth && sumRaw > 0) {
      final scale = maxAllowedButtonsWidth / sumRaw;
      return rawWidths.map((w) => w * scale).toList();
    }
    return rawWidths;
  }

  double _getButtonsWidth(
    List<NixSwipeAction> actions,
    double itemWidth, [
    double? itemHeight,
  ]) {
    if (actions.isEmpty) return 0.0;
    final h = itemHeight ?? _currentItemHeight;
    final widths = _getRestingButtonWidths(actions, itemWidth, h);
    final sumWidths = widths.fold(0.0, (a, b) => a + b);
    return _actionOuterMargin +
        _actionCardGap +
        sumWidths +
        (_actionButtonSpacing * (actions.length - 1));
  }

  SingleMotionController _ensureResetController() {
    if (_resetController != null) return _resetController!;
    final controller = SingleMotionController(
      vsync: this,
      motion: NixMotion.swipeClose,
      initialValue: 0.0,
      velocityTracking: const VelocityTracking.off(),
    );
    controller.addListener(() {
      if (!mounted || !_isElementActive) return;
      final previous = _swipeOffset;
      final next = controller.value;
      _swipeOffset = next;
      // Rebuild outer item only when active/threshold boundary toggles (corner radius / tap state).
      if ((previous.abs() > 1.5) != (next.abs() > 1.5)) {
        setState(() {});
      }
      if (controller.isAnimating && !_isDismissed) {
        final scope = _safeScope;
        scope?.onSwipeUpdate?.call(scope.index, next);
      }
    });
    return _resetController = controller;
  }

  BoundedSingleMotionController _ensureDismissExpandController() {
    if (_dismissExpandController != null) return _dismissExpandController!;
    return _dismissExpandController = BoundedSingleMotionController(
      vsync: this,
      motion: NixMotion.swipeDismiss,
      initialValue: 0.0,
      velocityTracking: const VelocityTracking.off(),
    );
  }

  BoundedSingleMotionController _ensureCollapseController() {
    if (_collapseController != null) return _collapseController!;
    return _collapseController = BoundedSingleMotionController(
      vsync: this,
      motion: NixMotion.swipeDismiss,
      initialValue: 0.0,
      velocityTracking: const VelocityTracking.off(),
    );
  }

  @override
  void initState() {
    super.initState();
    _cachedPrimaryActions = _computePrimaryActions();
    _cachedSecondaryActions = _computeSecondaryActions();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isElementActive = true;
    _cachedScope = NixListScope.of(context);
  }

  @override
  void activate() {
    super.activate();
    _isElementActive = true;
  }

  @override
  void deactivate() {
    _isElementActive = false;
    super.deactivate();
  }

  @override
  void didUpdateWidget(covariant NixListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.primaryActions != oldWidget.primaryActions ||
        widget.leftAction != oldWidget.leftAction ||
        widget.onSwipeRight != oldWidget.onSwipeRight ||
        widget.confirmSwipeRight != oldWidget.confirmSwipeRight) {
      _cachedPrimaryActions = _computePrimaryActions();
    }
    if (widget.secondaryActions != oldWidget.secondaryActions ||
        widget.rightAction != oldWidget.rightAction ||
        widget.onSwipeLeft != oldWidget.onSwipeLeft ||
        widget.confirmSwipeLeft != oldWidget.confirmSwipeLeft) {
      _cachedSecondaryActions = _computeSecondaryActions();
    }

    final isDismissSequenceAnimating =
        _isDismissAnimating ||
        (_resetController?.isAnimating ?? false) ||
        (_dismissExpandController?.isAnimating ?? false) ||
        (_collapseController?.isAnimating ?? false);
    // If widget was reused in the element tree, reset dismissed/collapsed state.
    if (_isDismissed && !isDismissSequenceAnimating) {
      _isDismissed = false;
      _dismissingActionIndex = null;
      _isActionInFlight = false;
      if (_dismissExpandController != null) {
        _dismissExpandController!.value = 0.0;
      }
      if (_collapseController != null) {
        _collapseController!.value = 0.0;
      }
      _swipeOffset = 0.0;
      _dragInitialSign = 0;
      _peakSwipeMagnitude = 0.0;
      _isHorizontalDragging = false;
      _thresholdTriggered = false;
      _isOpen = false;
      _isActionSwiping = false;
    }
  }

  @override
  void dispose() {
    _resetMotionGeneration++;
    _resetController?.dispose();
    _dismissExpandController?.dispose();
    _collapseController?.dispose();
    _swipeOffsetNotifier.dispose();
    super.dispose();
  }

  void _onHorizontalDragStart(DragStartDetails details) {
    if (!widget.enabled || _isDismissed) return;
    if (_isReorderHandleTouched) return;
    final scope = _safeScope;
    if (scope?.isReordering == true || scope?.isDragged == true) return;

    final isEffectiveSelected =
        widget.isSelected || (scope?.isSelected ?? false);
    final isEffectiveSelectable =
        widget.isSelectable || (scope?.isSelectable ?? false);
    // In default select cannot swipe, only in play or normal unselected!
    if (isEffectiveSelected || isEffectiveSelectable) return;

    _isHorizontalDragging = false;
    final mode = widget.swipeMode ?? scope?.swipeMode ?? NixSwipeMode.dismiss;
    if (mode == NixSwipeMode.actions) {
      _isActionSwiping = true;
    }

    _thresholdTriggered = false;
    _hasVibratedForSwipe = false;

    // Explicitly cancel any pending long-press reorder so horizontal swipe is isolated
    scope?.onCancelReorder?.call();
    if (_resetController?.isAnimating ?? false) {
      _resetController!.stop();
      _swipeOffset = _resetController!.value;
    }
    _isHorizontalDragging = true;
    _dragInitialSign = _swipeOffset.abs() > 1.0
        ? (_swipeOffset > 0 ? 1 : -1)
        : 0;
    _peakSwipeMagnitude = _swipeOffset.abs();
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details, double itemWidth) {
    if (!widget.enabled || _isDismissed) return;
    if (_isReorderHandleTouched) return;
    final scope = _safeScope;
    if (scope?.isReordering == true || scope?.isDragged == true) return;

    final isEffectiveSelected =
        widget.isSelected || (scope?.isSelected ?? false);
    final isEffectiveSelectable =
        widget.isSelectable || (scope?.isSelectable ?? false);
    // In default select cannot swipe, only in play or normal unselected!
    if (isEffectiveSelected || isEffectiveSelectable) return;

    scope?.onCancelReorder?.call();

    final mode = widget.swipeMode ?? scope?.swipeMode ?? NixSwipeMode.dismiss;
    if (mode == NixSwipeMode.actions) {
      _isActionSwiping = true;
    }

    final direction =
        widget.swipeDirection ??
        scope?.swipeDirection ??
        NixSwipeDirection.both;
    if (direction == NixSwipeDirection.disabled) return;

    final dx = details.primaryDelta ?? 0.0;
    final primaryActions = _effectivePrimaryActions;
    final secondaryActions = _effectiveSecondaryActions;

    // Check direction constraints on starting new movement from center
    if (direction == NixSwipeDirection.rightOnly &&
        _swipeOffset <= 0 &&
        dx < 0) {
      return;
    }
    if (direction == NixSwipeDirection.leftOnly &&
        _swipeOffset >= 0 &&
        dx > 0) {
      return;
    }

    // Prevent starting a swipe into an unconfigured side while still allowing
    // dragging back toward 0.0 from an active offset.
    if (_swipeOffset >= 0 && dx > 0 && primaryActions.isEmpty) return;
    if (_swipeOffset <= 0 && dx < 0 && secondaryActions.isEmpty) return;

    double newOffset = _swipeOffset + dx;

    // Enforce directional barriers
    if (direction == NixSwipeDirection.rightOnly && newOffset < 0) {
      newOffset = 0.0;
    } else if (direction == NixSwipeDirection.leftOnly && newOffset > 0) {
      newOffset = 0.0;
    }

    if (newOffset > 0 && primaryActions.isEmpty) newOffset = 0.0;
    if (newOffset < 0 && secondaryActions.isEmpty) newOffset = 0.0;

    // Commit to a side once past initial slop so swiping back to cancel stops
    // cleanly at center (0.0) instead of overshooting into the opposite action.
    if (_dragInitialSign == 0 && newOffset.abs() > 12.0) {
      _dragInitialSign = newOffset > 0 ? 1 : -1;
    } else if (_dragInitialSign > 0 && newOffset < 0.0) {
      newOffset = 0.0;
    } else if (_dragInitialSign < 0 && newOffset > 0.0) {
      newOffset = 0.0;
    }
    _peakSwipeMagnitude = math.max(_peakSwipeMagnitude, newOffset.abs());

    final bool wasSwiping = _swipeOffset.abs() > 1.5;
    final bool wasThresholdCrossed = _thresholdTriggered;

    if (mode == NixSwipeMode.actions) {
      final double maxOpenWidth = newOffset > 0
          ? _getButtonsWidth(primaryActions, itemWidth)
          : _getButtonsWidth(secondaryActions, itemWidth);
      final double overAllowance = math.max(
        0.0,
        _effectiveSwipeOverPullLimit(scope),
      );
      final double? customPullLimit = _effectiveSwipePullLimit(scope);
      final double hardPullCap = customPullLimit != null
          ? math.max(maxOpenWidth, math.min(customPullLimit, itemWidth - 8.0))
          : (itemWidth * 0.94);
      final double maxTotalPull = math.min(
        maxOpenWidth + overAllowance,
        hardPullCap,
      );
      final double maxOverPull = math.max(0.0, maxTotalPull - maxOpenWidth);

      newOffset = _applyOverPullResistance(
        newOffset: newOffset,
        currentOffset: _swipeOffset,
        delta: dx,
        maxOpenWidth: maxOpenWidth,
        maxOverPull: maxOverPull,
      );
    } else {
      // In dismiss mode, slide freely all the way through across the screen!
      newOffset = newOffset.clamp(-itemWidth * 1.35, itemWidth * 1.35);

      final activeAction = newOffset > 0
          ? (primaryActions.isNotEmpty ? primaryActions.first : null)
          : (secondaryActions.isNotEmpty ? secondaryActions.first : null);

      if (activeAction != null) {
        final thresholdPx = itemWidth * activeAction.threshold;
        final crossed = newOffset.abs() >= thresholdPx;
        if (crossed && !_thresholdTriggered) {
          _thresholdTriggered = true;
          if (!_hasVibratedForSwipe) {
            _hasVibratedForSwipe = true;
            if (activeAction.hapticFeedback) {
              HapticFeedback.mediumImpact();
            }
          }
        } else if (!crossed && _thresholdTriggered) {
          _thresholdTriggered = false;
          _hasVibratedForSwipe = false;
          if (activeAction.hapticFeedback) {
            HapticFeedback.selectionClick();
          }
        }
      }
    }

    _swipeOffset = newOffset;
    if (wasSwiping != (newOffset.abs() > 1.5) ||
        wasThresholdCrossed != _thresholdTriggered) {
      setState(() {});
    }

    scope?.onSwipeUpdate?.call(scope.index, _swipeOffset);
  }

  double _applyOverPullResistance({
    required double newOffset,
    required double currentOffset,
    required double delta,
    required double maxOpenWidth,
    required double maxOverPull,
  }) {
    final absNew = newOffset.abs();
    if (absNew <= maxOpenWidth) return newOffset;
    final sign = newOffset >= 0 ? 1.0 : -1.0;
    final signedCurrent = currentOffset * sign;
    final signedDelta = delta * sign;
    double mag;
    if (signedCurrent <= maxOpenWidth) {
      final over = absNew - maxOpenWidth;
      mag = maxOpenWidth + (over / (1.0 + (over / 88.0)));
    } else if (signedDelta > 0) {
      final currentOver = signedCurrent - maxOpenWidth;
      final resistance = 1.0 / (1.0 + (currentOver / 44.0));
      mag = signedCurrent + (signedDelta * resistance.clamp(0.08, 1.0));
    } else {
      mag = absNew;
    }
    return sign * math.min(maxOpenWidth + maxOverPull, mag);
  }

  double _computeReleaseVelocity(
    double rawVelocity,
    double start,
    double target,
  ) {
    final delta = target - start;
    if (delta.abs() < 0.5 || rawVelocity.abs() < 10.0) return 0.0;
    if (delta.sign != rawVelocity.sign) return 0.0;
    return (rawVelocity * 0.35).clamp(-360.0, 360.0);
  }

  Future<void> _onHorizontalDragEnd(
    DragEndDetails details,
    double itemWidth,
  ) async {
    if (!widget.enabled || _isDismissed) return;
    if (_isReorderHandleTouched) return;
    final scope = _safeScope;
    final isEffectiveSelected =
        widget.isSelected || (scope?.isSelected ?? false);
    final isEffectiveSelectable =
        widget.isSelectable || (scope?.isSelectable ?? false);
    // In default select cannot swipe, only in play or normal unselected!
    if (isEffectiveSelected || isEffectiveSelectable) return;

    _isHorizontalDragging = false;
    final mode = widget.swipeMode ?? scope?.swipeMode ?? NixSwipeMode.dismiss;
    final velocity = details.primaryVelocity ?? 0.0;
    final primaryActions = _effectivePrimaryActions;
    final secondaryActions = _effectiveSecondaryActions;

    if (mode == NixSwipeMode.actions) {
      if (_swipeOffset > 0 && primaryActions.isNotEmpty) {
        final openWidth = _getButtonsWidth(primaryActions, itemWidth);
        final pullBackDistance = _peakSwipeMagnitude - _swipeOffset.abs();
        final pulledBackToClose =
            _swipeOffset.abs() < openWidth * 0.85 &&
            pullBackDistance > 16.0 &&
            velocity < 150.0;
        final shouldClose = velocity < -100 || pulledBackToClose;
        final shouldOpen =
            !shouldClose &&
            (velocity > 200 || _swipeOffset >= openWidth * 0.45);
        if (shouldOpen) {
          _animateTo(openWidth, velocity: velocity);
        } else {
          _animateTo(0.0, velocity: velocity);
        }
      } else if (_swipeOffset < 0 && secondaryActions.isNotEmpty) {
        final openWidth = _getButtonsWidth(secondaryActions, itemWidth);
        final pullBackDistance = _peakSwipeMagnitude - _swipeOffset.abs();
        final pulledBackToClose =
            _swipeOffset.abs() < openWidth * 0.85 &&
            pullBackDistance > 16.0 &&
            velocity > -150.0;
        final shouldClose = velocity > 100 || pulledBackToClose;
        final shouldOpen =
            !shouldClose &&
            (velocity < -200 || _swipeOffset.abs() >= openWidth * 0.45);
        if (shouldOpen) {
          _animateTo(-openWidth, velocity: velocity);
        } else {
          _animateTo(0.0, velocity: velocity);
        }
      } else {
        _animateTo(0.0, velocity: velocity);
      }
      return;
    }

    // Dismiss mode
    final bool crossedZeroDuringCancel =
        _dragInitialSign != 0 &&
        (_swipeOffset == 0.0 || _swipeOffset.sign != _dragInitialSign);
    final activeAction = (!crossedZeroDuringCancel && _swipeOffset != 0.0)
        ? (_swipeOffset > 0
              ? (primaryActions.isNotEmpty ? primaryActions.first : null)
              : (secondaryActions.isNotEmpty ? secondaryActions.first : null))
        : null;

    if (activeAction != null) {
      final thresholdPx = itemWidth * activeAction.threshold;
      final isFlingOutward =
          (_swipeOffset > 0 && velocity > 400) ||
          (_swipeOffset < 0 && velocity < -400);
      final isMovingInwardToCancel =
          (_swipeOffset > 0 && velocity < -100) ||
          (_swipeOffset < 0 && velocity > 100);
      final pullBackDistance = _peakSwipeMagnitude - _swipeOffset.abs();
      final pulledBackToCancel = pullBackDistance > 16.0 && !isFlingOutward;
      final isCrossed = _swipeOffset.abs() >= thresholdPx;

      if (!isMovingInwardToCancel &&
          !pulledBackToCancel &&
          (isCrossed || isFlingOutward)) {
        // Fast swipe / fling catch: vibrate if not already vibrated during drag update
        if (!_hasVibratedForSwipe) {
          _thresholdTriggered = true;
          _hasVibratedForSwipe = true;
          if (activeAction.hapticFeedback) {
            unawaited(HapticFeedback.mediumImpact());
          }
        }

        if (activeAction.actionType == NixSwipeActionType.dismiss) {
          bool canDismiss = true;
          if (activeAction.confirmDismiss != null) {
            canDismiss = await activeAction.confirmDismiss!();
          }
          if (!mounted || !_isElementActive) return;

          if (canDismiss) {
            await _slideOutAndDismiss(itemWidth, activeAction);
            return;
          }
        } else {
          // Trigger action without dismissing
          activeAction.onTriggered();
        }
      }
    }

    // Spring back to center
    if (mounted && _isElementActive) {
      _resetSpringBack();
    }
  }

  void _animateTo(double target, {double velocity = 0.0}) {
    if (!mounted || !_isElementActive) return;
    _thresholdTriggered = false;
    _hasVibratedForSwipe = false;
    if (target.abs() <= 0.5) {
      _dragInitialSign = 0;
      _peakSwipeMagnitude = 0.0;
    }
    final resetController = _ensureResetController();
    final gen = ++_resetMotionGeneration;
    if (resetController.isAnimating) {
      resetController.stop(canceled: true);
    }
    final scope = _safeScope;
    final bool isClosing = target.abs() <= 0.5;
    final double releaseVelocity = _computeReleaseVelocity(
      velocity,
      _swipeOffset,
      target,
    );
    _resetTargetOffset = target;
    resetController.value = _swipeOffset;
    resetController.motion = isClosing
        ? NixMotion.swipeClose
        : NixMotion.swipeOpen;

    final willBeOpen = target.abs() > 1.0;
    if (_isOpen != willBeOpen) {
      setState(() {
        _isOpen = willBeOpen;
        if (!willBeOpen) _isActionSwiping = false;
      });
      scope?.onActionOpenChanged?.call(scope.index, willBeOpen);
    }

    resetController.animateTo(target, withVelocity: releaseVelocity).then((_) {
      if (gen != _resetMotionGeneration || !mounted || !_isElementActive) {
        return;
      }
      final currentScope = _safeScope;
      final mode =
          widget.swipeMode ?? currentScope?.swipeMode ?? NixSwipeMode.dismiss;
      if (!_isDismissed && (_swipeOffset - _resetTargetOffset).abs() <= 1.0) {
        _swipeOffset = _resetTargetOffset;
      }
      if (!_isDismissed && mode == NixSwipeMode.actions) {
        final nowOpen = _swipeOffset.abs() > 1.0;
        if (_isOpen != nowOpen || (!nowOpen && _isActionSwiping)) {
          setState(() {
            _isOpen = nowOpen;
            if (!nowOpen) _isActionSwiping = false;
          });
        } else {
          setState(() {});
        }
        currentScope?.onActionOpenChanged?.call(currentScope.index, nowOpen);
      } else {
        if (_isOpen || _isActionSwiping) {
          setState(() {
            _isOpen = false;
            _isActionSwiping = false;
          });
        } else {
          setState(() {});
        }
        currentScope?.onActionOpenChanged?.call(currentScope.index, false);
      }
      currentScope?.onSwipeEnd?.call(currentScope.index);
    });
  }

  Future<void> _slideOutAndDismiss(
    double itemWidth,
    NixSwipeAction action, {
    int? triggeredActionIndex,
  }) async {
    if (!mounted || !_isElementActive) return;
    _isDismissAnimating = true;
    try {
      setState(() {
        _isDismissed = true;
        _dismissingActionIndex = triggeredActionIndex;
        _isOpen = false;
        _isActionSwiping = false;
        _thresholdTriggered = false;
        _hasVibratedForSwipe = false;
      });
      final scope = _safeScope;
      scope?.onActionOpenChanged?.call(scope.index, false);
      scope?.onSwipeEnd?.call(scope.index);

      final resetController = _ensureResetController();
      final gen = ++_resetMotionGeneration;
      if (resetController.isAnimating) {
        unawaited(resetController.stop(canceled: true));
      }
      final dismissExpandController = triggeredActionIndex != null
          ? _ensureDismissExpandController()
          : _dismissExpandController;
      if (dismissExpandController != null &&
          dismissExpandController.isAnimating) {
        unawaited(dismissExpandController.stop(canceled: true));
      }

      // Smoothly glide card off-screen while the pressed/deleted button expands to take all.
      final targetOffset = _swipeOffset >= 0
          ? itemWidth * 1.15
          : -itemWidth * 1.15;
      _resetTargetOffset = targetOffset;
      resetController.value = _swipeOffset;
      resetController.motion = NixMotion.swipeDismissSlide;
      final slideFuture = resetController.animateTo(targetOffset);

      if (triggeredActionIndex != null && dismissExpandController != null) {
        dismissExpandController.value = 0.0;
        dismissExpandController.motion = NixMotion.swipeDismiss;
        final expandFuture = dismissExpandController.animateTo(1.0);
        await Future.wait([slideFuture, expandFuture]);
      } else {
        await slideFuture;
      }
      if (gen != _resetMotionGeneration || !mounted || !_isElementActive) {
        return;
      }

      // Smoothly collapse height with critically-damped motor physics.
      final collapseController = _ensureCollapseController();
      collapseController.value = 0.0;
      collapseController.motion = NixMotion.swipeDismiss;
      await collapseController.animateTo(1.0);
      if (!mounted || !_isElementActive) return;
      setState(() {});

      final afterScope = _safeScope;
      afterScope?.onActionOpenChanged?.call(afterScope.index, false);
      afterScope?.onSwipeEnd?.call(afterScope.index);
      afterScope?.onItemDismissed?.call(afterScope.index);

      action.onTriggered();
    } finally {
      _isDismissAnimating = false;
    }
  }

  void _resetSpringBack() {
    _dragInitialSign = 0;
    _peakSwipeMagnitude = 0.0;
    _thresholdTriggered = false;
    _hasVibratedForSwipe = false;
    if (_swipeOffset.abs() <= 0.25 &&
        !(_resetController?.isAnimating ?? false)) {
      _swipeOffset = 0.0;
      if (_isOpen || _isActionSwiping) {
        setState(() {
          _isOpen = false;
          _isActionSwiping = false;
        });
      }
      final scope = _safeScope;
      scope?.onActionOpenChanged?.call(scope.index, false);
      scope?.onSwipeEnd?.call(scope.index);
      return;
    }
    _animateTo(0.0);
  }

  void _handleTap() {
    if (!widget.enabled || _isReorderHandleTouched) return;
    final scope = _safeScope;
    final mode = widget.swipeMode ?? scope?.swipeMode ?? NixSwipeMode.dismiss;
    final currentOffset = (_resetController?.isAnimating ?? false)
        ? _resetController!.value
        : _swipeOffset;
    final isActionTriggered =
        mode == NixSwipeMode.actions &&
        (_isOpen ||
            _isActionSwiping ||
            currentOffset.abs() > 1.0 ||
            _swipeOffset.abs() > 1.0);

    if (_isOpen || _swipeOffset.abs() > 1.0 || isActionTriggered) {
      // Tap closes revealed actions
      _animateTo(0.0);
      return;
    }
    final canSelect = widget.isSelectable || (scope?.isSelectable ?? false);
    if (canSelect && !isActionTriggered) {
      final nextState = !(widget.isSelected || (scope?.isSelected ?? false));
      widget.onSelectionChanged?.call(nextState);
      scope?.onItemSelect?.call(scope.index, nextState);
      return;
    }
    if (!isActionTriggered) {
      widget.onTap?.call();
    }
  }

  Widget _buildReorderHandle(Widget handle, bool isActionTriggered) {
    if (isActionTriggered) {
      return IgnorePointer(child: handle);
    }
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _isReorderHandleTouched = true,
      onPointerUp: (_) => _isReorderHandleTouched = false,
      onPointerCancel: (_) => _isReorderHandleTouched = false,
      child: handle,
    );
  }

  @override
  Widget build(BuildContext context) {
    final collapseController = _collapseController;
    if (_isDismissed &&
        collapseController != null &&
        !collapseController.isAnimating &&
        collapseController.value >= 0.999) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final nixTheme = NixThemeData.maybeOverrideOf(context);
    final colors = theme.colorScheme;
    final scope = NixListScope.of(context);
    _cachedScope = scope;

    final currentOffset = (_resetController?.isAnimating ?? false)
        ? _resetController!.value
        : _swipeOffset;
    final isCurrentlySwiping = currentOffset.abs() > 1.5;

    final mode = widget.swipeMode ?? scope?.swipeMode ?? NixSwipeMode.dismiss;
    final isActionSwipeTriggered =
        mode == NixSwipeMode.actions &&
        (_isOpen ||
            _isActionSwiping ||
            currentOffset.abs() > 1.0 ||
            _swipeOffset.abs() > 1.0);

    final isEffectivePlaying =
        !isActionSwipeTriggered &&
        (widget.isPlaying || widget.isActive || (scope?.isPlaying ?? false));
    final isEffectiveSelected =
        !isActionSwipeTriggered &&
        (widget.isSelected || (scope?.isSelected ?? false));
    final isEffectiveSelectable =
        !isActionSwipeTriggered &&
        (widget.isSelectable || (scope?.isSelectable ?? false));

    final isDragged = (scope?.isDragged ?? false);

    final double resolvedOuterRadius =
        scope?.outerItemRadius ??
        nixTheme?.listOuterRadius ??
        NixListPhysics.outerItemRadius;

    // Compute dynamic segmented corner radius
    final BorderRadius computedRadius;
    if (widget.borderRadius != null) {
      computedRadius = widget.borderRadius!;
    } else if (isEffectiveSelected && widget.selectedBorderRadius != null) {
      computedRadius = widget.selectedBorderRadius!;
    } else if (isEffectivePlaying && widget.activeBorderRadius != null) {
      computedRadius = widget.activeBorderRadius!;
    } else if (isDragged || isCurrentlySwiping) {
      computedRadius = BorderRadius.all(
        Radius.circular(resolvedOuterRadius),
      );
    } else {
      computedRadius = NixListPhysics.computeSegmentedRadius(
        index: scope?.index ?? 0,
        totalCount: scope?.totalCount ?? 1,
        isSelected: isEffectiveSelected,
        isPlaying: isEffectivePlaying,
        isDragged: false,
        prevDetached: scope?.prevDetached ?? false,
        nextDetached: scope?.nextDetached ?? false,
        prevSameState: scope?.prevSameState ?? false,
        nextSameState: scope?.nextSameState ?? false,
        outerRadius: resolvedOuterRadius,
        detachedRadius: resolvedOuterRadius,
      );
    }

    // Dynamic background colors (solid & opaque to prevent see-through during swipe/reorder)
    final baseColor = widget.backgroundColor ?? colors.surfaceContainerLow;
    Color effectiveBgColor;
    if (isEffectiveSelected || isEffectivePlaying) {
      final selectedTint =
          widget.selectedBackgroundColor ??
          widget.activeBackgroundColor ??
          (nixTheme?.primary ?? colors.primary).withValues(alpha: 0.16);
      effectiveBgColor = selectedTint.a >= 1.0
          ? selectedTint
          : Color.alphaBlend(selectedTint, baseColor);
    } else {
      effectiveBgColor = baseColor;
    }

    if (effectiveBgColor.a < 1.0) {
      effectiveBgColor = Color.alphaBlend(effectiveBgColor, colors.surface);
    }
    if (effectiveBgColor.a < 1.0) {
      effectiveBgColor = effectiveBgColor.withValues(alpha: 1.0);
    }

    // Dynamic border (no border by default for select/play unless explicitly specified)
    BoxBorder? effectiveBorder;
    if (isEffectiveSelected) {
      effectiveBorder = widget.selectedBorder ?? widget.border;
    } else if (isEffectivePlaying) {
      effectiveBorder = widget.activeBorder ?? widget.border;
    } else {
      effectiveBorder = widget.border;
    }

    // Elevation & shadow (flat 0.0 by default for both select and play)
    final effectiveElevation = isEffectiveSelected
        ? (widget.selectedElevation ?? 0.0)
        : isEffectivePlaying
        ? (widget.activeElevation ?? 0.0)
        : (widget.elevation ?? 0.0);

    final List<BoxShadow>? effectiveShadow = isCurrentlySwiping
        ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 6.0,
              spreadRadius: 0.0,
              offset: Offset(currentOffset > 0 ? -1.0 : 1.0, 2.0),
            ),
          ]
        : (effectiveElevation > 0
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: effectiveElevation * 2.5,
                    offset: Offset(0, effectiveElevation),
                  ),
                ]
              : null);

    final List<NixSwipeAction> primaryActions = _effectivePrimaryActions;
    final List<NixSwipeAction> secondaryActions = _effectiveSecondaryActions;
    final NixSwipeDirection effectiveSwipeDirection =
        widget.swipeDirection ??
        scope?.swipeDirection ??
        NixSwipeDirection.both;
    final bool hasSwipeActions =
        primaryActions.isNotEmpty || secondaryActions.isNotEmpty;
    final bool canAcceptSwipeGesture =
        widget.enabled &&
        !_isDismissed &&
        effectiveSwipeDirection != NixSwipeDirection.disabled &&
        !isEffectiveSelected &&
        !isEffectiveSelectable &&
        ((primaryActions.isNotEmpty &&
                (effectiveSwipeDirection == NixSwipeDirection.both ||
                    effectiveSwipeDirection == NixSwipeDirection.rightOnly)) ||
            (secondaryActions.isNotEmpty &&
                (effectiveSwipeDirection == NixSwipeDirection.both ||
                    effectiveSwipeDirection == NixSwipeDirection.leftOnly)) ||
            _isOpen ||
            currentOffset.abs() > 0.5);
    final bool needsSwipeLayer =
        canAcceptSwipeGesture ||
        _isDismissed ||
        _isDismissAnimating ||
        _isOpen ||
        currentOffset.abs() > 0.5;

    if (isEffectiveSelectable) {
      _wasSelectable = true;
    }

    Widget buildItemTree(double? itemWidth) {
      final itemCanReorder = !isActionSwipeTriggered && widget.canReorder;
      final canReorderHandle =
          (scope?.canReorderHandle ?? false) && itemCanReorder;
      Widget? effectiveReorderHandle = widget.reorderHandle;
      if (effectiveReorderHandle == null &&
          (scope?.buildDefaultDragHandles ?? false) &&
          canReorderHandle) {
        effectiveReorderHandle = const NixReorderHandle();
      } else if (effectiveReorderHandle != null &&
          (!itemCanReorder || isActionSwipeTriggered)) {
        effectiveReorderHandle = IgnorePointer(child: effectiveReorderHandle);
      }

      Widget? selectionIndicatorWidget;
      if (widget.showSelectionIndicator &&
          (isEffectiveSelectable || _wasSelectable)) {
        selectionIndicatorWidget = NixMotionSize(
          expanded: isEffectiveSelectable,
          motion: NixMotion.expressive.scaleTo(
            const Duration(milliseconds: 220),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildSelectionIndicator(colors, isEffectiveSelected),
              const SizedBox(width: 12),
            ],
          ),
        );
      }

      Widget content =
          widget.child ??
          Row(
            children: [
              ?selectionIndicatorWidget,
              if (widget.leading != null) ...[
                widget.leading!,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.title != null)
                      DefaultTextStyle(
                        style:
                            (theme.textTheme.bodyLarge ??
                                    const TextStyle(fontSize: 16))
                                .copyWith(
                                  fontWeight:
                                      isEffectivePlaying || isEffectiveSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: isEffectivePlaying
                                      ? (nixTheme?.primary ?? colors.primary)
                                      : (widget.enabled
                                            ? colors.onSurface
                                            : colors.onSurface.withValues(
                                                alpha: 0.4,
                                              )),
                                ),
                        child: widget.title!,
                      ),
                    if (widget.subtitle != null) ...[
                      const SizedBox(height: 2),
                      DefaultTextStyle(
                        style:
                            (theme.textTheme.bodyMedium ??
                                    const TextStyle(fontSize: 13))
                                .copyWith(
                                  color: widget.enabled
                                      ? colors.onSurfaceVariant
                                      : colors.onSurfaceVariant.withValues(
                                          alpha: 0.4,
                                        ),
                                ),
                        child: widget.subtitle!,
                      ),
                    ],
                  ],
                ),
              ),
              if (isEffectivePlaying &&
                  widget.showEqualizerWhenPlaying &&
                  widget.customEqualizer != null) ...[
                const SizedBox(width: 8),
                widget.customEqualizer!,
              ],
              if (widget.trailing != null) ...[
                const SizedBox(width: 8),
                widget.trailing!,
              ],
              if (effectiveReorderHandle != null) ...[
                const SizedBox(width: 4),
                _buildReorderHandle(
                  effectiveReorderHandle,
                  isActionSwipeTriggered,
                ),
              ],
            ],
          );

      final canTap =
          widget.enabled &&
          (widget.onTap != null ||
              isEffectiveSelectable ||
              _isOpen ||
              isActionSwipeTriggered ||
              _swipeOffset.abs() > 1.0);
      final canLongPress = widget.enabled && widget.onLongPress != null;

      // Card surface with Flutter's native Material ink splash
      final cardSurface = NixMotionContainer(
        motion: (scope?.isReordering ?? false)
            ? const Motion.instant()
            : NixMotion.expressive.scaleTo(const Duration(milliseconds: 220)),
        decoration: BoxDecoration(
          color: effectiveBgColor,
          borderRadius: computedRadius,
          border: effectiveBorder,
          boxShadow: effectiveShadow,
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: computedRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: computedRadius,
            splashColor: widget.splashColor,
            highlightColor: widget.highlightColor,
            hoverColor: widget.hoverColor,
            onTap: canTap ? _handleTap : null,
            onLongPress: canLongPress ? widget.onLongPress : null,
            child: Padding(
              padding: widget.contentPadding ?? widget.padding,
              child: _NixItemInternalScope(
                onHandlePointerDown: () => _isReorderHandleTouched = true,
                onHandlePointerUp: () => _isReorderHandleTouched = false,
                child: content,
              ),
            ),
          ),
        ),
      );

      if (!needsSwipeLayer || itemWidth == null) {
        return cardSurface;
      }

      if (hasSwipeActions) {
        final swipeListenable = _dismissExpandController != null
            ? Listenable.merge([
                _swipeOffsetNotifier,
                _dismissExpandController!,
              ])
            : _swipeOffsetNotifier;

        final contentStack = RepaintBoundary(
          child: AnimatedBuilder(
            animation: swipeListenable,
            child: cardSurface,
            builder: (context, cachedCardSurface) {
              final double liveOffset = (_resetController?.isAnimating ?? false)
                  ? _resetController!.value
                  : _swipeOffsetNotifier.value;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: (liveOffset.abs() > 0.5 || _isDismissed)
                        ? _buildSwipeBackground(
                            colors: colors,
                            offset: liveOffset,
                            itemWidth: itemWidth,
                            scope: scope,
                            resolvedOuterRadius: resolvedOuterRadius,
                          )
                        : const SizedBox.shrink(),
                  ),
                  Transform.translate(
                    offset: Offset(liveOffset, 0),
                    child: cachedCardSurface,
                  ),
                ],
              );
            },
          ),
        );

        // Attach horizontal gesture detector ONLY when horizontal swipe can be initiated
        return canAcceptSwipeGesture
            ? GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragStart: _onHorizontalDragStart,
                onHorizontalDragUpdate: (details) =>
                    _onHorizontalDragUpdate(details, itemWidth),
                onHorizontalDragEnd: (details) =>
                    _onHorizontalDragEnd(details, itemWidth),
                onHorizontalDragCancel: () {
                  if (!_isHorizontalDragging) return;
                  _isHorizontalDragging = false;
                  _resetSpringBack();
                },
                child: contentStack,
              )
            : contentStack;
      }

      return cardSurface;
    }

    Widget builtItem = (needsSwipeLayer && hasSwipeActions)
        ? LayoutBuilder(
            builder: (context, constraints) =>
                buildItemTree(constraints.maxWidth),
          )
        : buildItemTree(null);

    if (_collapseController != null) {
      builtItem = SizeTransition(
        sizeFactor: Tween<double>(
          begin: 1.0,
          end: 0.0,
        ).animate(_collapseController!),
        child: builtItem,
      );
    }

    return builtItem;
  }

  Widget _buildSelectionIndicator(ColorScheme colors, bool isSelected) {
    return NixMotionContainer(
      motion: NixMotion.expressive.scaleTo(const Duration(milliseconds: 220)),
      width: 22.0,
      height: 22.0,
      decoration: BoxDecoration(
        color: isSelected ? colors.primary : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected
              ? colors.primary
              : colors.onSurfaceVariant.withValues(alpha: 0.4),
          width: 2.0,
        ),
      ),
      child: Center(
        child: NixMotionScale(
          scale: isSelected ? 1.0 : 0.0,
          motion: NixMotion.expressive.scaleTo(
            const Duration(milliseconds: 200),
          ),
          child: Icon(Icons.check_rounded, size: 14.0, color: colors.onPrimary),
        ),
      ),
    );
  }

  Widget _buildSwipeBackground({
    required ColorScheme colors,
    required double offset,
    required double itemWidth,
    required NixListScope? scope,
    required double resolvedOuterRadius,
  }) {
    final mode = widget.swipeMode ?? scope?.swipeMode ?? NixSwipeMode.dismiss;
    final primaryActions = _effectivePrimaryActions;
    final secondaryActions = _effectiveSecondaryActions;

    if (offset > 0 && primaryActions.isNotEmpty) {
      if (mode == NixSwipeMode.actions) {
        return _buildActionButtonsRow(
          actions: primaryActions,
          offset: offset,
          isStart: true,
          itemWidth: itemWidth,
          resolvedOuterRadius: resolvedOuterRadius,
        );
      }

      // Dismiss mode - primary action background
      final action = primaryActions.first;
      return _buildDismissActionBackground(
        action: action,
        offset: offset,
        itemWidth: itemWidth,
        isRightSwipe: true,
        colors: colors,
        resolvedOuterRadius: resolvedOuterRadius,
      );
    } else if (offset < 0 && secondaryActions.isNotEmpty) {
      if (mode == NixSwipeMode.actions) {
        return _buildActionButtonsRow(
          actions: secondaryActions,
          offset: offset,
          isStart: false,
          itemWidth: itemWidth,
          resolvedOuterRadius: resolvedOuterRadius,
        );
      }

      // Dismiss mode - secondary action background
      final action = secondaryActions.first;
      return _buildDismissActionBackground(
        action: action,
        offset: offset,
        itemWidth: itemWidth,
        isRightSwipe: false,
        colors: colors,
        resolvedOuterRadius: resolvedOuterRadius,
      );
    }

    return const SizedBox.shrink();
  }

  Future<void> _triggerSwipeActionButton(
    NixSwipeAction action,
    double itemWidth,
    int actionIndex,
  ) async {
    if (_isActionInFlight || _isDismissed) return;
    _isActionInFlight = true;
    try {
      if (action.actionType == NixSwipeActionType.dismiss) {
        bool canDismiss = true;
        if (action.confirmDismiss != null) {
          canDismiss = await action.confirmDismiss!();
        }
        if (!mounted || !_isElementActive) return;
        if (canDismiss) {
          await _slideOutAndDismiss(
            itemWidth,
            action,
            triggeredActionIndex: actionIndex,
          );
          return;
        }
      }
      action.onTriggered();
      if (mounted && _isElementActive) {
        _animateTo(0.0);
      }
    } finally {
      _isActionInFlight = false;
    }
  }

  Widget _buildActionButtonsRow({
    required List<NixSwipeAction> actions,
    required double offset,
    required bool isStart,
    required double itemWidth,
    required double resolvedOuterRadius,
  }) {
    final absOffset = offset.abs();
    if (absOffset <= 0.5 || actions.isEmpty) {
      return const SizedBox.shrink();
    }

    final widthRatio = _effectiveWidthRatio();

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight =
            constraints.maxHeight.isFinite && constraints.maxHeight > 0
            ? constraints.maxHeight
            : 56.0;

        final restingWidths = _getRestingButtonWidths(
          actions,
          itemWidth,
          availableHeight,
        );
        final totalWidth = _getButtonsWidth(
          actions,
          itemWidth,
          availableHeight,
        );
        if (totalWidth <= 0.0) {
          return const SizedBox.shrink();
        }

        final double exposedWidth = math.min(absOffset, itemWidth);
        final bool isTakingAllForDismiss =
            _isDismissed &&
            _dismissingActionIndex != null &&
            _dismissingActionIndex! >= 0 &&
            _dismissingActionIndex! < actions.length;

        final double expandT = isTakingAllForDismiss
            ? ((_dismissExpandController != null &&
                      !_dismissExpandController!.isAnimating &&
                      _dismissExpandController!.value >= 0.999)
                  ? 1.0
                  : (_dismissExpandController?.value.clamp(0.0, 1.0) ?? 0.0))
            : 0.0;

        final bool isOverPulling =
            !isTakingAllForDismiss && exposedWidth > totalWidth;
        final double overPull = isOverPulling
            ? (exposedWidth - totalWidth)
            : 0.0;
        final double overRatio = (overPull / 90.0).clamp(0.0, 1.0);

        final double effectiveOuterMargin;
        final double effectiveCardGap;
        final double effectiveSpacing;
        final double remainingStretch;
        final double overScaleY;

        if (isTakingAllForDismiss) {
          effectiveOuterMargin = _actionOuterMargin * (1.0 - expandT);
          effectiveCardGap = _actionCardGap * (1.0 - expandT);
          effectiveSpacing = _actionButtonSpacing * (1.0 - expandT);
          remainingStretch = 0.0;
          overScaleY = 1.0;
        } else if (isOverPulling) {
          // Real physics pull distributed across outer edge, gaps, and all buttons
          effectiveOuterMargin = _actionOuterMargin + (overPull * 0.12);
          effectiveCardGap = _actionCardGap;
          final double totalGapStretch = actions.length > 1
              ? (overPull * 0.34)
              : 0.0;
          final double perGapStretch = actions.length > 1
              ? totalGapStretch / (actions.length - 1)
              : 0.0;
          effectiveSpacing = _actionButtonSpacing + perGapStretch;
          remainingStretch = math.max(
            0.0,
            overPull - (overPull * 0.12) - totalGapStretch - 0.001,
          );
          overScaleY = 1.0 - (overRatio * 0.032);
        } else {
          // Gmail-style sequential reveal beside card: margins ramp softly, then
          // complete button #1 before opening button #2, #3, etc.
          final double edgeRamp = NixMotion.spatialCurve.transform(
            (exposedWidth / math.min(totalWidth, 24.0)).clamp(0.0, 1.0),
          );
          effectiveOuterMargin = _actionOuterMargin * edgeRamp;
          effectiveCardGap = _actionCardGap * edgeRamp;
          effectiveSpacing = 0.0;
          remainingStretch = 0.0;
          overScaleY = 1.0;
        }

        double sumNonDismissingSiblingWidths = 0.0;
        if (isTakingAllForDismiss) {
          for (int j = 0; j < actions.length; j++) {
            if (j != _dismissingActionIndex) {
              sumNonDismissingSiblingWidths +=
                  restingWidths[j] * (1.0 - expandT);
            }
          }
        }

        // Compute sequential Gmail-style pill widths & icon shrink factors
        final List<double> sequentialProgress = List<double>.filled(
          actions.length,
          1.0,
        );
        final List<double> sequentialWidths = List<double>.filled(
          actions.length,
          0.0,
        );
        final List<double> sequentialGaps = List<double>.filled(
          actions.length,
          0.0,
        );

        if (!isTakingAllForDismiss && !isOverPulling) {
          double budget = math.max(
            0.0,
            exposedWidth - effectiveOuterMargin - effectiveCardGap - 0.001,
          );
          if (budget <= 0.5) {
            return const SizedBox.shrink();
          }

          for (int step = 0; step < actions.length; step++) {
            final idx = isStart ? step : (actions.length - 1 - step);
            final double w = restingWidths[idx];
            if (budget <= 0.0) {
              sequentialProgress[idx] = 0.0;
              sequentialWidths[idx] = 0.0;
              sequentialGaps[idx] = 0.0;
              continue;
            }

            double gap = 0.0;
            if (step > 0) {
              final double gapRamp =
                  (budget /
                          math.min(
                            _actionButtonSpacing + 14.0,
                            _actionButtonSpacing + w,
                          ))
                      .clamp(0.0, 1.0);
              gap = _actionButtonSpacing * gapRamp;
              budget = math.max(0.0, budget - gap);
            }

            final double alloc = math.min(w, budget);
            budget = math.max(0.0, budget - alloc);
            sequentialGaps[idx] = gap;
            sequentialWidths[idx] = alloc;
            sequentialProgress[idx] = w > 0.0
                ? (alloc / w).clamp(0.0, 1.0)
                : 1.0;
          }
        }

        final visibleIndices = <int>[];
        for (int i = 0; i < actions.length; i++) {
          if (isTakingAllForDismiss ||
              isOverPulling ||
              sequentialWidths[i] > 0.5) {
            visibleIndices.add(i);
          }
        }
        if (visibleIndices.isEmpty) {
          return const SizedBox.shrink();
        }

        final buttons = <Widget>[];
        for (int vPos = 0; vPos < visibleIndices.length; vPos++) {
          final int i = visibleIndices[vPos];
          final action = actions[i];
          if (vPos > 0) {
            final int prevIdx = visibleIndices[vPos - 1];
            final int laterIdx = isStart ? i : prevIdx;
            final double gapWidth = (isTakingAllForDismiss || isOverPulling)
                ? effectiveSpacing
                : sequentialGaps[laterIdx];
            if (gapWidth > 0.01) {
              buttons.add(SizedBox(width: gapWidth));
            }
          }

          final emergeIndex = isStart ? i : (actions.length - 1 - i);
          final restingWidth = restingWidths[i];

          final double rawProgress;
          final double iconScale;
          final double iconOpacity;
          final double outerOpacity;
          final double effectiveButtonWidth;
          final double extraScaleY;

          if (isTakingAllForDismiss) {
            rawProgress = 1.0;
            iconScale = 1.0;
            iconOpacity = 1.0;
            if (i == _dismissingActionIndex) {
              final double totalGapSpace =
                  effectiveSpacing * (actions.length - 1);
              effectiveButtonWidth = math.max(
                0.0,
                exposedWidth -
                    effectiveOuterMargin -
                    effectiveCardGap -
                    sumNonDismissingSiblingWidths -
                    totalGapSpace -
                    0.001,
              );
              outerOpacity = 1.0;
              extraScaleY = 1.0;
            } else {
              effectiveButtonWidth = math.max(
                0.0,
                restingWidth * (1.0 - expandT),
              );
              final double shrinkFactor = 1.0 - (0.28 * expandT);
              outerOpacity = (1.0 - (expandT * 1.8)).clamp(0.0, 1.0);
              extraScaleY = shrinkFactor;
            }
          } else if (isOverPulling) {
            rawProgress = 1.0;
            iconScale = 1.0;
            iconOpacity = 1.0;
            outerOpacity = 1.0;

            // Progressive over-pull weight: buttons closer to the pulled card stretch more,
            // while all buttons pull and elongate together as a real elastic chain.
            final double stretchWeight = actions.length > 1
                ? (0.70 + 0.60 * (emergeIndex / (actions.length - 1))) /
                      actions.length
                : 1.0;
            final double stretchPx = remainingStretch * stretchWeight;
            effectiveButtonWidth = restingWidth + stretchPx;
            extraScaleY = overScaleY;
          } else {
            rawProgress = sequentialProgress[i];
            final double eased = NixMotion.standardCurve.transform(rawProgress);
            iconScale = 0.20 + (0.80 * eased);
            iconOpacity = NixMotion.spatialCurve.transform(
              (rawProgress * 1.55).clamp(0.0, 1.0),
            );
            outerOpacity = NixMotion.spatialCurve.transform(
              (rawProgress * 2.2).clamp(0.0, 1.0),
            );
            effectiveButtonWidth = sequentialWidths[i];
            extraScaleY = 1.0;
          }

          final bool isCustomWidget =
              action.child != null || action.builder != null;

          Widget buttonContent;
          if (action.builder != null) {
            buttonContent = GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => _triggerSwipeActionButton(action, itemWidth, i),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: action.builder!(context, rawProgress),
              ),
            );
          } else if (action.child != null) {
            buttonContent = GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => _triggerSwipeActionButton(action, itemWidth, i),
              child: FittedBox(fit: BoxFit.scaleDown, child: action.child!),
            );
            if (isTakingAllForDismiss && i == _dismissingActionIndex) {
              final expandBg =
                  action.backgroundColor ?? Theme.of(context).colorScheme.error;
              buttonContent = DecoratedBox(
                decoration: BoxDecoration(
                  color: expandBg.withValues(alpha: expandT),
                  borderRadius: BorderRadius.circular(resolvedOuterRadius),
                ),
                child: Center(child: buttonContent),
              );
            }
          } else {
            final showsLabel = _actionShowsLabel(action);
            buttonContent = NixSwipeActionButton.fromAction(
              action: action,
              height: availableHeight,
              width: effectiveButtonWidth,
              contentWidth: (!isTakingAllForDismiss && !isOverPulling)
                  ? restingWidth
                  : null,
              contentScale: iconScale,
              contentOpacity: iconOpacity,
              widthRatio: widthRatio,
              labelPosition: showsLabel
                  ? NixSwipeLabelPosition.inside
                  : NixSwipeLabelPosition.hidden,
              onPressed: () => _triggerSwipeActionButton(action, itemWidth, i),
            );
          }

          final double pullStretch =
              !isTakingAllForDismiss && isCustomWidget && restingWidth > 0
              ? 1.0 +
                    (((effectiveButtonWidth - restingWidth) / restingWidth) *
                        0.35)
              : 1.0;
          final double customScale = isCustomWidget ? iconScale : 1.0;

          buttons.add(
            SizedBox(
              width: effectiveButtonWidth,
              height: availableHeight,
              child: Center(
                child: Transform.scale(
                  scaleX: customScale * pullStretch,
                  scaleY: customScale * extraScaleY,
                  child: Opacity(opacity: outerOpacity, child: buttonContent),
                ),
              ),
            ),
          );
        }

        final stripPadding = isStart
            ? EdgeInsets.only(
                left: effectiveOuterMargin,
                right: effectiveCardGap,
              )
            : EdgeInsets.only(
                left: effectiveCardGap,
                right: effectiveOuterMargin,
              );

        final strip = Padding(
          padding: stripPadding,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: buttons,
          ),
        );

        return Align(
          alignment: isStart ? Alignment.centerLeft : Alignment.centerRight,
          child: ClipRect(
            child: SizedBox(
              width: exposedWidth,
              height: availableHeight,
              child: strip,
            ),
          ),
        );
      },
    );
  }

  Widget _buildDismissActionBackground({
    required NixSwipeAction action,
    required double offset,
    required double itemWidth,
    required bool isRightSwipe,
    required ColorScheme colors,
    required double resolvedOuterRadius,
  }) {
    final progress = (offset.abs() / (itemWidth * action.threshold)).clamp(
      0.0,
      2.0,
    );
    if (action.builder != null) {
      return action.builder!(context, progress);
    }

    final bgColor =
        action.backgroundColor ??
        (action.actionType == NixSwipeActionType.dismiss
            ? (isRightSwipe ? const Color(0xFF2E7D32) : colors.error)
            : (isRightSwipe ? colors.primary : colors.secondary));
    final fgColor =
        action.foregroundColor ??
        (action.actionType == NixSwipeActionType.dismiss
            ? Colors.white
            : (isRightSwipe ? colors.onPrimary : colors.onSecondary));

    final slideProgress = progress.clamp(0.0, 1.0);

    if (action.emailStyle || action.centeredIcon) {
      // Email / Gmail style: Material 3 Expressive fully rounded pill adapting width directly to swipe
      return LayoutBuilder(
        builder: (context, constraints) {
          final revealDistance = offset.abs();
          if (revealDistance <= 0.0) {
            return const SizedBox.shrink();
          }

          final availableHeight =
              constraints.maxHeight.isFinite && constraints.maxHeight > 0
              ? constraints.maxHeight
              : 56.0;
          final availableWidth =
              constraints.maxWidth.isFinite && constraints.maxWidth > 0
              ? constraints.maxWidth
              : itemWidth;

          // Fully rounded pill radius (stadium / pill capsule)
          final fullyRoundedRadius = BorderRadius.circular(
            availableHeight / 2.0,
          );

          // Does NOT overlap the list item. The swipe background expands beside the sliding card.
          final pillWidth = math.min(availableWidth, revealDistance);

          final activeBgColor = bgColor;

          final alignment = isRightSwipe
              ? Alignment.centerLeft
              : Alignment.centerRight;

          final badgeSize = math.min(40.0, availableHeight - 12.0);
          final labelOpacity = ((revealDistance - 80.0) / 30.0).clamp(0.0, 1.0);

          Widget? labelWidget;
          if (action.label != null && labelOpacity > 0.0) {
            labelWidget = Opacity(
              opacity: labelOpacity,
              child: DefaultTextStyle(
                style: TextStyle(
                  color: fgColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5,
                  letterSpacing: 0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                child: action.label!,
              ),
            );
          }

          // Animated Material 3 Expressive icon presentation with smooth entry scaling, rotation, and threshold pop
          final double revealFactor = (revealDistance / 50.0).clamp(0.0, 1.0);
          final double entryScale = NixMotion.standardCurve.transform(
            revealFactor,
          );
          final double targetScale = _thresholdTriggered ? 1.25 : entryScale;
          final double iconOpacity = (revealDistance / 28.0).clamp(0.0, 1.0);
          final double targetRotation = _thresholdTriggered
              ? (isRightSwipe ? 0.04 : -0.04)
              : 0.0;

          final Widget centeredContent = Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (action.icon != null)
                NixMotionRotation(
                  turns: targetRotation,
                  motion: NixMotion.expressive.scaleTo(
                    const Duration(milliseconds: 180),
                  ),
                  child: NixMotionScale(
                    scale: targetScale,
                    motion: NixMotion.expressive.scaleTo(
                      const Duration(milliseconds: 180),
                    ),
                    child: Opacity(
                      opacity: iconOpacity,
                      child: Container(
                        width: badgeSize,
                        height: badgeSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(
                            alpha: _thresholdTriggered ? 0.32 : 0.22,
                          ),
                        ),
                        child: Center(
                          child: IconTheme(
                            data: IconThemeData(
                              color: fgColor,
                              size: (badgeSize * 0.58).clamp(18.0, 24.0),
                            ),
                            child: action.icon!,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (labelWidget != null) ...[
                const SizedBox(width: 8.0),
                Flexible(child: labelWidget),
              ],
            ],
          );

          final pillOpacity = (revealDistance / 12.0).clamp(0.0, 1.0);
          return Align(
            alignment: alignment,
            child: Opacity(
              opacity: pillOpacity,
              child: Container(
                width: pillWidth,
                height: availableHeight,
                decoration: BoxDecoration(
                  color: activeBgColor,
                  borderRadius: fullyRoundedRadius,
                ),
                clipBehavior: Clip.antiAlias,
                child: Center(
                  child: ClipRect(
                    child: OverflowBox(
                      maxWidth: availableWidth,
                      maxHeight: availableHeight,
                      child: Center(child: centeredContent),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    // Synchronous rounded container tracking the swipe offset 1:1 with zero lag
    final slideX = isRightSwipe
        ? (1.0 - NixMotion.standardCurve.transform(slideProgress)) * -22.0
        : (1.0 - NixMotion.standardCurve.transform(slideProgress)) * 22.0;
    final opacity = NixMotion.spatialCurve.transform(slideProgress);

    return Align(
      alignment: isRightSwipe ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        width: offset.abs(),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(resolvedOuterRadius),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 22.0),
        alignment: isRightSwipe ? Alignment.centerLeft : Alignment.centerRight,
        clipBehavior: Clip.antiAlias,
        child: Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(slideX, 0),
            child: OverflowBox(
              maxWidth: itemWidth,
              alignment: isRightSwipe
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isRightSwipe) ...[
                    if (action.icon != null)
                      NixMotionScale(
                        scale: _thresholdTriggered ? 1.25 : 1.0,
                        motion: NixMotion.expressive.scaleTo(
                          const Duration(milliseconds: 180),
                        ),
                        child: IconTheme(
                          data: IconThemeData(color: fgColor, size: 24.0),
                          child: action.icon!,
                        ),
                      ),
                    if (action.label != null) ...[
                      const SizedBox(width: 8),
                      DefaultTextStyle(
                        style: TextStyle(
                          color: fgColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        child: action.label!,
                      ),
                    ],
                  ] else ...[
                    if (action.label != null) ...[
                      DefaultTextStyle(
                        style: TextStyle(
                          color: fgColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        child: action.label!,
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (action.icon != null)
                      NixMotionScale(
                        scale: _thresholdTriggered ? 1.25 : 1.0,
                        motion: NixMotion.expressive.scaleTo(
                          const Duration(milliseconds: 180),
                        ),
                        child: IconTheme(
                          data: IconThemeData(color: fgColor, size: 24.0),
                          child: action.icon!,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
