import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../widgets/app_navigation/profile_menu.dart';
import 'nav_search_dialog.dart';

class DesktopNav extends StatelessWidget {
  final String? logoUrl;
  final String? avatarUrl;

  const DesktopNav({
    super.key,
    this.logoUrl,
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 5),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light ? AppPalette.white : AppPalette.grey850,
        border: Border(
          bottom: BorderSide(color:Theme.of(context).brightness == Brightness.light ? AppPalette.grey300 : AppPalette.grey700,),
        ),
      ),
      child: Row(
        children: [
          // LOGO
          GestureDetector(
            onTap: () {
              if (ModalRoute.of(context)?.settings.name != '/') {
                Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
              }
            },
            child: logoUrl != null
                ? Image.network(
                    logoUrl!,
                    height: 90,
                    fit: BoxFit.contain,
                  )
                : const Text(
                    "ShareCook",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),

          const SizedBox(width: 40),

          // ✅ main menu (verhindert Overflow bei kleineren Breiten)
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: const [
                  _MenuItem("Homepage", route: '/home'),
                  _MenuItem("Rezepte entdecken", route: '/recipes'),
                  _MenuItem("Kategorien", route: '/categories'),
                  _MenuItem("Merkliste", route: '/favorites'),
                  _MenuItem("Wochenplaner", route: '/meal-planner'),
                  _MenuItem("Einkaufsliste", route: '/shopping-list'),
                  _MenuItem("Meine Rezepte", route: '/my-recipes'),
                ],
              ),
            ),
          ),

          // search icon
          IconButton(
            icon: const Icon(Icons.search, size: 28),
            onPressed: () {
              () async {
                final query = await openNavSearchDialog(
                  context,
                  topOffset: 110,
                  width: 650,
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

          const SizedBox(width: 16),

          // user avatar
          const ProfileMenu(),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final String text;
  final String route;

  const _MenuItem(this.text, {required this.route});

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: TextButton(
        onPressed: () {
          Navigator.pushReplacementNamed(context, route);
        },
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16,
            color: ModalRoute.of(context)?.settings.name == route
                ? AppPalette.primary
                : isDarkTheme 
                    ? AppPalette.grey50  
                    : AppPalette.grey950, 
            fontWeight: ModalRoute.of(context)?.settings.name == route
                ? FontWeight.w600
                : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
