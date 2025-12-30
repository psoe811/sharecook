import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/shared/constants.dart';

import '../../../core/device/device_provider.dart';
import '../../../core/device/device_type.dart';

class ShoppingListActions extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceType = ref.watch(deviceProvider);
    final isMobile = deviceType == DeviceType.mobile;

    return Row(
      children: [
        // delete button
        ElevatedButton(
          onPressed: () => _confirmClear(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryOrange,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.delete),
              const SizedBox(width: 16),
              Text(
                isMobile
                    ? 'Einkaufsliste\nlöschen'
                    : 'Einkaufsliste löschen',
                textAlign: TextAlign.left,
                maxLines: 2,
              ),
            ],
          ),
        ),

        const SizedBox(width: 20),

        // share button
        OutlinedButton(
          onPressed: onShare,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: primaryOrange, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ).copyWith(
            overlayColor: WidgetStateProperty.resolveWith<Color?>(
              (states) {
                if (states.contains(WidgetState.hovered)) {
                  return primaryOrange.withValues(alpha: 0.08);
                }
                if (states.contains(WidgetState.pressed)) {
                  return primaryOrange.withValues(alpha: 0.1);
                }
                return null;
              },
            ),
            side: WidgetStateProperty.resolveWith<BorderSide?>(
              (states) {
                if (states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.pressed)) {
                  return const BorderSide(color: primaryOrange, width: 2.0);
                }
                return const BorderSide(color: primaryOrange, width: 1.5);
              },
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.share, color: primaryOrange),
              const SizedBox(width: 16),
              Text(
                isMobile
                    ? 'Einkaufsliste\nteilen'
                    : 'Einkaufsliste teilen',
                textAlign: TextAlign.left,
                maxLines: 2,
                style: const TextStyle(
                  color: primaryOrange,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
