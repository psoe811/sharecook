import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../core/theme/app_palette.dart';

const _defaultRadius = BorderRadius.all(Radius.circular(16));

class AuthHelper {
  static Future<bool> ensureLoggedIn(BuildContext context, WidgetRef ref) async {
    final authState = ref.read(authProvider).value;
    final userId = authState?.userId;

    if (userId == null || userId.isEmpty) {
      final String? action = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: _defaultRadius),
          title: const Text('Anmeldung erforderlich'),
          content: const Text(
            'Melden Sie sich an oder erstellen Sie ein Konto, um diese Funktion zu nutzen.',
          ),
          actions: [
            Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 12, 
              runSpacing: 8,
              children: [
                SizedBox(
                  width: 140,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, 'cancel'),
                    child: const Text(
                      'Abbrechen',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
                
                SizedBox(
                  width: 150,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, 'register'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppPalette.primary),
                      foregroundColor: AppPalette.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: _defaultRadius,
                      ),
                    ),
                    child: const Text('Konto erstellen'),
                  ),
                ),
                SizedBox(
                  width: 140,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, 'login'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppPalette.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: _defaultRadius,
                      ),
                    ),
                    child: const Text('Einloggen'),
                  ),
                ),
              ],
            ),
          ),
          ],
        ),
      );

      if (!context.mounted) return false;

      if (action == 'login') {
        if (!context.mounted) return false;
        Navigator.pushNamed(context, '/login');
      } else if (action == 'register') {
        if (!context.mounted) return false;
        Navigator.pushNamed(context, '/register');
      }

      return false;
    }

    return true;
  }
}