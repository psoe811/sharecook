import 'package:flutter/material.dart';
import 'package:sharecook/pages/login.dart';

class MobileNav extends StatelessWidget implements PreferredSizeWidget {
  final String logoUrl;
  final String? avatarUrl;

  const MobileNav({
    super.key,
    required this.logoUrl,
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
            onPressed: () {
              // TODO: search
            },
          ),

          // avatar (öffnet Login)
          GestureDetector(
            onTap: () => _openProfileMenu(context),
            child: ClipOval(
              child: avatarUrl != null
                  ? Image.network(
                      avatarUrl!,
                      width: 30,
                      height: 30,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 30,
                      height: 30,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.person, size: 24),
                    ),
            ),
          ),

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
