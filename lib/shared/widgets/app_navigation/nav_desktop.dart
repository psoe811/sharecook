import 'package:flutter/material.dart';
import '../../constants.dart';
import 'package:sharecook/pages/login.dart';

class DesktopNav extends StatelessWidget {
  final String? logoUrl;
  final String? avatarUrl;

  const DesktopNav({
    super.key,
    this.logoUrl,
    this.avatarUrl,
  });

  void _openLogin(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const LoginPage(title: 'Login'),
      ),
    );
  }

  void _openProfileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.login),
          title: const Text('Login'),
          onTap: () {
            Navigator.pop(ctx);
            _openLogin(context);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 5),
      decoration: BoxDecoration(
        color: white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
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

          // main menu
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: const [
                _MenuItem("Homepage", route: '/home'),
                _MenuItem("Rezepte", route: '/recipes'),
                _MenuItem("Kategorien", route: '/categories'),
                _MenuItem("Merkliste", route: '/favorites'),
                _MenuItem("Wochenplaner", route: '/meal-planner'),
                _MenuItem("Einkaufsliste", route: '/shopping-list'),
                _MenuItem("Meine Rezepte", route: '/my-recipes'),
              ],
            ),
          ),

          // search icon
          IconButton(
            icon: const Icon(Icons.search, size: 28),
            onPressed: () {
              // TODO: search
            },
          ),
          const SizedBox(width: 16),

          // user avatar (öffnet Login)
          GestureDetector(
            onTap: () => _openProfileMenu(context),
            child: ClipOval(
              child: avatarUrl != null
                  ? Image.network(
                      avatarUrl!,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 40,
                      height: 40,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.person, size: 24),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final String text;
  final String route;

  const _MenuItem(this.text, {super.key, required this.route});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: TextButton(
        onPressed: () => Navigator.pushNamed(context, route),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16,
            color: ModalRoute.of(context)?.settings.name == route
                ? Colors.blue
                : Colors.black87,
            fontWeight: ModalRoute.of(context)?.settings.name == route
                ? FontWeight.w600
                : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
