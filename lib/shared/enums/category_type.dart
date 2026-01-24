/// Represents recipe categories in the application.
///
/// This enum defines all available recipe categories with associated metadata:
/// - Display names for user interfaces
/// - Detailed descriptions for category pages
/// - Image URLs for icons and headers
/// - Classification into logical groups (diet, meal type, etc.)
///
/// Categories are organized into logical groups for filtering and navigation:
/// - Diet types (vegan, vegetarian, meat)
/// - Meal types (breakfast, soups, salad, etc.)
/// - Main dishes (pasta, pizza, burgers, etc.)
/// - Desserts (cakes, pastries, desserts, etc.)
/// - Extras (quick recipes, dips)
///
/// Each category includes German display names and descriptions for
/// the primary target audience, along with image resources stored in Supabase.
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

  /// The display name of the category in German.
  ///
  /// Used in user interfaces for category selection, filtering, and display.
  /// These names are user-friendly and descriptive for the German-speaking audience.
  final String displayName;

  /// Creates a [Category] enum value with its display name.
  const Category(this.displayName);

  /// Returns a detailed description of the category in German.
  ///
  /// Provides rich, descriptive text suitable for category detail pages,
  /// marketing content, and user education. Each description highlights
  /// the characteristics, typical dishes, and appeal of the category.
  ///
  /// Returns a [String] containing the German description.
  /// Returns a default description if no specific description is defined.
  String get description {
    const descriptions = {
      Category.seafood: 
          'Entdecken Sie die Vielfalt der Meeresfrüchte – von zartem Fischfilet bis zu exquisiten Schalentieren. Perfekt für leichte Sommergerichte oder festliche Menüs.',
      
      Category.soups: 
          'Wärmende Komfortgerichte für kalte Tage und erfrischende Kaltschalen für den Sommer. Von cremigen Suppen bis zu klaren Brühen – hier finden Sie die perfekte Basis.',
      
      Category.pancakes: 
          'Fluffige Pfannkuchen in süßen und herzhaften Variationen. Ob klassisch amerikanisch, französische Crêpes oder kreative Füllungen – hier wird jede Mahlzeit zum Genuss.',
      
      Category.meat: 
          'Herzhafte Fleischgerichte für anspruchsvolle Gaumen. Von saftigen Steaks über langsam geschmortes Ragout bis zu würzigen BBQ-Spezialitäten.',
      
      Category.chicken: 
          'Vielseitige Geflügelrezepte für jeden Anlass. Knusprig gebraten, zart geschmort oder würzig mariniert – Hähnchen ist immer eine köstliche Wahl.',
      
      Category.quickRecipes: 
          'Zeitsparende Gerichte für hektische Tage. In 30 Minuten oder weniger zubereitet – perfekt für Berufstätige, Studenten und alle, die schnell lecker essen möchten.',
      
      Category.pasta: 
          'Italienische Klassiker und moderne Nudelkreationen. Von al dente gekochter Pasta mit frischen Saucen bis zu außergewöhnlichen Füllungen und Formen.',
      
      Category.pizza: 
          'Knusprige Teigkreationen mit kreativen Belägen. Traditionell italienisch, amerikanisch üppig oder vegan – hier findet jeder seine Lieblingspizza.',
      
      Category.cakes: 
          'Prachtvolle Torten und herzhafte Kuchen für festliche Anlässe und den Alltag. Von luftigen Biskuitböden bis zu saftigen Käsekuchen.',
      
      Category.pastries: 
          'Feines Gebäck und süße Versuchungen aus Blätterteig, Mürbeteig und Hefeteig. Perfekt für Kaffeeklatsch und besondere Momente.',
      
      Category.burgers: 
          'Saftige Patties zwischen weichen Brötchen – klassisch, gourmet oder pflanzlich. Mit kreativen Toppings und Saucen für den ultimativen Genuss.',
      
      Category.vegan: 
          'Pflanzliche Gerichte voller Geschmack und Nährstoffe. Ohne tierische Produkte, aber mit vollem Genuss – ideal für bewusste Ernährung.',
      
      Category.desserts: 
          'Süße Abschlüsse für jedes Menü. Von cremigen Puddings über fruchtige Kompotte bis zu schokoladigen Verführungen – hier finden Sie die perfekte süße Versuchung.',
      
      Category.smoothies: 
          'Vitamincocktails und sättigende Mixgetränke. Perfekt als schnelles Frühstück, erfrischender Snack oder gesunde Zwischenmahlzeit.',
      
      Category.breakfast: 
          'Energiereiche Starts in den Tag. Von herzhaften Eiergerichten über knuspriges Brot bis zu süßen Cerealien – so beginnt ein perfekter Morgen.',
      
      Category.salad: 
          'Frische Kreationen aus knackigem Gemüse, saisonalen Zutaten und aromatischen Dressings. Leichte Mahlzeiten oder sättigende Hauptgänge.',
      
      Category.sandwiches: 
          'Schnelle und vielseitige Mahlzeiten zwischen zwei Brotscheiben. Perfekt für unterwegs, als Lunch oder leichte Abendmahlzeit.',
      
      Category.waffles: 
          'Knusprige Waffeln in belgischer Tradition oder luftig-weichen Variationen. Mit süßen oder herzhaften Toppings für jede Tageszeit.',
      
      Category.ramen: 
          'Ursprüngliche japanische Nudelsuppen und moderne Interpretationen. Reichhaltige Brühen, al dente Nudeln und perfekt abgestimmte Toppings.',
      
      Category.dips: 
          'Cremige Dips und aromatische Saucen für Snacks, Gemüse oder als Beilage. Von klassischen Favoriten bis zu exotischen Kreationen.',
      
      Category.vegetarian: 
          'Ausgewogene Gerichte ohne Fleisch, aber mit viel Geschmack. Eierspeisen, Käsekreationen und pflanzliche Proteinquellen im Mittelpunkt.',
    };
    
    return descriptions[this] ?? 'Entdecken Sie unsere köstliche Auswahl an Rezepten dieser Kategorie.';
  }

  /// Returns the URL for the category icon image (circular icons).
  ///
  /// Used on homepage category grids and category selection interfaces.
  /// Images are stored in Supabase storage under the `categories` folder.
  ///
  /// Returns a [String] URL pointing to the category's icon image.
  /// Format: `https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/categories/{category_name}.png`
  String get iconImageUrl {
  return 'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/categories/$name.png';
}

  /// Returns the URL for the category header image.
  ///
  /// Used on category detail pages as large header/hero images.
  /// Images are stored in Supabase storage under the `category-headers` folder.
  ///
  /// Returns a [String] URL pointing to the category's header image.
  /// Format: `https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/category-headers/{category_name}.png`
  String get headerImageUrl {
    return 'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/category-headers/$name.png';
  }


  /// Converts the category to a JSON-serializable string.
  ///
  /// Used for API communication, database storage, and serialization.
  /// Returns the enum name as a string (e.g., "pasta", "vegan").
  ///
  /// Returns a [String] containing the enum name.
  String toJson() => name;

  /// Creates a Category from a JSON-serialized string.
  ///
  /// Parses a string (typically from JSON) back into a Category enum.
  /// Uses [fromName] internally for name matching.
  ///
  /// - [name]: The string representation of the category
  ///
  /// Returns the corresponding [Category] enum value.
  /// Throws [ArgumentError] if the name doesn't match any category.
  static Category fromJson(String name) => fromName(name);

  /// Finds a Category by name (case-insensitive) or display name.
  ///
  /// Searches through all categories for a match on either:
  /// - The enum name (e.g., "pasta")
  /// - The display name (e.g., "Pasta")
  ///
  /// - [name]: The name to search for (can be enum name or display name)
  ///
  /// Returns the corresponding [Category] enum value.
  /// Throws [ArgumentError] if no matching category is found.
  static Category fromName(String name) {
    final lowerName = name.toLowerCase();
    return Category.values.firstWhere(
      (c) =>
          c.name.toLowerCase() == lowerName ||
          c.displayName.toLowerCase() == lowerName,
      orElse: () => throw ArgumentError('Unknown category: $name'),
    );
  }

  // =========================
  // Diet type classification
  // =========================

  // =========================
  // Ernährung
  // =========================
  static const _dietTypes = {
    vegan,
    vegetarian,
    meat,
  };
  bool get isDietType => _dietTypes.contains(this);

  // =========================
  // Mahlzeit
  // =========================
  static const _mealTypes = {
    breakfast,
    soups,
    salad,
    smoothies,
    pancakes,
  };

  /// Whether this category represents a meal type.
  ///
  /// Meal types define when a dish is typically consumed:
  /// breakfast, soups, salads, smoothies, and pancakes.
  bool get isMealType => _mealTypes.contains(this);

  // =========================
  // Hauptgerichte
  // =========================
  static const _mainDishes = {
    pasta,
    pizza,
    burgers,
    ramen,
    chicken,
    seafood,
    sandwiches,
  };

  /// Whether this category represents a main dish.
  ///
  /// Main dishes are substantial meals that can serve as the
  /// primary course: pasta, pizza, burgers, ramen, chicken,
  /// seafood, and sandwiches.
  bool get isMainDish => _mainDishes.contains(this);

  // =========================
  // Süßes
  // =========================
  static const _desserts = {
    cakes,
    pastries,
    desserts,
    waffles,
  };

  /// Whether this category represents a dessert.
  ///
  /// Desserts are sweet dishes typically served at the end of a meal:
  /// cakes, pastries, desserts, and waffles.
  bool get isDessert => _desserts.contains(this);

  // =========================
  // Extras / Sonstiges
  // =========================
  static const _extras = {
    quickRecipes,
    dips,
  };

  /// Whether this category represents an extra/special category.
  ///
  /// Extras are special-purpose categories that don't fit neatly
  /// into other classifications: quick recipes and dips.
  bool get isExtra => _extras.contains(this);

  // =========================
  // Listen für UI / Filter
  // =========================
  /// Returns all categories classified as diet types.
  ///
  /// Useful for creating diet-specific filters or navigation sections.
  static List<Category> get dietCategories =>
      Category.values.where((c) => c.isDietType).toList();

  /// Returns all categories classified as meal types.
  ///
  /// Useful for creating time-of-day filters or meal planning sections.
  static List<Category> get mealTypeCategories =>
      Category.values.where((c) => c.isMealType).toList();

  /// Returns all categories classified as main dishes.
  ///
  /// Useful for creating main course filters or dinner planning sections.
  static List<Category> get mainDishCategories =>
      Category.values.where((c) => c.isMainDish).toList();

  /// Returns all categories classified as desserts.
  ///
  /// Useful for creating dessert filters or sweet treat sections.
  static List<Category> get dessertCategories =>
      Category.values.where((c) => c.isDessert).toList();

  /// Returns all categories classified as extras.
  ///
  /// Useful for creating special sections or miscellaneous filters.
  static List<Category> get extraCategories =>
      Category.values.where((c) => c.isExtra).toList();

  // =========================
  // ALLE Kategorien (für CategoriesPage)
  // =========================
  /// Returns all categories in the enum.
  ///
  /// Useful for complete listings, such as on a categories overview page.
  static List<Category> get allCategories => Category.values;
}