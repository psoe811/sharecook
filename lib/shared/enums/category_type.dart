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

  // Get detailed description for each category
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

    /// Bild für runde Kategorie-Icons (Homepage / Categories)
  String get imageUrl {
    return 'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/category-icons/$name.png';
  }

  /// Header-Bild (du nutzt das schon in CategoryRecipesPage)
  String get headerImageUrl {
    return 'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/category-headers/$name.png';
  }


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
  bool get isDessert => _desserts.contains(this);

  // =========================
  // Extras / Sonstiges
  // =========================
  static const _extras = {
    quickRecipes,
    dips,
  };
  bool get isExtra => _extras.contains(this);

  // =========================
  // Listen für UI / Filter
  // =========================
  static List<Category> get dietCategories =>
      Category.values.where((c) => c.isDietType).toList();

  static List<Category> get mealTypeCategories =>
      Category.values.where((c) => c.isMealType).toList();

  static List<Category> get mainDishCategories =>
      Category.values.where((c) => c.isMainDish).toList();

  static List<Category> get dessertCategories =>
      Category.values.where((c) => c.isDessert).toList();

  static List<Category> get extraCategories =>
      Category.values.where((c) => c.isExtra).toList();

  // =========================
  // ALLE Kategorien (für CategoriesPage)
  // =========================
  static List<Category> get allCategories => Category.values;
}