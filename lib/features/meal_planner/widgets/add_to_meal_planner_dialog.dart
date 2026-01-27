import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../../models/week_range.dart';
import '../../../shared/enums/meal_planner_dialog_mode.dart';
import '../../../shared/date_formatters.dart';
import '../../../core/device/device_provider.dart';
import '../../../core/device/device_type.dart';

/// Dialog for adding or moving recipes in the meal planner.
///
/// Allows users to select a specific date (within a weekly view) to either:
/// - Add a new recipe to their meal planner
/// - Move an existing recipe to a different date
/// 
/// Features include:
/// - Weekly navigation (previous/next week)
/// - Seven-day selector with ChoiceChips
class AddToMealPlannerDialog extends ConsumerStatefulWidget {
  final MealPlannerDialogMode mode;

  const AddToMealPlannerDialog({
    super.key,
    this.mode = MealPlannerDialogMode.add,
  });

  @override
  ConsumerState<AddToMealPlannerDialog> createState() =>
      _AddToMealPlannerDialogState();
}

class _AddToMealPlannerDialogState
    extends ConsumerState<AddToMealPlannerDialog> {
  late WeekRange _week;
  late DateTime _selectedDate;
  

  @override
  void initState() {
    super.initState();
    _week = WeekRange.current();
    _selectedDate = _week.start;
  }

  /// Returns the dialog title based on the current mode.
  String get _title {
    switch (widget.mode) {
      case MealPlannerDialogMode.add:
        return 'Zum Wochenplaner hinzufügen';
      case MealPlannerDialogMode.move:
        return 'Rezept verschieben';
    }
  }

  /// Returns the dialog title based on the current mode.
  String get _confirmButtonText {
    switch (widget.mode) {
      case MealPlannerDialogMode.add:
        return 'Hinzufügen';
      case MealPlannerDialogMode.move:
        return 'Verschieben';
    }
  }

  @override
  Widget build(BuildContext context) {
    final deviceType = ref.watch(deviceProvider);

    // Responsive dialog width based on device type
    final dialogWidth = switch (deviceType) {
      DeviceType.mobile =>
          MediaQuery.of(context).size.width * 0.9,
      DeviceType.tablet => 480.0,
      DeviceType.desktop => 420.0,
    };
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;

     // Theme-aware colors
    final Color dialogBackground = isDarkTheme ?AppPalette.grey870 : AppPalette.grey25;
    final Color headerColor = Theme.of(context).colorScheme.onPrimary;
    final Color subHeaderColor = isDarkTheme ? AppPalette.grey200 : AppPalette.subHeader;

    final Color primaryButtonColor = Theme.of(context).colorScheme.primary; 
    final Color cancelButtonColor = Theme.of(context).colorScheme.secondary;

    final Color chipSelectedColor = Theme.of(context).colorScheme.primary;
    final Color chipUnSelectedColor = isDarkTheme ? AppPalette.grey200 : AppPalette.white;
    final Color chipTextSelected = Theme.of(context).colorScheme.onPrimary;
    final Color chipTextUnselected = AppPalette.chipText;

    // Generate list of days for the current week
    final days = List.generate(
      7,
      (i) => _week.start.add(Duration(days: i)),
    );

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      
      backgroundColor: dialogBackground,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: dialogWidth,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Dialog title
              Text(
                _title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 16),

              // Week navigation controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _week = _week.previous();
                        _selectedDate = _week.start;
                      });
                    },
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text(
                    _week.label,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: subHeaderColor,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _week = _week.next();
                        _selectedDate = _week.start;
                      });
                    },
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Day selector chips
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final day in days)
                    ChoiceChip(
                      label: Text(
                        formatDayShort(day),
                        style: TextStyle(
                          color: _selectedDate == day
                              ? chipTextSelected
                              : chipTextUnselected,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      selected: _selectedDate == day,
                      selectedColor: chipSelectedColor,
                      backgroundColor: chipUnSelectedColor,
                      side: BorderSide(
                        color: AppPalette.grey300,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedDate = day);
                      },
                    ),
                ],
              ),

              const SizedBox(height: 24),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: cancelButtonColor,
                        foregroundColor: headerColor,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Abbrechen'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context, _selectedDate);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryButtonColor,
                        foregroundColor: Theme.of(context).colorScheme.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(_confirmButtonText),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      )
    );
  }
}
