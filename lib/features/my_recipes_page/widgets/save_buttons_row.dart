import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';

/// Row of action buttons for saving or canceling recipe form operations.
///
/// Provides standardized cancel and save buttons for recipe creation/editing forms.
class SaveButtonsRow extends StatelessWidget {
  final VoidCallback onCancel;
  final VoidCallback onSave;

  const SaveButtonsRow({
    super.key,
    required this.onCancel,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Cancel button
        TextButton(
          onPressed: onCancel,
          style: TextButton.styleFrom(
            foregroundColor: AppPalette.grey700,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: Text(
            'Abbrechen',
            style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ),

        const SizedBox(width: 16),

        // Save button
        ElevatedButton(
          onPressed: onSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: Text(
            'Speichern',
            style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onPrimary),
          ),
        ),
      ],
    );
  }
}
