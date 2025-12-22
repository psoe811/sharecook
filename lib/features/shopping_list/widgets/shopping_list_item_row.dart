import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/shopping_list_item.dart';
import '../providers/shopping_list_provider.dart';


class ShoppingListItemRow extends ConsumerWidget {
  final ShoppingListItem item;

  const ShoppingListItemRow({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textStyle = TextStyle(
      fontSize: 16,
      decoration:
          item.isChecked ? TextDecoration.lineThrough : TextDecoration.none,
      color: item.isChecked ? Colors.grey : Colors.black,
    );

    return Row(
      children: [
        Checkbox(
          value: item.isChecked,
          onChanged: (_) {
            ref.read(shoppingListProvider.notifier).toggleChecked(item);
          },
        ),
        Expanded(
          child: Text(
            '${item.displayAmount} ${item.displayUnit.abbreviation} ${item.name}',
            style: textStyle,
          ),
        ),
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
