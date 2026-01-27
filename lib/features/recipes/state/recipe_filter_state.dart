import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/enums/category_type.dart' as my;
import '../../../shared/enums/challenge_level.dart';

/// Sort options for the recipe list.
///
/// These values are typically translated into a server-side ORDER BY / RPC
/// parameter to keep sorting consistent across pagination.
enum RecipeSort {
  /// Newest recipes first (e.g. created_at desc).
  newest,

  /// Fastest recipes first (shortest duration).
  fastest,

  /// Sort by name ascending (A–Z).
  nameAsc,

  /// Sort by name descending (Z–A).
  nameDesc,

  /// Sort by difficulty ascending.
  difficultyAsc,

  /// Sort by difficulty descending.
  difficultyDesc,

  /// Sort by cooking/prep time ascending.
  timeAsc,

  /// Sort by cooking/prep time descending.
  timeDesc,

  /// Sort by rating ascending.
  ratingAsc,

  /// Sort by rating descending.
  ratingDesc,
}

/// Time-range buckets used for quick duration filtering.
///
/// Buckets are intentionally coarse-grained to keep the UI simple and to allow
/// efficient server-side filtering.
enum TimeBucket {
  /// No time constraint.
  any,

  /// Up to 15 minutes.
  le15,

  /// Up to 30 minutes.
  le30,

  /// Up to 60 minutes.
  le60,

  /// More than 60 minutes.
  gt60,
}

/// Immutable filter state for the recipe browse/search pages.
///
/// This state is the single source of truth for the active filters and
/// pagination settings used when querying the backend.
///
/// ## Stored filter dimensions
/// - [categories]: selected recipe categories
/// - [difficulty]: optional difficulty level
/// - [timeBucket]: coarse duration filter
/// - [sort]: current sort order
///
/// ## Pagination
/// Pagination is 1-based via [page]. Changing any filter should reset [page]
/// back to 1 to avoid invalid offsets and confusing result sets.
class RecipeFilterState {
  /// Selected recipe categories (can be empty).
  final Set<my.Category> categories;

  /// Optional difficulty filter. `null` means "any difficulty".
  final ChallengeLevel? difficulty;

  /// Selected time bucket (duration filter).
  final TimeBucket timeBucket;

  /// Current sort order for the results.
  final RecipeSort sort;

  /// Current page index (1-based).
  final int page;

  /// Number of items per page.
  final int pageSize;

  /// Creates a new immutable filter state.
  ///
  /// Defaults are chosen to provide a sensible initial recipe listing:
  /// - no filters applied
  /// - sorted by [RecipeSort.newest]
  /// - [page] = 1 and [pageSize] = 12
  const RecipeFilterState({
    this.categories = const {},
    this.difficulty,
    this.timeBucket = TimeBucket.any,
    this.sort = RecipeSort.newest,
    this.page = 1,
    this.pageSize = 12,
  });

  /// Creates a modified copy of this state.
  ///
  /// Use [clearDifficulty] to explicitly reset [difficulty] to `null`. This is
  /// useful because `difficulty: null` could otherwise be interpreted as "do not
  /// change" when using `copyWith`.
  RecipeFilterState copyWith({
    Set<my.Category>? categories,
    ChallengeLevel? difficulty,
    bool clearDifficulty = false,
    TimeBucket? timeBucket,
    RecipeSort? sort,
    int? page,
    int? pageSize,
  }) {
    return RecipeFilterState(
      categories: categories ?? this.categories,
      difficulty: clearDifficulty ? null : (difficulty ?? this.difficulty),
      timeBucket: timeBucket ?? this.timeBucket,
      sort: sort ?? this.sort,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
    );
  }
}

/// State controller for [RecipeFilterState].
///
/// This notifier exposes a small API used by UI components (filter chips,
/// dropdowns, pagination controls). Any filter change resets [RecipeFilterState.page]
/// to 1 to keep pagination offsets consistent.
class RecipeFilterNotifier extends Notifier<RecipeFilterState> {
  /// Initializes the filter state with default values.
  @override
  RecipeFilterState build() => const RecipeFilterState();

  /// Toggles the given category in [RecipeFilterState.categories].
  ///
  /// Resets [RecipeFilterState.page] to 1 because the result set changes.
  void toggleCategory(my.Category c) {
    final next = {...state.categories};
    if (next.contains(c)) {
      next.remove(c);
    } else {
      next.add(c);
    }

    state = state.copyWith(
      categories: next,
      page: 1,
    );
  }

  /// Sets the difficulty filter.
  ///
  /// Passing `null` clears the difficulty filter ("any difficulty").
  /// Resets [RecipeFilterState.page] to 1.
  void setDifficulty(ChallengeLevel? value) {
    state = state.copyWith(
      difficulty: value,
      page: 1,
    );
  }

  /// Clears the difficulty filter explicitly.
  ///
  /// Resets [RecipeFilterState.page] to 1.
  void clearDifficulty() {
    state = state.copyWith(
      clearDifficulty: true,
      page: 1,
    );
  }

  /// Sets the time bucket (duration) filter and resets the page to 1.
  void setTimeBucket(TimeBucket bucket) {
    state = state.copyWith(
      timeBucket: bucket,
      page: 1,
    );
  }

  /// Sets the current sort order and resets the page to 1.
  void setSort(RecipeSort sort) {
    state = state.copyWith(
      sort: sort,
      page: 1,
    );
  }

  /// Updates the current page for pagination.
  ///
  /// Guard clauses prevent invalid pages and unnecessary reloads.
  void setPage(int page) {
    if (page < 1) return;
    if (page == state.page) return;
    state = state.copyWith(page: page);
  }

  /// Resets all filters back to their defaults and sets [RecipeFilterState.page] to 1.
  void resetAll() {
    state = const RecipeFilterState(page: 1);
  }
}

/// Riverpod provider exposing the current [RecipeFilterState] and its controller.
///
/// Used by recipe list pages and filter widgets to read/update the active filters.
final recipeFilterProvider =
    NotifierProvider<RecipeFilterNotifier, RecipeFilterState>(
  RecipeFilterNotifier.new,
);
