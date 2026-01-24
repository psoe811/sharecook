/// Represents the difficulty levels for recipes in the application.
///
/// This enum defines three standardized difficulty levels that categorize
/// recipes based on their preparation complexity, required cooking skills,
/// and time investment. Each level provides a user-friendly display name
/// in German for the primary target audience.
///
/// The difficulty levels are:
/// - [easy]: Suitable for beginners, with simple techniques and few ingredients
/// - [medium]: Requires some cooking experience and moderate preparation time
/// - [hard]: For experienced cooks, with complex techniques or lengthy preparation
///
/// Difficulty levels help users:
/// - Choose recipes matching their skill level
/// - Estimate preparation time and effort
/// - Filter recipes by complexity
/// - Set appropriate expectations for recipe outcomes
///
/// Example usage:
/// ```dart
/// // Get display name
/// print(ChallengeLevel.easy.displayName); // "Einfach"
///
/// // Use in recipe model
/// final recipe = Recipe(
///   name: 'Spaghetti Carbonara',
///   challenge: ChallengeLevel.medium,
///   // ... other properties
/// );
///
/// // Filter recipes by difficulty
/// final easyRecipes = recipes.where((r) => r.challenge == ChallengeLevel.easy);
/// ```
/// 
enum ChallengeLevel {
  /// Easy difficulty level.
  ///
  /// Characteristics:
  /// - Minimal cooking skills required
  /// - Few ingredients (typically 5-7)
  /// - Simple preparation steps
  /// - Short preparation time (usually under 30 minutes)
  /// - Basic kitchen equipment needed
  ///
  /// Ideal for: Beginners, quick meals, family cooking with children
  easy('Einfach'),

  /// Hard difficulty level.
  ///
  /// Characteristics:
  /// - Advanced cooking skills required
  /// - Many ingredients (13+)
  /// - Complex techniques (e.g., baking, fermenting, multi-stage preparation)
  /// - Long preparation time (60+ minutes, may include resting/proofing time)
  /// - Specialized equipment may be needed
  ///
  /// Ideal for: Experienced cooks, special occasions, culinary challenges
  medium('Mittel'),


  /// The display name of the challenge level in German.
  ///
  /// Used throughout the user interface for:
  /// - Recipe cards and detail pages
  /// - Filter and sort interfaces
  /// - User preferences and skill level selection
  /// - Recipe search and discovery
  hard('Anspruchsvoll');

  /// The German names are: "Einfach", "Mittel", "Anspruchsvoll"
  final String displayName;

  /// Creates a [ChallengeLevel] enum value with its display name.
  const ChallengeLevel(this.displayName);
}

