import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../constants.dart';

class AppRating extends StatelessWidget {
  final double rating;
  final double size;
  final bool readOnly;
  final bool allowHalf;
  final ValueChanged<double>? onChanged;
  final Color color;

  const AppRating({
    super.key,
    required this.rating,
    this.size = 20,
    this.readOnly = true,
    this.allowHalf = true,
    this.onChanged,
    this.color = primaryOrange,
  });

  @override
  Widget build(BuildContext context) {
    return RatingBar.builder(
      initialRating: rating,
      minRating: 1,
      allowHalfRating: allowHalf,
      itemSize: size,
      ignoreGestures: readOnly,
      direction: Axis.horizontal,
      itemPadding: const EdgeInsets.symmetric(horizontal: 1),
      itemBuilder: (_, __) => Icon(
        Icons.star,
        color: color,
      ),
      onRatingUpdate: onChanged ?? (_) {},
    );
  }
}
