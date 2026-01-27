import 'package:flutter/material.dart';
import '../state/meal_planner_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/device/device_provider.dart';
import '../../../core/device/device_type.dart';

/// Header component for week navigation in the meal planner.
///
/// Displays the current week range with navigation controls:
/// - Previous week button (left chevron)
/// - Current week label (e.g., "12 Aug - 18 Aug 2024")
/// - "Heute" button to return to current week
/// - Next week button (right chevron)
///
/// Automatically adjusts font size based on device type for optimal
/// readability across mobile, tablet, and desktop devices.
class WeekHeader extends ConsumerWidget {
  const WeekHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weekLabel = ref.watch(
      mealPlannerProvider.select((state) => state.week.label)
    );
    final deviceType = ref.watch(deviceProvider);

    double weekFontSize;

    // Responsive font sizing based on device type
    switch (deviceType) {
      case DeviceType.mobile:
        weekFontSize = 16;
        break;
      case DeviceType.tablet:
        weekFontSize = 17;
        break;
      case DeviceType.desktop:
        weekFontSize = 18;
        break;
    }


    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 5),
      child: Row(
        children: [
          // Previous week navigation
          IconButton(
            onPressed: () {
              ref.read(mealPlannerProvider.notifier).previousWeek();
            },
            icon: const Icon(Icons.chevron_left),
          ),

          // Week label and today button
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  weekLabel,
                  style:  TextStyle(
                    fontSize: weekFontSize,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: () {
                    ref.read(mealPlannerProvider.notifier).goToCurrentWeek();
                  },
                   style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: const Text('Heute'),
                ),
              ],
            ),
          ),

          // Next week navigation
          IconButton(
            onPressed: () {
              ref.read(mealPlannerProvider.notifier).nextWeek();
            },
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
