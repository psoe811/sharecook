import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sharecook/core/theme/app_palette.dart';

/// Text field for entering recipe titles with character count and validation.
///
/// Provides a specialized text input for recipe names with:
/// - Character count limiting (max 150 characters)
/// - Real-time validation feedback
/// - Visual indicators for approaching limits
/// - Proper text formatting and capitalization
/// - Theme-aware styling for light/dark modes
///
/// ## Features
/// - Required field validation (minimum 3 characters)
/// - Smart character counter with color coding
/// - Automatic focus management with next field navigation
/// - Input filtering to allow only valid characte
class RecipeTitleField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final VoidCallback? onNext;

  const RecipeTitleField({
    super.key, 
    required this.controller,
    this.focusNode,
    this.onNext,
  });

  @override
  State<RecipeTitleField> createState() => _RecipeTitleFieldState();
}

class _RecipeTitleFieldState extends State<RecipeTitleField> {
  static const int maxLength = 150;

  /// Returns the appropriate color for the character counter
  /// based on the current text length.
  ///
  /// [length] Current character count
  /// Returns: Color for the counter display
  Color _getCounterColor(int length) {
    if (length == 0) return AppPalette.grey400;
    if (length >= maxLength) return  AppPalette.primaryLight;
    if (length >= maxLength * 0.9) return AppPalette.blue200;
    return AppPalette.grey500;
  }

  @override
  Widget build(BuildContext context) {
    final currentLength = widget.controller.text.length;
    final isNearLimit = currentLength >= maxLength * 0.9;
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Rezepttitel*",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),

        // Title input field
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          maxLength: maxLength,
          maxLines: 1,
          keyboardType: TextInputType.text,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          inputFormatters: [
            LengthLimitingTextInputFormatter(maxLength),
            FilteringTextInputFormatter.allow(
              RegExp(r'[a-zA-ZäöüÄÖÜß0-9\s\-.,!?()":;]')
            ),
          ],
          decoration: InputDecoration(
            hintText: "Wie heißt dein Rezept?",
            hintStyle: const TextStyle(             
              fontWeight: FontWeight.w400,
            ),
            counterText: "", // Hide the standard counter
            filled: true,
            fillColor: isDarkTheme? AppPalette.grey800 : AppPalette.lightSand,
          ),

          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return "Bitte geben Sie einen Rezepttitel ein";
            }
            if (value.trim().length < 3) {
              return "Der Titel muss mindestens 3 Buchstaben enthalten";
            }
            return null;
          },
          onChanged: (_) => setState(() {}),
          onFieldSubmitted: (_) {
            if (widget.onNext != null) {
              widget.onNext!();
            } else {
              FocusScope.of(context).nextFocus();
            }
          },
        ),

        // Character counter and limit warnings
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Message when approaching the limit
              if (isNearLimit && currentLength < maxLength)
                Text(
                  "Noch ${maxLength - currentLength} Zeichen verfügbar",
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppPalette.blue200,
                  ),
                )
              else if (currentLength >= maxLength)
                const Text(
                  "Maximale Zeichenanzahl erreicht",
                  style: TextStyle(
                    fontSize: 11,
                    color: AppPalette.primaryLight,
                  ),
                )
              else
                const SizedBox.shrink(),

              // Character counter
              Text(
                "$currentLength/$maxLength",
                style: TextStyle(
                  fontSize: 12,
                  color: _getCounterColor(currentLength),
                  fontWeight: isNearLimit ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
