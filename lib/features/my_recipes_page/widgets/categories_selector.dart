import 'package:flutter/material.dart';
import 'package:sharecook/shared/constants.dart';
import '../../../shared/enums/category_type.dart';

class CategorySelector extends StatefulWidget {
  final List<Category> initial;
  final void Function(List<Category>) onChanged;
  final bool validate; 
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

  bool get _hasError => widget.validate && selected.isEmpty;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Kategorien",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),

        if (_hasError)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              widget.errorText ?? "Bitte wählen Sie mindestens eine Kategorie",
              style: TextStyle(
                fontSize: 14,
                color: primaryOrange,
              ),
            ),
          ),

        Container(
          constraints: const BoxConstraints(
            minWidth: double.infinity,
          ),
          padding: const EdgeInsets.all(12),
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
                    color: isSel ? Colors.white : Colors.black,
                    fontSize: 13,
                  ),
                ),
                selected: isSel,
                onSelected: (_) => toggle(c),
                selectedColor: primaryOrange,
                backgroundColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: _hasError && !isSel
                        ? primaryOrange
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

// FormField for Form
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
