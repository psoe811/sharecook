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



class HomePage extends ConsumerWidget {
  const HomePage({super.key});
  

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

    // Desktop-Version
    if (nav.isDesktop) {
      return Scaffold(
        body: Column(
          children: [
            // Navigationsleiste oben
            nav.widget,

            // Haupt-Content
            const Expanded(
              child: _HomePageContent(),
            ),
          ],
        ),
      );
    }

    // Mobile / Tablet-Version
    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      body: const _HomePageContent(),
    );
  }
}

class _HomePageContent extends ConsumerWidget {
  const _HomePageContent();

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

