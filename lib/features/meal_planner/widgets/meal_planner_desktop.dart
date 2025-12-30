import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; 
import '../../../shared/widgets/page_header.dart';
import '../widgets/week_header.dart';
import 'days_kanban_row.dart';


class MealPlannerDesktop extends ConsumerWidget {
  const MealPlannerDesktop({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        PageHeader(title: 'Wochenplaner'),
        WeekHeader(),
        SizedBox(height: 16),
        DaysKanbanRow(),
      ],
    );
  }
}

