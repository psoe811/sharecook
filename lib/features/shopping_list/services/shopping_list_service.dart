import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/shopping_list_item.dart';
import '../../../shared/enums/unit.dart';

class ShoppingListService {
  final SupabaseClient _db = Supabase.instance.client;

  static const table = 'shopping_list_items';

  // Load all shopping list items for user
  Future<List<ShoppingListItem>> getItems(String userId) async {
    final res = await _db
        .from(table)
        .select()
        .eq('user_id', userId)
        .order('created_at');

    return (res as List)
        .map((e) => ShoppingListItem.fromJson(e))
        .toList();
  }

  // Insert new item
  Future<ShoppingListItem> insertItem({
    required String userId,
    required String name,
    required double amountBase,
    required Unit unit,
  }) async {
    final normalized = ShoppingListItem.normalizeName(name);

    final res = await _db
        .from(table)
        .insert({
          'user_id': userId,
          'name': name.trim(),
          'normalized_name': normalized,
          'amount_base': amountBase,
          'unit': unit.abbreviation,
        })
        .select()
        .single();

    return ShoppingListItem.fromJson(res);
  }

 
 // Update base amount (used for merge)
  Future<void> updateAmount({
    required String id,
    required double newAmountBase,
  }) async {
    await _db
        .from(table)
        .update({'amount_base': newAmountBase})
        .eq('id', id);
  }



  // Toggle checkbox
  Future<void> toggleChecked({
    required String id,
    required bool value,
  }) async {
    await _db
        .from(table)
        .update({'is_checked': value})
        .eq('id', id);
  }

  // Delete single item
  Future<void> deleteItem(String id) async {
    await _db.from(table).delete().eq('id', id);
  }

  // Clear full shopping list
  Future<void> clearAll(String userId) async {
    await _db.from(table).delete().eq('user_id', userId);
  }
}
