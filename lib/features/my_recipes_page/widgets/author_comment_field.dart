import 'package:flutter/material.dart';
import 'package:sharecook/shared/constants.dart';

class AuthorCommentField extends StatelessWidget {
  final TextEditingController controller;

  const AuthorCommentField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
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
            fillColor: Color(0xFFFFF9F2),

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
        ),
      ],
    );
  }
}
