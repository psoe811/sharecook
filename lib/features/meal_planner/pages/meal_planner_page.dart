import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';
import '../../../providers/auth_provider.dart';
import '../widgets/meal_planner_desktop.dart';
import '../widgets/meal_planner_mobile.dart';
import '../../auth/widgets/auth_required.dart';
import '../../auth/widgets/auth_page_wrapper.dart';

class MealPlannerPage extends ConsumerWidget {
  const MealPlannerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navResult = ResponsiveNav.build(
      context,
      ref,
      "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    final authAsync = ref.watch(authProvider);

    // Authorization check
    if (authAsync.isLoading) {
      return _buildScaffold(
        navResult: navResult,
        content: const Center(child: CircularProgressIndicator()),
      );
    } else if (authAsync.hasError ||
        !(authAsync.asData?.value.isAuthenticated ?? false)) {
      // not authenticated 
      return _buildScaffold(
        navResult: navResult,
        content: const AuthRequired(
          message: 'Bitte melde dich an, um deinen Wochenplaner zu sehen.',
        ),
      );
    }

    // authenticated 
    return _buildScaffold(
      navResult: navResult,
      content: navResult.isDesktop 
          ? const MealPlannerDesktop()
          : const MealPlannerMobile(),
    );
  }

  Widget _buildScaffold({
    required ResponsiveNavResult navResult,
    required Widget content,
  }) {
    // Desktop
    if (navResult.isDesktop) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            navResult.widget,
            Expanded(
              child: content is AuthRequired
                  ? AuthPageWrapper(child: content)
                  : SingleChildScrollView(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.only(
                            left: 100,
                            right: 100,
                            bottom: 100,
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1800),
                            child: content,
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      );
    }

    // Mobile
    return Scaffold(
      appBar: navResult.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      backgroundColor: Colors.white,
      body: content is AuthRequired
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: AuthPageWrapper(child: content),
            )
          : content,
    );
  }
}