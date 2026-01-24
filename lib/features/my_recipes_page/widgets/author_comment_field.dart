import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';

/// Text field for recipe author comments, tips, and additional notes.
///
/// Provides a multi-line text input for recipe creators to add:
/// - Personal cooking tips and tricks
/// - Recipe variations or substitutions
/// - Serving suggestions
/// - Storage or preparation notes
/// - Any other helpful information for users
class AuthorCommentField extends StatelessWidget {
  final TextEditingController controller;

  const AuthorCommentField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Weitere Angaben",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),

        TextField(
          controller: controller,
          maxLines: 5,
          decoration:  InputDecoration(
            hintText: "Kommentare, Tipps & Tricks",
            filled: true,
            fillColor: isDarkTheme? AppPalette.grey800 : AppPalette.lightSand,
          ),
        ),
      ],
    );
  }
}
