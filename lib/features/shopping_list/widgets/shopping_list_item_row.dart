import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../../models/shopping_list_item.dart';
import '../providers/shopping_list_provider.dart';

class ShoppingListItemRow extends ConsumerWidget {
  final ShoppingListItem item;

  const ShoppingListItemRow({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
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
