import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';

import '../../../core/device/device_provider.dart';
import '../../../core/device/device_type.dart';

/// Default border radius for action buttons.
///
/// Used consistently across both clear and share buttons
/// to maintain visual harmony.
const _defaultRadius = BorderRadius.all(Radius.circular(16));

/// A widget containing action buttons for shopping list operations.
///
/// Provides two primary actions for shopping list management:
/// 1. **Clear List**: Deletes all items from the shopping list
///    (with confirmation dialog)
/// 2. **Share List**: Shares the shopping list via device's native sharing
///
/// The widget is responsive and adapts button labels based on device type:
/// - Mobile: Multi-line labels for compact display
/// - Desktop/Tablet: Single-line labels
///
/// Visual design adapts to both light and dark themes with appropriate
/// color schemes and hover/pressed states.
///
/// Example usage:
/// ```dart
/// ShoppingListActions(
///   onClear: () => shoppingListProvider.clearAll(),
///   onShare: () => shareShoppingList(),
/// )
/// ```
class ShoppingListActions extends ConsumerWidget {
  /// Callback triggered when the clear action is confirmed.
  ///
  /// This callback is called after the user confirms they want to
  /// delete all items from the shopping list.
  /// Typically connects to a shopping list provider's `clearAll()` method.
  final VoidCallback onClear;

  /// Callback triggered when the share button is pressed.
  ///
  /// This callback should handle sharing the shopping list content
  /// via the device's native sharing capabilities.
  /// Typically generates shareable text and calls `Share.share()`.
  final VoidCallback onShare;

  /// Creates a [ShoppingListActions] widget.
  ///
  /// Both [onClear] and [onShare] callbacks are required.
  /// The [key] parameter is forwarded to the superclass constructor.
  const ShoppingListActions({
    super.key,
    required this.onClear,
    required this.onShare,
  });

  /// Shows a confirmation dialog before clearing the shopping list.
  ///
  /// Presents a modal dialog asking the user to confirm they want to
  /// delete all items from the shopping list. The dialog uses the
  /// current theme's surface color and includes both "Cancel" and "Delete"
  /// options.
  ///
  /// - [context]: The build context for showing the dialog
  ///
  /// Returns a [Future] that resolves to `void`.
  /// Only calls [onClear] if the user confirms the action.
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

    // If user confirmed, trigger the clear callback
    if (ok == true) {
      onClear();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Determine device type for responsive text
    final deviceType = ref.watch(deviceProvider);
    final isMobile = deviceType == DeviceType.mobile;

     // Determine theme for button styling
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        // Clear/Delete button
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

        // Share button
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
            // Hover and pressed state overlays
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
          // Border color changes on hover/press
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
