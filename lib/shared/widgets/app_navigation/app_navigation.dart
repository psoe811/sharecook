// lib/shared/widgets/app_navigation/app_navigation.dart
import 'package:flutter/material.dart';

import 'desktop_navigation.dart';
import 'mobile_navigation.dart';

/// Zentrale App-Navigation.
/// Entscheidet je nach Bildschirmbreite zwischen Desktop- und Mobile-Version.
class AppNavigation extends StatelessWidget implements PreferredSizeWidget {
  const AppNavigation({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;
        if (isDesktop) {
          return const DesktopNavigation();
        } else {
          return const MobileNavigation();
        }
      },
    );
  }
}
