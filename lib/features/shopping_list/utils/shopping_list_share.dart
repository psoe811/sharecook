import '../../../models/shopping_list_item.dart';

String buildShoppingListShareText(List<ShoppingListItem> items) {
  final activeItems = items.where((i) => !i.isChecked).toList();

  if (activeItems.isEmpty) {
    return '🛒 Meine Einkaufsliste ist leer.';
  }

  final buffer = StringBuffer();
  buffer.writeln('\n');

  for (final item in activeItems) {
    buffer.writeln(
      '• ${item.displayAmount} ${item.displayUnit.abbreviation} ${item.name}',
    );
  }

  buffer.writeln('\nGeteilt aus der Sharecook-App');

  return buffer.toString();
}
