import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sharecook/shared/constants.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../shared/enums/unit.dart';
import '../../../models/ingredient.dart';

class IngredientGroup extends StatefulWidget {
  final void Function(List<Ingredient>) onChanged;
  final List<Ingredient>? initial;

  const IngredientGroup({
    super.key,
    required this.onChanged,
    this.initial,
  });

  @override
  State<IngredientGroup> createState() => _IngredientGroupState();
}

class _IngredientGroupState extends State<IngredientGroup> {
  final List<Ingredient> _list = [];

  final amountController = TextEditingController();
  Unit? selectedUnit;
  final nameController = TextEditingController();

  final uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      _list.addAll(widget.initial!);
    }
  }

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


  void _editIngredient(int index) {
    final ing = _list[index];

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
                          style: const TextStyle(fontSize: 14, color: Colors.black),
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

  void _deleteIngredient(int index) {
    setState(() => _list.removeAt(index));
    widget.onChanged(_list);
  }

  InputDecoration _inputDecoration(String labelText) {
    return InputDecoration(
      labelText: labelText,
      filled: true,
      fillColor: const Color(0xFFFFF9F2),
      border: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey, width: 1),
      ),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey, width: 1),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.blue, width: 1.5),
      ),
       errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: primaryOrange,
          width: 2.0,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 30),
        /// HEADER
        Row(
          children: [
            SvgPicture.network(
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

        /// LIST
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
                ListTile(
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
            ],
          ),

        const SizedBox(height: 20),

        /// INPUT FIELDS
        Row(
          children: [
            /// Amount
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

            SizedBox(
              width: 120,
              child: DropdownButtonFormField<Unit>(
                isExpanded: true, 
                initialValue: selectedUnit,
                decoration: _inputDecoration("Einheit"),
                style: const TextStyle(fontSize: 14),
                itemHeight: 48, 
                menuMaxHeight: 200,
                items: Unit.values
                    .map((u) => DropdownMenuItem<Unit>(
                          value: u,
                          child: Container(
                            height: 20, 
                            alignment: Alignment.centerLeft,
                            child: Text(
                              u.abbreviation,
                              style: const TextStyle(fontSize: 14, color: Colors.black),
                            ),
                          ),
                        ))
                    .toList(),
                onChanged: (u) => setState(() => selectedUnit = u),
              ),
            ),
            
            const SizedBox(width: 8),

            /// Name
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

            /// ADD BUTTON
            IconButton(
              icon: const Icon(Icons.add_circle, color: primaryOrange, size: 28),
              onPressed: _addIngredient,
            ),
          ],
        ),
        
        const SizedBox(height: 30),
      ],
    );
  }
}
