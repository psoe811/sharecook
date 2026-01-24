import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/shopping_list_provider.dart';
import '../../../shared/enums/unit.dart';
import 'package:sharecook/core/theme/app_palette.dart';

/// A form widget for adding new items to the shopping list.
///
/// This widget provides a convenient interface for users to add
/// new grocery items to their shopping list with:
/// - Amount input (numeric with decimal support)
/// - Unit selection (dropdown with all available units)
/// - Product name input (text with validation)
/// - One-tap addition with visual feedback
///
/// The form validates inputs and integrates with the shopping list
/// provider to add or merge items. Input validation includes:
/// - Amount must be a positive number
/// - Product name must not be empty
/// - Unit must be selected
/// - Product name format restrictions (no leading numbers)
///
/// Example usage:
/// ```dart
/// const ShoppingListAddForm()
/// ```
class ShoppingListAddForm extends ConsumerStatefulWidget {
  /// Creates a [ShoppingListAddForm] widget.
  ///
  /// The [key] parameter is forwarded to the superclass constructor.
  const ShoppingListAddForm({super.key});

  @override
  ConsumerState<ShoppingListAddForm> createState() =>
      _ShoppingListAddFormState();
}

/// The state class for [ShoppingListAddForm].
///
/// Manages:
/// - Text controllers for amount and name inputs
/// - Selected unit state
/// - Form submission logic
/// - Input validation and formatting
/// - Theme adaptation for dark/light modes
class _ShoppingListAddFormState
    extends ConsumerState<ShoppingListAddForm> {
  /// Controller for the amount input field.
  ///
  /// Manages text input for the ingredient amount.
  /// Accepts decimal numbers with up to 2 decimal places
  final amountController = TextEditingController();

  /// Controller for the product name input field.
  ///
  /// Manages text input for the ingredient name.
  /// Validates input format to prevent invalid names.
  final nameController = TextEditingController();

  /// Currently selected unit for the new ingredient.
  ///
  /// `null` initially, must be selected by user before submission.
  /// Updates the unit dropdown display.
  Unit? selectedUnit;

  @override
  void dispose() {
    amountController.dispose();
    nameController.dispose();
    super.dispose();
  }

  /// Validates and submits the form data to add a new shopping list item.
  ///
  /// Performs validation checks:
  /// 1. Amount must be a valid positive number
  /// 2. Product name must not be empty
  /// 3. Unit must be selected
  ///
  /// If validation passes, adds the item to the shopping list using
  /// the provider's `addOrMerge` method, which handles duplicate items
  /// by merging amounts.
  ///
  /// After successful submission, clears all form fields and resets
  /// the selected unit.
  void _submit() {
    final amountText = amountController.text.trim();
    final name = nameController.text.trim();
    final amount = double.tryParse(amountText);

  // Validate inputs
    if (amount == null || amount <= 0) return;
    if (name.isEmpty) return;
    if (selectedUnit == null) return;

    // Add item to shopping list
    ref.read(shoppingListProvider.notifier).addOrMerge(
          name: name,
          amount: amount,
          unit: selectedUnit!,
        );

    // Clear form
    amountController.clear();
    nameController.clear();
    setState(() => selectedUnit = null);
  }

  /// Creates a consistent input decoration for form fields.
  ///
  /// Applies theme-appropriate colors and consistent styling
  /// to all input fields in the form.
  ///
  /// - [label]: The label text for the input field
  ///
  /// Returns an [InputDecoration] with consistent styling.
  InputDecoration _decoration(String label) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: isDarkTheme? AppPalette.grey800 : AppPalette.lightSand,
      border: const OutlineInputBorder(),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    return Form(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          // Form title
          const Text(
            'Möchtest du noch etwas auf die Einkaufsliste setzen?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),

          // Input row
          Row(
            children: [
              // Amount input
              SizedBox(
                width: 90,
                child: TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    // Allow numbers with up to 2 decimal places
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}$'),
                    ),
                  ],
                  decoration: _decoration('Menge'),
                ),
              ),
              const SizedBox(width: 8),

              // Unit dropdown
              SizedBox(
                width: 120,
                child: DropdownButtonFormField<Unit>(
                  isExpanded: true,
                  initialValue: selectedUnit,
                  decoration: _decoration('Einheit'),
                  style: const TextStyle(fontSize: 14),
                  itemHeight: 48, 
                  menuMaxHeight: 200,
                  dropdownColor: isDarkTheme ? AppPalette.grey850 : AppPalette.white,
                  borderRadius: BorderRadius.circular(6),
                  items: Unit.values
                      .map(
                        (u) => DropdownMenuItem<Unit>(
                          value: u,
                           child: Container(
                            height: 20, 
                            alignment: Alignment.centerLeft,
                            child: Text(
                              u.abbreviation,
                              style:  TextStyle(fontSize: 14, color: isDarkTheme ? AppPalette.grey25 : AppPalette.grey900),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (u) => setState(() => selectedUnit = u),
                ),
              ),
              const SizedBox(width: 8),

              // Product name input
              Expanded(
                child: TextField(
                  controller: nameController,
                  keyboardType: TextInputType.name,
                  inputFormatters: [
                    // Allow letters, spaces, dashes, commas
                    // Prevent starting with a number
                    FilteringTextInputFormatter.allow(
                      RegExp(
                        r'^(?!\d)[a-zA-ZäöüÄÖÜß\s\-,]*[a-zA-ZäöüÄÖÜß\d\s\-,]*$',
                      ),
                    ),
                  ],
                  decoration: _decoration('Produkt'),
                ),
              ),
              const SizedBox(width: 8),

              // Add button
              IconButton(
                icon: Icon(
                  Icons.add_circle,
                  color: Theme.of(context).colorScheme.primary,
                  size: 30,
                ),
                onPressed: _submit,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
