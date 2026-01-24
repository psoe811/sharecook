import 'package:flutter/material.dart';
import '../features/recipes/state/recipe_filter_state.dart';

/// A controller for managing paginated and sortable data loading.
///
/// This controller handles the common pattern of loading paginated data
/// with sorting capabilities. It manages loading state, pagination tracking,
/// and sorting logic while providing a clean interface for data fetching.
///
/// Key features:
/// - Paginated loading with configurable page size
/// - Sorting support with automatic refresh on sort change
/// - Loading state management
/// - "Has more" detection for infinite scrolling
/// - ChangeNotifier for UI reactivity
///
/// The controller works with any data type `T` and relies on an external
/// loader function to fetch data, making it reusable across different
/// data sources and types.
///
/// Example usage with recipes:
/// ```dart
/// final controller = PaginatedSortController<Recipe>(
///   pageSize: 20,
///   loader: ({limit, offset, sort}) => 
///     recipeService.getRecipes(limit: limit, offset: offset, sort: sort),
/// );
///
/// // Initial load
/// await controller.refresh();
///
/// // Change sorting
/// await controller.changeSort(RecipeSort.fastest);
///
/// // Load more items
/// await controller.loadMore();
/// ```
class PaginatedSortController<T> extends ChangeNotifier {
  /// The number of items to load per page.
  ///
  /// Determines how many items are fetched in each API call.
  /// Also used to detect if there are more items to load
  /// (if fewer than [pageSize] items are returned, there are no more items).
  final int pageSize;

  /// The function responsible for loading data.
  ///
  /// This callback is called whenever data needs to be loaded
  /// (initial load, load more, or sort change). It should handle
  /// the actual API/database interaction and return a list of items.
  ///
  /// Parameters:
  /// - `limit`: Number of items to load (equals [pageSize])
  /// - `offset`: Starting position for loading (0-based)
  /// - `sort`: The sorting criteria to apply
  ///
  /// Returns: A `Future<List<T>>` containing the loaded items.
  final Future<List<T>> Function({
    required int limit,
    required int offset,
    required RecipeSort sort,
  }) loader;

  /// The current sorting criteria.
  ///
  /// Defaults to [RecipeSort.newest]. Changing this value triggers
  /// a refresh of all data with the new sorting applied.
  RecipeSort sort = RecipeSort.newest; 

  /// Creates a [PaginatedSortController].
  ///
  /// - [pageSize]: Required, number of items per page
  /// - [loader]: Required, function that loads data from source
  PaginatedSortController({
    required this.pageSize,
    required this.loader,
  });

  /// The currently loaded items.
  ///
  /// Contains all items loaded so far across all pages.
  /// Automatically cleared and refilled when sorting changes.
  List<T> items = [];

  /// The current offset for the next load operation.
  ///
  /// Represents how many items have been loaded so far.
  /// Used as the starting point for the next `loadMore()` call.
  int offset = 0;

  /// Whether a data loading operation is currently in progress.
  ///
  /// `true` when loading initial data or loading more items.
  /// `false` when no loading operation is active.
  bool loading = false;

  /// Whether there are more items available to load.
  ///
  /// `true` if the last load returned a full page of items.
  /// `false` if the last load returned fewer items than [pageSize],
  /// indicating that all items have been loaded.
  bool hasMore = true;

  /// Refreshes all data from the beginning.
  ///
  /// Resets the controller state and loads the first page of items
  /// with the current sorting applied. This is useful for:
  /// - Initial data loading
  /// - Manual refresh (pull-to-refresh)
  /// - Re-fetching after data changes on server
  ///
  /// The method:
  /// 1. Resets all state variables
  /// 2. Notifies listeners (shows loading state)
  /// 3. Loads the first page using the [loader] function
  /// 4. Updates state and notifies listeners
  ///
  /// Returns a [Future] that completes when the refresh is done.
  ///
  /// Note: If a load is already in progress, this method does nothing.
  Future<void> refresh() async {
    if (loading) return;

    loading = true;
    offset = 0;
    hasMore = true;
    items.clear();
    notifyListeners();

    final fetched = await loader(
      limit: pageSize,
      offset: 0,
      sort: sort, 
    );

    items = fetched;
    offset = fetched.length;
    hasMore = fetched.length == pageSize;
    loading = false;
    notifyListeners();
  }

  /// Loads the next page of items.
  ///
  /// Loads additional items starting from the current [offset].
  /// This enables infinite scrolling functionality.
  ///
  /// The method:
  /// 1. Checks if loading is possible (not already loading, has more items)
  /// 2. Sets loading state and notifies listeners
  /// 3. Loads the next page using the [loader] function
  /// 4. Appends new items to the existing list
  /// 5. Updates state and notifies listeners
  ///
  /// Returns a [Future] that completes when loading is done.
  ///
  /// Note: If already loading or if no more items exist, does nothing.
  Future<void> loadMore() async {
    if (loading || !hasMore) return;

    loading = true;
    notifyListeners();

    final fetched = await loader(
      limit: pageSize,
      offset: offset,
      sort: sort,
    );

    items.addAll(fetched);
    offset += fetched.length;
    hasMore = fetched.length == pageSize;
    loading = false;
    notifyListeners();
  }

  /// Changes the sorting criteria and refreshes data.
  ///
  /// Updates the [sort] field and triggers a complete refresh
  /// with the new sorting applied. This ensures all data is
  /// re-fetched and sorted correctly from the beginning.
  ///
  /// - [newSort]: The new sorting criteria to apply
  ///
  /// Returns a [Future] that completes when the refresh with
  /// new sorting is done.
  Future<void> changeSort(RecipeSort newSort) async {
    sort = newSort;
    await refresh();
  }
}

