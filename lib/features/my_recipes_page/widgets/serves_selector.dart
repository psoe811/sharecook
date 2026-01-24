import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sharecook/core/theme/app_palette.dart';

/// Interactive selector for specifying the number of recipe servings.
///
/// Allows users to adjust the number of servings (portionen) for a recipe
/// using increment/decrement buttons. Features theme-aware styling and
/// visual feedback for user interactions.
class ServesSelector extends StatefulWidget {
  final int initialValue;
  final void Function(int) onChanged;

  const ServesSelector({
    super.key,
    this.initialValue = 4,
    required this.onChanged,
  });

  @override
  State<ServesSelector> createState() => _ServesSelectorState();
}

class _ServesSelectorState extends State<ServesSelector> {
  late int _serves;

  @override
  void initState() {
    super.initState();
    _serves = widget.initialValue;
  }

  /// Updates the serving count and notifies parent widget.
  ///
  /// [value] New serving count to set
  void _update(int value) {
    setState(() => _serves = value);
    widget.onChanged(_serves);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        // Serving plate icon
        SvgPicture.network(
          isDarkTheme? 
          "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/plateDarkTheme.svg" :
          "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/plate-with-fork-and-knife-eating-set-tools-from-top-view-svgrepo-com.svg",
          width: 38,
          height: 32,
        ),

        const SizedBox(width: 20),

        // Serving selector container
        Container(
            width: 300,
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: isDarkTheme ? AppPalette.grey800 : AppPalette.lightSand,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppPalette.grey400, 
                width: 1, 
              ),
            ),
            child: Row(
              children: [
                // Label text
                Text(
                  "Für $_serves Portionen",
                  style: const TextStyle(fontSize: 16,
                  ),
                ),
                const Spacer(),

                // Decrement button
                IconButton(
                  onPressed: () {
                    if (_serves > 1) _update(_serves - 1);
                  },
                  icon: const Icon(Icons.remove),
                ),

                const SizedBox(width: 10),

                // Current value display
                Text(
                  "$_serves",
                style: const TextStyle(fontSize: 16,
                   fontWeight: FontWeight.bold,
                  ),
                ),
                

                const SizedBox(width: 10),

                // Increment button
                IconButton(
                  onPressed: () => _update(_serves + 1),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
        
      ],
    );
  }
}
