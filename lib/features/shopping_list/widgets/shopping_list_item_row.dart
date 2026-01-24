import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../../models/shopping_list_item.dart';
import '../providers/shopping_list_provider.dart';

/// A single row widget representing an item in the shopping list.
///
/// This widget displays an individual shopping list item with:
/// - Checkbox for marking items as purchased/available
/// - Formatted item description (amount, unit, and name)
/// - Delete button for removing items from the list
///
/// The row provides interactive functionality:
/// - Toggle checked state (strikethrough text when checked)
/// - Delete item with confirmation (via icon button)
/// - Theme-adaptive text colors (dark/light mode)
///
/// When an item is checked, its text appears with a strikethrough
/// and grey color to visually distinguish it from active items.
///
/// Example usage:
/// ```dart
/// ShoppingListItemRow(item: shoppingListItem)
/// ```
class ShoppingListItemRow extends ConsumerWidget {
  /// The shopping list item to display in this row.
  ///
  /// Contains all necessary information: name, amount, unit,
  /// checked state, and unique identifier.
  final ShoppingListItem item;

  /// Creates a [ShoppingListItemRow] widget.
  ///
  /// The [item] parameter is required.
  /// The [key] parameter is forwarded to the superclass constructor.
  const ShoppingListItemRow({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Determine theme for adaptive text colors
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    
    // Style for item text with strikethrough when checked
    final textStyle = TextStyle(
      fontSize: 16,
      decoration:
          item.isChecked ? TextDecoration.lineThrough : TextDecoration.none,
      color: item.isChecked ? 
        AppPalette.grey400 
        : isDarkTheme ?
         AppPalette.grey25 :
         AppPalette.black, 
    );

    return Row(
      children: [
        // Checkbox for marking item as purchased/available
        Checkbox(
          value: item.isChecked,
          onChanged: (_) {
            ref.read(shoppingListProvider.notifier).toggleChecked(item);
          },
        ),

        // Item description (amount, unit, name)
        Expanded(
          child: Text(
            '${item.displayAmount} ${item.displayUnit.abbreviation} ${item.name}',
            style: textStyle,
          ),
        ),

        // Delete button
        IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () {
            ref.read(shoppingListProvider.notifier).deleteItem(item.id);
          },
        ),
      ],
    );
  }
}
