import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../models/ingredient.dart';
import '../../../models/nutrition.dart';
import '../../../shared/enums/unit.dart';

/// A service for calculating nutritional information for recipes.
///
/// This service provides functionality to estimate the total nutritional
/// content of a recipe by:
/// 1. Fetching nutritional data for individual ingredients from OpenFoodFacts
/// 2. Converting ingredient amounts to grams using standardized conversion factors
/// 3. Summing the nutritional values across all ingredients
///
/// The service handles unit conversions, ingredient name normalization,
/// and network requests with proper error handling. It's designed to provide
/// reasonable nutritional estimates for recipe planning and dietary tracking.
///
/// Example usage:
/// ```dart
/// final nutritionService = NutritionService();
/// final totalNutrition = await nutritionService.calculateTotalNutrition(ingredients);
/// ```
class NutritionService {
  
  /// Helper method to safely parse numeric values from API responses.
  ///
  /// Handles various input types (null, numbers, strings) and returns
  /// a double value. Returns 0.0 for unparseable or null values.
  ///
  /// - [value]: The value to parse (can be null, num, or String)
  ///
  /// Returns a [double] representing the parsed value, or 0.0 if unparseable.
  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  /// Normalizes ingredient names for API queries.
  ///
  /// Converts names to lowercase, removes non-alphabetic characters
  /// (except German umlauts and spaces), and trims whitespace.
  /// This improves match rates with the OpenFoodFacts database.
  ///
  /// - [name]: The raw ingredient name (e.g., "Tomatoes, fresh!")
  ///
  /// Returns a [String] with the normalized name (e.g., "tomatoes fresh")
  String _normalizeName(String name) {
    return name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-zA-ZäöüÄÖÜß ]'), '')
        .trim();
  }

  /// Fetches nutritional information for a product from OpenFoodFacts API.
  ///
  /// Queries the OpenFoodFacts database for the given product name
  /// and returns nutritional data per 100g if found.
  ///
  /// The OpenFoodFacts API provides crowd-sourced nutritional data
  /// for food products worldwide. This method:
  /// 1. Normalizes the product name for better search results
  /// 2. Performs a simple product search
  /// 3. Extracts nutritional data from the first matching product
  /// 4. Returns null if no data is found or if an error occurs
  ///
  /// Note: Uses a 5-second timeout to prevent hanging requests.
  ///
  /// - [productName]: The name of the food product to search for
  ///
  /// Returns a [Future] that resolves to a [Nutrition] object if found,
  /// or `null` if no data is available or an error occurs.
  Future<Nutrition?> fetchFromOpenFoodFacts(String productName) async {
    try {
      final query = _normalizeName(productName);
      if (query.isEmpty) return null;

      final url =
          'https://world.openfoodfacts.org/cgi/search.pl'
          '?search_terms=$query'
          '&search_simple=1'
          '&action=process'
          '&json=1';

      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body);
      final products = data['products'];

      if (products == null || products.isEmpty) return null;

      final nutri = products[0]['nutriments'];
      if (nutri == null) return null;

      return Nutrition(
        energy: _parseDouble(nutri['energy-kcal_100g']),
        fat: _parseDouble(nutri['fat_100g']),
        saturatedFat: _parseDouble(nutri['saturated-fat_100g']),
        carbohydrates: _parseDouble(nutri['carbohydrates_100g']),
        sugar: _parseDouble(nutri['sugars_100g']),
        protein: _parseDouble(nutri['proteins_100g']),
        salt: _parseDouble(nutri['salt_100g']),
      );
    } catch (_) {
      return null;
    }
  }

  /// Converts ingredient amounts to grams based on unit type.
  ///
  /// Provides standardized conversion factors for common cooking units
  /// to enable nutritional calculation per 100g basis.
  ///
  /// Conversion factors are based on typical densities and average weights:
  /// - Gram/kg: Direct conversion (1kg = 1000g)
  /// - Milliliter/liter: Assumes density of water (1ml ≈ 1g)
  /// - Teaspoon: Approx. 5g (varies by substance, this is a general estimate)
  /// - Tablespoon: Approx. 15g (varies by substance, general estimate)
  /// - Piece: Approx. 120g (average for medium fruits/vegetables)
  ///
  /// These are approximate values suitable for recipe nutrition estimation.
  /// For precise nutritional calculations, exact weights should be used.
  ///
  /// - [ing]: The ingredient with amount and unit to convert
  ///
  /// Returns a [double] representing the approximate weight in grams.
  double _convertToGrams(Ingredient ing) {
    switch (ing.unit) {
      case Unit.gram:
        return ing.amount;
      case Unit.kilogram:
        return ing.amount * 1000;
      case Unit.milliliter:
        return ing.amount;
      case Unit.liter:
        return ing.amount * 1000;
      case Unit.teaspoon:
        return ing.amount * 5;
      case Unit.tablespoon:
        return ing.amount * 15;
      case Unit.piece:
        return ing.amount * 120;
      default:
        return ing.amount;
    }
  }

  /// Calculates total nutritional information for a list of ingredients.
  ///
  /// This is the main public method that estimates the total nutritional
  /// content of a recipe by:
  /// 1. Fetching nutritional data for each ingredient from OpenFoodFacts
  /// 2. Converting each ingredient amount to grams
  /// 3. Scaling nutritional values based on the actual amount used
  /// 4. Summing values across all ingredients
  ///
  /// The method handles missing data gracefully - if no nutritional data
  /// is found for an ingredient, it uses zero values for that ingredient.
  ///
  /// Limitations:
  /// - Accuracy depends on OpenFoodFacts database completeness
  /// - Unit conversions are approximate (see [_convertToGrams])
  /// - Cooking processes (heat, mixing) may alter nutritional values
  /// - Brand-specific variations are not accounted for
  ///
  /// - [ingredients]: List of ingredients in the recipe
  ///
  /// Returns a [Future] that resolves to a [Nutrition] object containing
  /// the estimated total nutritional values for the entire recipe.
  ///
  /// Example:
  /// ```dart
  /// final total = await nutritionService.calculateTotalNutrition([
  ///   Ingredient(name: "Flour", amount: 250, unit: Unit.gram),
  ///   Ingredient(name: "Sugar", amount: 100, unit: Unit.gram),
  /// ]);
  /// ``` 
  Future<Nutrition> calculateTotalNutrition(
      List<Ingredient> ingredients) async {
    double energy = 0;
    double fat = 0;
    double satFat = 0;
    double carbs = 0;
    double sugar = 0;
    double protein = 0;
    double salt = 0;

    for (final ing in ingredients) {
      // Fetch nutritional data per 100g
      final nutri =
          await fetchFromOpenFoodFacts(ing.name) ?? Nutrition.zero();

      // Convert ingredient amount to grams
      final grams = _convertToGrams(ing);

      // Calculate scaling factor (nutrition per 100g × actual grams / 100)
      final factor = grams / 100.0;

      // Add scaled nutritional values
      energy += nutri.energy * factor;
      fat += nutri.fat * factor;
      satFat += nutri.saturatedFat * factor;
      carbs += nutri.carbohydrates * factor;
      sugar += nutri.sugar * factor;
      protein += nutri.protein * factor;
      salt += nutri.salt * factor;
    }

    return Nutrition(
      energy: energy,
      fat: fat,
      saturatedFat: satFat,
      carbohydrates: carbs,
      sugar: sugar,
      protein: protein,
      salt: salt,
    );
  }
}
