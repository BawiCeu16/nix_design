import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

import 'nix_geometry.dart';
import 'nix_motion.dart';
import 'nix_theme.dart';

/// Theme configuration for the Nix Design System.
///
/// Implements Flutter's native [ThemeExtension] pattern so it can be registered
/// directly inside [ThemeData.extensions] or accessed via [NixThemeData.of].
///
/// If no custom [NixThemeData] is provided in the developer's app theme, all
/// colors and typography automatically derive from the developer's [ColorScheme]
/// and [TextTheme] defined in standard Flutter [ThemeData].
class NixThemeData extends ThemeExtension<NixThemeData> {
  const NixThemeData({
    this.primary,
    this.onPrimary,
    this.secondary,
    this.onSecondary,
    this.surface,
    this.onSurface,
    this.surfaceContainer,
    this.surfaceContainerHigh,
    this.outline,
    this.outlineVariant,
    this.error,
    this.onError,
    this.cardRadius = 24.0,
    this.listOuterRadius,
    this.animationDuration = const Duration(milliseconds: 220),
    this.animationCurve = NixMotion.expressiveCurve,
    this.enablePressFeedback = true,
    this.enableExpressiveShapeMorph = true,
    this.shapeMorphDuration = const Duration(milliseconds: 90),
    this.buttonPressedRadius,
    this.buttonHoveredRadius,
    this.defaultMotion = NixMotion.expressive,
    this.effectsMotion = NixMotion.effects,
    this.shapeMorphMotion = NixMotion.shapeMorph,
    this.shapeReleaseMotion = NixMotion.shapeRelease,
  });

  /// Primary accent color for prominent pill elements.
  /// If null, falls back to [ColorScheme.primary].
  final Color? primary;

  /// Text and icon color placed on top of [primary].
  /// If null, falls back to [ColorScheme.onPrimary].
  final Color? onPrimary;

  /// Secondary accent color.
  /// If null, falls back to [ColorScheme.secondary].
  final Color? secondary;

  /// Text and icon color on top of [secondary].
  /// If null, falls back to [ColorScheme.onSecondary].
  final Color? onSecondary;

  /// Base surface color for cards and containers.
  /// If null, falls back to [ColorScheme.surface].
  final Color? surface;

  /// Content color for text and icons on [surface].
  /// If null, falls back to [ColorScheme.onSurface].
  final Color? onSurface;

  /// Subdued container surface for tonal buttons, chips, and fields.
  /// If null, falls back to [ColorScheme.surfaceContainer].
  final Color? surfaceContainer;

  /// Elevated container surface for active pill highlights and popovers.
  /// If null, falls back to [ColorScheme.surfaceContainerHigh].
  final Color? surfaceContainerHigh;

  /// Border and divider color for outlined pills.
  /// If null, falls back to [ColorScheme.outline].
  final Color? outline;

  /// Subtle outline color for faint borders.
  /// If null, falls back to [ColorScheme.outlineVariant].
  final Color? outlineVariant;

  /// Destructive/error color for alert badges, error fields, and warning pills.
  /// If null, falls back to [ColorScheme.error].
  final Color? error;

  /// Text and icon color on top of [error].
  /// If null, falls back to [ColorScheme.onError].
  final Color? onError;

  /// Corner radius for larger pill-styled surfaces like [NixCard].
  final double cardRadius;

  /// Optional outer corner radius for segmented items inside [NixListView],
  /// [NixSliverList], and [NixSwitchTile]. Defaults to [NixListPhysics.outerItemRadius].
  final double? listOuterRadius;

  /// Default animation duration for interactive transitions.
  final Duration animationDuration;

  /// Default animation curve for fluid pill transitions.
  final Curve animationCurve;

  /// Whether buttons and interactive surfaces exhibit gentle haptic-like scale compression.
  final bool enablePressFeedback;

  /// Whether buttons morph their pill shape to an expressive squircle on press/hold,
  /// matching Material 3 Expressive standards.
  final bool enableExpressiveShapeMorph;

  /// Duration of the shape morph animation on press/hold.
  /// Defaults to a snappy 90ms.
  final Duration shapeMorphDuration;

  /// Global override for button corner radius when pressed/held.
  /// If null, derives a crisp squircle from button size (e.g. 8.0 for medium).
  final double? buttonPressedRadius;

  /// Global override for button corner radius when hovered/focused.
  /// If null, derives an intermediate expressive squircle (e.g. 15.0 for medium).
  final double? buttonHoveredRadius;

  /// Default `motor` spatial motion used across Nix widgets.
  final Motion defaultMotion;

  /// Default `motor` effects motion used for color, opacity, and non-spatial fades.
  final Motion effectsMotion;

  /// Default `motor` motion for pill-to-squircle press/hover morphs.
  final Motion shapeMorphMotion;

  /// Default `motor` motion restoring morphed buttons back to resting pill shape.
  final Motion shapeReleaseMotion;

  /// Factory constructor that initializes all values from Flutter's native [ThemeData].
  factory NixThemeData.fromTheme(ThemeData theme) {
    final colors = theme.colorScheme;
    return NixThemeData(
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      secondary: colors.secondary,
      onSecondary: colors.onSecondary,
      surface: colors.surface,
      onSurface: colors.onSurface,
      surfaceContainer: colors.surfaceContainer,
      surfaceContainerHigh: colors.surfaceContainerHigh,
      outline: colors.outline,
      outlineVariant: colors.outlineVariant,
      error: colors.error,
      onError: colors.onError,
    );
  }

  /// Retrieves the nearest [NixThemeData] from the ambient [BuildContext].
  ///
  /// Checks an enclosing [NixTheme] inherited widget first, then
  /// [ThemeData.extensions], falling back to [NixThemeData.fromTheme].
  static NixThemeData of(BuildContext context) {
    final theme = Theme.of(context);
    final inherited = context.dependOnInheritedWidgetOfExactType<NixTheme>();
    if (inherited != null) {
      return inherited.data.resolveWithTheme(theme);
    }
    final ext = theme.extension<NixThemeData>();
    if (ext != null) {
      return ext.resolveWithTheme(theme);
    }
    return NixThemeData.fromTheme(theme);
  }

  /// Returns an explicit [NixThemeData] override from [NixTheme] or
  /// [ThemeData.extensions] without allocating a resolved copy.
  static NixThemeData? maybeOverrideOf(
    BuildContext context, [
    ThemeData? theme,
  ]) {
    final inherited = context.dependOnInheritedWidgetOfExactType<NixTheme>();
    if (inherited != null) return inherited.data;
    return (theme ?? Theme.of(context)).extension<NixThemeData>();
  }

  /// Merges unset values with ambient theme colors.
  NixThemeData resolveWithTheme(ThemeData theme) {
    final colors = theme.colorScheme;
    return NixThemeData(
      primary: primary ?? colors.primary,
      onPrimary: onPrimary ?? colors.onPrimary,
      secondary: secondary ?? colors.secondary,
      onSecondary: onSecondary ?? colors.onSecondary,
      surface: surface ?? colors.surface,
      onSurface: onSurface ?? colors.onSurface,
      surfaceContainer: surfaceContainer ?? colors.surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh ?? colors.surfaceContainerHigh,
      outline: outline ?? colors.outline,
      outlineVariant: outlineVariant ?? colors.outlineVariant,
      error: error ?? colors.error,
      onError: onError ?? colors.onError,
      cardRadius: cardRadius,
      listOuterRadius: listOuterRadius,
      animationDuration: animationDuration,
      animationCurve: animationCurve,
      enablePressFeedback: enablePressFeedback,
      enableExpressiveShapeMorph: enableExpressiveShapeMorph,
      shapeMorphDuration: shapeMorphDuration,
      buttonPressedRadius: buttonPressedRadius,
      buttonHoveredRadius: buttonHoveredRadius,
      defaultMotion: defaultMotion,
      effectsMotion: effectsMotion,
      shapeMorphMotion: shapeMorphMotion,
      shapeReleaseMotion: shapeReleaseMotion,
    );
  }

  /// Standard stadium border for this theme.
  StadiumBorder get stadiumBorder => NixGeometry.stadiumBorder;

  @override
  NixThemeData copyWith({
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? onSecondary,
    Color? surface,
    Color? onSurface,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? outline,
    Color? outlineVariant,
    Color? error,
    Color? onError,
    double? cardRadius,
    double? listOuterRadius,
    Duration? animationDuration,
    Curve? animationCurve,
    bool? enablePressFeedback,
    bool? enableExpressiveShapeMorph,
    Duration? shapeMorphDuration,
    double? buttonPressedRadius,
    double? buttonHoveredRadius,
    Motion? defaultMotion,
    Motion? effectsMotion,
    Motion? shapeMorphMotion,
    Motion? shapeReleaseMotion,
  }) {
    return NixThemeData(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      surface: surface ?? this.surface,
      onSurface: onSurface ?? this.onSurface,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
      outline: outline ?? this.outline,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      cardRadius: cardRadius ?? this.cardRadius,
      listOuterRadius: listOuterRadius ?? this.listOuterRadius,
      animationDuration: animationDuration ?? this.animationDuration,
      animationCurve: animationCurve ?? this.animationCurve,
      enablePressFeedback: enablePressFeedback ?? this.enablePressFeedback,
      enableExpressiveShapeMorph:
          enableExpressiveShapeMorph ?? this.enableExpressiveShapeMorph,
      shapeMorphDuration: shapeMorphDuration ?? this.shapeMorphDuration,
      buttonPressedRadius: buttonPressedRadius ?? this.buttonPressedRadius,
      buttonHoveredRadius: buttonHoveredRadius ?? this.buttonHoveredRadius,
      defaultMotion: defaultMotion ?? this.defaultMotion,
      effectsMotion: effectsMotion ?? this.effectsMotion,
      shapeMorphMotion: shapeMorphMotion ?? this.shapeMorphMotion,
      shapeReleaseMotion: shapeReleaseMotion ?? this.shapeReleaseMotion,
    );
  }

  @override
  NixThemeData lerp(ThemeExtension<NixThemeData>? other, double t) {
    if (other is! NixThemeData) return this;
    return NixThemeData(
      primary: Color.lerp(primary, other.primary, t),
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t),
      secondary: Color.lerp(secondary, other.secondary, t),
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t),
      surface: Color.lerp(surface, other.surface, t),
      onSurface: Color.lerp(onSurface, other.onSurface, t),
      surfaceContainer: Color.lerp(surfaceContainer, other.surfaceContainer, t),
      surfaceContainerHigh: Color.lerp(
        surfaceContainerHigh,
        other.surfaceContainerHigh,
        t,
      ),
      outline: Color.lerp(outline, other.outline, t),
      outlineVariant: Color.lerp(outlineVariant, other.outlineVariant, t),
      error: Color.lerp(error, other.error, t),
      onError: Color.lerp(onError, other.onError, t),
      cardRadius: (cardRadius + (other.cardRadius - cardRadius) * t),
      listOuterRadius: (listOuterRadius != null && other.listOuterRadius != null)
          ? (listOuterRadius! + (other.listOuterRadius! - listOuterRadius!) * t)
          : (t < 0.5 ? listOuterRadius : other.listOuterRadius),
      animationDuration: t < 0.5 ? animationDuration : other.animationDuration,
      animationCurve: t < 0.5 ? animationCurve : other.animationCurve,
      enablePressFeedback: t < 0.5
          ? enablePressFeedback
          : other.enablePressFeedback,
      enableExpressiveShapeMorph: t < 0.5
          ? enableExpressiveShapeMorph
          : other.enableExpressiveShapeMorph,
      shapeMorphDuration: t < 0.5
          ? shapeMorphDuration
          : other.shapeMorphDuration,
      buttonPressedRadius: t < 0.5
          ? buttonPressedRadius
          : other.buttonPressedRadius,
      buttonHoveredRadius: t < 0.5
          ? buttonHoveredRadius
          : other.buttonHoveredRadius,
      defaultMotion: t < 0.5 ? defaultMotion : other.defaultMotion,
      effectsMotion: t < 0.5 ? effectsMotion : other.effectsMotion,
      shapeMorphMotion: t < 0.5 ? shapeMorphMotion : other.shapeMorphMotion,
      shapeReleaseMotion: t < 0.5
          ? shapeReleaseMotion
          : other.shapeReleaseMotion,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NixThemeData &&
        other.primary == primary &&
        other.onPrimary == onPrimary &&
        other.secondary == secondary &&
        other.onSecondary == onSecondary &&
        other.surface == surface &&
        other.onSurface == onSurface &&
        other.surfaceContainer == surfaceContainer &&
        other.surfaceContainerHigh == surfaceContainerHigh &&
        other.outline == outline &&
        other.outlineVariant == outlineVariant &&
        other.error == error &&
        other.onError == onError &&
        other.cardRadius == cardRadius &&
        other.listOuterRadius == listOuterRadius &&
        other.animationDuration == animationDuration &&
        other.animationCurve == animationCurve &&
        other.enablePressFeedback == enablePressFeedback &&
        other.enableExpressiveShapeMorph == enableExpressiveShapeMorph &&
        other.shapeMorphDuration == shapeMorphDuration &&
        other.buttonPressedRadius == buttonPressedRadius &&
        other.buttonHoveredRadius == buttonHoveredRadius &&
        other.defaultMotion == defaultMotion &&
        other.effectsMotion == effectsMotion &&
        other.shapeMorphMotion == shapeMorphMotion &&
        other.shapeReleaseMotion == shapeReleaseMotion;
  }

  @override
  int get hashCode => Object.hashAll([
    primary,
    onPrimary,
    secondary,
    onSecondary,
    surface,
    onSurface,
    surfaceContainer,
    surfaceContainerHigh,
    outline,
    outlineVariant,
    error,
    onError,
    cardRadius,
    listOuterRadius,
    animationDuration,
    animationCurve,
    enablePressFeedback,
    enableExpressiveShapeMorph,
    shapeMorphDuration,
    buttonPressedRadius,
    buttonHoveredRadius,
    defaultMotion,
    effectsMotion,
    shapeMorphMotion,
    shapeReleaseMotion,
  ]);
}
