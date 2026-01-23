import 'package:flutter/material.dart';
import '../state/meal_planner_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/device/device_provider.dart';
import '../../../core/device/device_type.dart';


class WeekHeader extends ConsumerWidget {
  const WeekHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weekLabel = ref.watch(
      mealPlannerProvider.select((state) => state.week.label)
    );
    final deviceType = ref.watch(deviceProvider);

    double weekFontSize;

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
          IconButton(
            onPressed: () {
              ref.read(mealPlannerProvider.notifier).previousWeek();
            },
            icon: const Icon(Icons.chevron_left),
          ),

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
