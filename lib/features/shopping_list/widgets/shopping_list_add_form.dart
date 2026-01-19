import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/shopping_list_provider.dart';
import '../../../shared/enums/unit.dart';
import 'package:sharecook/core/theme/app_palette.dart';

class ShoppingListAddForm extends ConsumerStatefulWidget {
  const ShoppingListAddForm({super.key});

  @override
  ConsumerState<ShoppingListAddForm> createState() =>
      _ShoppingListAddFormState();
}

class _ShoppingListAddFormState
    extends ConsumerState<ShoppingListAddForm> {
  final amountController = TextEditingController();
  final nameController = TextEditingController();
  Unit? selectedUnit;

  @override
  void dispose() {
    amountController.dispose();
    nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final amountText = amountController.text.trim();
    final name = nameController.text.trim();
    final amount = double.tryParse(amountText);

    if (amount == null || amount <= 0) return;
    if (name.isEmpty) return;
    if (selectedUnit == null) return;

    ref.read(shoppingListProvider.notifier).addOrMerge(
          name: name,
          amount: amount,
          unit: selectedUnit!,
        );

    amountController.clear();
    nameController.clear();
    setState(() => selectedUnit = null);
  }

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
          const Text(
            'Möchtest du noch etwas auf die Einkaufsliste setzen?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              // Amount
              SizedBox(
                width: 90,
                child: TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}$'),
                    ),
                  ],
                  decoration: _decoration('Menge'),
                ),
              ),
              const SizedBox(width: 8),

              // Unit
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

              // Name
              Expanded(
                child: TextField(
                  controller: nameController,
                  keyboardType: TextInputType.name,
                  inputFormatters: [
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
