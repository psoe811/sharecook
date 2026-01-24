import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';

/// A pagination control widget for navigating between recipe steps or pages.
///
/// This widget provides a simple and intuitive pagination interface with:
/// - Previous button (left chevron)
/// - Current page indicator with optional "last page" indicator
/// - Next button (right chevron)
///
/// The widget automatically disables buttons based on the current page
/// and provided callbacks. When on the last page, the page indicator
/// displays "• letzte" (• last) next to the page number.
///
/// Example usage for recipe steps pagination:
/// ```dart
/// RecipePagination(
///   page: currentStep,
///   canNext: currentStep < totalSteps,
///   onPrev: () => goToStep(currentStep - 1),
///   onNext: () => goToStep(currentStep + 1),
/// )
/// `
class RecipePagination extends StatelessWidget {
  /// The current page number (1-indexed).
  ///
  /// Typically represents the current step in a multi-step recipe
  /// or the current page in a paginated list.
  /// Must be greater than 0.
  final int page;

  /// Controls whether there is a next page available.
  ///
  /// When `false`, the next button will be disabled regardless
  /// of whether [onNext] callback is provided.
  /// When `true`, the next button will be enabled only if [onNext] is not null.
  final bool canNext;

  /// Callback triggered when the previous button is pressed.
  ///
  /// If `null`, the previous button will be disabled.
  /// The callback is only called when [page] > 1 and this callback is provided.
  final VoidCallback? onPrev;

  /// Callback triggered when the next button is pressed.
  ///
  /// If `null`, the next button will be disabled.
  /// The callback is only called when [canNext] is `true` and this callback is provided.
  final VoidCallback? onNext;

  /// Creates a [RecipePagination] widget.
  ///
  /// - [page]: The current page number (required, must be >= 1)
  /// - [canNext]: Whether there is a next page available (required)
  /// - [onPrev]: Optional callback for previous navigation
  /// - [onNext]: Optional callback for next navigation
  /// - [key]: Widget key, forwarded to superclass constructor
  const RecipePagination({
    super.key,
    required this.page,
    required this.canNext,
    this.onPrev,
    this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    // Determine if previous navigation is possible
    final canPrev = page > 1 && onPrev != null;

    // Determine if next navigation is possible
    final nextEnabled = canNext && onNext != null;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Previous button
        OutlinedButton(
          onPressed: canPrev ? onPrev : null,
          child: const Icon(Icons.chevron_left),
        ),
        const SizedBox(width: 12),

        // Page indicator container
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: AppPalette.grey300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Current page number
              Text(
                'Seite $page',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),

              // "Last page" indicator (shown when there is no next page)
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

        // Next button
        OutlinedButton(
          onPressed: nextEnabled ? onNext : null,
          child: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
