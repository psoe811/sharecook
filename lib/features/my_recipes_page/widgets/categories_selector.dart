import 'package:flutter/material.dart';
import '../../../shared/enums/category_type.dart';

/// Interactive category selector widget for recipe forms.
///
/// Allows users to select one or more categories (e.g., Breakfast, Dinner, Desserts)
/// for their recipes using choice chips. Supports validation and error display.
///
/// ## Features
/// - Multi-select chip interface for category selection
/// - Visual validation feedback
/// - Error messaging for required fields
class CategorySelector extends StatefulWidget {
  /// The list of categories selected by default.
  final List<Category> initial;

  /// Callback triggered whenever the selection changes.
  final void Function(List<Category>) onChanged;

  /// Whether to show the error state (e.g., if the selection is mandatory).
  final bool validate; 

  /// Custom text to display when [validate] is true and selection is empty.
  final String? errorText;

  const CategorySelector({
    super.key,
    this.initial = const [],
    required this.onChanged,
    this.validate = false,
    this.errorText,
  });

  @override
  State<CategorySelector> createState() => _CategorySelectorState();
}

class _CategorySelectorState extends State<CategorySelector> {
  late List<Category> selected;

  @override
  void initState() {
    super.initState();
    selected = List.from(widget.initial);
  }

  /// Toggles the selection state of a category.
  ///
  /// If the category is already selected, removes it from the selection.
  /// If not selected, adds it to the selection.
  ///
  /// [c] The category to toggle
  void toggle(Category c) {
    setState(() {
      if (selected.contains(c)) {
        selected.remove(c);
      } else {
        selected.add(c);
      }
    });
    widget.onChanged(selected);
  }

  /// Returns true if validation is active and no items are selected.
  bool get _hasError => widget.validate && selected.isEmpty;

  @override
  Widget build(BuildContext context) {
    // UI rendering logic using ChoiceChips and Wrap
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Kategorien",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),

        // Error message display
        if (_hasError)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              widget.errorText ?? "Bitte wählen Sie mindestens eine Kategorie",
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),

        // Category chip container
        Container(
          constraints: const BoxConstraints(
            minWidth: double.infinity,
          ),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color:  Colors.transparent,
              width: _hasError ? 1.5 : 1,
            ),
            boxShadow: _hasError
                ? [
                    BoxShadow(
                      color: Colors.transparent,
                      blurRadius: 4,
                      spreadRadius: 1,
                    )
                  ]
                : null,
          ),
          child: Wrap(
            alignment: WrapAlignment.start,
            crossAxisAlignment: WrapCrossAlignment.start,
            spacing: 8,
            runSpacing: 6,
            children: Category.values.map((c) {
              final isSel = selected.contains(c);
              return ChoiceChip(
                label: Text(
                  c.displayName,
                  style: TextStyle(
                    fontSize: 13,
                  ),
                ),
                selected: isSel,
                onSelected: (_) => toggle(c),
                selectedColor: Theme.of(context).colorScheme.primary,
                backgroundColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: _hasError && !isSel
                        ? Theme.of(context).colorScheme.error
                        : Colors.transparent,
                    width: 0.5,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

/// FormField wrapper for [CategorySelector] that integrates with Flutter forms.
///
/// Provides form validation and state management for category selection
/// within a Form widget.
class CategoryFormField extends FormField<List<Category>> {
  CategoryFormField({
    super.key,
    List<Category> initialValue = const [],
    required void Function(List<Category>) onChanged,
    super.validator,
    super.autovalidateMode = AutovalidateMode.onUserInteraction,
  }) : super(
          initialValue: initialValue,
          builder: (FormFieldState<List<Category>> field) {
            return CategorySelector(
              initial: field.value ?? [],
              validate: field.hasError,
              errorText: field.errorText,
              onChanged: (categories) {
                field.didChange(categories);
                onChanged(categories);
              },
            );
          },
        );
}
