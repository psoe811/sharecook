import 'package:flutter/material.dart';
import '../../constants.dart';

class MobileDrawer extends StatelessWidget {
  const MobileDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: const [
          DrawerHeader(
            decoration: BoxDecoration(color: primaryOrange),
            child: Text(
              'Menü',
              style: TextStyle(fontSize: 20, color: white),
            ),
          ),

          _DrawerItem("Homepage"),
          _DrawerItem("Rezepte"),
          _DrawerItem("Kategorien"),
          _DrawerItem("Merkliste"),
          _DrawerItem("Wochenplaner"),
          _DrawerItem("Einkaufsliste"),
          _DrawerItem("Meine Rezepte"),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final String title;

  const _DrawerItem(this.title);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
      },
    );
  }
}

