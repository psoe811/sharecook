import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/shared/constants.dart';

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




class AppRoot extends ConsumerWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ref.read(deviceProvider.notifier)
            .updateFromWidth(constraints.maxWidth);
        });

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: "ShareCook",
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
            seedColor: primaryOrange,
            brightness: Brightness.light,
          ).copyWith(
            surface: Colors.white, 
            surfaceContainerHighest: Colors.white, 
          ),
            scaffoldBackgroundColor: Colors.white,
            checkboxTheme: CheckboxThemeData(
            fillColor: WidgetStateProperty.all(Colors.white), 
            checkColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return primaryOrange; 
              }
              return Colors.transparent;
            }),
            side: const BorderSide(width: 0),
          ),
          ),
          
          initialRoute: '/',
          routes: {
            '/': (_) => const AuthGate(),       
            '/login': (_) => const LoginPage(title: 'Login Page'),
            '/register': (_) => const RegisterPage(title: 'Register Page'),

            '/home': (_) => const HomePage(),

            '/recipes': (_) => const RecipePage(),
            '/categories': (_) => const CategoriesPage(),
            '/favorites': (_) => const FavoritesPage(),
            '/meal-planner': (_) => const MealPlannerPage(),
            '/shopping-list': (_) => const ShoppingListPage(),
            '/my-recipes': (_) => const MyRecipesPage(),
            '/profile': (_) => const UserProfile(),
            '/profile/edit': (_) => const EditUser(),
            '/recipes/search' : (_) => const SearchResultsPage(),
            
            
            '/recipe-form': (context) {
              final args = ModalRoute.of(context)?.settings.arguments;
              return RecipeFormPage(recipeId: args as String?);
            },
      
          },
          onGenerateRoute: (settings) {
            if (settings.name == '/category-recipes') {
              final category = settings.arguments as my.Category;

              return MaterialPageRoute(
                builder: (_) => CategoryRecipesPage(category: category),
              );
            }
            if (settings.name == '/recipe-detail') {
              final recipeId = settings.arguments as String;

              return MaterialPageRoute(
                builder: (_) => RecipeDetailPage(recipeId: recipeId),
              );
            }
            return null;
          }
        );
      },
    );
  }
}

