import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../providers/shopping_list_provider.dart';
import 'shopping_list_item_row.dart';

class ShoppingListCard extends ConsumerWidget {
  const ShoppingListCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(shoppingListProvider);
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return Container(
      constraints: const BoxConstraints(maxWidth: 700),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkTheme? AppPalette.grey800 : AppPalette.grey25,
        border: Border.all(color: AppPalette.grey500),
        borderRadius: BorderRadius.circular(12),
      ),
      child: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('Fehler: $e'),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text('Deine Einkaufsliste ist leer'),
            );
          }

          return Column(
            children: [
              for (final item in items)
                ShoppingListItemRow(item: item),
            ],
          );
        },
      ),
    );
  }
}
