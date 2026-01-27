import '../../../models/shopping_list_item.dart';

/// Generates a formatted text representation of shopping list items for sharing.
///
/// This utility function creates a human-readable, formatted string from a list
/// of shopping list items, suitable for sharing via messaging apps, email, or
/// other text-based sharing platforms. The function:
/// - Filters out checked/completed items (only includes active items)
/// - Formats each item with bullet points and proper unit display
/// - Handles empty lists gracefully
///
/// The output format is optimized for readability in chat applications
/// and follows conventional shopping list formatting.
///
/// Example output:
/// ```
/// 
/// • 250 g Flour
/// • 2 Piece Eggs
/// • 1 Liter Milk
/// 
/// Shared from the Sharecook App
/// ```
///
/// - [items]: The list of shopping list items to format. Can be empty.
///
/// Returns a [String] containing the formatted shopping list text.
/// If all items are checked (or the input list is empty), returns a message
/// indicating the shopping list is empty.
String buildShoppingListShareText(List<ShoppingListItem> items) {
  // Filter out checked items (only share active items)
  final activeItems = items.where((i) => !i.isChecked).toList();

  // Handle empty list case
  if (activeItems.isEmpty) {
    return '🛒 Meine Einkaufsliste ist leer.';
  }

  // Start with a blank line for better formatting in chat apps
  final buffer = StringBuffer();
  buffer.writeln('\n');

  // Add each item as a bullet point
  for (final item in activeItems) {
    buffer.writeln(
      '• ${item.displayAmount} ${item.displayUnit.abbreviation} ${item.name}',
    );
  }

   // Add footer with app attribution
  buffer.writeln('\nGeteilt aus der Sharecook-App');

  return buffer.toString();
}
