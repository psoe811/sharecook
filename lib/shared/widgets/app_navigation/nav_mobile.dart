import 'package:flutter/material.dart';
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
    return AppBar(
      backgroundColor: Colors.white,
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
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () async {
              final query = await openNavSearchDialog(
                context,
                topOffset: 70, // AppBar ist ~60 hoch, bisschen Abstand
                width: 420,
              );

              final q = (query ?? '').trim();
              if (q.isEmpty) return;

              Navigator.pushNamed(
                context,
                '/recipes/search',
                arguments: q,
              );
            },
          ),


          // avatar (öffnet Login)
          const ProfileMenu(),

          const SizedBox(width: 10),

          // menu btn, open Drawer
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: Colors.black),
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
