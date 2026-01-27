import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sharecook/core/theme/app_palette.dart';

/// Interactive duration selector for recipe preparation time.
///
/// Allows users to set the cooking/preparation time with hours and minutes
/// using increment/decrement controls. Features validation and error display
/// for required fields. Uses theme-aware styling for both light and dark modes.
///
/// ## Features
/// - Separate hour and minute controls
/// - Increment/decrement buttons with visual feedback
/// - Validation for required duration fields
/// - Theme-aware colors and icons
/// - Responsive layout for different screen sizes
class DurationSelector extends StatefulWidget {
  /// The initial hour count (default is 0).
  final int initialHours;

  /// The initial minute count (default is 0).
  final int initialMinutes;

  /// Callback that returns the updated [hours] and [minutes].
  final void Function(int hours, int minutes) onChanged;

  /// Whether to highlight the widget with an error state.
  final bool validate; 

  /// Message displayed when validation fails (selection is zero).
  final String? errorText; 

  const DurationSelector({
    super.key,
    this.initialHours = 0,
    this.initialMinutes = 0,
    required this.onChanged,
    this.validate = false,
    this.errorText,
  });

  @override
  State<DurationSelector> createState() => _DurationSelectorState();
}

class _DurationSelectorState extends State<DurationSelector> {
  late int _hours;
  late int _minutes;

  @override
  void initState() {
    super.initState();
    _hours = widget.initialHours;
    _minutes = widget.initialMinutes;
  }

  /// Updates the hour value by the specified delta.
  ///
  /// Adjusts [_hours] within the 0-23 range.
  ///
  /// [delta] Amount to add/subtract from current hours
  void _updateHours(int delta) {
    setState(() {
      _hours = (_hours + delta).clamp(0, 23);
      _notifyParent();
    });
  }

  /// Adjusts [_minutes] and overflows/underflows into [_hours] if necessary.
  void _updateMinutes(int delta) {
    setState(() {
      _minutes = (_minutes + delta).clamp(0, 59);
      if (_minutes >= 60) {
        _hours += _minutes ~/ 60;
        _minutes = _minutes % 60;
      } else if (_minutes < 0 && _hours > 0) {
        _hours -= 1;
        _minutes = 60 + _minutes;
      }
      _hours = _hours.clamp(0, 99);
      _notifyParent();
    });
  }

  /// Internal helper to trigger the [widget.onChanged] callback.
  void _notifyParent() {
    widget.onChanged(_hours, _minutes);
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.validate && _hours == 0 && _minutes == 0;
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with icon
        Row(
          children: [
            SvgPicture.network(
              isDarkTheme?
              "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/timeDark.svg" :
              "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/time-svgrepo-com.svg", 
              width: 24, 
              height: 24
            ),
            const SizedBox(width: 8),
            const Text(
              "Dauer",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 10),

        const Text(
          "Arbeitszeit",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 6),

        // Hour and minute selectors
        Row(
          children: [
            _timeSelector(
              label: "Stunden",
              value: _hours,
              hasError: hasError,
              onIncrement: () => _updateHours(1),
              onDecrement: () => _updateHours(-1),
            ),
            const SizedBox(width: 12),
            _timeSelector(
              label: "Minuten",
              value: _minutes,
              hasError: hasError,
              onIncrement: () => _updateMinutes(5),
              onDecrement: () => _updateMinutes(-5),
            ),
          ],
        ),
        
        // Error message
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              widget.errorText ?? "Bitte geben Sie die Dauer ein",
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }
  
  /// Builds a time selector widget for hours or minutes.
  ///
  /// Creates a container with increment/decrement buttons and a value display.
  ///
  /// [label] Text label (e.g., "Stunden", "Minuten")
  /// [value] Current numerical value
  /// [hasError] Whether to show error styling
  /// [onIncrement] Callback for increment button
  /// [onDecrement] Callback for decrement button
  /// Returns: A styled time selector widget
  Widget _timeSelector({
    required String label,
    required int value,
    required bool hasError,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
  }) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 160,
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: isDarkTheme ? AppPalette.grey800 : AppPalette.lightSand,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: hasError ? AppPalette.primaryLight : AppPalette.black,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Decrement button
          IconButton(
            onPressed: onDecrement,
            icon: const Icon(Icons.remove, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),

          // Value display
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value.toString(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
          
          // Increment button
          IconButton(
            onPressed: onIncrement,
            icon: const Icon(Icons.add, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

/// FormField wrapper for [DurationSelector] that integrates with Flutter forms.
///
/// Provides form validation and state management for duration selection
/// within a Form widget.
class DurationFormField extends FormField<Duration> {
  DurationFormField({
    super.key,
    Duration initialValue = Duration.zero,
    required void Function(int hours, int minutes) onChanged,
    super.validator,
    super.autovalidateMode = AutovalidateMode.onUserInteraction,
  }) : super(
          initialValue: initialValue,
          builder: (FormFieldState<Duration> field) {
            final currentValue = field.value ?? Duration.zero;
            final hours = currentValue.inHours;
            final minutes = currentValue.inMinutes.remainder(60);
            
            return DurationSelector(
              initialHours: hours,
              initialMinutes: minutes,
              validate: field.hasError,
              errorText: field.errorText,
              onChanged: (h, m) {
                final newDuration = Duration(hours: h, minutes: m);
                field.didChange(newDuration);
                onChanged(h, m);
              },
            );
          },
        );
}

