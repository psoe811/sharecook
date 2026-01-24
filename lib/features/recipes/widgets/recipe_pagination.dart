import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';

class RecipePagination extends StatelessWidget {
  final int page;

  /// Steuert, ob man überhaupt weiter kann.
  /// Wenn false -> Next Button disabled.
  final bool canNext;

  /// Callbacks (können null sein -> dann automatisch disabled)
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  const RecipePagination({
    super.key,
    required this.page,
    required this.canNext,
    this.onPrev,
    this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final canPrev = page > 1 && onPrev != null;
    final nextEnabled = canNext && onNext != null;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        OutlinedButton(
          onPressed: canPrev ? onPrev : null,
          child: const Icon(Icons.chevron_left),
        ),
        const SizedBox(width: 12),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: AppPalette.grey300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Seite $page',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (!nextEnabled) ...[
                const SizedBox(width: 10),
                Text(
                  '• letzte',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppPalette.grey600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(width: 12),
        OutlinedButton(
          onPressed: nextEnabled ? onNext : null,
          child: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
