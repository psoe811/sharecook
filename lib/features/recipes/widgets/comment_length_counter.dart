import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';


class CommentLengthCounter extends StatelessWidget {
  final int currentLength;
  final int maxLength;

  const CommentLengthCounter({
    super.key,
    required this.currentLength,
    required this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    final isNearLimit = currentLength >= maxLength * 0.9;
    
    Color getCounterColor() {
      if (currentLength == 0) return AppPalette.grey400;
      if (currentLength >= maxLength) return AppPalette.error;
      if (isNearLimit) return AppPalette.blue200;
      return AppPalette.grey500;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (isNearLimit && currentLength < maxLength)
          Text(
            "Noch ${maxLength - currentLength} Zeichen",
            style: const TextStyle(fontSize: 11, color: AppPalette.blue200),
          )
        else if (currentLength >= maxLength)
          const Text(
            "Limit erreicht",
            style: TextStyle(fontSize: 11, color: AppPalette.error),
          )
        else
          const SizedBox.shrink(),
        Text(
          "$currentLength/$maxLength",
          style: TextStyle(
            fontSize: 11,
            color: getCounterColor(),
            fontWeight: isNearLimit ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}