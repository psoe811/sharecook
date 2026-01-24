import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import 'package:sharecook/shared/widgets/app_navigation/responsive_nav.dart';
import 'package:sharecook/shared/widgets/app_navigation/mobile_drawer.dart';
import 'package:sharecook/shared/widgets/footer/responsive_footer.dart';
import 'widgets/top_recipes_section.dart';
import '../../core/device/device_provider.dart';
import '../../core/device/device_type.dart';
import 'widgets/home_hero_section.dart';
import 'widgets/quick_recipes_section.dart';
import 'widgets/popular_categories_section.dart';
import 'widgets/fresh_recipes_section.dart';

/// Home screen of the ShareCook app.
///
/// This page is the main entry point for recipe discovery. It combines multiple
/// curated sections (hero, top recipes, quick recipes, categories, fresh recipes)
/// and adapts its layout for desktop vs. mobile/tablet.
///
/// ## Features
/// - Responsive navigation:
///   - Desktop: top navigation bar embedded in the page
///   - Mobile/Tablet: `AppBar` + `Drawer`
/// - Responsive spacing/padding based on [DeviceType]
/// - Scrollable page layout with a consistent footer
///
/// ## Notes
/// - The current device type is updated via [deviceProvider] using the current
///   [BuildContext].
/// - The logo URL is selected based on the active theme (dark/light).
class HomePage extends ConsumerWidget {
  /// Creates the home page.
  const HomePage({super.key});

  /// Builds the responsive scaffold for the home screen.
  ///
  /// Uses [ResponsiveNav.build] to create a navigation configuration and then
  /// chooses the appropriate scaffold structure depending on `nav.isDesktop`.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.read(deviceProvider.notifier).updateFromContext(context);

    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    final nav = ResponsiveNav.build(
      context,
      ref,
      isDarkTheme
          ? "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/LogoDark.png"
          : "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    // Desktop layout
    if (nav.isDesktop) {
      return Scaffold(
        body: Column(
          children: [
            nav.widget,
            const Expanded(
              child: _HomePageContent(),
            ),
          ],
        ),
      );
    }

    // Mobile/Tablet layout
    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      body: const _HomePageContent(),
    );
  }
}

/// Scrollable content of the [HomePage].
///
/// This widget hosts the actual home sections and applies responsive paddings
/// based on the current [DeviceType]. The footer is rendered after the padded
/// content to remain visually separated and consistent across breakpoints.
///
/// ## Sections
/// - [HomeHeroSection]
/// - [TopRecipesSection]
/// - [QuickRecipesSection]
/// - [PopularCategoriesSection]
/// - [FreshRecipesSection]
class _HomePageContent extends ConsumerWidget {
  /// Creates the scrollable home content.
  const _HomePageContent();

  /// Builds the section layout and spacing for desktop and mobile.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceType = ref.watch(deviceProvider);
    final isDesktop = deviceType == DeviceType.desktop;

    final horizontalPadding = isDesktop ? 100.0 : 20.0;
    final sectionPadding = isDesktop ? 72.0 : 35.0;

    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const HomeHeroSection(),

                SizedBox(height: sectionPadding),

                SizedBox(
                  width: double.infinity,
                  child: const TopRecipesSection(),
                ),

                SizedBox(height: sectionPadding),

                SizedBox(
                  width: double.infinity,
                  child: const QuickRecipesSection(),
                ),

                SizedBox(height: sectionPadding),

                const PopularCategoriesSection(),

                SizedBox(height: sectionPadding),

                const FreshRecipesSection(),

                const SizedBox(height: 64),
              ],
            ),
          ),
          const ResponsiveFooter(),
        ],
      ),
    );
  }
}
