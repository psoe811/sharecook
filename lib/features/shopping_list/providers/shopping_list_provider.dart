import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:collection/collection.dart';

import '../../../models/shopping_list_item.dart';
import '../services/shopping_list_service.dart';
import '../../../shared/enums/unit.dart';
import '../../../shared/unit_converter.dart';
import '../../../shared/number_utils.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/auth_state.dart';

/// A Riverpod provider that manages the shopping list state for the application.
///
/// This provider offers reactive access to the user's shopping list with:
/// - Automatic loading when user authenticates
/// - Real-time state updates across the application
/// - Support for all CRUD operations (create, read, update, delete)
/// - Unit conversion and merging for duplicate items
/// - Authentication-gated operations
///
/// The provider uses [AsyncNotifier] to handle asynchronous operations
/// and automatically updates the UI when the shopping list changes.
///
/// Example usage:
/// ```dart
/// // Watch the entire shopping list
/// final shoppingList = ref.watch(shoppingListProvider);
///
/// // Read the notifier for operations
/// ref.read(shoppingListProvider.notifier).addOrMerge(...);
/// ```
final shoppingListProvider =
    AsyncNotifierProvider<ShoppingListNotifier, List<ShoppingListItem>>(
  ShoppingListNotifier.new,
);

/// The notifier class that manages shopping list state and operations.
///
/// This class handles all business logic for shopping list management:
/// - Loading shopping list items from persistent storage
/// - Adding new items with automatic merging of duplicates
/// - Toggling item checked status
/// - Deleting individual items
/// - Clearing the entire list
/// - Automatic reloading on authentication changes
///
/// All operations are authenticated and tied to the current user.
/// The notifier ensures data consistency and provides proper error handling.
class ShoppingListNotifier
    extends AsyncNotifier<List<ShoppingListItem>> {
  /// Service layer for shopping list data operations.
  ///
  /// Handles communication with the backend/database
  /// for persistent storage of shopping list items.    
  final ShoppingListService service = ShoppingListService();

  @override
  Future<List<ShoppingListItem>> build() async {
    // Listen to authentication changes and reload shopping list accordingly
    ref.listen<AsyncValue<AuthState>>(authProvider, (_, next) {
      final auth = next.asData?.value;

      if (auth == null || !auth.isAuthenticated || auth.userId == null) {
        // Clear shopping list when user logs out
        state = const AsyncValue.data([]);
      } else {
        // Reload shopping list when user logs in
        _reload(auth.userId!);
      }
    });

    // Initial load - check if user is authenticated
    final auth = ref.read(authProvider).asData?.value;
    if (auth == null || !auth.isAuthenticated || auth.userId == null) {
      return [];
    }

    // Load shopping list items for authenticated user
    return service.getItems(auth.userId!);
  }

  /// Reloads shopping list items for a given user.
  ///
  /// Sets loading state, fetches items from service, and updates state.
  /// Handles errors gracefully by setting error state.
  ///
  /// - [userId]: The ID of the user whose shopping list to reload
  ///
  /// Returns a [Future] that completes when reloading is done.
  Future<void> _reload(String userId) async {
    state = const AsyncValue.loading();
    try {
      final items = await service.getItems(userId);
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Adds a new item to the shopping list or merges with existing item.
  ///
  /// This is the primary method for adding items to the shopping list.
  /// It intelligently handles duplicates by:
  /// 1. Normalizing the item name for comparison
  /// 2. Converting amounts to base units for accurate merging
  /// 3. Merging amounts if the same item exists in the same unit category
  /// 4. Creating a new item if no matching item exists
  ///
  /// Only merges with unchecked items to prevent modifying purchased items.
  /// Automatically reloads the list after successful operation.
  ///
  /// - [name]: The name of the item (e.g., "Flour", "Milk")
  /// - [amount]: The amount of the item (e.g., 250, 1.5)
  /// - [unit]: The unit of measurement (e.g., gram, liter, piece)
  ///
  /// Returns a [Future] that completes when the operation is finished.
  /// May set error state if operation fails.
  Future<void> addOrMerge({
  required String name,
  required double amount,
  required Unit unit,
}) async {
  final auth = ref.read(authProvider).asData?.value;
  if (auth == null || auth.userId == null) return;

  try {
    final current = state.value ?? [];
    final normalized = ShoppingListItem.normalizeName(name);

    // Find existing unchecked item with same normalized name and unit category
    final existing = current.firstWhereOrNull(
      (i) =>
          i.normalizedName == normalized &&
          i.unit.category == unit.category &&
          !i.isChecked,
    );

    // Convert input amount to base units for accurate merging
    final addedBase = toBase(amount, unit);

    if (existing != null && unit.isConvertible) {
      // Merge with existing item
      final newBase = round1(existing.amountBase + addedBase);

      await service.updateAmount(
        id: existing.id,
        newAmountBase: newBase,
      );
    } else {
      // Create new item
      await service.insertItem(
        userId: auth.userId!,
        name: name,
        amountBase: round1(addedBase),
        unit: unit,
      );
    }

    // Reload to reflect changes
    await reload();
  } catch (e, st) {
    state = AsyncValue.error(e, st);
  }
}

  /// Toggles the checked status of a shopping list item.
  ///
  /// Updates the local state immediately for responsive UI,
  /// then persists the change to the backend.
  ///
  /// - [item]: The item to toggle checked status for
  ///
  /// Returns a [Future] that completes when the operation is finished.
  Future<void> toggleChecked(ShoppingListItem item) async {
    // Create updated item with toggled checked status
    final updated = item.copyWith(isChecked: !item.isChecked);

    // Update local state immediately
    state = AsyncValue.data([
      for (final i in state.value ?? [])
        if (i.id == item.id) updated else i,
    ]);

    // Persist change to backend
    await service.toggleChecked(
      id: item.id,
      value: updated.isChecked,
    );
  }

  /// Reloads the shopping list from the backend.
  ///
  /// Forces a fresh fetch of shopping list items.
  /// Useful after external changes or to ensure data consistency.
  ///
  /// Returns a [Future] that completes when reloading is done.
  Future<void> reload() async {
    final auth = ref.read(authProvider).asData?.value;
    if (auth == null || auth.userId == null) return;

    await _reload(auth.userId!);
  }

  /// Deletes a specific item from the shopping list.
  ///
  /// Removes the item both from local state and persistent storage.
  ///
  /// - [id]: The unique identifier of the item to delete
  ///
  /// Returns a [Future] that completes when the deletion is finished.
  Future<void> deleteItem(String id) async {
    await service.deleteItem(id);
    state = AsyncValue.data(
      (state.value ?? []).where((i) => i.id != id).toList(),
    );
  }

  /// Clears all items from the shopping list.
  ///
  /// Removes all items for the current user from both
  /// local state and persistent storage.
  ///
  /// Returns a [Future] that completes when clearing is finished.
  Future<void> clearAll() async {
    final auth = ref.read(authProvider).asData?.value;
    if (auth == null || auth.userId == null) return;

    await service.clearAll(auth.userId!);
    state = const AsyncValue.data([]);
  }
}
