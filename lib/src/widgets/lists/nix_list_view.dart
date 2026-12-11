import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:motor/motor.dart';

import '../../theme/nix_motion.dart';
import '../../theme/nix_theme_data.dart';
import '../common/nix_motion_widgets.dart';
import 'nix_list_item.dart';
import 'nix_list_item_transition.dart';
import 'nix_list_physics.dart';
import 'nix_swipe_action.dart';

/// Selection mode for [NixListView].
enum NixSelectionMode {
  /// Selection is disabled.
  none,

  /// At most one item can be selected at a time.
  single,

  /// Multiple items can be selected concurrently.
  multi,
}

/// Defines how reorder drag gestures can be initiated in a [NixListView].
enum NixReorderTrigger {
  /// Reordering is completely disabled for the entire list.
  disabled,

  /// Reordering can only be initiated via a developer's reorder handle or icon ([NixReorderHandle]).
  handleOnly,

  /// Reordering can be initiated by long-pressing anywhere on the whole list item.
  wholeItem,

  /// Reordering can be initiated either via [NixReorderHandle] or by long-pressing the whole list item.
  both,
}

/// A premium, pill-inspired segmented list view designed for the Nix Design System.
///
/// Features:
/// - **Segmented Corner Radii**: Encapsulates items within a 16px container
///   with 12px outer corners, 6px inner/neighbor corners, and dynamic sealing.
/// - **Neighbour Squish Physics**: Interactive horizontal swipe gestures causing
///   adjacent neighbor cards to organically squish, compress, reach, and displace.
/// - **Independent Left/Right Dismiss**: Supports different swipe gestures and actions.
/// - **Smooth Reorder Support**: Fluid drag-and-drop reordering with smooth
///   slot opening, elevated floating layer, and decoupled clean slot movement.
/// - **Selection & Active/Playing States**: Built-in support for single/multi
///   selection and media playback active states.
class NixListView extends StatefulWidget {
  /// Creates a standard [NixListView] with explicit [children].
  const NixListView({
    super.key,
    required List<Widget> this.children,
    this.controller,
    this.scrollDirection = Axis.vertical,
    this.physics,
    this.padding = const EdgeInsets.all(16.0),
    this.scrollPadding,
    this.shrinkWrap = false,
    this.onReorder,
    this.onReorderStart,
    this.onReorderEnd,
    this.reorderable = false,
    this.canReorderOnLongPress = true,
    this.reorderTrigger = NixReorderTrigger.both,
    this.buildDefaultDragHandles = true,
    this.enableContainer = true,
    this.enableInnerClipping = true,
    this.innerClipBorderRadius,
    this.clipBehavior = Clip.antiAlias,
    this.containerColor,
    this.containerBorderRadius = const BorderRadius.all(
      Radius.circular(NixListPhysics.containerRadius),
    ),
    this.containerBorder,
    this.containerPadding = const EdgeInsets.all(4.0),
    this.gap,
    this.itemSpacing = NixListPhysics.itemGap,
    this.outerItemRadius,
    this.enableNeighbourSquish = true,
    this.selectionMode = NixSelectionMode.none,
    this.selectedIndices,
    this.onSelectionChanged,
    this.playingIndex,
    this.emptyPlaceholder,
    this.swipeMode = NixSwipeMode.dismiss,
    this.swipeDirection = NixSwipeDirection.both,
    this.actionButtonWidthRatio = 2.0 / 3.0,
    this.swipePullLimit,
    this.swipeOverPullLimit = 84.0,
    this.dropTargetColor,
    this.dropTargetBorder,
    this.dropTargetBorderRadius,
    this.enableAppearAnimation = true,
    this.enableItemTransitions = true,
    this.transitionStyle = NixListTransitionStyle.nix,
    this.transitionDuration = NixListPhysics.defaultTransitionDuration,
    this.transitionStaggerDelay = NixListPhysics.defaultStaggerDelay,
  }) : itemCount = null,
       itemBuilder = null,
       separatorBuilder = null;

  /// Creates a lazily-built [NixListView] using an [itemBuilder].
  const NixListView.builder({
    super.key,
    required int this.itemCount,
    required Widget Function(BuildContext context, int index) this.itemBuilder,
    this.controller,
    this.scrollDirection = Axis.vertical,
    this.physics,
    this.padding = const EdgeInsets.all(16.0),
    this.scrollPadding,
    this.shrinkWrap = false,
    this.onReorder,
    this.onReorderStart,
    this.onReorderEnd,
    this.reorderable = false,
    this.canReorderOnLongPress = true,
    this.reorderTrigger = NixReorderTrigger.both,
    this.buildDefaultDragHandles = true,
    this.enableContainer = true,
    this.enableInnerClipping = true,
    this.innerClipBorderRadius,
    this.clipBehavior = Clip.antiAlias,
    this.containerColor,
    this.containerBorderRadius = const BorderRadius.all(
      Radius.circular(NixListPhysics.containerRadius),
    ),
    this.containerBorder,
    this.containerPadding = const EdgeInsets.all(4.0),
    this.gap,
    this.itemSpacing = NixListPhysics.itemGap,
    this.outerItemRadius,
    this.enableNeighbourSquish = true,
    this.selectionMode = NixSelectionMode.none,
    this.selectedIndices,
    this.onSelectionChanged,
    this.playingIndex,
    this.emptyPlaceholder,
    this.swipeMode = NixSwipeMode.dismiss,
    this.swipeDirection = NixSwipeDirection.both,
    this.actionButtonWidthRatio = 2.0 / 3.0,
    this.swipePullLimit,
    this.swipeOverPullLimit = 84.0,
    this.dropTargetColor,
    this.dropTargetBorder,
    this.dropTargetBorderRadius,
    this.enableAppearAnimation = true,
    this.enableItemTransitions = true,
    this.transitionStyle = NixListTransitionStyle.nix,
    this.transitionDuration = NixListPhysics.defaultTransitionDuration,
    this.transitionStaggerDelay = NixListPhysics.defaultStaggerDelay,
  }) : children = null,
       separatorBuilder = null;

  /// Creates a separated [NixListView] using an [itemBuilder] and [separatorBuilder].
  const NixListView.separated({
    super.key,
    required int this.itemCount,
    required Widget Function(BuildContext context, int index) this.itemBuilder,
    required Widget Function(BuildContext context, int index)
    this.separatorBuilder,
    this.controller,
    this.scrollDirection = Axis.vertical,
    this.physics,
    this.padding = const EdgeInsets.all(16.0),
    this.scrollPadding,
    this.shrinkWrap = false,
    this.onReorder,
    this.onReorderStart,
    this.onReorderEnd,
    this.reorderable = false,
    this.canReorderOnLongPress = true,
    this.reorderTrigger = NixReorderTrigger.both,
    this.buildDefaultDragHandles = true,
    this.enableContainer = true,
    this.enableInnerClipping = true,
    this.innerClipBorderRadius,
    this.clipBehavior = Clip.antiAlias,
    this.containerColor,
    this.containerBorderRadius = const BorderRadius.all(
      Radius.circular(NixListPhysics.containerRadius),
    ),
    this.containerBorder,
    this.containerPadding = const EdgeInsets.all(4.0),
    this.gap,
    this.itemSpacing = NixListPhysics.itemGap,
    this.outerItemRadius,
    this.enableNeighbourSquish = true,
    this.selectionMode = NixSelectionMode.none,
    this.selectedIndices,
    this.onSelectionChanged,
    this.playingIndex,
    this.emptyPlaceholder,
    this.swipeMode = NixSwipeMode.dismiss,
    this.swipeDirection = NixSwipeDirection.both,
    this.actionButtonWidthRatio = 2.0 / 3.0,
    this.swipePullLimit,
    this.swipeOverPullLimit = 84.0,
    this.dropTargetColor,
    this.dropTargetBorder,
    this.dropTargetBorderRadius,
    this.enableAppearAnimation = true,
    this.enableItemTransitions = true,
    this.transitionStyle = NixListTransitionStyle.nix,
    this.transitionDuration = NixListPhysics.defaultTransitionDuration,
    this.transitionStaggerDelay = NixListPhysics.defaultStaggerDelay,
  }) : children = null;

  /// Explicit list of children.
  final List<Widget>? children;

  /// Explicit number of items when using builders.
  final int? itemCount;

  /// Effective number of items in the list.
  int get effectiveItemCount => children?.length ?? itemCount ?? 0;

  /// Builder for indexed items.
  final Widget Function(BuildContext context, int index)? itemBuilder;

  /// Optional separator builder.
  final Widget Function(BuildContext context, int index)? separatorBuilder;

  /// Optional scroll controller.
  final ScrollController? controller;

  /// Scroll axis direction.
  final Axis scrollDirection;

  /// Scroll physics.
  final ScrollPhysics? physics;

  /// Outer padding around the list or container.
  final EdgeInsetsGeometry padding;

  /// Inner content padding passed directly to the scrollable [ListView.builder].
  final EdgeInsetsGeometry? scrollPadding;

  /// Whether the scroll view wraps its content tightly.
  final bool shrinkWrap;

  /// Callback executed when an item is reordered.
  final void Function(int oldIndex, int newIndex)? onReorder;

  /// Called when a reorder drag begins for item at `index`.
  final void Function(int index)? onReorderStart;

  /// Called when a reorder drag settles or cancels.
  final VoidCallback? onReorderEnd;

  /// Whether items can be dragged to reorder.
  final bool reorderable;

  /// Whether long-pressing an item starts reordering.
  final bool canReorderOnLongPress;

  /// Determines how items can be dragged to reorder:
  /// - [NixReorderTrigger.both]: Can drag using [NixReorderHandle] or long-pressing the whole item.
  /// - [NixReorderTrigger.handleOnly]: Can ONLY drag using a [NixReorderHandle].
  /// - [NixReorderTrigger.wholeItem]: Can drag by long-pressing anywhere on the whole list item.
  final NixReorderTrigger reorderTrigger;

  /// Whether to automatically render default drag handles ([NixReorderHandle])
  /// for list items when [reorderable] is true and [reorderTrigger] allows handles.
  ///
  /// Modeled after Flutter's native [ReorderableListView.buildDefaultDragHandles].
  /// Defaults to true. Set to false if you supply your own [NixReorderHandle]
  /// or [NixReorderDragListener] inside item content.
  final bool buildDefaultDragHandles;

  /// Whether to wrap items in the segmented surface container.
  final bool enableContainer;

  /// Custom background color for the segmented container.
  /// Defaults to [ColorScheme.surfaceContainer].
  final Color? containerColor;

  /// Corner radius of the outer container. Defaults to 16px.
  final BorderRadius containerBorderRadius;

  /// Optional border around the outer container.
  final BoxBorder? containerBorder;

  /// Inner padding inside the container surrounding the items. Defaults to 4px.
  final EdgeInsetsGeometry containerPadding;

  /// Whether to clip the inner list to the container's rounded corner bounds.
  ///
  /// Defaults to `true`. When set to `false`, inner [ClipRRect] clipping is disabled,
  /// allowing child shadows, custom elevations, or borders to render without being clipped.
  final bool enableInnerClipping;

  /// Optional custom border radius for inner clipping.
  ///
  /// If null and [enableInnerClipping] is true, automatically derives from
  /// [containerBorderRadius] reduced by the container padding inset.
  final BorderRadius? innerClipBorderRadius;

  /// The clip behavior applied when [enableInnerClipping] is true.
  ///
  /// Defaults to [Clip.antiAlias]. Setting this to [Clip.none] or setting
  /// [enableInnerClipping] to `false` disables inner clipping.
  final Clip clipBehavior;

  /// Optional spacing/gap between adjacent list items. Defaults to 2px ([NixListPhysics.itemGap]).
  ///
  /// Can be specified via [gap] or [itemSpacing].
  final double? gap;

  /// Spacing between adjacent list items. Defaults to 2px ([NixListPhysics.itemGap]).
  final double itemSpacing;

  /// Optional outer corner radius override for top/bottom and standalone items.
  final double? outerItemRadius;

  /// Effective spacing/gap between adjacent list items.
  double get effectiveItemSpacing => gap ?? itemSpacing;

  /// Whether adjacent items dynamically squish and displace during drag/swipe gestures.
  final bool enableNeighbourSquish;

  /// Multi-select or single-select mode.
  final NixSelectionMode selectionMode;

  /// The currently selected indices.
  final Set<int>? selectedIndices;

  /// Callback when the selected indices change.
  final ValueChanged<Set<int>>? onSelectionChanged;

  /// Index of the item that is actively playing / active.
  final int? playingIndex;

  /// Optional placeholder displayed when [itemCount] is 0.
  final Widget? emptyPlaceholder;

  /// Default swipe mode for descendant [NixListItem]s (dismiss or action buttons).
  final NixSwipeMode swipeMode;

  /// Permitted swipe directions for descendant [NixListItem]s.
  final NixSwipeDirection swipeDirection;

  /// Default width-to-height ratio for built-in swipe action buttons in
  /// [NixSwipeMode.actions]. Defaults to `2 / 3` (`0.667` of item height).
  final double actionButtonWidthRatio;

  /// Optional maximum horizontal swipe pull distance (in logical pixels) for
  /// descendant [NixListItem]s in [NixSwipeMode.actions].
  final double? swipePullLimit;

  /// Maximum elastic over-pull distance beyond the resting action buttons width
  /// in [NixSwipeMode.actions]. Defaults to `84.0`.
  final double swipeOverPullLimit;

  /// Background color of the drop target slot while an item is being dragged.
  /// If null, defaults to primary color with 0.14 opacity.
  final Color? dropTargetColor;

  /// Border of the drop target slot while an item is being dragged.
  /// If null, defaults to a subtle primary border.
  final BoxBorder? dropTargetBorder;

  /// Corner radius of the drop target slot while an item is being dragged.
  /// If null, automatically computes the segmented radius of its current target place.
  final BorderRadius? dropTargetBorderRadius;

  /// Whether items animate in sequentially when the list first appears or
  /// transitions from an empty state. Defaults to `true`.
  final bool enableAppearAnimation;

  /// Whether dynamically inserted/removed keyed items and empty-state switches
  /// animate in and out smoothly. Defaults to `true`.
  final bool enableItemTransitions;

  /// Aesthetic transition preset applied when list items appear or disappear.
  /// Defaults to [NixListTransitionStyle.nix].
  final NixListTransitionStyle transitionStyle;

  /// Duration of each item's appear/disappear transition.
  /// Defaults to [NixListPhysics.defaultTransitionDuration] (`280ms`).
  final Duration transitionDuration;

  /// Per-item stagger delay when cascading list items into view.
  /// Defaults to [NixListPhysics.defaultStaggerDelay] (`36ms`).
  final Duration transitionStaggerDelay;

  @override
  State<NixListView> createState() => _NixListViewState();
}

class _NixListViewState extends State<NixListView>
    with TickerProviderStateMixin {
  final GlobalKey _listContainerKey = GlobalKey();
  final Map<Key, GlobalKey> _measurementKeys = {};
  final Map<int, GlobalKey> _measurementKeysByIndex = {};
  final List<double> _restingSlotTops = [];
  final List<double> _restingSlotHeights = [];
  final List<double> _restingSlotCenters = [];

  BuildContext? _frameCacheContext;
  final Map<int, Widget> _frameRawChildCache = {};
  final Map<int, ({bool selected, bool playing, Key itemKey, bool hasExplicitKey})>
  _frameMetaCache = {};
  bool _frameCacheClearScheduled = false;

  late final BoundedSingleMotionController _settleController;
  Animation<double>? _settleAnimation;
  Animation<double>? _settleXAnimation;

  // Reorder Gestures (Flutter-native architecture)
  MultiDragGestureRecognizer? _recognizer;
  int? _recognizerPointer;

  // Active Drag State
  int? _draggedIndex;
  int? _hoverTargetIndex;
  final ValueNotifier<Offset> _dragOffsetNotifier = ValueNotifier<Offset>(
    Offset.zero,
  );
  double _draggedInitialTop = 0.0;
  double _draggedHeight = 56.0;

  // Active swiping item index for dynamic neighbor corner sealing
  int? _activeSwipingIndex;

  // Internal selection state if not controlled externally
  late Set<int> _internalSelected;
  final Set<int> _actionOpenIndices = <int>{};
  bool _justReordered = false;

  // Appear / disappear transition tracking
  final GlobalKey _appearContentKey = GlobalKey();
  late final BoundedSingleMotionController _containerAppearController;
  final List<_NixVisualListEntry> _entries = [];
  final Set<Key> _swipeDismissedKeys = <Key>{};
  final Set<int> _initialTransitionIndices = <int>{};
  int _appearEpoch = 0;
  int _insertBatchId = 1;
  int _nextExitId = 0;
  bool _hasBuiltOnce = false;
  int _prevActiveCount = 0;

  Motion _resolveAppearContainerMotion() {
    final ms = math.max(
      180,
      (widget.transitionDuration.inMilliseconds * 0.85).round(),
    );
    return NixMotion.expressive.scaleTo(Duration(milliseconds: ms));
  }

  @override
  void initState() {
    super.initState();
    _internalSelected = widget.selectedIndices != null
        ? Set<int>.from(widget.selectedIndices!)
        : <int>{};

    _settleController = BoundedSingleMotionController(
      vsync: this,
      motion: NixMotion.reorderSettle,
      initialValue: 0.0,
      velocityTracking: const VelocityTracking.off(),
    );
    _settleController.addListener(() {
      if (_settleController.isAnimating && _settleAnimation != null) {
        _dragOffsetNotifier.value = Offset(
          _settleXAnimation?.value ?? _dragOffsetNotifier.value.dx,
          _settleAnimation!.value,
        );
      }
    });

    _containerAppearController = BoundedSingleMotionController(
      vsync: this,
      motion: _resolveAppearContainerMotion(),
      initialValue:
          (widget.enableAppearAnimation &&
              widget.transitionStyle != NixListTransitionStyle.none)
          ? 0.0
          : 1.0,
      velocityTracking: const VelocityTracking.off(),
    );
    if (_containerAppearController.value == 0.0) {
      _containerAppearController.forward(from: 0.0);
    }
  }

  @override
  void didUpdateWidget(covariant NixListView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectionMode == NixSelectionMode.none) {
      _internalSelected.clear();
    } else if (widget.selectedIndices != null) {
      _internalSelected = Set<int>.from(widget.selectedIndices!);
    }
    if (widget.transitionDuration != oldWidget.transitionDuration) {
      _containerAppearController.motion = _resolveAppearContainerMotion();
    }
    if (widget.effectiveItemCount != oldWidget.effectiveItemCount ||
        !widget.reorderable) {
      _measurementKeysByIndex.clear();
      if (!widget.reorderable) {
        _measurementKeys.clear();
      } else if (_measurementKeys.length >
          math.max(64, widget.effectiveItemCount * 2)) {
        _measurementKeys.removeWhere((_, key) => key.currentContext == null);
      }
      _activeSwipingIndex = null;
      _actionOpenIndices.clear();
    } else {
      _actionOpenIndices.removeWhere((i) => i >= widget.effectiveItemCount);
    }
    _clearFrameCache();
  }

  void _clearFrameCache() {
    _frameCacheContext = null;
    _frameRawChildCache.clear();
    _frameMetaCache.clear();
  }

  void _scheduleFrameCacheClear() {
    if (_frameCacheClearScheduled) return;
    _frameCacheClearScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _frameCacheClearScheduled = false;
      if (mounted) {
        _clearFrameCache();
      }
    });
  }

  @override
  void dispose() {
    _clearFrameCache();
    _measurementKeys.clear();
    _measurementKeysByIndex.clear();
    _dragOffsetNotifier.dispose();
    _containerAppearController.dispose();
    _settleController.dispose();
    _recognizer?.dispose();
    _recognizer = null;
    _recognizerPointer = null;
    super.dispose();
  }

  void _handleItemSelect(int index, bool selected) {
    if (_activeSwipingIndex == index || _actionOpenIndices.contains(index)) {
      return;
    }
    setState(() {
      if (widget.selectionMode == NixSelectionMode.single) {
        _internalSelected.clear();
        if (selected) {
          _internalSelected.add(index);
        }
      } else if (widget.selectionMode == NixSelectionMode.multi) {
        if (selected) {
          _internalSelected.add(index);
        } else {
          _internalSelected.remove(index);
        }
      }
    });

    widget.onSelectionChanged?.call(Set<int>.from(_internalSelected));
  }

  void _startItemDragReorder({
    required int index,
    required PointerDownEvent event,
    required MultiDragGestureRecognizer recognizer,
  }) {
    _actionOpenIndices.removeWhere((i) => i >= widget.effectiveItemCount);
    if (!widget.reorderable ||
        widget.onReorder == null ||
        widget.reorderTrigger == NixReorderTrigger.disabled ||
        widget.selectionMode != NixSelectionMode.none ||
        index < 0 ||
        index >= widget.effectiveItemCount ||
        _activeSwipingIndex != null ||
        _actionOpenIndices.isNotEmpty) {
      recognizer.dispose();
      return;
    }
    final rawChild = _getRawChild(context, index);
    if (rawChild is NixListItem && !rawChild.canReorder) {
      recognizer.dispose();
      return;
    }

    if (_draggedIndex != null) {
      _cancelDrag();
    } else if (_recognizer != null && _recognizerPointer != event.pointer) {
      _recognizer!.dispose();
      _recognizer = null;
      _recognizerPointer = null;
    }

    recognizer.onStart = (position) => _handleDragStart(index, position);
    recognizer.addPointer(event);
    _recognizer = recognizer;
    _recognizerPointer = event.pointer;
  }

  void _startPointerDrag(
    int index,
    PointerDownEvent event, {
    required bool isImmediate,
  }) {
    final settings = MediaQuery.maybeGestureSettingsOf(context);
    _startItemDragReorder(
      index: index,
      event: event,
      recognizer: isImmediate
          ? (ImmediateMultiDragGestureRecognizer(debugOwner: this)
              ..gestureSettings = settings)
          : (DelayedMultiDragGestureRecognizer(
              delay: const Duration(milliseconds: 200),
              debugOwner: this,
            )..gestureSettings = settings),
    );
  }

  Key _getItemKey(int index) {
    final cachedMeta = _frameMetaCache[index];
    if (cachedMeta != null) return cachedMeta.itemKey;
    final rawChild = _getRawChild(context, index);
    final hasExplicit = rawChild.key != null;
    final itemKey = rawChild.key ?? ValueKey<String>('nix_item_$index');
    _frameMetaCache[index] = _extractChildMeta(rawChild, itemKey, hasExplicit);
    return itemKey;
  }

  double _measureItemHeight(int index) {
    final ctx = _measurementKeysByIndex[index]?.currentContext;
    if (ctx != null) {
      final box = ctx.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        return box.size.height;
      }
    }
    return 56.0;
  }

  Drag? _handleDragStart(int index, Offset startPosition) {
    if (index < 0 ||
        index >= widget.effectiveItemCount ||
        _settleController.isAnimating ||
        widget.selectionMode != NixSelectionMode.none ||
        !widget.reorderable ||
        widget.onReorder == null ||
        widget.reorderTrigger == NixReorderTrigger.disabled) {
      return null;
    }
    final rawChild = _getRawChild(context, index);
    if (rawChild is NixListItem && !rawChild.canReorder) {
      return null;
    }

    HapticFeedback.mediumImpact();
    widget.onReorderStart?.call(index);

    // Cache the exact resting tops, heights, and centers of all items BEFORE anything moves.
    // Extrapolate offscreen slots cleanly from nearest mounted items so scrolled ListView.builder
    // never collides offscreen indices with visible viewport slots.
    _restingSlotTops.clear();
    _restingSlotHeights.clear();
    _restingSlotCenters.clear();

    final int count = widget.effectiveItemCount;
    final List<double?> measuredTops = List<double?>.filled(count, null);
    final List<double?> measuredHeights = List<double?>.filled(count, null);
    int? firstMounted;
    int? lastMounted;

    final containerBox =
        _listContainerKey.currentContext?.findRenderObject() as RenderBox?;
    for (int i = 0; i < count; i++) {
      final ctx = _measurementKeysByIndex[i]?.currentContext;
      if (ctx != null) {
        final box = ctx.findRenderObject() as RenderBox?;
        if (box != null && box.hasSize && containerBox != null) {
          measuredTops[i] =
              box.localToGlobal(Offset.zero, ancestor: containerBox).dy;
          measuredHeights[i] = box.size.height;
          firstMounted ??= i;
          lastMounted = i;
        }
      }
    }

    final double draggedMeasuredHeight = measuredHeights[index] ?? 56.0;
    final double fallbackStep =
        draggedMeasuredHeight + widget.effectiveItemSpacing;

    for (int i = 0; i < count; i++) {
      final double h = measuredHeights[i] ?? draggedMeasuredHeight;
      double top;
      if (measuredTops[i] != null) {
        top = measuredTops[i]!;
      } else if (firstMounted != null && i < firstMounted) {
        top = measuredTops[firstMounted]! - (firstMounted - i) * fallbackStep;
      } else if (lastMounted != null && i > lastMounted) {
        top = measuredTops[lastMounted]! + (i - lastMounted) * fallbackStep;
      } else {
        top = i * fallbackStep;
      }
      _restingSlotTops.add(top);
      _restingSlotHeights.add(h);
      _restingSlotCenters.add(top + (h / 2.0));
    }

    final initialTop = _restingSlotTops[index];
    final height = _restingSlotHeights[index];

    _dragOffsetNotifier.value = Offset.zero;
    setState(() {
      _draggedIndex = index;
      _hoverTargetIndex = index;
      _draggedInitialTop = initialTop;
      _draggedHeight = height;
    });

    return _NixReorderDragSession(
      onUpdate: (details) => _updateDrag(details),
      onEnd: (details) => _finishDrag(details),
      onCancel: () => _cancelDrag(),
    );
  }

  void _updateDrag(DragUpdateDetails details) {
    if (_draggedIndex == null || _settleController.isAnimating) return;

    final currentOffset = _dragOffsetNotifier.value;
    final newOffsetY = currentOffset.dy + details.delta.dy;
    final newOffsetX = (currentOffset.dx + details.delta.dx * 0.4).clamp(
      -28.0,
      28.0,
    );

    // Current center of the floating dragged card
    final currentDraggedCenter =
        _draggedInitialTop + (_draggedHeight / 2.0) + newOffsetY;

    // Compare against the STATIC, FIXED resting slot centers
    int bestSlot = _draggedIndex!;
    double minDistance = double.infinity;

    for (int i = 0; i < _restingSlotCenters.length; i++) {
      final distance = (currentDraggedCenter - _restingSlotCenters[i]).abs();
      if (distance < minDistance) {
        minDistance = distance;
        bestSlot = i;
      }
    }

    _dragOffsetNotifier.value = Offset(newOffsetX, newOffsetY);

    if (bestSlot != _hoverTargetIndex) {
      HapticFeedback.selectionClick();
      setState(() {
        _hoverTargetIndex = bestSlot;
      });
    }
  }

  void _finishDrag(DragEndDetails details) {
    _recognizer?.dispose();
    _recognizer = null;
    _recognizerPointer = null;

    if (_draggedIndex == null || _settleController.isAnimating) return;

    final from = _draggedIndex!;
    final to = _hoverTargetIndex ?? from;

    _settleToSlot(from, to);
  }

  void _settleToSlot(int from, int to) {
    double targetTop = _draggedInitialTop;
    if (_restingSlotTops.isNotEmpty &&
        to >= 0 &&
        to < _restingSlotTops.length) {
      targetTop = _restingSlotTops[to];
    }
    final targetOffsetY = targetTop - _draggedInitialTop;
    final currentOffset = _dragOffsetNotifier.value;

    _settleAnimation = Tween<double>(begin: currentOffset.dy, end: targetOffsetY)
        .animate(_settleController);

    _settleXAnimation = Tween<double>(begin: currentOffset.dx, end: 0.0)
        .animate(_settleController);

    _settleController.forward(from: 0.0).then((_) {
      if (!mounted) return;

      HapticFeedback.lightImpact();

      if (from != to) {
        _justReordered = true;
        widget.onReorder?.call(from, to);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _justReordered = false;
            });
          }
        });
      }

      _dragOffsetNotifier.value = Offset.zero;
      setState(() {
        _draggedIndex = null;
        _hoverTargetIndex = null;
      });
      widget.onReorderEnd?.call();
    });
  }

  void _cancelDrag() {
    _recognizer?.dispose();
    _recognizer = null;
    _recognizerPointer = null;

    if (_draggedIndex == null) {
      widget.onReorderEnd?.call();
      return;
    }
    _settleToSlot(_draggedIndex!, _draggedIndex!);
  }

  void _cancelPendingReorder() {
    if (_draggedIndex == null) {
      _recognizer?.dispose();
      _recognizer = null;
      _recognizerPointer = null;
    }
  }

  void _handleSwipeUpdate(int index, double offset) {
    if (_activeSwipingIndex != index) {
      setState(() {
        _activeSwipingIndex = index;
      });
    }
  }

  void _handleSwipeEnd(int index) {
    setState(() {
      if (_activeSwipingIndex == index || _activeSwipingIndex != null) {
        _activeSwipingIndex = null;
      }
    });
  }

  void _handleActionOpenChanged(int index, bool isOpen) {
    if (isOpen) {
      if (!_actionOpenIndices.contains(index)) {
        setState(() {
          _actionOpenIndices.add(index);
        });
      }
    } else {
      if (_actionOpenIndices.contains(index)) {
        setState(() {
          _actionOpenIndices.remove(index);
        });
      }
    }
  }

  void _handleItemDismissed(int index) {
    if (index < 0 || index >= widget.effectiveItemCount) return;
    _swipeDismissedKeys.add(_getItemKey(index));
  }

  ({bool selected, bool playing, Key itemKey, bool hasExplicitKey})
  _extractChildMeta(
    Widget raw,
    Key itemKey,
    bool hasExplicitKey,
  ) {
    if (raw is NixListItem) {
      return (
        selected: raw.isSelected,
        playing: raw.isPlaying || raw.isActive,
        itemKey: itemKey,
        hasExplicitKey: hasExplicitKey,
      );
    }
    return (
      selected: false,
      playing: false,
      itemKey: itemKey,
      hasExplicitKey: hasExplicitKey,
    );
  }

  ({bool selected, bool playing, Key itemKey, bool hasExplicitKey})
  _inspectChild(
    BuildContext context,
    int index,
  ) {
    if (index < 0 || index >= widget.effectiveItemCount) {
      return (
        selected: false,
        playing: false,
        itemKey: ValueKey<String>('nix_item_$index'),
        hasExplicitKey: false,
      );
    }

    if (widget.children != null) {
      final raw = widget.children![index];
      final hasExplicit = raw.key != null;
      final key = raw.key ?? ValueKey<String>('nix_item_$index');
      return _extractChildMeta(raw, key, hasExplicit);
    }

    if (!identical(_frameCacheContext, context)) {
      _frameRawChildCache.clear();
      _frameMetaCache.clear();
      _frameCacheContext = context;
    }

    final existing = _frameMetaCache[index];
    if (existing != null) {
      return existing;
    }

    final raw = widget.itemBuilder!(context, index);
    final hasExplicit = raw.key != null;
    final key = raw.key ?? ValueKey<String>('nix_item_$index');
    final meta = _extractChildMeta(raw, key, hasExplicit);
    _frameMetaCache[index] = meta;
    _frameRawChildCache[index] = raw;
    _scheduleFrameCacheClear();
    return meta;
  }

  Widget _takeOrBuildRawChild(BuildContext context, int index) {
    if (widget.children != null) {
      return widget.children![index];
    }
    if (!identical(_frameCacheContext, context)) {
      _frameRawChildCache.clear();
      _frameMetaCache.clear();
      _frameCacheContext = context;
    }
    final cached = _frameRawChildCache.remove(index);
    if (cached != null) {
      return cached;
    }
    final raw = widget.itemBuilder!(context, index);
    final hasExplicit = raw.key != null;
    final key = raw.key ?? ValueKey<String>('nix_item_$index');
    _frameMetaCache[index] = _extractChildMeta(raw, key, hasExplicit);
    _scheduleFrameCacheClear();
    return raw;
  }

  bool _isChildSelectedWithContext(BuildContext context, int index) {
    if (index < 0 || index >= widget.effectiveItemCount) return false;
    if (_activeSwipingIndex == index || _actionOpenIndices.contains(index)) {
      return false;
    }
    if (widget.selectionMode != NixSelectionMode.none &&
        _internalSelected.contains(index)) {
      return true;
    }
    return _inspectChild(context, index).selected;
  }

  bool _isChildPlayingWithContext(BuildContext context, int index) {
    if (index < 0 || index >= widget.effectiveItemCount) return false;
    if (_activeSwipingIndex == index || _actionOpenIndices.contains(index)) {
      return false;
    }
    if (widget.playingIndex == index) return true;
    return _inspectChild(context, index).playing;
  }

  Widget _getRawChild(BuildContext context, int index) {
    if (widget.children != null) {
      return widget.children![index];
    }
    if (identical(_frameCacheContext, context)) {
      final cached = _frameRawChildCache[index];
      if (cached != null) return cached;
    }
    return widget.itemBuilder!(context, index);
  }

  Widget _buildScopedChild(
    BuildContext context,
    int index, {
    _NixVisualListEntry? entry,
  }) {
    final rawChild = _takeOrBuildRawChild(context, index);
    final itemKey =
        _frameMetaCache[index]?.itemKey ??
        rawChild.key ??
        ValueKey<String>('nix_item_$index');
    final GlobalKey? measurementKey = widget.reorderable
        ? (_measurementKeysByIndex[index] = _measurementKeys.putIfAbsent(
            itemKey,
            () => GlobalKey(),
          ))
        : null;

    final theme = Theme.of(context);
    final nixTheme = NixThemeData.maybeOverrideOf(context);
    final colors = theme.colorScheme;
    final double resolvedOuterRadius =
        widget.outerItemRadius ??
        nixTheme?.listOuterRadius ??
        NixListPhysics.outerItemRadius;

    final bool isItemActiveSwiping =
        _activeSwipingIndex == index || _actionOpenIndices.contains(index);
    final bool isSelected =
        !isItemActiveSwiping &&
        ((widget.selectionMode != NixSelectionMode.none &&
                _internalSelected.contains(index)) ||
            (rawChild is NixListItem && rawChild.isSelected));
    final bool isPlaying =
        !isItemActiveSwiping &&
        (widget.playingIndex == index ||
            (rawChild is NixListItem &&
                (rawChild.isPlaying || rawChild.isActive)));
    final isDragged = _draggedIndex == index;

    // Target slot for drop target
    final targetSlot = _hoverTargetIndex ?? _draggedIndex;

    // Check neighbors detached state for dynamic corner radius morphing & sealing
    final bool prevSel = _isChildSelectedWithContext(context, index - 1);
    final bool prevPlay = _isChildPlayingWithContext(context, index - 1);
    final bool prevDetached =
        prevSel || prevPlay || (_activeSwipingIndex == index - 1);

    final bool nextSel = _isChildSelectedWithContext(context, index + 1);
    final bool nextPlay = _isChildPlayingWithContext(context, index + 1);
    final bool nextDetached =
        nextSel || nextPlay || (_activeSwipingIndex == index + 1);

    final isCurrentActive = isSelected || isPlaying;

    final prevSameState =
        isCurrentActive ? (prevSel || prevPlay) : !prevDetached;

    final nextSameState =
        isCurrentActive ? (nextSel || nextPlay) : !nextDetached;

    // Calculate slot shift during reorder (Reorder opens slots cleanly)
    double slotShiftFraction = 0.0;
    if (_draggedIndex != null && _hoverTargetIndex != null) {
      final from = _draggedIndex!;
      final to = _hoverTargetIndex!;

      final double currentItemHeight =
          (_restingSlotHeights.isNotEmpty && index < _restingSlotHeights.length)
          ? _restingSlotHeights[index]
          : _measureItemHeight(index);

      final double step = (_draggedHeight + widget.effectiveItemSpacing);
      final double fractionStep = currentItemHeight > 0
          ? (step / currentItemHeight)
          : 1.0;

      if (isDragged) {
        if (_restingSlotTops.length > to && _restingSlotTops.length > from) {
          final double targetPixelShift =
              _restingSlotTops[to] - _restingSlotTops[from];
          slotShiftFraction = currentItemHeight > 0
              ? (targetPixelShift / currentItemHeight)
              : (to - from).toDouble();
        } else {
          slotShiftFraction = (to - from) * fractionStep;
        }
      } else if (from < to && index > from && index <= to) {
        slotShiftFraction = -fractionStep;
      } else if (from > to && index < from && index >= to) {
        slotShiftFraction = fractionStep;
      }
    }

    final isSelectable = widget.selectionMode != NixSelectionMode.none;

    Widget childContent = rawChild;
    if (isDragged) {
      final effectiveDropTargetColor =
          widget.dropTargetColor ??
          (nixTheme?.primary ?? colors.primary).withValues(alpha: 0.14);

      final effectiveDropTargetBorder = widget.dropTargetBorder;

      final effectiveDropTargetRadius =
          widget.dropTargetBorderRadius ??
          NixListPhysics.computeSegmentedRadius(
            index: targetSlot ?? index,
            totalCount: widget.effectiveItemCount,
            outerRadius: resolvedOuterRadius,
            detachedRadius: resolvedOuterRadius,
          );

      childContent = NixMotionContainer(
        motion: NixMotion.smooth.scaleTo(const Duration(milliseconds: 140)),
        width: double.infinity,
        height: _draggedHeight > 0 ? _draggedHeight : 56.0,
        decoration: BoxDecoration(
          color: effectiveDropTargetColor,
          borderRadius: effectiveDropTargetRadius,
          border: effectiveDropTargetBorder,
        ),
      );
    }

    _actionOpenIndices.removeWhere((i) => i >= widget.effectiveItemCount);
    final bool isActionOpenForThisItem =
        _actionOpenIndices.contains(index) || _activeSwipingIndex == index;
    final isSelectMode = widget.selectionMode != NixSelectionMode.none;
    final effectiveTrigger = widget.reorderTrigger;
    final bool itemCanReorder =
        (rawChild is! NixListItem || rawChild.canReorder) &&
        !isActionOpenForThisItem;
    final isReorderDisabled =
        !widget.reorderable ||
        widget.onReorder == null ||
        isSelectMode ||
        effectiveTrigger == NixReorderTrigger.disabled ||
        !itemCanReorder ||
        _actionOpenIndices.isNotEmpty;

    final canReorderHandle =
        !isReorderDisabled &&
        (effectiveTrigger == NixReorderTrigger.handleOnly ||
            effectiveTrigger == NixReorderTrigger.both);
    final canReorderWholeItem =
        !isReorderDisabled &&
        widget.canReorderOnLongPress &&
        (effectiveTrigger == NixReorderTrigger.wholeItem ||
            effectiveTrigger == NixReorderTrigger.both);

    final shouldWrapDelayed =
        widget.reorderable &&
        widget.canReorderOnLongPress &&
        (widget.reorderTrigger == NixReorderTrigger.both ||
            widget.reorderTrigger == NixReorderTrigger.wholeItem);

    Widget itemContent = childContent;
    if (shouldWrapDelayed) {
      itemContent = NixReorderDelayedDragListener(
        index: index,
        enabled: canReorderWholeItem,
        child: itemContent,
      );
    }

    final nixScopeWidget = NixListScope(
      index: index,
      totalCount: widget.effectiveItemCount,
      isSelected: isSelected,
      isSelectable: isSelectable,
      isPlaying: isPlaying,
      prevDetached: prevDetached,
      nextDetached: nextDetached,
      prevSameState: prevSameState,
      nextSameState: nextSameState,
      isDragged: isDragged,
      isReordering: _draggedIndex != null,
      startItemDragReorder: canReorderHandle || canReorderWholeItem
          ? _startItemDragReorder
          : null,
      onStartReorder: canReorderHandle
          ? (idx, event) => _startPointerDrag(idx, event, isImmediate: true)
          : null,
      onStartDelayedReorder: canReorderWholeItem
          ? (idx, event) => _startPointerDrag(idx, event, isImmediate: false)
          : null,
      onCancelReorder: _cancelPendingReorder,
      onSwipeUpdate: _handleSwipeUpdate,
      onSwipeEnd: _handleSwipeEnd,
      onItemDismissed: _handleItemDismissed,
      onItemSelect: _handleItemSelect,
      onActionOpenChanged: _handleActionOpenChanged,
      swipeMode: widget.swipeMode,
      swipeDirection: widget.swipeDirection,
      actionButtonWidthRatio: widget.actionButtonWidthRatio,
      swipePullLimit: widget.swipePullLimit,
      swipeOverPullLimit: widget.swipeOverPullLimit,
      buildDefaultDragHandles: widget.buildDefaultDragHandles,
      canReorderHandle: canReorderHandle,
      outerItemRadius: resolvedOuterRadius,
      child: itemContent,
    );

    final bool hasSeparator =
        index < widget.effectiveItemCount - 1 &&
        (widget.separatorBuilder != null || widget.effectiveItemSpacing > 0);
    if (entry != null) {
      entry.lastBuiltScopedSnapshot = nixScopeWidget;
      entry.lastHadTrailingGap =
          widget.effectiveItemSpacing > 0 &&
          index < widget.effectiveItemCount - 1;
    }

    Widget item = KeyedSubtree(
      key: measurementKey,
      child: nixScopeWidget,
    );

    // Animate slot shifts ONLY when actively reordering, never for static scrolling items
    if (_draggedIndex != null || _justReordered) {
      item = NixMotionSlide(
        offset: Offset(0, slotShiftFraction),
        motion: _justReordered
            ? const Motion.instant()
            : NixMotion.expressive.scaleTo(const Duration(milliseconds: 200)),
        child: item,
      );
    }

    // Wrap with custom separator or spacing between items
    if (hasSeparator) {
      if (widget.separatorBuilder != null) {
        final separator = widget.separatorBuilder!(context, index);
        item = Flex(
          direction: widget.scrollDirection,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: widget.scrollDirection == Axis.vertical
              ? CrossAxisAlignment.stretch
              : CrossAxisAlignment.center,
          children: [
            item,
            if (widget.effectiveItemSpacing > 0)
              Padding(
                padding: widget.scrollDirection == Axis.vertical
                    ? EdgeInsets.symmetric(
                        vertical: widget.effectiveItemSpacing / 2.0,
                      )
                    : EdgeInsets.symmetric(
                        horizontal: widget.effectiveItemSpacing / 2.0,
                      ),
                child: separator,
              )
            else
              separator,
          ],
        );
      } else {
        item = Padding(
          padding: widget.scrollDirection == Axis.vertical
              ? EdgeInsets.only(bottom: widget.effectiveItemSpacing)
              : EdgeInsets.only(right: widget.effectiveItemSpacing),
          child: item,
        );
      }
    }

    // Outer KeyedSubtree preserves item state and element identity across reorders
    return KeyedSubtree(key: itemKey, child: item);
  }

  bool _supportsFullKeyedDiff(bool isNonScrollable) {
    return widget.children != null ||
        isNonScrollable ||
        widget.effectiveItemCount <= 64;
  }

  void _reconcileEntries(BuildContext context) {
    final int count = widget.effectiveItemCount;

    if (count == 0 && widget.emptyPlaceholder != null) {
      _entries.clear();
      _swipeDismissedKeys.clear();
      _prevActiveCount = 0;
      return;
    }

    if (!_hasBuiltOnce || (_prevActiveCount == 0 && count > 0)) {
      if (_hasBuiltOnce) {
        _appearEpoch++;
        _initialTransitionIndices.clear();
        if (widget.enableAppearAnimation &&
            widget.transitionStyle != NixListTransitionStyle.none) {
          _containerAppearController.forward(from: 0.0);
        }
      }
      _entries.clear();
      _swipeDismissedKeys.clear();
      for (int i = 0; i < count; i++) {
        final meta = _inspectChild(context, i);
        _entries.add(
          _NixVisualListEntry(
            itemKey: meta.itemKey,
            hasExplicitKey: meta.hasExplicitKey,
            entryKey: ValueKey<_NixEntryKey>(_NixEntryKey(meta.itemKey, _appearEpoch)),
            activeIndex: i,
            animateSizeOnEnter: false,
            staggerIndex: math.min(i, 7),
            appearEpoch: _appearEpoch,
          ),
        );
      }
      _hasBuiltOnce = true;
      _prevActiveCount = count;
      return;
    }

    final newActive = <({Key itemKey, bool hasExplicitKey})>[];
    for (int i = 0; i < count; i++) {
      final meta = _inspectChild(context, i);
      newActive.add((
        itemKey: meta.itemKey,
        hasExplicitKey: meta.hasExplicitKey,
      ));
    }

    final oldActiveMap = <Key, _NixVisualListEntry>{
      for (final e in _entries)
        if (!e.isExiting) e.itemKey: e,
    };

    if (!widget.enableItemTransitions ||
        widget.transitionStyle == NixListTransitionStyle.none ||
        _justReordered) {
      final nextEntries = <_NixVisualListEntry>[];
      for (int i = 0; i < count; i++) {
        final a = newActive[i];
        final reused = oldActiveMap[a.itemKey];
        if (reused != null) {
          reused.activeIndex = i;
          nextEntries.add(reused);
        } else {
          final batchEpoch = ++_insertBatchId;
          nextEntries.add(
            _NixVisualListEntry(
              itemKey: a.itemKey,
              hasExplicitKey: a.hasExplicitKey,
              entryKey: ValueKey<_NixEntryKey>(_NixEntryKey(a.itemKey, batchEpoch)),
              activeIndex: i,
              animateSizeOnEnter: false,
              staggerIndex: 0,
              appearEpoch: batchEpoch,
            ),
          );
        }
      }
      _entries
        ..clear()
        ..addAll(nextEntries);
      _swipeDismissedKeys.clear();
      _prevActiveCount = count;
      return;
    }

    final newKeySet = <Key>{for (final a in newActive) a.itemKey};

    // Anchor each kept exiting snapshot after the nearest preceding surviving key
    final leadingExits = <_NixVisualListEntry>[];
    final trailingExitsByAnchor = <Key, List<_NixVisualListEntry>>{};
    Key? lastSurvivingAnchor;

    void addAnchoredExit(_NixVisualListEntry exitEntry) {
      final anchor = lastSurvivingAnchor;
      if (anchor == null) {
        leadingExits.add(exitEntry);
      } else {
        trailingExitsByAnchor.putIfAbsent(anchor, () => []).add(exitEntry);
      }
    }

    for (final old in _entries) {
      if (old.isExiting) {
        if (!newKeySet.contains(old.itemKey)) {
          addAnchoredExit(old);
        }
        continue;
      }

      if (newKeySet.contains(old.itemKey)) {
        lastSurvivingAnchor = old.itemKey;
      } else if (old.hasExplicitKey) {
        if (_swipeDismissedKeys.remove(old.itemKey)) {
          continue;
        }
        if (old.lastBuiltScopedSnapshot != null) {
          addAnchoredExit(
            _NixVisualListEntry(
              itemKey: old.itemKey,
              hasExplicitKey: true,
              entryKey: ValueKey<_NixExitingKey>(_NixExitingKey(_nextExitId++)),
              activeIndex: null,
              animateSizeOnEnter: false,
              staggerIndex: 0,
              appearEpoch: old.appearEpoch,
              isExiting: true,
              exitingSnapshot: IgnorePointer(
                child: old.lastBuiltScopedSnapshot!,
              ),
              exitingHasTrailingGap: old.lastHadTrailingGap,
            ),
          );
        }
      }
    }

    final nextEntries = <_NixVisualListEntry>[...leadingExits];
    int insertSeq = 0;

    for (int i = 0; i < count; i++) {
      final a = newActive[i];
      final reused = oldActiveMap[a.itemKey];
      if (reused != null) {
        reused.activeIndex = i;
        nextEntries.add(reused);
      } else {
        final batchEpoch = ++_insertBatchId;
        nextEntries.add(
          _NixVisualListEntry(
            itemKey: a.itemKey,
            hasExplicitKey: a.hasExplicitKey,
            entryKey: ValueKey<_NixEntryKey>(
              _NixEntryKey(a.itemKey, batchEpoch),
            ),
            activeIndex: i,
            animateSizeOnEnter: true,
            staggerIndex: insertSeq++,
            appearEpoch: batchEpoch,
          ),
        );
      }
      final trailing = trailingExitsByAnchor[a.itemKey];
      if (trailing != null) {
        nextEntries.addAll(trailing);
      }
    }

    _entries
      ..clear()
      ..addAll(nextEntries);
    _swipeDismissedKeys.clear();
    _prevActiveCount = count;
  }

  Widget _buildEntryWidget(BuildContext context, int visualIndex) {
    final entry = _entries[visualIndex];
    if (entry.isExiting) {
      Widget exitingChild = entry.exitingSnapshot ?? const SizedBox.shrink();
      if (entry.exitingHasTrailingGap && widget.effectiveItemSpacing > 0) {
        exitingChild = Padding(
          padding: widget.scrollDirection == Axis.vertical
              ? EdgeInsets.only(bottom: widget.effectiveItemSpacing)
              : EdgeInsets.only(right: widget.effectiveItemSpacing),
          child: exitingChild,
        );
      }
      return NixListItemTransition(
        key: entry.entryKey,
        style: widget.transitionStyle,
        duration: widget.transitionDuration,
        axis: widget.scrollDirection,
        animateSize: true,
        isExiting: true,
        enabled: widget.enableItemTransitions,
        onExitCompleted: () {
          if (mounted) {
            setState(() {
              _entries.removeWhere((e) => e.entryKey == entry.entryKey);
            });
          }
        },
        child: exitingChild,
      );
    }

    final activeIndex = entry.activeIndex!;
    final bool shouldAnimate = entry.animateSizeOnEnter
        ? widget.enableItemTransitions
        : widget.enableAppearAnimation;

    if (!shouldAnimate || widget.transitionStyle == NixListTransitionStyle.none) {
      return KeyedSubtree(
        key: entry.entryKey,
        child: _buildScopedChild(context, activeIndex, entry: entry),
      );
    }

    final Duration staggerDelay = entry.staggerIndex > 0
        ? widget.transitionStaggerDelay * math.min(entry.staggerIndex, 7)
        : Duration.zero;

    return NixListItemTransition(
      key: entry.entryKey,
      style: widget.transitionStyle,
      duration: widget.transitionDuration,
      staggerDelay: staggerDelay,
      axis: widget.scrollDirection,
      animateSize: entry.animateSizeOnEnter,
      enabled: true,
      child: _buildScopedChild(context, activeIndex, entry: entry),
    );
  }

  Widget _buildLazyAnimatedItem(BuildContext context, int index) {
    final bool containerStillAppearing =
        _containerAppearController.isAnimating ||
        _containerAppearController.value < 0.995;
    final bool shouldAnimateAppear =
        widget.enableAppearAnimation &&
        widget.transitionStyle != NixListTransitionStyle.none &&
        ((containerStillAppearing && index < 12) ||
            _initialTransitionIndices.contains(index));

    if (!shouldAnimateAppear) {
      return _buildScopedChild(context, index);
    }

    _initialTransitionIndices.add(index);
    final Duration delay = index > 0 && index < 8
        ? widget.transitionStaggerDelay * index
        : Duration.zero;
    final meta = _inspectChild(context, index);
    return NixListItemTransition(
      key: ValueKey<_NixEntryKey>(
        _NixEntryKey(meta.itemKey, _appearEpoch),
      ),
      style: widget.transitionStyle,
      duration: widget.transitionDuration,
      staggerDelay: delay,
      axis: widget.scrollDirection,
      enabled: true,
      child: _buildScopedChild(context, index),
    );
  }

  Widget _buildFloatingDraggedCard(BuildContext context) {
    if (_draggedIndex == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final rawChild = _getRawChild(context, _draggedIndex!);
    final resolvedPadding = widget.containerPadding.resolve(
      Directionality.maybeOf(context),
    );
    final leftOffset = widget.enableContainer ? resolvedPadding.left : 0.0;
    final rightOffset = widget.enableContainer ? resolvedPadding.right : 0.0;

    final double floatingOuterRadius =
        widget.outerItemRadius ??
        NixThemeData.maybeOverrideOf(context)?.listOuterRadius ??
        NixListPhysics.outerItemRadius;

    final Widget cardShell = IgnorePointer(
      child: Transform.scale(
        scale: 1.02,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(floatingOuterRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 10.0,
                spreadRadius: 0.0,
                offset: const Offset(0.0, 4.0),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 3.0,
                spreadRadius: 0.0,
                offset: const Offset(0.0, 1.0),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(floatingOuterRadius),
            child: NixListScope(
              index: _draggedIndex!,
              totalCount: widget.effectiveItemCount,
              isSelected:
                  widget.selectionMode != NixSelectionMode.none &&
                  _internalSelected.contains(_draggedIndex!),
              isSelectable: widget.selectionMode != NixSelectionMode.none,
              isPlaying: widget.playingIndex == _draggedIndex!,
              prevDetached: true,
              nextDetached: true,
              squishTopReach: 0.0,
              squishBottomReach: 0.0,
              displacementOffsetY: 0.0,
              scaleX: 1.0,
              scaleY: 1.0,
              swipePullOffsetX: 0.0,
              swipePullOffsetY: 0.0,
              swipePullScaleY: 1.0,
              isDragged: true,
              isReordering: true,
              startItemDragReorder: null,
              outerItemRadius: floatingOuterRadius,
              onStartReorder: null,
              onStartDelayedReorder: null,
              onCancelReorder: null,
              onSwipeUpdate: null,
              onSwipeEnd: null,
              onItemSelect: null,
              swipeMode: widget.swipeMode,
              swipeDirection: widget.swipeDirection,
              buildDefaultDragHandles: false,
              canReorderHandle: false,
              child: rawChild,
            ),
          ),
        ),
      ),
    );

    return Positioned(
      top: _draggedInitialTop,
      left: leftOffset,
      right: rightOffset,
      child: ValueListenableBuilder<Offset>(
        valueListenable: _dragOffsetNotifier,
        child: RepaintBoundary(child: cardShell),
        builder: (context, offset, cachedCard) {
          return Transform.translate(
            offset: offset,
            child: cachedCard,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _clearFrameCache();
    final bool isNonScrollable =
        widget.shrinkWrap && widget.physics is NeverScrollableScrollPhysics;
    final bool useReconciledEntries = _supportsFullKeyedDiff(isNonScrollable);
    if (useReconciledEntries) {
      _reconcileEntries(context);
    }

    final bool showEmpty =
        widget.effectiveItemCount == 0 && widget.emptyPlaceholder != null;

    Widget builtBody;
    if (showEmpty) {
      builtBody = KeyedSubtree(
        key: const ValueKey<bool>(true),
        child: widget.emptyPlaceholder!,
      );
    } else {
      final theme = Theme.of(context);
      final nixTheme = NixThemeData.maybeOverrideOf(context);
      final colors = theme.colorScheme;

      final int visualCount = useReconciledEntries
          ? _entries.length
          : widget.effectiveItemCount;

      Widget listView = isNonScrollable
          ? (widget.scrollDirection == Axis.vertical
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: List<Widget>.generate(
                      visualCount,
                      (index) => _buildEntryWidget(context, index),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List<Widget>.generate(
                      visualCount,
                      (index) => _buildEntryWidget(context, index),
                    ),
                  ))
          : ListView.builder(
              controller: widget.controller,
              scrollDirection: widget.scrollDirection,
              physics: _draggedIndex != null
                  ? const NeverScrollableScrollPhysics()
                  : widget.physics,
              padding: widget.scrollPadding ?? EdgeInsets.zero,
              shrinkWrap: widget.shrinkWrap,
              itemCount: visualCount,
              itemBuilder: useReconciledEntries
                  ? _buildEntryWidget
                  : _buildLazyAnimatedItem,
            );

      // Outer segmented container
      Widget listContent = listView;
      if (widget.enableContainer) {
        final effectiveContainerColor =
            widget.containerColor ??
            (nixTheme?.surfaceContainer ?? colors.surfaceContainer);

        final bool shouldClip =
            widget.enableInnerClipping && widget.clipBehavior != Clip.none;

        final effectiveInnerClipRadius = widget.innerClipBorderRadius ??
            BorderRadius.all(
              Radius.circular(
                math.max(0.0, widget.containerBorderRadius.topLeft.x - 2.5),
              ),
            );

        final Widget innerContent = shouldClip
            ? ClipRRect(
                clipBehavior: widget.clipBehavior,
                borderRadius: effectiveInnerClipRadius,
                child: listView,
              )
            : listView;

        listContent = Container(
          padding: widget.containerPadding,
          decoration: BoxDecoration(
            color: effectiveContainerColor,
            borderRadius: widget.containerBorderRadius,
            border: widget.containerBorder,
          ),
          child: innerContent,
        );
      }

      // Wrap in Stack to render floating dragged card on top layer OUTSIDE container's ClipRRect
      // so shadows, elevation and scale are never clipped!
      listContent = Stack(
        key: _listContainerKey,
        clipBehavior: Clip.none,
        children: [
          listContent,
          if (_draggedIndex != null) _buildFloatingDraggedCard(context),
        ],
      );

      // Apply outer list padding
      if (widget.padding != EdgeInsets.zero) {
        listContent = Padding(padding: widget.padding, child: listContent);
      }

      listContent = KeyedSubtree(key: _appearContentKey, child: listContent);
      if (widget.enableAppearAnimation &&
          widget.transitionStyle != NixListTransitionStyle.none) {
        listContent = AnimatedBuilder(
          animation: _containerAppearController,
          builder: (context, child) {
            final rawV = _containerAppearController.value;
            final v = rawV.clamp(0.0, 1.0);
            if (!_containerAppearController.isAnimating && v >= 0.995) {
              return child!;
            }
            final scale = 0.985 + (0.015 * rawV);
            final opacity = (v * 1.35).clamp(0.0, 1.0);
            return Opacity(
              opacity: opacity,
              child: Transform.scale(
                scale: scale,
                child: RepaintBoundary(child: child),
              ),
            );
          },
          child: listContent,
        );
      }

      builtBody = KeyedSubtree(
        key: const ValueKey<bool>(false),
        child: listContent,
      );
    }

    if (widget.emptyPlaceholder != null &&
        widget.enableItemTransitions &&
        widget.transitionStyle != NixListTransitionStyle.none) {
      return NixMotionSwitcher(
        motion: NixMotion.listAppear.scaleTo(widget.transitionDuration),
        child: builtBody,
      );
    }

    return builtBody;
  }
}

class _NixVisualListEntry {
  _NixVisualListEntry({
    required this.itemKey,
    required this.hasExplicitKey,
    required this.entryKey,
    required this.activeIndex,
    required this.animateSizeOnEnter,
    required this.staggerIndex,
    required this.appearEpoch,
    this.isExiting = false,
    this.exitingSnapshot,
    this.exitingHasTrailingGap = false,
  });

  final Key itemKey;
  final bool hasExplicitKey;
  final Key entryKey;
  int? activeIndex;
  final bool animateSizeOnEnter;
  final int staggerIndex;
  final int appearEpoch;
  final bool isExiting;
  final Widget? exitingSnapshot;
  final bool exitingHasTrailingGap;
  Widget? lastBuiltScopedSnapshot;
  bool lastHadTrailingGap = false;
}

class _NixEntryKey {
  const _NixEntryKey(this.itemKey, this.epoch);

  final Key itemKey;
  final int epoch;

  @override
  bool operator ==(Object other) =>
      other is _NixEntryKey &&
      other.itemKey == itemKey &&
      other.epoch == epoch;

  @override
  int get hashCode => Object.hash(itemKey, epoch);
}

class _NixExitingKey {
  const _NixExitingKey(this.id);

  final int id;

  @override
  bool operator ==(Object other) => other is _NixExitingKey && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Drag session handling updates and finishes for [NixListView] reordering.
class _NixReorderDragSession extends Drag {
  _NixReorderDragSession({
    required this.onUpdate,
    required this.onEnd,
    required this.onCancel,
  });

  final void Function(DragUpdateDetails details) onUpdate;
  final void Function(DragEndDetails details) onEnd;
  final VoidCallback onCancel;

  @override
  void update(DragUpdateDetails details) {
    onUpdate(details);
  }

  @override
  void end(DragEndDetails details) {
    onEnd(details);
  }

  @override
  void cancel() {
    onCancel();
  }
}
