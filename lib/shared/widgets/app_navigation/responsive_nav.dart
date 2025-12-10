import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/device/device_provider.dart';
import '../../../core/device/device_type.dart';

import 'nav_desktop.dart';
import 'nav_mobile.dart';

class ResponsiveNavResult {
  final bool isAppBar;
  final bool isDesktop;
  final Widget widget;

  ResponsiveNavResult({
    required this.isAppBar,
    required this.isDesktop,
    required this.widget,
  });
}

class ResponsiveNav {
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

