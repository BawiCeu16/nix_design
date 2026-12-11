/// Custom Popup Menu aliases for the Nix Design System.
///
/// Provides [NixCustomPopup] and [NixCustomPopupItem] as aliases for
/// [NixPopupMenu] and [NixPopupMenuItem], and re-exports [NixPopupPosition]
/// and [showNixPopupMenu].
library;

import 'nix_popup_menu.dart';

export 'nix_popup_menu.dart';

/// Type alias for [NixPopupMenu] for custom popup usage.
typedef NixCustomPopup<T> = NixPopupMenu<T>;

/// Type alias for [NixPopupMenuItem] for custom popup usage.
typedef NixCustomPopupItem<T> = NixPopupMenuItem<T>;

