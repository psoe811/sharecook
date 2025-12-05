// lib/shared/widgets/app_navigation/desktop_navigation.dart
import 'package:flutter/material.dart';

class DesktopNavigation extends StatelessWidget {
  const DesktopNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 0,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        child: Row(
          children: [
            // Logo / App-Name
            Text(
              'ShareCook',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(width: 32),

            // Hauptnavigation
            const _NavLink(label: 'Homepage'),
            const _NavLink(label: 'Rezepte'),
            const _NavLink(label: 'Merkliste'),
            const _NavLink(label: 'Wochenplaner'),
            const _NavLink(label: 'Einkaufsliste'),

            const Spacer(),

            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                // TODO: Suche öffnen
              },
            ),
            IconButton(
              icon: const Icon(Icons.person_outline),
              onPressed: () {
                // TODO: Profil / Login
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    this.onTap,
  });

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: TextButton(
        onPressed: onTap ?? () {},
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
      ),
    );
  }
}
