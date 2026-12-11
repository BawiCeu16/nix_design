import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

import '../../theme/nix_motion.dart';
import '../../theme/nix_theme.dart';
import '../../theme/nix_theme_data.dart';

/// A pill-styled modal dialog following Flutter's native [AlertDialog] ergonomics.
class NixDialog extends StatelessWidget {
  const NixDialog({
    super.key,
    this.icon,
    this.title,
    this.content,
    this.actions,
    this.backgroundColor,
    this.borderRadius,
    this.padding = const EdgeInsets.all(16.0),
    this.actionsPadding = const EdgeInsets.only(
      left: 16.0,
      right: 16.0,
      bottom: 16.0,
    ),
  });

  /// Optional header icon positioned prominently at the top.
  final Widget? icon;

  /// Dialog title widget.
  final Widget? title;

  /// Main content body.
  final Widget? content;

  /// Action buttons at the bottom (recommend using [NixButton]).
  final List<Widget>? actions;

  /// Background color override.
  final Color? backgroundColor;

  /// Corner radius override.
  final BorderRadiusGeometry? borderRadius;

  /// Internal padding for title and content.
  final EdgeInsetsGeometry padding;

  /// Padding around the action buttons.
  final EdgeInsetsGeometry actionsPadding;

  static const BorderRadius _defaultBorderRadius = BorderRadius.all(
    Radius.circular(28.0),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nixTheme = NixThemeData.maybeOverrideOf(context);
    final colors = theme.colorScheme;
    final accentColor = nixTheme?.primary ?? colors.primary;

    final bg =
        backgroundColor ??
        (colors.brightness == Brightness.dark
            ? colors.surfaceContainerHigh
            : colors.surface);

    final effectiveRadius = borderRadius ?? _defaultBorderRadius;

    return Dialog(
      backgroundColor: bg,
      shape: RoundedRectangleBorder(borderRadius: effectiveRadius),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: padding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Container(
                        width: 52.0,
                        height: 52.0,
                        decoration: ShapeDecoration(
                          color: accentColor.withValues(alpha: 0.12),
                          shape: const CircleBorder(),
                        ),
                        child: Center(
                          child: IconTheme(
                            data: IconThemeData(
                              color: accentColor,
                              size: 26.0,
                            ),
                            child: icon!,
                          ),
                        ),
                      ),
                      if (title != null || content != null)
                        const SizedBox(height: 12.0),
                    ],
                    if (title != null) ...[
                      DefaultTextStyle(
                        style: (theme.textTheme.titleLarge ?? const TextStyle()).copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                        textAlign: TextAlign.center,
                        child: title!,
                      ),
                      if (content != null) const SizedBox(height: 6.0),
                    ],
                    if (content != null) ...[
                      DefaultTextStyle(
                        style: (theme.textTheme.bodyMedium ?? const TextStyle()).copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                        child: content!,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (actions != null && actions!.isNotEmpty)
              Padding(
                padding: actionsPadding,
                child: Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: actions!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Displays a [NixDialog] with Expressive spring open motion by default.
Future<T?> showNixDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color? barrierColor,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Motion? motion,
  Duration transitionDuration = const Duration(milliseconds: 280),
}) {
  final capturedThemes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: useRootNavigator).context,
  );
  final capturedNixTheme = useRootNavigator
      ? context.getInheritedWidgetOfExactType<NixTheme>()
      : null;
  final Curve openCurve = motion != null
      ? NixMotionCurve(motion: motion, clamp: false)
      : NixMotion.expressiveCurve;

  return showGeneralDialog<T>(
    context: context,
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      final Widget dialog = Builder(builder: builder);
      final Widget themedDialog = capturedNixTheme == null
          ? dialog
          : NixTheme(data: capturedNixTheme.data, child: dialog);
      return capturedThemes.wrap(themedDialog);
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final scaleAnimation = Tween<double>(begin: 0.86, end: 1.0).animate(
        CurvedAnimation(
          parent: animation,
          curve: openCurve,
          reverseCurve: NixMotion.standardCurve,
        ),
      );
      final fadeAnimation = CurvedAnimation(
        parent: animation,
        curve: const Interval(0.0, 0.65, curve: NixMotion.standardCurve),
        reverseCurve: NixMotion.standardCurve,
      );
      return FadeTransition(
        opacity: fadeAnimation,
        child: ScaleTransition(scale: scaleAnimation, child: child),
      );
    },
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor ?? Colors.black54,
    barrierLabel:
        barrierLabel ??
        Localizations.of<MaterialLocalizations>(
          context,
          MaterialLocalizations,
        )?.modalBarrierDismissLabel,
    transitionDuration: transitionDuration,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
  );
}
