import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sharecook/shared/constants.dart';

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

  Color _getCounterColor(int length) {
    if (length == 0) return Colors.grey;
    if (length >= maxLength) return const Color.fromARGB(255, 63, 167, 242);
    if (length >= maxLength * 0.9) return primaryOrange;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    final currentLength = widget.controller.text.length;
    final isNearLimit = currentLength >= maxLength * 0.9;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Rezepttitel*",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),

        /// INPUT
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
              color: Colors.grey,                      
              fontWeight: FontWeight.w400,
            ),
            counterText: "", // We hide the standard counter
            filled: true,
            fillColor:const Color(0xFFFFF9F2),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: Color.fromARGB(255, 106, 160, 241), 
                width: 2.0,
              ),
            ),

             enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: Colors.grey,
              ),
            ),

            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: primaryOrange,
                width: 2.0,
              ),
            ),
            
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: primaryOrange,
                width: 2.0,
              ),
            ),

            errorStyle: const TextStyle(
              color: primaryOrange,  
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),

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
                    color: primaryOrange,
                  ),
                )
              else if (currentLength >= maxLength)
                const Text(
                  "Maximale Zeichenanzahl erreicht",
                  style: TextStyle(
                    fontSize: 11,
                    color: primaryOrange,
                  ),
                )
              else
                const SizedBox.shrink(),

              // Counter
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
