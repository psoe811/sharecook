import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';

/// Pagination control for recipe result lists.
///
/// This widget renders previous/next navigation controls together with the
/// current page indicator. It is intentionally kept stateless and delegates
/// all state changes to the parent via callbacks.
///
/// ## Behavior
/// - The "previous" button is disabled on the first page.
/// - The "next" button is disabled when [canNext] is false.
/// - When no further pages are available, a "last" indicator is shown.
///
/// The actual pagination logic (page calculation, data loading) is handled
/// outside of this widget.
class RecipePagination extends StatelessWidget {
  /// Current page index (1-based).
  final int page;

  /// Whether a next page is available.
  ///
  /// If `false`, the next button is disabled and the UI indicates that the
  /// current page is the last one.
  final bool canNext;

  /// Callback for navigating to the previous page.
  ///
  /// If `null`, the previous button is disabled automatically.
  final VoidCallback? onPrev;

  /// Callback for navigating to the next page.
  ///
  /// If `null`, the next button is disabled automatically.
  final VoidCallback? onNext;

  /// Creates a pagination control widget.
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
