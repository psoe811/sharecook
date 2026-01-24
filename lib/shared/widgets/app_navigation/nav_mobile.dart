import 'package:flutter/material.dart';

import 'package:sharecook/core/theme/app_palette.dart';
import '../../widgets/app_navigation/profile_menu.dart';
import 'nav_search_dialog.dart';

class MobileNav extends StatelessWidget implements PreferredSizeWidget {
  final String logoUrl;
  final String? avatarUrl;

  const MobileNav({
    super.key,
    required this.logoUrl,
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    return AppBar(
      backgroundColor: isDarkTheme? AppPalette.grey870 : AppPalette.white,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      title: Row(
        children: [
          // logo left
          GestureDetector(
            onTap: () {
              if (ModalRoute.of(context)?.settings.name != '/') {
                Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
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

          // search
          IconButton(
            icon: Icon(
              Icons.search, 
              color: isDarkTheme ? AppPalette.grey25 : AppPalette.black),
            onPressed: ()  {
              () async {
                final query = await openNavSearchDialog(
                  context,
                  topOffset: 70, // AppBar ist ~60 hoch, bisschen Abstand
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

          // avatar (öffnet Login)
          const ProfileMenu(),

          const SizedBox(width: 10),

          // menu btn, open Drawer
          Builder(
            builder: (context) => IconButton(
              icon: Icon(Icons.menu, color: isDarkTheme ? AppPalette.grey25 : AppPalette.black),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),

          const SizedBox(width: 8),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(60);
}
