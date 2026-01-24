import 'package:flutter/material.dart';

import 'package:sharecook/core/theme/app_palette.dart';
import '../../widgets/app_navigation/profile_menu.dart';
import 'nav_search_dialog.dart';

/// Mobile navigation bar implemented as an [AppBar].
///
/// This navigation variant is used on mobile and tablet devices and includes:
/// - Application logo with navigation to the home route
/// - Search icon opening the navigation search dialog
/// - User profile menu (login/avatar actions)
/// - Menu button to open the [Drawer]
///
/// The widget implements [PreferredSizeWidget] so it can be
/// directly used as an AppBar in a [Scaffold].
class MobileNav extends StatelessWidget implements PreferredSizeWidget {
  /// URL of the application logo.
  final String logoUrl;

  /// Optional user avatar URL (handled by [ProfileMenu]).
  final String? avatarUrl;

  const MobileNav({
    super.key,
    required this.logoUrl,
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme =
        Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      backgroundColor:
          isDarkTheme ? AppPalette.grey870 : AppPalette.white,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      title: Row(
        children: [
          // Application logo (navigates to home)
          GestureDetector(
            onTap: () {
              if (ModalRoute.of(context)?.settings.name != '/') {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/',
                  (route) => false,
                );
              }
            },
            child: Padding(
              padding: const EdgeInsets.only(left: 12.0),
              child: Image.network(
                logoUrl,
                height: 55,
              ),
            ),
          ),

          const Spacer(),

          // Search button (opens navigation search dialog)
          IconButton(
            icon: Icon(
              Icons.search,
              color:
                  isDarkTheme ? AppPalette.grey25 : AppPalette.black,
            ),
            onPressed: () {
              () async {
                final query = await openNavSearchDialog(
                  context,
                  topOffset: 70, // AppBar height + spacing
                  width: 420,
                );

                final q = (query ?? '').trim();
                if (q.isEmpty) return;
                if (!context.mounted) return;

                Navigator.pushNamed(
                  context,
                  '/recipes/search',
                  arguments: q,
                );
              }();
            },
          ),

          // User profile menu
          const ProfileMenu(),

          const SizedBox(width: 10),

          // Menu button opening the drawer
          Builder(
            builder: (context) => IconButton(
              icon: Icon(
                Icons.menu,
                color:
                    isDarkTheme ? AppPalette.grey25 : AppPalette.black,
              ),
              onPressed: () =>
                  Scaffold.of(context).openDrawer(),
            ),
          ),

          const SizedBox(width: 8),
        ],
      ),
    );
  }

  /// Preferred height of the mobile navigation bar.
  @override
  Size get preferredSize => const Size.fromHeight(60);
}
