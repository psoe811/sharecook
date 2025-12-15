// lib/shared/widgets/app_navigation/mobile_navigation.dart
import 'package:flutter/material.dart';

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
