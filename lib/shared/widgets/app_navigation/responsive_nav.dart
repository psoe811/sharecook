import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/device/device_provider.dart';
import '../../../core/device/device_type.dart';

import 'nav_desktop.dart';
import 'nav_mobile.dart';

/// Result object returned by [ResponsiveNav.build].
///
/// Contains metadata about the chosen navigation variant as well as
/// the navigation widget itself. This allows calling widgets to decide
/// whether the navigation should be used as an AppBar (mobile/tablet)
/// or as a standalone widget (desktop).
class ResponsiveNavResult {
  /// Whether the navigation widget should be used as an AppBar.
  final bool isAppBar;

  /// Whether the current navigation layout is desktop-based.
  final bool isDesktop;

  /// The resolved navigation widget (desktop or mobile).
  final Widget widget;

  ResponsiveNavResult({
    required this.isAppBar,
    required this.isDesktop,
    required this.widget,
  });
}

/// Responsive navigation factory.
///
/// This class decides which navigation layout to render based on the
/// current device type provided by [deviceProvider].
///
/// - Desktop devices use [DesktopNav] rendered as a standalone widget
/// - Tablet and mobile devices use [MobileNav] rendered as an AppBar
///
/// The navigation is built via a static factory method to keep
/// layout decisions centralized and consistent across the application.
class ResponsiveNav {
  /// Builds and returns the appropriate navigation widget for the
  /// current device type.
  ///
  /// [logoUrl] URL of the application logo displayed in the navigation bar  
  /// [avatarUrl] Optional user avatar shown in the navigation (if available)
  static ResponsiveNavResult build(
    BuildContext context,
    WidgetRef ref,
    String logoUrl,
    String? avatarUrl,
  ) {
    final deviceType = ref.watch(deviceProvider);

    switch (deviceType) {
      case DeviceType.desktop:
        return ResponsiveNavResult(
          isAppBar: false,
          isDesktop: true,
          widget: DesktopNav(
            logoUrl: logoUrl,
            avatarUrl: avatarUrl,
          ),
        );

      case DeviceType.tablet:
      default:
        return ResponsiveNavResult(
          isAppBar: true,
          isDesktop: false,
          widget: MobileNav(
            logoUrl: logoUrl,
            avatarUrl: avatarUrl,
          ),
        );
    }
  }
}
