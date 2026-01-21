import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';

import '../../../shared/enums/category_type.dart' as my;
import '../../../shared/enums/challenge_level.dart';
import '../state/recipe_filter_state.dart';

class RecipeFilters extends ConsumerWidget {
  final bool isMobile;
  final bool scrollable;

  const RecipeFilters({
    super.key,
    this.isMobile = false,
    this.scrollable = true,
  });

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
        // Header bleibt fix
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
        const SizedBox(height: 18),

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

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.w800),
    );
  }
}

class _CategoryList extends StatelessWidget {
  final List<my.Category> categories;
  final Set<my.Category> selected;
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

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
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
