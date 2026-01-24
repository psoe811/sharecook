import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/shopping_list_item.dart';
import '../../../shared/enums/unit.dart';

/// A service class that handles all shopping list data operations with Supabase.
///
/// This service provides the data layer for shopping list functionality,
/// managing all CRUD operations for shopping list items in the database.
/// It serves as an abstraction layer between the application logic
/// and the Supabase backend, handling data persistence and retrieval.
///
/// The service uses normalized item names for efficient duplicate detection
/// and stores amounts in base units to enable accurate merging across
/// different unit types within the same category.
///
/// Database table schema:
/// - `user_id`: Foreign key to user profiles
/// - `name`: Display name of the item
/// - `normalized_name`: Lowercase, normalized version for duplicate detection
/// - `amount_base`: Amount stored in base units (grams for mass, ml for volume)
/// - `unit`: Unit abbreviation (e.g., 'g', 'kg', 'ml', 'L')
/// - `is_checked`: Boolean indicating if item is purchased/checked off
/// - `created_at`: Timestamp for ordering
///
/// Example usage:
/// ```dart
/// final service = ShoppingListService();
/// final items = await service.getItems(userId);
/// await service.insertItem(...);
/// ```
class ShoppingListService {
  /// Supabase client instance for database operations.
  ///
  /// Used for all database queries related to shopping list items.
  /// Initialized from the global Supabase instance.
  final SupabaseClient _db = Supabase.instance.client;

   /// The name of the shopping list items table in the database.
  ///
  /// Used consistently across all database operations to ensure
  /// correct table references.
  static const table = 'shopping_list_items';

  /// Retrieves all shopping list items for a specific user.
  ///
  /// Fetches items from the database, ordered by creation date
  /// (oldest first). This maintains the order in which items
  /// were added to the list.
  ///
  /// - [userId]: The unique identifier of the user whose items to fetch
  ///
  /// Returns a [Future] that resolves to a list of [ShoppingListItem] objects.
  /// Returns an empty list if no items exist for the user.
  ///
  /// Throws exceptions if the database query fails or if the user ID is invalid.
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

  /// Inserts a new item into the shopping list.
  ///
  /// Creates a new shopping list item with the provided details.
  /// Automatically generates a normalized name for duplicate detection
  /// and stores the amount in base units for accurate future merging.
  ///
  /// - [userId]: The ID of the user who owns this item
  /// - [name]: The display name of the item (e.g., "All-purpose flour")
  /// - [amountBase]: The amount in base units (e.g., grams for mass)
  /// - [unit]: The unit of measurement for display purposes
  ///
  /// Returns a [Future] that resolves to the created [ShoppingListItem]
  /// with its database-generated ID and timestamps.
  ///
  /// Throws exceptions if:
  /// - Database insertion fails
  /// - User ID is invalid
  /// - Required fields are missing
  Future<ShoppingListItem> insertItem({
    required String userId,
    required String name,
    required double amountBase,
    required Unit unit,
  }) async {
    // Generate normalized name for duplicate detection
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

  /// Updates the base amount of an existing shopping list item.
  ///
  /// Used primarily when merging duplicate items. Updates only the
  /// amount in base units, leaving other fields unchanged.
  ///
  /// - [id]: The unique identifier of the item to update
  /// - [newAmountBase]: The new amount in base units
  ///
  /// Returns a [Future] that completes when the update is finished.
  ///
  /// Throws exceptions if:
  /// - Database update fails
  /// - Item ID doesn't exist
  /// - User doesn't have permission to update the item
  Future<void> updateAmount({
    required String id,
    required double newAmountBase,
  }) async {
    await _db
        .from(table)
        .update({'amount_base': newAmountBase})
        .eq('id', id);
  }

  /// Toggles the checked status of a shopping list item.
  ///
  /// Updates the `is_checked` field to mark an item as purchased
  /// or unmark it if previously checked.
  ///
  /// - [id]: The unique identifier of the item to update
  /// - [value]: The new checked status (true = checked/purchased)
  ///
  /// Returns a [Future] that completes when the update is finished.
  ///
  /// Throws exceptions if:
  /// - Database update fails
  /// - Item ID doesn't exist
  Future<void> toggleChecked({
    required String id,
    required bool value,
  }) async {
    await _db
        .from(table)
        .update({'is_checked': value})
        .eq('id', id);
  }

  /// Deletes a single shopping list item.
  ///
  /// Permanently removes an item from the shopping list.
  ///
  /// - [id]: The unique identifier of the item to delete
  ///
  /// Returns a [Future] that completes when the deletion is finished.
  ///
  /// Throws exceptions if:
  /// - Database deletion fails
  /// - Item ID doesn't exist
  /// - User doesn't have permission to delete the item
  Future<void> deleteItem(String id) async {
    await _db.from(table).delete().eq('id', id);
  }

  /// Clears all shopping list items for a specific user.
  ///
  /// Deletes all items belonging to the specified user.
  /// Useful for "Clear All" functionality or when resetting the list.
  ///
  /// - [userId]: The ID of the user whose items to delete
  ///
  /// Returns a [Future] that completes when all deletions are finished.
  ///
  /// Throws exceptions if:
  /// - Database deletion fails
  /// - User ID is invalid
  Future<void> clearAll(String userId) async {
    await _db.from(table).delete().eq('user_id', userId);
  }
}
