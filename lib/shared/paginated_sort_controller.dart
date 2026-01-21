import 'package:flutter/material.dart';
import '../features/recipes/state/recipe_filter_state.dart';

class PaginatedSortController<T> extends ChangeNotifier {
  final int pageSize;
  final Future<List<T>> Function({
    required int limit,
    required int offset,
    required RecipeSort sort,
  }) loader;

  RecipeSort sort = RecipeSort.newest; 

  PaginatedSortController({
    required this.pageSize,
    required this.loader,
  });

  List<T> items = [];
  int offset = 0;
  bool loading = false;
  bool hasMore = true;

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

  Future<void> changeSort(RecipeSort newSort) async {
    sort = newSort;
    await refresh();
  }
}

