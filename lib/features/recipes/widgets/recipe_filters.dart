import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';

import '../../../shared/enums/category_type.dart' as my;
import '../../../shared/enums/challenge_level.dart';
import '../state/recipe_filter_state.dart';

/// Filter panel for the recipe browse/search pages.
///
/// This widget renders the complete filter UI and binds directly to
/// [recipeFilterProvider]. It is used in two contexts:
/// - **Desktop**: as a left sidebar (usually non-scrollable, parent scrolls)
/// - **Mobile**: inside a bottom sheet (often scrollable within the sheet)
///
/// ## Features
/// - Category selection grouped by domain (diet, main dishes, meal types, desserts, extras)
/// - Difficulty filter (chips)
/// - Time bucket filter (chips)
/// - "Reset" action that restores default filter state
///
/// ## Parameters
/// - [isMobile] toggles styling differences (e.g. shadows)
/// - [scrollable] wraps the content in a [SingleChildScrollView] when needed
class RecipeFilters extends ConsumerWidget {
  /// Whether this filter panel is rendered for mobile UX (e.g. inside a sheet).
  final bool isMobile;

  /// Whether the inner content should be scrollable.
  ///
  /// This is useful when the widget is placed inside a constrained container
  /// (e.g. a modal bottom sheet).
  final bool scrollable;

  /// Creates the filter panel.
  const RecipeFilters({
    super.key,
    this.isMobile = false,
    this.scrollable = true,
  });

  /// Builds the filter panel UI and wires user actions to [RecipeFilterNotifier].
  ///
  /// The current selected values are read from [RecipeFilterState] via
  /// `ref.watch(recipeFilterProvider)`.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recipeFilterProvider);
    final notifier = ref.read(recipeFilterProvider.notifier);

    final boxDecoration = BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainer,
      border: Border.all(color: AppPalette.grey300),
      borderRadius: BorderRadius.circular(14),
      boxShadow: isMobile
          ? []
          : [
              BoxShadow(
                blurRadius: 8,
                offset: const Offset(0, 2),
                color: Colors.black.withValues(alpha: 0.03),
              )
            ],
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header (title + reset)
        Row(
          children: [
            const Text(
              'Filter',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            TextButton(
              onPressed: notifier.resetAll,
              child: const Text('Zurücksetzen'),
            ),
          ],
        ),
        const SizedBox(height: 10),

        _SectionTitle('Ernährung'),
        _CategoryList(
          categories: my.Category.dietCategories,
          selected: state.categories,
          onToggle: notifier.toggleCategory,
        ),
        const SizedBox(height: 14),

        _SectionTitle('Hauptgerichte'),
        _CategoryList(
          categories: my.Category.mainDishCategories,
          selected: state.categories,
          onToggle: notifier.toggleCategory,
        ),
        const SizedBox(height: 14),

        _SectionTitle('Mahlzeit'),
        _CategoryList(
          categories: my.Category.mealTypeCategories,
          selected: state.categories,
          onToggle: notifier.toggleCategory,
        ),
        const SizedBox(height: 14),

        _SectionTitle('Süßes'),
        _CategoryList(
          categories: my.Category.dessertCategories,
          selected: state.categories,
          onToggle: notifier.toggleCategory,
        ),
        const SizedBox(height: 14),

        _SectionTitle('Extras'),
        _CategoryList(
          categories: my.Category.extraCategories,
          selected: state.categories,
          onToggle: notifier.toggleCategory,
        ),

        const SizedBox(height: 18),

        _SectionTitle('Schwierigkeit'),
        const SizedBox(height: 6),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _Chip(
              label: 'Alle',
              selected: state.difficulty == null,
              onTap: notifier.clearDifficulty,
            ),
            _Chip(
              label: 'Einfach',
              selected: state.difficulty == ChallengeLevel.easy,
              onTap: () => notifier.setDifficulty(ChallengeLevel.easy),
            ),
            _Chip(
              label: 'Mittel',
              selected: state.difficulty == ChallengeLevel.medium,
              onTap: () => notifier.setDifficulty(ChallengeLevel.medium),
            ),
            _Chip(
              label: 'Schwer',
              selected: state.difficulty == ChallengeLevel.hard,
              onTap: () => notifier.setDifficulty(ChallengeLevel.hard),
            ),
          ],
        ),

        _SectionTitle('Zeitaufwand'),
        const SizedBox(height: 6),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _Chip(
              label: 'Alle',
              selected: state.timeBucket == TimeBucket.any,
              onTap: () => notifier.setTimeBucket(TimeBucket.any),
            ),
            _Chip(
              label: '≤ 15 min',
              selected: state.timeBucket == TimeBucket.le15,
              onTap: () => notifier.setTimeBucket(TimeBucket.le15),
            ),
            _Chip(
              label: '≤ 30 min',
              selected: state.timeBucket == TimeBucket.le30,
              onTap: () => notifier.setTimeBucket(TimeBucket.le30),
            ),
            _Chip(
              label: '≤ 60 min',
              selected: state.timeBucket == TimeBucket.le60,
              onTap: () => notifier.setTimeBucket(TimeBucket.le60),
            ),
            _Chip(
              label: '> 60 min',
              selected: state.timeBucket == TimeBucket.gt60,
              onTap: () => notifier.setTimeBucket(TimeBucket.gt60),
            ),
          ],
        ),

        const SizedBox(height: 10),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: boxDecoration,
      child: scrollable ? SingleChildScrollView(child: content) : content,
    );
  }
}

/// Section header text used inside [RecipeFilters].
class _SectionTitle extends StatelessWidget {
  /// Title text to display.
  final String text;

  /// Creates a section title label.
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.w800),
    );
  }
}

/// Checkbox list for a group of categories.
///
/// Used by [RecipeFilters] to render multiple category groups
/// (e.g. diet, meal types, desserts).
class _CategoryList extends StatelessWidget {
  /// Categories to render as checkboxes.
  final List<my.Category> categories;

  /// Currently selected categories.
  final Set<my.Category> selected;

  /// Callback invoked when a category is toggled.
  final void Function(my.Category) onToggle;

  const _CategoryList({
    required this.categories,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: categories.map((c) {
        final isSelected = selected.contains(c);
        return CheckboxListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: isSelected,
          onChanged: (_) => onToggle(c),
          title: Text(c.displayName),
        );
      }).toList(),
    );
  }
}

/// Selectable chip used for difficulty and time bucket filters.
///
/// The chip uses an animated container to provide visual feedback when the
/// selected state changes.
class _Chip extends StatelessWidget {
  /// Text shown inside the chip.
  final String label;

  /// Whether this chip is currently selected.
  final bool selected;

  /// Callback triggered when the chip is tapped.
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppPalette.black : AppPalette.white,
            border: Border.all(
              color: selected ? AppPalette.black : AppPalette.grey300,
            ),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppPalette.white : AppPalette.grey870,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
