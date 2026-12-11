import 'package:flutter/material.dart';

import '../buttons/nix_button.dart';

/// The behavior executed when a swipe gesture crosses the action threshold.
enum NixSwipeActionType {
  /// Dismisses and collapses the item, removing it from the list.
  dismiss,

  /// Triggers the action callback and springs the item back into its resting position.
  action,
}

/// The swipe interaction mode for [NixListItem] and [NixListView].
enum NixSwipeMode {
  /// Swiping slides the card all the way through and dismisses it, collapsing its height.
  dismiss,

  /// Swiping reveals interactive action buttons (e.g. Share, Archive, Collaborator, Edit)
  /// that snap open and can be tapped.
  actions,
}

/// Permitted swipe directions for [NixListItem] and [NixListView].
enum NixSwipeDirection {
  /// Both start-to-end (swipe right) and end-to-start (swipe left) gestures are enabled.
  both,

  /// Only swipe right (primary / start-to-end) is enabled.
  rightOnly,

  /// Only swipe left (secondary / end-to-start) is enabled.
  leftOnly,

  /// All horizontal swipe gestures are disabled.
  disabled,
}

/// Visual shape of a revealed [NixSwipeActionButton] when using [NixSwipeMode.actions].
enum NixSwipeButtonShape {
  /// Full-height vertical stadium pill (or circle when square) with expressive press morphing.
  circle,

  /// Full-height rounded squircle button with expressive press morphing.
  squircle,

  /// Full-height stadium capsule pill button with expressive press morphing.
  pill,
}

/// Where the optional label is rendered on a [NixSwipeActionButton].
enum NixSwipeLabelPosition {
  /// Label rendered neatly underneath the icon inside the full-height button (or below standalone).
  below,

  /// Label rendered inside the button alongside or beneath the icon.
  inside,

  /// Hides the visible label, rendering an icon-only button with optional [tooltip].
  hidden,
}

/// Defines an independent swipe action for [NixListItem] (left or right).
///
/// Swipe actions allow swipe-to-dismiss (e.g. delete or archive) or swipe-to-trigger
/// (e.g. share, edit, favorite, pin) with independent thresholds, icons, labels,
/// tooltips, expressive button styles, arbitrary custom widgets via [child] or
/// [builder], colors, and callbacks.
class NixSwipeAction {
  /// Creates a [NixSwipeAction].
  const NixSwipeAction({
    required this.onTriggered,
    this.child,
    this.width,
    this.widthRatio,
    this.icon,
    this.label,
    this.tooltip,
    this.showLabel = true,
    this.labelPosition = NixSwipeLabelPosition.inside,
    this.buttonShape = NixSwipeButtonShape.pill,
    this.buttonVariant = NixButtonVariant.filled,
    this.enableShapeMorph = true,
    this.backgroundColor,
    this.foregroundColor,
    this.accentColor,
    this.labelColor,
    this.borderColor,
    this.threshold = 0.35,
    this.actionType = NixSwipeActionType.dismiss,
    this.confirmDismiss,
    this.builder,
    this.hapticFeedback = true,
    this.centeredIcon = false,
    bool? emailStyle,
  }) : emailStyle = emailStyle ?? centeredIcon,
       assert(
         threshold > 0.0 && threshold < 1.0,
         'Threshold must be strictly between 0.0 and 1.0',
       );

  /// Creates a swipe action backed by any custom widget [child].
  factory NixSwipeAction.custom({
    required Widget child,
    VoidCallback? onTriggered,
    double? width,
    double? widthRatio,
    Color? backgroundColor,
    NixSwipeActionType actionType = NixSwipeActionType.action,
    Future<bool> Function()? confirmDismiss,
    bool hapticFeedback = true,
  }) {
    return NixSwipeAction(
      onTriggered: onTriggered ?? _noop,
      child: child,
      width: width,
      widthRatio: widthRatio,
      backgroundColor: backgroundColor,
      actionType: actionType,
      confirmDismiss: confirmDismiss,
      hapticFeedback: hapticFeedback,
    );
  }

  /// Callback executed when the swipe gesture or action button triggers this action.
  final VoidCallback onTriggered;

  /// Optional arbitrary widget rendered directly inside the swipe action slot
  /// when using [NixSwipeMode.actions].
  final Widget? child;

  /// Optional explicit width for this action button in [NixSwipeMode.actions].
  ///
  /// When null on built-in [NixSwipeActionButton]s, derives from
  /// `height * widthRatio` (defaulting to `2 / 3` of the item's height).
  final double? width;

  /// Optional width-to-height ratio override for this action button.
  ///
  /// When null, falls back to the enclosing [NixListItem] or [NixListView]'s
  /// `actionButtonWidthRatio` (`2 / 3` of height by default).
  final double? widthRatio;

  /// Optional leading or primary icon displayed in the action surface or button.
  final Widget? icon;

  /// Optional text label displayed with the action.
  final Widget? label;

  /// Optional tooltip displayed on hover or long-press of the swipe action button.
  final String? tooltip;

  /// Whether to render [label] visibly when shown as an action button.
  ///
  /// Set to `false` for pure icon-only buttons with optional [tooltip].
  final bool showLabel;

  /// Where [label] is placed on the swipe action button.
  final NixSwipeLabelPosition labelPosition;

  /// Visual shape of the built-in action button in [NixSwipeMode.actions].
  /// Defaults to [NixSwipeButtonShape.pill].
  final NixSwipeButtonShape buttonShape;

  /// Visual button variant in [NixSwipeMode.actions] (`filled`, `tonal`,
  /// `outlined`, `text`, or `ghost`). Defaults to [NixButtonVariant.filled].
  final NixButtonVariant buttonVariant;

  /// Whether to enable Material 3 Expressive corner shape morphing on press/hover.
  final bool enableShapeMorph;

  /// Custom background color revealed as the user swipes or applied to the button.
  ///
  /// If null, derives from [ColorScheme] and [buttonVariant].
  final Color? backgroundColor;

  /// Foreground color for [icon] and [label].
  final Color? foregroundColor;

  /// Optional semantic accent color used by non-filled presets to adapt
  /// light and dark mode contrast automatically.
  final Color? accentColor;

  /// Optional color override for [label] when rendered outside the button surface.
  final Color? labelColor;

  /// Optional border color when [buttonVariant] is [NixButtonVariant.outlined].
  final Color? borderColor;

  /// The fraction of the item width (from 0.0 to 1.0) that must be swiped
  /// to arm and trigger the action in [NixSwipeMode.dismiss]. Defaults to `0.35`.
  final double threshold;

  /// Whether the item collapses and dismisses, or triggers and springs back.
  final NixSwipeActionType actionType;

  /// Optional confirmation callback before a dismiss action is finalized.
  /// If it returns `false`, the item springs back and is not dismissed.
  final Future<bool> Function()? confirmDismiss;

  /// Optional custom builder for the revealed action surface.
  ///
  /// Provides the [BuildContext] and normalized swipe progress (0.0 to 1.0+).
  final Widget Function(BuildContext context, double progress)? builder;

  /// Whether to produce subtle haptic feedback when crossing the threshold or tapping.
  final bool hapticFeedback;

  /// Whether the icon is centered in the action background (Gmail style).
  final bool centeredIcon;

  /// Whether this action uses email/Gmail style: circle shape adapting to the
  /// swipe side and stadium pilled style on both sides.
  final bool emailStyle;

  static void _noop() {}

  static ({Color? bg, Color? fg, Color? accent, Color? border})
  _resolvePresetPalette({
    required Color accent,
    required NixButtonVariant variant,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? borderColor,
  }) {
    return switch (variant) {
      NixButtonVariant.filled => (
        bg: backgroundColor ?? accent,
        fg: foregroundColor ?? Colors.white,
        accent: accent,
        border: borderColor,
      ),
      NixButtonVariant.tonal => (
        bg: backgroundColor ?? accent.withValues(alpha: 0.18),
        fg: foregroundColor,
        accent: accent,
        border: borderColor,
      ),
      NixButtonVariant.outlined => (
        bg: backgroundColor ?? Colors.transparent,
        fg: foregroundColor,
        accent: accent,
        border: borderColor ?? accent.withValues(alpha: 0.65),
      ),
      NixButtonVariant.text => (
        bg: backgroundColor ?? Colors.transparent,
        fg: foregroundColor,
        accent: accent,
        border: borderColor,
      ),
      NixButtonVariant.ghost => (
        bg: backgroundColor ?? Colors.transparent,
        fg: foregroundColor,
        accent: null,
        border: borderColor,
      ),
    };
  }

  /// Creates a Gmail-style green archive swipe action.
  factory NixSwipeAction.gmailArchive({
    VoidCallback? onTriggered,
    Widget? icon,
    Widget? label,
    Color? backgroundColor,
    Color? foregroundColor,
    Future<bool> Function()? confirmDismiss,
    bool centeredIcon = true,
    bool? emailStyle,
  }) {
    return NixSwipeAction(
      onTriggered: onTriggered ?? _noop,
      icon: icon ?? const Icon(Icons.archive_rounded),
      label: label,
      backgroundColor: backgroundColor ?? const Color(0xFF2E7D32),
      foregroundColor: foregroundColor ?? Colors.white,
      actionType: NixSwipeActionType.dismiss,
      confirmDismiss: confirmDismiss,
      centeredIcon: centeredIcon,
      emailStyle: emailStyle ?? true,
    );
  }

  /// Creates a Gmail-style red delete swipe action.
  factory NixSwipeAction.gmailDelete({
    VoidCallback? onTriggered,
    Widget? icon,
    Widget? label,
    Color? backgroundColor,
    Color? foregroundColor,
    Future<bool> Function()? confirmDismiss,
    bool centeredIcon = true,
    bool? emailStyle,
  }) {
    return NixSwipeAction(
      onTriggered: onTriggered ?? _noop,
      icon: icon ?? const Icon(Icons.delete_outline_rounded),
      label: label,
      backgroundColor: backgroundColor ?? const Color(0xFFC62828),
      foregroundColor: foregroundColor ?? Colors.white,
      actionType: NixSwipeActionType.dismiss,
      confirmDismiss: confirmDismiss,
      centeredIcon: centeredIcon,
      emailStyle: emailStyle ?? true,
    );
  }

  /// Creates a Share action button preset.
  factory NixSwipeAction.share({
    VoidCallback? onTriggered,
    Widget? icon,
    Widget? label,
    String? tooltip,
    bool showLabel = true,
    NixSwipeLabelPosition labelPosition = NixSwipeLabelPosition.inside,
    NixSwipeButtonShape buttonShape = NixSwipeButtonShape.pill,
    NixButtonVariant buttonVariant = NixButtonVariant.filled,
    bool enableShapeMorph = true,
    double? width,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? labelColor,
    Color? borderColor,
  }) {
    final palette = _resolvePresetPalette(
      accent: const Color(0xFF1976D2),
      variant: buttonVariant,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      borderColor: borderColor,
    );
    return NixSwipeAction(
      onTriggered: onTriggered ?? _noop,
      width: width,
      icon: icon ?? const Icon(Icons.share_rounded),
      label: label ?? const Text('Share'),
      tooltip: tooltip ?? 'Share',
      showLabel: showLabel,
      labelPosition: labelPosition,
      buttonShape: buttonShape,
      buttonVariant: buttonVariant,
      enableShapeMorph: enableShapeMorph,
      backgroundColor: palette.bg,
      foregroundColor: palette.fg,
      accentColor: palette.accent,
      labelColor: labelColor,
      borderColor: palette.border,
      actionType: NixSwipeActionType.action,
    );
  }

  /// Creates an Archive action button preset.
  factory NixSwipeAction.archive({
    VoidCallback? onTriggered,
    Widget? icon,
    Widget? label,
    String? tooltip,
    bool showLabel = true,
    NixSwipeLabelPosition labelPosition = NixSwipeLabelPosition.inside,
    NixSwipeButtonShape buttonShape = NixSwipeButtonShape.pill,
    NixButtonVariant buttonVariant = NixButtonVariant.filled,
    bool enableShapeMorph = true,
    double? width,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? labelColor,
    Color? borderColor,
    NixSwipeActionType actionType = NixSwipeActionType.action,
    Future<bool> Function()? confirmDismiss,
  }) {
    final palette = _resolvePresetPalette(
      accent: const Color(0xFF2E7D32),
      variant: buttonVariant,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      borderColor: borderColor,
    );
    return NixSwipeAction(
      onTriggered: onTriggered ?? _noop,
      width: width,
      icon: icon ?? const Icon(Icons.archive_rounded),
      label: label ?? const Text('Archive'),
      tooltip: tooltip ?? 'Archive',
      showLabel: showLabel,
      labelPosition: labelPosition,
      buttonShape: buttonShape,
      buttonVariant: buttonVariant,
      enableShapeMorph: enableShapeMorph,
      backgroundColor: palette.bg,
      foregroundColor: palette.fg,
      accentColor: palette.accent,
      labelColor: labelColor,
      borderColor: palette.border,
      actionType: actionType,
      confirmDismiss: confirmDismiss,
    );
  }

  /// Creates a Collaborator action button preset.
  factory NixSwipeAction.collaborator({
    VoidCallback? onTriggered,
    Widget? icon,
    Widget? label,
    String? tooltip,
    bool showLabel = true,
    NixSwipeLabelPosition labelPosition = NixSwipeLabelPosition.inside,
    NixSwipeButtonShape buttonShape = NixSwipeButtonShape.pill,
    NixButtonVariant buttonVariant = NixButtonVariant.filled,
    bool enableShapeMorph = true,
    double? width,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? labelColor,
    Color? borderColor,
  }) {
    final palette = _resolvePresetPalette(
      accent: const Color(0xFF7B1FA2),
      variant: buttonVariant,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      borderColor: borderColor,
    );
    return NixSwipeAction(
      onTriggered: onTriggered ?? _noop,
      width: width,
      icon: icon ?? const Icon(Icons.person_add_rounded),
      label: label ?? const Text('Collaborator'),
      tooltip: tooltip ?? 'Collaborator',
      showLabel: showLabel,
      labelPosition: labelPosition,
      buttonShape: buttonShape,
      buttonVariant: buttonVariant,
      enableShapeMorph: enableShapeMorph,
      backgroundColor: palette.bg,
      foregroundColor: palette.fg,
      accentColor: palette.accent,
      labelColor: labelColor,
      borderColor: palette.border,
      actionType: NixSwipeActionType.action,
    );
  }

  /// Creates an Edit action button preset.
  factory NixSwipeAction.edit({
    VoidCallback? onTriggered,
    Widget? icon,
    Widget? label,
    String? tooltip,
    bool showLabel = true,
    NixSwipeLabelPosition labelPosition = NixSwipeLabelPosition.inside,
    NixSwipeButtonShape buttonShape = NixSwipeButtonShape.pill,
    NixButtonVariant buttonVariant = NixButtonVariant.filled,
    bool enableShapeMorph = true,
    double? width,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? labelColor,
    Color? borderColor,
  }) {
    final palette = _resolvePresetPalette(
      accent: const Color(0xFFE65100),
      variant: buttonVariant,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      borderColor: borderColor,
    );
    return NixSwipeAction(
      onTriggered: onTriggered ?? _noop,
      width: width,
      icon: icon ?? const Icon(Icons.edit_rounded),
      label: label ?? const Text('Edit'),
      tooltip: tooltip ?? 'Edit',
      showLabel: showLabel,
      labelPosition: labelPosition,
      buttonShape: buttonShape,
      buttonVariant: buttonVariant,
      enableShapeMorph: enableShapeMorph,
      backgroundColor: palette.bg,
      foregroundColor: palette.fg,
      accentColor: palette.accent,
      labelColor: labelColor,
      borderColor: palette.border,
      actionType: NixSwipeActionType.action,
    );
  }

  /// Creates a Delete action button preset.
  factory NixSwipeAction.delete({
    VoidCallback? onTriggered,
    Widget? icon,
    Widget? label,
    String? tooltip,
    bool showLabel = true,
    NixSwipeLabelPosition labelPosition = NixSwipeLabelPosition.inside,
    NixSwipeButtonShape buttonShape = NixSwipeButtonShape.pill,
    NixButtonVariant buttonVariant = NixButtonVariant.filled,
    bool enableShapeMorph = true,
    double? width,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? labelColor,
    Color? borderColor,
    NixSwipeActionType actionType = NixSwipeActionType.dismiss,
    Future<bool> Function()? confirmDismiss,
  }) {
    final palette = _resolvePresetPalette(
      accent: const Color(0xFFC62828),
      variant: buttonVariant,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      borderColor: borderColor,
    );
    return NixSwipeAction(
      onTriggered: onTriggered ?? _noop,
      width: width,
      icon: icon ?? const Icon(Icons.delete_outline_rounded),
      label: label ?? const Text('Delete'),
      tooltip: tooltip ?? 'Delete',
      showLabel: showLabel,
      labelPosition: labelPosition,
      buttonShape: buttonShape,
      buttonVariant: buttonVariant,
      enableShapeMorph: enableShapeMorph,
      backgroundColor: palette.bg,
      foregroundColor: palette.fg,
      accentColor: palette.accent,
      labelColor: labelColor,
      borderColor: palette.border,
      actionType: actionType,
      confirmDismiss: confirmDismiss,
    );
  }

  /// Creates a Pin action button preset.
  factory NixSwipeAction.pin({
    VoidCallback? onTriggered,
    Widget? icon,
    Widget? label,
    String? tooltip,
    bool showLabel = true,
    NixSwipeLabelPosition labelPosition = NixSwipeLabelPosition.inside,
    NixSwipeButtonShape buttonShape = NixSwipeButtonShape.pill,
    NixButtonVariant buttonVariant = NixButtonVariant.filled,
    bool enableShapeMorph = true,
    double? width,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? labelColor,
    Color? borderColor,
  }) {
    final palette = _resolvePresetPalette(
      accent: const Color(0xFF4F46E5),
      variant: buttonVariant,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      borderColor: borderColor,
    );
    return NixSwipeAction(
      onTriggered: onTriggered ?? _noop,
      width: width,
      icon: icon ?? const Icon(Icons.push_pin_rounded),
      label: label ?? const Text('Pin'),
      tooltip: tooltip ?? 'Pin',
      showLabel: showLabel,
      labelPosition: labelPosition,
      buttonShape: buttonShape,
      buttonVariant: buttonVariant,
      enableShapeMorph: enableShapeMorph,
      backgroundColor: palette.bg,
      foregroundColor: palette.fg,
      accentColor: palette.accent,
      labelColor: labelColor,
      borderColor: palette.border,
      actionType: NixSwipeActionType.action,
    );
  }

  /// Creates a Favorite action button preset.
  factory NixSwipeAction.favorite({
    VoidCallback? onTriggered,
    Widget? icon,
    Widget? label,
    String? tooltip,
    bool showLabel = true,
    NixSwipeLabelPosition labelPosition = NixSwipeLabelPosition.inside,
    NixSwipeButtonShape buttonShape = NixSwipeButtonShape.pill,
    NixButtonVariant buttonVariant = NixButtonVariant.filled,
    bool enableShapeMorph = true,
    double? width,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? labelColor,
    Color? borderColor,
  }) {
    final palette = _resolvePresetPalette(
      accent: const Color(0xFFE11D48),
      variant: buttonVariant,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      borderColor: borderColor,
    );
    return NixSwipeAction(
      onTriggered: onTriggered ?? _noop,
      width: width,
      icon: icon ?? const Icon(Icons.favorite_rounded),
      label: label ?? const Text('Favorite'),
      tooltip: tooltip ?? 'Favorite',
      showLabel: showLabel,
      labelPosition: labelPosition,
      buttonShape: buttonShape,
      buttonVariant: buttonVariant,
      enableShapeMorph: enableShapeMorph,
      backgroundColor: palette.bg,
      foregroundColor: palette.fg,
      accentColor: palette.accent,
      labelColor: labelColor,
      borderColor: palette.border,
      actionType: NixSwipeActionType.action,
    );
  }
}
