/// Represents recipe categories in the application.
///
/// Each category has a display name for UI presentation and
/// can be categorized into different types (diet, meal type, etc.)
enum Category {
  seafood('Meeresfrüchte'),
  soups('Suppen'),
  pancakes('Pfannkuchen'),
  meat('Fleisch'),
  chicken('Hähnchen'),
  quickRecipes('Schnelle Rezepte'),
  pasta('Pasta'),
  pizza('Pizza'),
  cakes('Torte & Kuchen'),
  pastries('Feingebäck'),
  burgers('Burger'),
  vegan('Vegan'),
  desserts('Desserts'),
  smoothies('Smoothies'),
  breakfast('Frühstück'),
  salad('Salat'),
  sandwiches('Sandwiches'),
  waffles('Waffeln'),
  ramen('Ramen'),
  dips('Dipsaucen'),
  vegetarian('Vegetarisch');

  final String displayName;
  const Category(this.displayName);

  /// JSON serialization
  String toJson() => name;

  static Category fromJson(String name) => fromName(name);

  /// Search by Name or displayName
  static Category fromName(String name) {
    final lowerName = name.toLowerCase();
    return Category.values.firstWhere(
      (c) =>
          c.name.toLowerCase() == lowerName ||
          c.displayName.toLowerCase() == lowerName,
      orElse: () => throw ArgumentError('Unknown category: $name'),
    );
  }

  /// Getters by type
  static const _dietTypes = {vegan, vegetarian};
  bool get isDietType => _dietTypes.contains(this);

  static const _mealTypes = {breakfast, smoothies, salad, soups, desserts};
  bool get isMealType => _mealTypes.contains(this);

  static const _mainDishes = {
    pasta,
    pizza,
    burgers,
    ramen,
    meat,
    chicken,
    seafood
  };
  bool get isMainDish => _mainDishes.contains(this);

  static const _quickCategories = {quickRecipes, sandwiches, smoothies, salad};
  bool get isQuick => _quickCategories.contains(this);

  static const _desserts = {cakes, pastries, desserts, waffles};
  bool get isDessert => _desserts.contains(this);

  static const _breakfast = {breakfast, pancakes, smoothies};
  bool get isBreakfast => _breakfast.contains(this);

  // Filters for UI
  static List<Category> get dietCategories =>
      Category.values.where((c) => c.isDietType).toList();

  static List<Category> get mealTypeCategories =>
      Category.values.where((c) => c.isMealType).toList();

  static List<Category> get mainDishCategories =>
      Category.values.where((c) => c.isMainDish).toList();

  static List<Category> get quickCategories =>
      Category.values.where((c) => c.isQuick).toList();

  static List<Category> get allCategories => Category.values;

  static List<Category> get dessertCategories =>
      Category.values.where((c) => c.isDessert).toList();

  static List<Category> get breakfastCategories =>
      Category.values.where((c) => c.isBreakfast).toList();

  @override
  String toString() => displayName;
}
