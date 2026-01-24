import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';

import '../../../core/device/device_provider.dart';
import '../../../core/device/device_type.dart';

const _defaultRadius = BorderRadius.all(Radius.circular(16));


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
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        title: const Text('Einkaufsliste löschen'),
        content: const Text(
          'Möchtest du deine Einkaufsliste wirklich löschen?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child:  Text('Abbrechen', style: TextStyle (color: AppPalette.grey400)),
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
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        // delete button
        ElevatedButton(
          onPressed: () => _confirmClear(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: AppPalette.grey25,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: _defaultRadius,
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
            backgroundColor: isDarkTheme ?
            AppPalette.grey800 : AppPalette.grey25,
            side:  BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: _defaultRadius,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ).copyWith(
            overlayColor: WidgetStateProperty.resolveWith<Color?>(
              (states) {
                if (states.contains(WidgetState.hovered)) {
                  return isDarkTheme ? 
                  AppPalette.grey200 : 
                  AppPalette.primaryWithAlpha01;
                }
                if (states.contains(WidgetState.pressed)) {
                  return isDarkTheme ? 
                  AppPalette.grey100 : 
                  AppPalette.primaryWithAlpha01;
                }
                return null;
              },
            ),
            side: WidgetStateProperty.resolveWith<BorderSide?>(
              (states) {
                if (states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.pressed)) {
                  return const BorderSide(color: AppPalette.primary, width: 2.0);
                }
                return const BorderSide(color: AppPalette.primary, width: 1.5);
              },
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.share, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 16),
              Text(
                isMobile
                    ? 'Einkaufsliste\nteilen'
                    : 'Einkaufsliste teilen',
                textAlign: TextAlign.left,
                maxLines: 2,
                style:  TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
