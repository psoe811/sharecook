import 'package:flutter/material.dart';

class RecipePagination extends StatelessWidget {
  final int page;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const RecipePagination({
    super.key,
    required this.page,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        OutlinedButton(
          onPressed: page <= 1 ? null : onPrev,
          child: const Icon(Icons.chevron_left),
        ),
        const SizedBox(width: 12),

        // Anzeige wie "Seite 1"
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'Seite $page',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),

        const SizedBox(width: 12),
        OutlinedButton(
          onPressed: onNext,
          child: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
