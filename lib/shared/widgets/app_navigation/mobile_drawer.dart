import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../constants.dart';

/// Mobile navigation drawer.
///
/// Displays the main navigation links for the application
/// and is opened via the menu button in the mobile navigation bar.
class MobileDrawer extends StatelessWidget {
  const MobileDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: const [
          DrawerHeader(
            decoration: BoxDecoration(color: AppPalette.primary),
            child: Text(
              'Menü',
              style: TextStyle(fontSize: 20, color: white),
            ),
          ),

          _DrawerItem("Homepage", route: '/home'),
          _DrawerItem("Rezepte entdecken", route: '/recipes'),
          _DrawerItem("Kategorien", route: '/categories'),
          _DrawerItem("Merkliste", route: '/favorites'),
          _DrawerItem("Wochenplaner", route: '/meal-planner'),
          _DrawerItem("Einkaufsliste", route: '/shopping-list'),
          _DrawerItem("Meine Rezepte", route: '/my-recipes'),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final String title;
  final String route;

  const _DrawerItem(this.title, {required this.route});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      onTap: () {
        Navigator.pop(context); 
        Navigator.pushNamed(context, route); 
      },
    );
  }
}