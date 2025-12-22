import 'package:flutter/material.dart';
import 'package:sharecook/shared/constants.dart';

class ShoppingListActions extends StatelessWidget {
  final VoidCallback onClear;
  final VoidCallback onShare;

  const ShoppingListActions({
    super.key,
    required this.onClear,
    required this.onShare,
  });

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Einkaufsliste löschen'),
        content: const Text(
          'Möchtest du deine Einkaufsliste wirklich löschen?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );

    if (ok == true) {
      onClear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ElevatedButton.icon(
          icon: const Icon(Icons.delete),
          label: const Text('Einkaufsliste löschen'),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryOrange,
            foregroundColor: Colors.white,
          ),
          onPressed: () => _confirmClear(context),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.share),
          label: const Text('Einkaufsliste teilen'),
          onPressed: onShare,
        ),
      ],
    );
  }
}

