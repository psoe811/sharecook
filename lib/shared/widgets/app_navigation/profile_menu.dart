import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/providers/auth_provider.dart';

/// The menu that pops out of the profile picture when pressed.
class ProfileMenu extends ConsumerWidget {
  const ProfileMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    return MenuAnchor(
      builder: (context, controller, child) {
        return InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            controller.isOpen
                ? controller.close()
                : controller.open();
          },
          child: auth.when(
            data: (user) => ClipOval(
              child: SizedBox(
                width: 40,
                height: 40,
                child: user.profilePicture,
              ),
            ),
            error: (err, stack) => Center(child: Text('Error: $err')),
            loading: () => const CircularProgressIndicator(),
          ),
        );
      },
      menuChildren: (auth.asData != null && auth.asData!.value.isAuthenticated)
          ? [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              auth.asData?.value.username ?? 'Error',
              textAlign: TextAlign.left,
            ),
          ),
          const Divider(),
          MenuItemButton(
            leadingIcon: const Icon(Icons.edit),
            child: const Text('Profil'),
            onPressed: () {
              Navigator.of(context).pushNamed('/profile');
            },
          ),
          MenuItemButton(
            leadingIcon: const Icon(Icons.logout),
            child: const Text('Logout'),
            onPressed: () {
              while (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
              Navigator.of(context).pushNamed('/');
              ref.read(authProvider.notifier).logout();
            },
          ),
        ]
        : [
          MenuItemButton(
            leadingIcon: const Icon(Icons.app_registration_rounded),
            child: const Text('Registrieren'),
            onPressed: () {
              Navigator.of(context).pushNamed('/register');
            },
          ),
          MenuItemButton(
            leadingIcon: const Icon(Icons.login),
            child: const Text('Login'),
            onPressed: () {
              Navigator.of(context).pushNamed('/login');
            },
          ),
        ],
    );
  }
}
