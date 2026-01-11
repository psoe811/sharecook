import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/enums/category_type.dart' as my;
import '../../../shared/enums/challenge_level.dart';

enum RecipeSort {
  newest,
  fastest,
}

enum TimeBucket {
  any,
  le15,
  le30,
  le60,
  gt60,
}

class RecipeFilterState {
  final Set<my.Category> categories; // ODER innerhalb der Gruppe
  final ChallengeLevel? difficulty;
  final TimeBucket timeBucket;
  final RecipeSort sort;

  final int page; // 1-based
  final int pageSize;

  const RecipeFilterState({
    this.categories = const {},
    this.difficulty,
    this.timeBucket = TimeBucket.any,
    this.sort = RecipeSort.newest,
    this.page = 1,
    this.pageSize = 12,
  });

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

class RecipeFilterNotifier extends Notifier<RecipeFilterState> {
  @override
  RecipeFilterState build() => const RecipeFilterState();

  void toggleCategory(my.Category c) {
    final next = {...state.categories};
    if (next.contains(c)) {
      next.remove(c);
    } else {
      next.add(c);
    }
    // Wenn Filter geändert: zurück auf Seite 1
    state = state.copyWith(categories: next, page: 1);
  }

  void setDifficulty(ChallengeLevel? value) {
    state = state.copyWith(difficulty: value, page: 1);
  }

  void clearDifficulty() {
    state = state.copyWith(clearDifficulty: true, page: 1);
  }

  void setTimeBucket(TimeBucket bucket) {
    state = state.copyWith(timeBucket: bucket, page: 1);
  }

  void setSort(RecipeSort sort) {
    state = state.copyWith(sort: sort, page: 1);
  }

  void setPage(int page) {
    if (page < 1) return;
    state = state.copyWith(page: page);
  }

  void resetAll() {
    state = const RecipeFilterState();
  }
}

final recipeFilterProvider =
    NotifierProvider<RecipeFilterNotifier, RecipeFilterState>(
  RecipeFilterNotifier.new,
);
