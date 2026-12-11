/// Nix Design System - A pill-first, theme-reactive Flutter widget library.
///
/// Every component is crafted with smooth stadium/capsule pill aesthetics,
/// mirrors Flutter's native developer ergonomics, and automatically adapts to
/// the host app's `ThemeData`, `ColorScheme`, and `TextTheme`.
library;

// Theme & Tokens
export 'package:motor/motor.dart'
    show
        BoundedMotionController,
        BoundedSingleMotionController,
        CupertinoMotion,
        CurveConversion,
        CurvedMotion,
        FixedDurationMotion,
        FreeMotion,
        FrictionMotion,
        LinearMotion,
        MaterialSpringMotion,
        Motion,
        MotionBuilder,
        MotionController,
        MotionCurve,
        SingleMotionBuilder,
        SingleMotionController,
        SpringMotion;

export 'src/theme/nix_geometry.dart';
export 'src/theme/nix_motion.dart';
export 'src/theme/nix_size.dart';
export 'src/theme/nix_theme.dart';
export 'src/theme/nix_theme_data.dart';

// Widgets (sorted alphabetically by relative path for directives_ordering lint)
export 'src/widgets/buttons/nix_button.dart';
export 'src/widgets/buttons/nix_button_group.dart';
export 'src/widgets/buttons/nix_icon_button.dart';
export 'src/widgets/chips/nix_chip.dart';
export 'src/widgets/chips/nix_filter_chip.dart';
export 'src/widgets/common/nix_motion_widgets.dart';
export 'src/widgets/common/nix_pressable.dart';
export 'src/widgets/feedback/nix_custom_popup.dart'
    show NixCustomPopup, NixCustomPopupItem;
export 'src/widgets/feedback/nix_dialog.dart';
export 'src/widgets/feedback/nix_popup_menu.dart';
export 'src/widgets/feedback/nix_snack_bar.dart';
export 'src/widgets/inputs/nix_switch.dart';
export 'src/widgets/inputs/nix_wave_slider.dart';
export 'src/widgets/lists/nix_list_item.dart';
export 'src/widgets/lists/nix_list_item_transition.dart';
export 'src/widgets/lists/nix_list_physics.dart';
export 'src/widgets/lists/nix_list_view.dart';
export 'src/widgets/lists/nix_sliver_list.dart';
export 'src/widgets/lists/nix_swipe_action.dart';
export 'src/widgets/lists/nix_swipe_action_button.dart';
export 'src/widgets/lists/nix_switch_tile.dart';
export 'src/widgets/navigation/nix_bottom_bar.dart';
export 'src/widgets/navigation/nix_segmented_control.dart';
export 'src/widgets/navigation/nix_tab_bar.dart';
export 'src/widgets/surfaces/nix_card.dart';
export 'src/widgets/surfaces/nix_expandable.dart';
