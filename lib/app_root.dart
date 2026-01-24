import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';

import 'core/device/device_provider.dart';
import 'features/recipes/pages/recipe_detail_page.dart';
import 'pages/login.dart';
import 'pages/register.dart';
import 'features/homepage/home_page.dart';
import 'features/favorites/pages/favorites_page.dart';
import 'features/meal_planner/pages/meal_planner_page.dart';
import 'features/profile/pages/profile_page.dart';
import 'features/shopping_list/pages/shopping_list_page.dart';
import 'features/categories/pages/categories_page.dart';
import 'features/my_recipes_page/pages/my_recipes_page.dart';
import 'features/my_recipes_page/pages/recipe_create_page.dart';
import 'pages/auth_gate.dart';
import 'package:sharecook/features/profile/pages/edit_profile.dart';
import 'features/categories/pages/category_recipes_page.dart';
import 'shared/enums/category_type.dart' as my;
import 'features/recipes/pages/search_results_page.dart';
import 'features/recipes/pages/recipe_page.dart';
import 'core/theme/app_color_scheme.dart';
import 'package:flutter/gestures.dart';
import 'core/theme/fade_page_transition.dart';
import 'core/theme/theme_provider.dart';

class AppRoot extends ConsumerWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ref
              .read(deviceProvider.notifier)
              .updateFromWidth(constraints.maxWidth);
        });

        return MaterialApp(
          themeMode: themeMode,
          debugShowCheckedModeBanner: false,
          title: "ShareCook",

          // WICHTIG: Damit Swipe/Drag auch mit Maus/Trackpad (Web/Desktop) geht
          scrollBehavior: const MaterialScrollBehavior().copyWith(
            dragDevices: {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
            },
          ),

          theme: ThemeData(
            useMaterial3: true,
            colorScheme: AppColorScheme.lightColorScheme,
            scaffoldBackgroundColor: AppPalette.white,
            checkboxTheme: CheckboxThemeData(
            fillColor: WidgetStateProperty.all(AppPalette.white), 
            checkColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppPalette.primary; 
              }
              return Colors.transparent;
            }),
            side: const BorderSide(width: 0),

            ),
            inputDecorationTheme: InputDecorationTheme(
              fillColor: AppPalette.grey25,
              filled: true,
              border: const OutlineInputBorder(
                borderSide: BorderSide(color: AppPalette.grey400),
              ),
              enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: AppPalette.grey400),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppPalette.primaryLight),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: AppPalette.primary,
                  width: 2.0,
                ),
              ),
            ),
            pageTransitionsTheme: const PageTransitionsTheme(
              builders: {
                TargetPlatform.android: FadePageTransitionsBuilder(),
                TargetPlatform.iOS: FadePageTransitionsBuilder(),
                TargetPlatform.macOS: FadePageTransitionsBuilder(),
                TargetPlatform.windows: FadePageTransitionsBuilder(),
              },
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: AppColorScheme.darkColorScheme,
            inputDecorationTheme: InputDecorationTheme(
              fillColor: AppPalette.grey800,
              filled: true,
              border: const OutlineInputBorder(
                borderSide: BorderSide(color: AppPalette.grey400),
              ),
              enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: AppPalette.grey400),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppPalette.primaryLight),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(
                  color: AppPalette.primaryLight,
                  width: 2.0,
                ),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppPalette.grey700, 
                foregroundColor: AppPalette.white,
              ),
            ),
            pageTransitionsTheme: const PageTransitionsTheme(
              builders: {
                TargetPlatform.android: FadePageTransitionsBuilder(),
                TargetPlatform.iOS: FadePageTransitionsBuilder(),
                TargetPlatform.macOS: FadePageTransitionsBuilder(),
                TargetPlatform.windows: FadePageTransitionsBuilder(),
              },
            ),
          ),
          initialRoute: '/',
          routes: {
            '/': (_) => const AuthGate(),
            '/login': (_) => const LoginPage(),
            '/register': (_) => const RegisterPage(),
            '/home': (_) => const HomePage(),
            '/recipes': (_) => const RecipePage(),
            '/categories': (_) => const CategoriesPage(),
            '/favorites': (_) => const FavoritesPage(),
            '/meal-planner': (_) => const MealPlannerPage(),
            '/shopping-list': (_) => const ShoppingListPage(),
            '/my-recipes': (_) => const MyRecipesPage(),
            '/profile': (_) => const UserProfile(),
            '/profile/edit': (_) => const EditUser(),
            '/recipes/search': (_) => const SearchResultsPage(),
            '/recipe-form': (context) {
              final args = ModalRoute.of(context)?.settings.arguments;
              
              return RecipeFormPage(recipeId: args as String?);
            },
          },
          onGenerateRoute: (settings) {
            if (settings.name == '/category-recipes') {
              final category = settings.arguments as my.Category?;

              if (category == null) return null;

              return MaterialPageRoute(
                builder: (_) => CategoryRecipesPage(category: category),
              );
            }

            if (settings.name == '/recipe-detail') {
              final recipeId = settings.arguments as String?;

              if (recipeId == null) return null;
              
              return MaterialPageRoute(
                builder: (_) => RecipeDetailPage(recipeId: recipeId),
              );
            }

            return null;
          },
        );
      },
    );
  }
}
