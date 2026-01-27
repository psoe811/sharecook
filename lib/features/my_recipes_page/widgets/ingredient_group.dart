import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../shared/enums/unit.dart';
import '../../../models/ingredient.dart';

/// Interactive ingredient management widget for recipe forms.
///
/// Allows users to add, edit, reorder, and delete recipe ingredients.
/// Features real-time validation, ingredient reordering via drag-and-drop,
/// and comprehensive input validation. Supports all standard measurement units.
///
/// ## Features
/// - Add ingredients with amount, unit, and name
/// - Edit existing ingredients inline
/// - Drag-and-drop reordering
/// - Input validation with user feedback
/// - Theme-aware styling (light/dark modes)
class IngredientGroup extends StatefulWidget {
  final void Function(List<Ingredient>) onChanged;
  final List<Ingredient>? initial;
  final bool validate;
  final String? errorText;

  const IngredientGroup({
    super.key,
    required this.onChanged,
    this.initial,
    this.validate = false,
    this.errorText,
  });

  @override
  State<IngredientGroup> createState() => _IngredientGroupState();
}

class _IngredientGroupState extends State<IngredientGroup> {
  final List<Ingredient> _list = [];

  final amountController = TextEditingController();
  Unit? selectedUnit;
  final nameController = TextEditingController();
   bool get _hasError => widget.validate && _list.isEmpty;

  final uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      _list.addAll(widget.initial!);
    }
  }

  /// Adds a new ingredient from the input fields.
  ///
  /// Validates input values and creates a new [Ingredient] with a unique ID.
  /// Clears input fields after successful addition.
  void _addIngredient() {
    final amountText = amountController.text.trim();
    final name = nameController.text.trim();

    final amount = double.tryParse(amountText);

    if (amount == null || amount <= 0) return;
    if (name.isEmpty) return;
    if (selectedUnit == null) return;

    final ingredient = Ingredient(
      id: uuid.v4(),
      name: name,
      amount: amount,
      unit: selectedUnit!,
      labels: const [],
    );

    setState(() => _list.add(ingredient));

    widget.onChanged(_list);

    amountController.clear();
    nameController.clear();
    selectedUnit = null;
  }

  /// Opens a dialog to edit an existing ingredient.
  ///
  /// [index]: The index of the ingredient to edit
  void _editIngredient(int index) {
    final ing = _list[index];
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark; 

    final amountCtrl = TextEditingController(text: ing.amount.toString());
    final nameCtrl = TextEditingController(text: ing.name);
    Unit unit = ing.unit;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Zutat bearbeiten"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}$'))
              ],
              decoration:  InputDecoration(
                labelText: "Menge",
                border: OutlineInputBorder(),
                
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<Unit>(
              initialValue: unit,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: Unit.values
                  .map((u) => DropdownMenuItem<Unit>(
                        value: u,
                        child: Text(
                          u.abbreviation,
                          style:  TextStyle(fontSize: 14, color: isDarkTheme ? AppPalette.grey25 : AppPalette.grey900),
                        ),
                      ))
                  .toList(),
              onChanged: (u) {
                if (u != null) unit = u;
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: "Zutat",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Abbrechen"),
          ),
          ElevatedButton(
            onPressed: () {
              final editedAmount = double.tryParse(amountCtrl.text);

              if (editedAmount == null || editedAmount <= 0) return;

              setState(() {
                _list[index] = ing.copyWith(
                  amount: editedAmount,
                  name: nameCtrl.text.trim(),
                  unit: unit,
                );
              });

              widget.onChanged(_list);

              if (mounted) Navigator.pop(context);
            },
            child: const Text("Speichern"),
          ),
        ],
      ),
    );
  }

  /// Deletes an ingredient at the specified index.
  ///
  /// [index] The index of the ingredient to delete
  void _deleteIngredient(int index) {
    setState(() => _list.removeAt(index));
    widget.onChanged(_list);
  }

  /// Creates a standardized input decoration for text fields.
  ///
  /// [labelText] The label text for the input field
  /// Returns: InputDecoration with theme-aware styling
  InputDecoration _inputDecoration(String labelText) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark; 
    return InputDecoration(
      labelText: labelText,
      filled: true,
      fillColor: isDarkTheme ? AppPalette.grey800 : AppPalette.lightSand,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: _hasError ? Theme.of(context).colorScheme.error : Colors.grey,
          width: _hasError ? 1.5 : 1,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 30),
        // Header with icon
        Row(
          children: [
            SvgPicture.network(
              isDarkTheme ?
              "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/carrotDark.svg" :
              "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/carrot-svgrepo-com.svg",
              width: 24,
              height: 24,
            ),
            const SizedBox(width: 8),
            const Text(
              "Zutaten",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Error message display
        if (_hasError)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              widget.errorText ?? "Bitte fügen Sie mindestens eine Zutat hinzu",
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.error, 
              ),
            ),
          ),

        // Ingredient list with reordering
        if (_list.isNotEmpty)
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            onReorder: (oldIndex, newIndex) {
              if (newIndex > oldIndex) newIndex--;

              setState(() {
                final item = _list.removeAt(oldIndex);
                _list.insert(newIndex, item);
              });

              widget.onChanged(_list);
            },
            children: [
              for (int i = 0; i < _list.length; i++)
                Container( 
                  key: ValueKey(_list[i].id),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    border: _hasError 
                      ? Border(
                          bottom: BorderSide(
                            color: Theme.of(context).colorScheme.error, 
                            width: 1,
                          ),
                        )
                      : null,
                  ),
                  child: ListTile(
                    key: ValueKey(_list[i].id),
                    title: Text(
                      "• ${_list[i].amount} ${_list[i].unit.abbreviation} ${_list[i].name}",
                      style: const TextStyle(fontSize: 15),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          onPressed: () => _editIngredient(i),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20),
                          onPressed: () => _deleteIngredient(i),
                        ),
                        const Icon(Icons.drag_handle),
                      ],
                    ),
                  ),
              ),
            ],
          ),

        const SizedBox(height: 20),

        // Input fields for new ingredients
        Row(
          children: [
            // Amount input
            SizedBox(
              width: 90,
              child: TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}$')),
                ],
                decoration: _inputDecoration("Menge"),
              ),
            ),
            const SizedBox(width: 8),

            // Unit dropdown
            SizedBox(
              width: 120,
              child: DropdownButtonFormField<Unit>(
                isExpanded: true, 
                initialValue: selectedUnit,
                decoration: _inputDecoration("Einheit"),
                style: const TextStyle(fontSize: 14),
                itemHeight: 48, 
                menuMaxHeight: 200,
                dropdownColor: isDarkTheme ? AppPalette.grey850 : AppPalette.white,
                borderRadius: BorderRadius.circular(6),
                items: Unit.values
                    .map((u) => DropdownMenuItem<Unit>(
                          value: u,
                          child: Container(
                            height: 20, 
                            alignment: Alignment.centerLeft,
                            child: Text(
                              u.abbreviation,
                              style:  TextStyle(fontSize: 14, color: isDarkTheme ? AppPalette.grey25 : AppPalette.grey900),
                            ),
                          ),
                        ))
                    .toList(),
                onChanged: (u) => setState(() => selectedUnit = u),
              ),
            ),
            
            const SizedBox(width: 8),

            // Name input
            Expanded(
              child: TextField(
                controller: nameController,
                keyboardType: TextInputType.name,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    
                    RegExp(r'^(?!\d)[a-zA-ZäöüÄÖÜß\s\-]*[a-zA-ZäöüÄÖÜß\d\s\-]*$'),
                  ),
                ],
                decoration: _inputDecoration("Zutat"),
              ),
            ),
            const SizedBox(width: 8),

            // Add button
            IconButton(
              icon: const Icon(Icons.add_circle, color: AppPalette.primary, size: 28),
              onPressed: _addIngredient,
            ),
          ],
        ),
        
        const SizedBox(height: 30),
      ],
    );
  }
}

/// FormField wrapper for [IngredientGroup] that integrates with Flutter forms.
///
/// Provides form validation and state management for ingredient lists
/// within a Form widget.
class IngredientFormField extends FormField<List<Ingredient>> {
  IngredientFormField({
    super.key,
    List<Ingredient> initialValue = const [],
    required void Function(List<Ingredient>) onChanged,
    super.validator,
    super.autovalidateMode = AutovalidateMode.onUserInteraction,
  }) : super(
          initialValue: initialValue,
          builder: (FormFieldState<List<Ingredient>> field) {
            return IngredientGroup(
              initial: field.value ?? [],
              validate: field.hasError,
              errorText: field.errorText,
              onChanged: (ingredients) {
                field.didChange(ingredients);
                onChanged(ingredients);
              },
            );
          },
        );
}
