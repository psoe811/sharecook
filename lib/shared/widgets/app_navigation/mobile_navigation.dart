import 'package:flutter/material.dart';

/// Lightweight mobile navigation bar (placeholder).
///
/// This widget provides a simple row-based navigation layout for mobile screens
/// with a title/logo and common actions (search, profile, menu).
///
/// Note: The button callbacks are currently TODOs and serve as placeholders
/// for future navigation logic (e.g., opening search, profile/login, or a drawer).
class MobileNavigation extends StatelessWidget {
  const MobileNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            // Logo / App-Name
            Text(
              'ShareCook',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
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
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                // TODO: spätes Menü (Drawer / BottomSheet)
              },
            ),
          ],
        ),
      ),
    );
  }
}
