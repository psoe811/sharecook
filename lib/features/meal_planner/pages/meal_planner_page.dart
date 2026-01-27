import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';
import '../../../providers/auth_provider.dart';
import '../widgets/meal_planner_desktop.dart';
import '../widgets/meal_planner_mobile.dart';
import '../../auth/widgets/auth_required.dart';
import '../../auth/widgets/auth_page_wrapper.dart';
import '../../../shared/widgets/footer/responsive_footer.dart';

/// Meal planner page for organizing weekly recipes.
///
/// Displays the weekly meal planner interface where authenticated users can:
/// - Plan meals for each day of the week
/// - Add/remove recipes to daily slots
/// - View planned meals in calendar format
///
/// The page automatically switches between desktop and mobile layouts
/// and requires user authentication to access the planner functionality.
class MealPlannerPage extends ConsumerWidget {
  const MealPlannerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final navResult = ResponsiveNav.build(
      context,
      ref,
      isDarkTheme
      ? "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/LogoDark.png"
      : "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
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

  /// Builds the appropriate scaffold layout for desktop or mobile.
  ///
  /// Creates the page structure with responsive navigation and proper
  /// content wrapping. For desktop, adds footer and max-width constraints.
  /// For mobile, uses standard scaffold with drawer navigation.
  ///
  /// [navResult]: Navigation configuration from ResponsiveNav
  /// [content]: Main content widget (planner or auth required message)
  /// Returns: Complete scaffold widget for the page
  Widget _buildScaffold({
    required ResponsiveNavResult navResult,
    required Widget content,
  }) {
    // Desktop layout with navigation and footer
    if (navResult.isDesktop) {
      return Scaffold(
        body: Column(
          children: [
            navResult.widget,
            Expanded(
              child: content is AuthRequired
                  ? AuthPageWrapper(child: content)
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          Padding(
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
                          const ResponsiveFooter(),
                        ]  
                      ),
                    ),
            ),
          ],
        ),
      );
    }

    // Mobile layout with drawer navigation and footer
    return Scaffold(
      appBar: navResult.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      body: content is AuthRequired
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: AuthPageWrapper(child: content),
            )
          : content,
    );
  }
}