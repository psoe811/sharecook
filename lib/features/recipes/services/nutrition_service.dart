import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../data/models/ingredient.dart';
import '../../../data/models/nutrition.dart';
import '../../../shared/enums/unit.dart';

class NutritionService {
  // helpers 

  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  String _normalizeName(String name) {
    return name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-zA-ZäöüÄÖÜß ]'), '')
        .trim();
  }

  // OpenFoodFacts 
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

  // units 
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

  // total calculation 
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
      final nutri =
          await fetchFromOpenFoodFacts(ing.name) ?? Nutrition.zero();

      final grams = _convertToGrams(ing);
      final factor = grams / 100.0;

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
