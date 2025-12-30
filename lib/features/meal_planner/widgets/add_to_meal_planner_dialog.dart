import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/shared/constants.dart';
import '../../../models/week_range.dart';
import '../../../shared/enums/meal_planner_dialog_mode.dart';
import '../../../shared/date_formatters.dart';
import '../../../core/device/device_provider.dart';
import '../../../core/device/device_type.dart';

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

   //  Title text
  String get _title {
    switch (widget.mode) {
      case MealPlannerDialogMode.add:
        return 'Zum Wochenplaner hinzufügen';
      case MealPlannerDialogMode.move:
        return 'Rezept verschieben';
    }
  }

  // Confirmation button text
  String get _confirmButtonText {
    switch (widget.mode) {
      case MealPlannerDialogMode.add:
        return 'Hinzufügen';
      case MealPlannerDialogMode.move:
        return 'Verschieben';
    }
  }

   final Color dialogBackground = const Color(0xFFFAFAFA);
    final Color headerColor = const Color(0xFF1F2937);
    final Color subHeaderColor = const Color(0xFF6B7280);

    final Color primaryButtonColor = primaryOrange; 
    final Color cancelButtonColor = const Color(0xFFE5E7EB);

    final Color chipSelectedColor = primaryOrange;
    final Color chipTextSelected = Colors.white;
    final Color chipTextUnselected = const Color(0xFF374151);

  @override
  Widget build(BuildContext context) {
    final deviceType = ref.watch(deviceProvider);

    final dialogWidth = switch (deviceType) {
      DeviceType.mobile =>
          MediaQuery.of(context).size.width * 0.9,
      DeviceType.tablet => 480.0,
      DeviceType.desktop => 420.0,
    };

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
              // header
              Text(
                _title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: headerColor,
                ),
              ),

              const SizedBox(height: 16),

              // week switch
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

              // day selector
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
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: Colors.grey.shade300,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedDate = day);
                      },
                    ),
                ],
              ),

              const SizedBox(height: 24),

              // actions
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
                        foregroundColor: Colors.white,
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
