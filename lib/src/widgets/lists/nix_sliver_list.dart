import 'package:flutter/material.dart';

import '../../theme/nix_theme_data.dart';
import 'nix_list_item.dart';
import 'nix_list_physics.dart';
import 'nix_list_view.dart';
import 'nix_swipe_action.dart';

/// A sliver-based, lazy-virtualized segmented list matching [NixListView]'s
/// visual container, dynamic segmented corner radii, selection, and swipe
/// interactions inside any [CustomScrollView].
///
/// Unlike placing `NixListView.builder(shrinkWrap: true, physics: NeverScrollableScrollPhysics())`
/// inside a [SliverToBoxAdapter] (which forces eager layout of all items at
/// once), [NixSliverList] delegates directly to [SliverList.builder] so only
/// viewport-visible rows are built and laid out.
class NixSliverList extends StatefulWidget {
  /// Creates a [NixSliverList] from explicit [children].
  const NixSliverList({
    super.key,
    required List<Widget> this.children,
    this.padding = EdgeInsets.zero,
    this.enableContainer = true,
    this.containerColor,
    this.containerBorderRadius = const BorderRadius.all(
      Radius.circular(NixListPhysics.containerRadius),
    ),
    this.containerBorder,
    this.containerPadding = const EdgeInsets.all(4.0),
    this.gap,
    this.itemSpacing = NixListPhysics.itemGap,
    this.outerItemRadius,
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
  }) : itemCount = null,
       itemBuilder = null,
       separatorBuilder = null;

  /// Creates a lazily-built [NixSliverList] backed by [SliverList.builder].
  const NixSliverList.builder({
    super.key,
    required int this.itemCount,
    required Widget Function(BuildContext context, int index) this.itemBuilder,
    this.separatorBuilder,
    this.padding = EdgeInsets.zero,
    this.enableContainer = true,
    this.containerColor,
    this.containerBorderRadius = const BorderRadius.all(
      Radius.circular(NixListPhysics.containerRadius),
    ),
    this.containerBorder,
    this.containerPadding = const EdgeInsets.all(4.0),
    this.gap,
    this.itemSpacing = NixListPhysics.itemGap,
    this.outerItemRadius,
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
  }) : children = null;

  /// Explicit list of children.
  final List<Widget>? children;

  /// Explicit number of items when using builders.
  final int? itemCount;

  /// Effective number of items in the list.
  int get effectiveItemCount => children?.length ?? itemCount ?? 0;

  /// Builder for indexed items.
  final Widget Function(BuildContext context, int index)? itemBuilder;

  /// Optional separator builder reserved for API symmetry with [NixListView].
  final Widget Function(BuildContext context, int index)? separatorBuilder;

  /// Outer padding around the sliver list.
  final EdgeInsetsGeometry padding;

  /// Whether to wrap items in the segmented surface container via [DecoratedSliver].
  final bool enableContainer;

  /// Custom background color for the segmented container.
  final Color? containerColor;

  /// Corner radius of the outer container. Defaults to 16px.
  final BorderRadius containerBorderRadius;

  /// Optional border around the outer container.
  final BoxBorder? containerBorder;

  /// Inner padding inside the container surrounding the items. Defaults to 4px.
  final EdgeInsetsGeometry containerPadding;

  /// Optional spacing/gap between adjacent list items. Defaults to 2px ([NixListPhysics.itemGap]).
  final double? gap;

  /// Optional outer corner radius override for top/bottom and standalone items.
  final double? outerItemRadius;

  /// Spacing between adjacent list items. Defaults to 2px ([NixListPhysics.itemGap]).
  final double itemSpacing;

  /// Effective spacing/gap between adjacent list items.
  double get effectiveItemSpacing => gap ?? itemSpacing;

  /// Multi-select or single-select mode.
  final NixSelectionMode selectionMode;

  /// The currently selected indices.
  final Set<int>? selectedIndices;

  /// Callback when the selected indices change.
  final ValueChanged<Set<int>>? onSelectionChanged;

  /// Index of the item that is actively playing / active.
  final int? playingIndex;

  /// Optional placeholder displayed when [effectiveItemCount] is 0.
  final Widget? emptyPlaceholder;

  /// Default swipe mode for descendant [NixListItem]s.
  final NixSwipeMode swipeMode;

  /// Permitted swipe directions for descendant [NixListItem]s.
  final NixSwipeDirection swipeDirection;

  /// Default width-to-height ratio for built-in swipe action buttons.
  final double actionButtonWidthRatio;

  /// Optional maximum horizontal swipe pull distance when swiping in [NixSwipeMode.actions].
  final double? swipePullLimit;

  /// Maximum elastic over-pull distance beyond the resting action buttons width.
  final double swipeOverPullLimit;

  @override
  State<NixSliverList> createState() => _NixSliverListState();
}

class _NixSliverListState extends State<NixSliverList> {
  int? _activeSwipingIndex;
  late Set<int> _internalSelected;
  final Set<int> _actionOpenIndices = <int>{};

  BuildContext? _frameCacheContext;
  final Map<int, Widget> _frameRawChildCache = {};
  final Map<int, ({bool selected, bool playing, Key itemKey})> _frameMetaCache =
      {};
  bool _frameCacheClearScheduled = false;

  @override
  void initState() {
    super.initState();
    _internalSelected = widget.selectedIndices != null
        ? Set<int>.from(widget.selectedIndices!)
        : <int>{};
  }

  @override
  void didUpdateWidget(covariant NixSliverList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectionMode == NixSelectionMode.none) {
      _internalSelected.clear();
    } else if (widget.selectedIndices != null) {
      _internalSelected = Set<int>.from(widget.selectedIndices!);
    }
    if (widget.effectiveItemCount != oldWidget.effectiveItemCount) {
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

  void _handleSwipeUpdate(int index, double offset) {
    if (_activeSwipingIndex != index) {
      setState(() {
        _activeSwipingIndex = index;
      });
    }
  }

  void _handleSwipeEnd(int index) {
    if (_activeSwipingIndex == index || _activeSwipingIndex != null) {
      setState(() {
        _activeSwipingIndex = null;
      });
    }
  }

  void _handleActionOpenChanged(int index, bool isOpen) {
    if (isOpen) {
      if (_actionOpenIndices.add(index)) {
        setState(() {});
      }
    } else if (_actionOpenIndices.remove(index)) {
      setState(() {});
    }
  }

  ({bool selected, bool playing, Key itemKey}) _extractChildMeta(
    Widget raw,
    Key itemKey,
  ) {
    if (raw is NixListItem) {
      return (
        selected: raw.isSelected,
        playing: raw.isPlaying || raw.isActive,
        itemKey: itemKey,
      );
    }
    return (selected: false, playing: false, itemKey: itemKey);
  }

  ({bool selected, bool playing, Key itemKey}) _inspectChild(
    BuildContext context,
    int index,
  ) {
    if (index < 0 || index >= widget.effectiveItemCount) {
      return (
        selected: false,
        playing: false,
        itemKey: ValueKey<String>('nix_sliver_item_$index'),
      );
    }

    if (widget.children != null) {
      final raw = widget.children![index];
      final key = raw.key ?? ValueKey<String>('nix_sliver_item_$index');
      return _extractChildMeta(raw, key);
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
    final key = raw.key ?? ValueKey<String>('nix_sliver_item_$index');
    final meta = _extractChildMeta(raw, key);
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
    final key = raw.key ?? ValueKey<String>('nix_sliver_item_$index');
    _frameMetaCache[index] = _extractChildMeta(raw, key);
    _scheduleFrameCacheClear();
    return raw;
  }

  bool _isNeighborSelected(BuildContext context, int index) {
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

  bool _isNeighborPlaying(BuildContext context, int index) {
    if (index < 0 || index >= widget.effectiveItemCount) return false;
    if (_activeSwipingIndex == index || _actionOpenIndices.contains(index)) {
      return false;
    }
    if (widget.playingIndex == index) return true;
    return _inspectChild(context, index).playing;
  }

  Widget _buildSliverItem(BuildContext context, int index) {
    final int count = widget.effectiveItemCount;
    final rawChild = _takeOrBuildRawChild(context, index);
    final Key itemKey =
        _frameMetaCache[index]?.itemKey ??
        rawChild.key ??
        ValueKey<String>('nix_sliver_item_$index');

    final bool isSwiping =
        _activeSwipingIndex == index || _actionOpenIndices.contains(index);
    final bool isSelected =
        !isSwiping &&
        ((widget.selectionMode != NixSelectionMode.none &&
                _internalSelected.contains(index)) ||
            (rawChild is NixListItem && rawChild.isSelected));
    final bool isPlaying =
        !isSwiping &&
        (widget.playingIndex == index ||
            (rawChild is NixListItem &&
                (rawChild.isPlaying || rawChild.isActive)));
    final bool isSelectable = widget.selectionMode != NixSelectionMode.none;

    final bool prevSel = _isNeighborSelected(context, index - 1);
    final bool prevPlay = _isNeighborPlaying(context, index - 1);
    final bool prevDetached =
        prevSel || prevPlay || (_activeSwipingIndex == index - 1);

    final bool nextSel = _isNeighborSelected(context, index + 1);
    final bool nextPlay = _isNeighborPlaying(context, index + 1);
    final bool nextDetached =
        nextSel || nextPlay || (_activeSwipingIndex == index + 1);

    final bool isCurrentActive = isSelected || isPlaying;
    final bool prevSameState =
        isCurrentActive ? (prevSel || prevPlay) : !prevDetached;
    final bool nextSameState =
        isCurrentActive ? (nextSel || nextPlay) : !nextDetached;

    final double effectiveOuterRadius =
        widget.outerItemRadius ??
        NixThemeData.maybeOverrideOf(context)?.listOuterRadius ??
        NixListPhysics.outerItemRadius;

    Widget item = NixListScope(
      index: index,
      totalCount: count,
      isSelected: isSelected,
      isSelectable: isSelectable,
      isPlaying: isPlaying,
      prevDetached: prevDetached,
      nextDetached: nextDetached,
      prevSameState: prevSameState,
      nextSameState: nextSameState,
      isDragged: false,
      isReordering: false,
      onCancelReorder: null,
      onSwipeUpdate: _handleSwipeUpdate,
      onSwipeEnd: _handleSwipeEnd,
      onItemSelect: _handleItemSelect,
      onActionOpenChanged: _handleActionOpenChanged,
      swipeMode: widget.swipeMode,
      swipeDirection: widget.swipeDirection,
      actionButtonWidthRatio: widget.actionButtonWidthRatio,
      swipePullLimit: widget.swipePullLimit,
      swipeOverPullLimit: widget.swipeOverPullLimit,
      outerItemRadius: effectiveOuterRadius,
      child: rawChild,
    );

    if (widget.effectiveItemSpacing > 0 && index < count - 1) {
      item = Padding(
        padding: EdgeInsets.only(bottom: widget.effectiveItemSpacing),
        child: item,
      );
    }

    return KeyedSubtree(key: itemKey, child: item);
  }

  @override
  Widget build(BuildContext context) {
    _clearFrameCache();
    final int count = widget.effectiveItemCount;

    if (count == 0) {
      final Widget empty = widget.emptyPlaceholder ?? const SizedBox.shrink();
      final Widget sliver = SliverToBoxAdapter(child: empty);
      if (widget.padding != EdgeInsets.zero) {
        return SliverPadding(padding: widget.padding, sliver: sliver);
      }
      return sliver;
    }

    Widget sliverList = SliverList.builder(
      itemCount: count,
      itemBuilder: _buildSliverItem,
    );

    if (widget.enableContainer) {
      final theme = Theme.of(context);
      final nixTheme = NixThemeData.of(context);
      final effectiveContainerColor =
          widget.containerColor ??
          (nixTheme.surfaceContainer ?? theme.colorScheme.surfaceContainer);

      if (widget.containerPadding != EdgeInsets.zero) {
        sliverList = SliverPadding(
          padding: widget.containerPadding,
          sliver: sliverList,
        );
      }

      sliverList = DecoratedSliver(
        decoration: BoxDecoration(
          color: effectiveContainerColor,
          borderRadius: widget.containerBorderRadius,
          border: widget.containerBorder,
        ),
        sliver: sliverList,
      );
    }

    if (widget.padding != EdgeInsets.zero) {
      return SliverPadding(padding: widget.padding, sliver: sliverList);
    }

    return sliverList;
  }
}
