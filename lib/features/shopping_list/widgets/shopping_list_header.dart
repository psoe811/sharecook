import 'package:flutter/material.dart';

class ShoppingListHeader extends StatelessWidget {
  const ShoppingListHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Einkaufsliste',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 2,
          width: double.infinity,
          color: Colors.grey.shade300,
        ),
      ],
    );
  }
}
