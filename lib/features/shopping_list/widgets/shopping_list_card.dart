import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../providers/shopping_list_provider.dart';
import 'shopping_list_item_row.dart';

/// A card widget that displays the current shopping list items.
///
/// This widget presents the user's shopping list in a styled container
/// with proper loading, error, and empty states. It serves as the
/// main display area for shopping list items within the shopping list page.
///
/// Features:
/// - Responsive container with max width constraint (700px)
/// - Theme-adaptive background colors (dark/light mode)
/// - Border styling for visual separation
/// - Loading indicator while data is being fetched
/// - Error message display if data loading fails
/// - Empty state message when no items exist
/// - List of [ShoppingListItemRow] widgets for each item
///
/// The widget is tightly integrated with the [shoppingListProvider]
/// and automatically updates when the shopping list state changes.
///
/// Example usage:
/// ```dart
/// const ShoppingListCard()
/// ```
class ShoppingListCard extends ConsumerWidget {
  /// Creates a [ShoppingListCard] widget.
  ///
  /// The [key] parameter is forwarded to the superclass constructor.
  const ShoppingListCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the shopping list state
    final state = ref.watch(shoppingListProvider);

    // Determine theme for adaptive styling
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return Container(
      // Constrain maximum width for better readability on large screens
      constraints: const BoxConstraints(maxWidth: 700),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // Theme-adaptive background color
        color: isDarkTheme? AppPalette.grey800 : AppPalette.grey25,
         // Subtle border for visual separation
        border: Border.all(color: AppPalette.grey500),
        borderRadius: BorderRadius.circular(12),
      ),
      child: state.when(
        // Loading state
        loading: () => const Center(child: CircularProgressIndicator()),
        
        // Error state
        error: (e, _) => Text('Fehler: $e'),

        // Data loaded successfully
        data: (items) {
          // Empty state
          if (items.isEmpty) {
            return const Center(
              child: Text('Deine Einkaufsliste ist leer'),
            );
          }

           // Display list of items
          return Column(
            children: [
              // Generate a ShoppingListItemRow for each item
              for (final item in items)
                ShoppingListItemRow(item: item),
            ],
          );
        },
      ),
    );
  }
}
