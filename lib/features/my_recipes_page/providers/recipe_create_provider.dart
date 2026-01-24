import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import '../../../models/ingredient.dart';
import '../../../models/recipe.dart';
import '../../../shared/enums/challenge_level.dart';
import '../../../shared/enums/category_type.dart' as my;
import '../../recipes/services/recipe_service.dart';
import 'package:image_picker/image_picker.dart';

/// State class for recipe creation and editing.
///
/// Contains all form data and UI state for the recipe creation/editing process.
/// Tracks both local and remote images, validation errors, and loading states.
class RecipeCreateState {
  final bool isLoading;
  final String title;
  final int serves;
  final ChallengeLevel difficulty;

  final int hours;
  final int minutes;

  final List<Ingredient> ingredients;
  final List<String> steps;
  // Already loaded URLs (via Supabase Storage)
  final List<String> imageUrls;
  // Local selected XFile that is NOT yet uploaded to the Internet
  final List<XFile> localImages;

  final String? authorComment;
  final List<my.Category> categories;
  final bool isSaving;
  final String? titleError;
  final String? ingredientsError;
  final String? stepsError;
  final String? categoriesError;
  final Recipe? originalRecipe;

  RecipeCreateState({
    this.originalRecipe,
    this.isLoading = false,
    this.title = "",
    this.serves = 4,
    this.difficulty = ChallengeLevel.medium,
    this.hours = 0,
    this.minutes = 0,
    this.ingredients = const [],
    this.steps = const [],
    this.imageUrls = const [],
    this.localImages = const [],
    this.authorComment,
    this.categories = const [],
    this.isSaving = false,
    this.titleError,
    this.ingredientsError,
    this.stepsError,
    this.categoriesError,
  });

  /// Creates a copy of this state with the specified fields replaced.
  RecipeCreateState copyWith({
    Recipe? originalRecipe,
    bool? isLoading,
    String? title,
    int? serves,
    ChallengeLevel? difficulty,
    int? hours,
    int? minutes,
    List<Ingredient>? ingredients,
    List<String>? steps,
    List<String>? imageUrls,
    List<XFile>? localImages,
    String? authorComment,
    List<my.Category>? categories,
    bool? isSaving,
    String? titleError,
    String? ingredientsError,
    String? stepsError,
    String? categoriesError,
  }) {
    return RecipeCreateState(
      originalRecipe: originalRecipe ?? this.originalRecipe,
      isLoading: isLoading ?? this.isLoading,
      title: title ?? this.title,
      serves: serves ?? this.serves,
      difficulty: difficulty ?? this.difficulty,
      hours: hours ?? this.hours,
      minutes: minutes ?? this.minutes,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      imageUrls: imageUrls ?? this.imageUrls,
      localImages: localImages ?? this.localImages,
      authorComment: authorComment ?? this.authorComment,
      categories: categories ?? this.categories,
      isSaving: isSaving ?? this.isSaving,
      titleError: titleError ?? this.titleError,
      ingredientsError: ingredientsError ?? this.ingredientsError,
      stepsError: stepsError ?? this.stepsError,
      categoriesError: categoriesError ?? this.categoriesError,
    );
  }
}

/// Notifier class for managing recipe creation and editing state.
///
/// Handles all business logic for recipe forms including:
/// - Form state management
/// - Image upload handling
/// - Validation
/// - Save/update operations
/// - Integration with RecipeService
class RecipeCreateNotifier extends Notifier<RecipeCreateState> {
  @override
  RecipeCreateState build() => RecipeCreateState();

  // ===== STATE MANAGEMENT =====
  void setLoading(bool loading) {
    state = state.copyWith(isLoading: loading);
  }

  void setTitle(String value) => state = state.copyWith(title: value);

  void increaseServes() => state = state.copyWith(serves: state.serves + 1);
  
  void decreaseServes() {
    if (state.serves > 1) {
      state = state.copyWith(serves: state.serves - 1);
    }
  }

  void setDifficulty(ChallengeLevel level) =>
      state = state.copyWith(difficulty: level);

  void setHours(int h) => state = state.copyWith(hours: h);
  
  void setMinutes(int m) => state = state.copyWith(minutes: m);

  void addIngredient(Ingredient ingredient) =>
      state = state.copyWith(ingredients: [...state.ingredients, ingredient]);

  void updateIngredient(int index, Ingredient ingredient) {
    final list = [...state.ingredients];
    list[index] = ingredient;
    state = state.copyWith(ingredients: list);
  }

  void removeIngredient(int index) {
    final list = [...state.ingredients]..removeAt(index);
    state = state.copyWith(ingredients: list);
  }

  void reorderIngredient(int oldIndex, int newIndex) {
    final items = [...state.ingredients];
    final item = items.removeAt(oldIndex);
    items.insert(newIndex, item);
    state = state.copyWith(ingredients: items);
  }

  void addStep(String step) =>
      state = state.copyWith(steps: [...state.steps, step]);

  void updateStep(int index, String newStep) {
    final list = [...state.steps];
    list[index] = newStep;
    state = state.copyWith(steps: list);
  }

  void removeStep(int index) {
    final list = [...state.steps]..removeAt(index);
    state = state.copyWith(steps: list);
  }

  void reorderSteps(int oldIndex, int newIndex) {
    final items = [...state.steps];
    final item = items.removeAt(oldIndex);
    items.insert(newIndex, item);
    state = state.copyWith(steps: items);
  }

  void setAuthorComment(String value) =>
      state = state.copyWith(authorComment: value);

  void setCategories(List<my.Category> list) =>
      state = state.copyWith(categories: list);

  void addImage(String url) =>
      state = state.copyWith(imageUrls: [...state.imageUrls, url]);

  void removeImage(int index) {
    final list = [...state.imageUrls]..removeAt(index);
    state = state.copyWith(imageUrls: list);
  }

  void setServes(int value) => state = state.copyWith(serves: value);

  void setIngredients(List<Ingredient> list) =>
      state = state.copyWith(ingredients: list);

  void setSteps(List<String> list) => state = state.copyWith(steps: list);

  void setImages(List<String> urls) => state = state.copyWith(imageUrls: urls);

  void reset() {
    state = RecipeCreateState();
  }

  void setLocalImages(List<XFile> files) =>
      state = state.copyWith(localImages: files);

  // ===== EDIT MODE SUPPORT =====

  /// Returns true if ingredients have changed from original recipe.
  bool get ingredientsChanged {
    final original = state.originalRecipe;
    if (original == null) return true;

    return !listEquals(original.ingredients, state.ingredients);
  }

  // Loads an existing recipe into a state for editing
  void loadRecipeForEditing(Recipe recipe) {
    state = state.copyWith(
      originalRecipe: recipe,
      isLoading: false,
      title: recipe.name,
      serves: recipe.serves,
      difficulty: recipe.challenge,
      hours: recipe.cookHours,
      minutes: recipe.cookMinutes,
      ingredients: List.from(recipe.ingredients),
      steps: List.from(recipe.steps),
      imageUrls: List.from(recipe.imageUrls),
      localImages: [],
      authorComment: recipe.authorComment,
      categories: List.from(recipe.categories),
      titleError: null,
      ingredientsError: null,
      stepsError: null,
      categoriesError: null,
    );
  }

  /// Returns true if any form fields have changed from original recipe.
  bool get hasChanges {
    final original = state.originalRecipe;
    if (original == null) return true; // create mode

    return original.name != state.title ||
        original.serves != state.serves ||
        original.challenge != state.difficulty ||
        original.cookHours != state.hours ||
        original.cookMinutes != state.minutes ||
        !listEquals(original.ingredients, state.ingredients) ||
        !listEquals(original.steps, state.steps) ||
        !listEquals(original.imageUrls, state.imageUrls) ||
        !listEquals(original.categories, state.categories) ||
        (original.authorComment ?? '') != (state.authorComment ?? '') ||
        state.localImages.isNotEmpty;
  }

  // ===== SAVE OPERATIONS =====

  /// Creates a new recipe with the current form data.
  ///
  /// [authorId] ID of the authenticated user creating the recipe
  /// [api] RecipeService instance for API operations
  /// Returns: true if successful, false otherwise 
  Future<bool> saveRecipe(String authorId, RecipeService api) async {
    state = state.copyWith(isLoading: true, isSaving: true);

    try {
      // Upload local images
      List<String> uploadedUrls = [];
      
      for (final file in state.localImages) {
        final url = await api.uploadImage(file);
        uploadedUrls.add(url);
      }

      //  Collecting all images
      final List<String> finalImageUrls = [
        ...state.imageUrls,
        ...uploadedUrls,
      ];

      //  Create and save a recipe
      await api.createRecipe(
        title: state.title,
        authorId: authorId,
        serves: state.serves,
        hours: state.hours,
        minutes: state.minutes,
        difficulty: state.difficulty,
        ingredients: state.ingredients,
        steps: state.steps,
        imageUrls: finalImageUrls,
        comment: state.authorComment,
        categories: state.categories,
      );

      return true;
    } catch (e) {
      debugPrint("Error while saving recipe: $e");
      return false;
    } finally {
      state = state.copyWith(isLoading: false, isSaving: false);
    }
  }

  /// Updates an existing recipe with the current form data.
  ///
  /// [existingRecipe] The original recipe to update
  /// [authorId] ID of the authenticated user
  /// [api] RecipeService instance for API operations
  /// Returns: true if successful, false otherwise
  Future<bool> updateRecipe(
    Recipe existingRecipe,
    String authorId,
    RecipeService api,
  ) async {
    if (!hasChanges) {
      debugPrint('No changes detected, skipping update');
      return true;
    }
    state = state.copyWith(isLoading: true, isSaving: true);

    try {
      //  Loading new local images
      List<String> uploadedUrls = [];
      
      for (final file in state.localImages) {
        final url = await api.uploadImage(file);
        uploadedUrls.add(url);
      }

      // Collecting all images: existing + uploaded
      final List<String> finalImageUrls = [
        ...state.imageUrls,
        ...uploadedUrls,
      ];

      // Create updated recipe
      final updatedRecipe = existingRecipe.copyWith(
        name: state.title,
        serves: state.serves,
        cookHours: state.hours,
        cookMinutes: state.minutes,
        challenge: state.difficulty,
        ingredients: state.ingredients,
        steps: state.steps,
        imageUrls: finalImageUrls,
        authorComment: state.authorComment,
        categories: state.categories,
        nutrition: ingredientsChanged
        ? null 
        : existingRecipe.nutrition,
      );

      // Save the updated recipe
      await api.updateRecipe(updatedRecipe);

      return true;
    } catch (e) {
      debugPrint("Error while updating recipe: $e");
      return false;
    } finally {
      state = state.copyWith(isLoading: false, isSaving: false);
    }
  }

  /// Universal save method that handles both create and update.
  ///
  /// [authorId] ID of the authenticated user
  /// [api] RecipeService instance for API operations
  /// [existingRecipe] If provided, updates the recipe; otherwise creates new
  /// Returns: true if successful, false otherwise 
  Future<bool> saveOrUpdateRecipe({
    required String authorId,
    required RecipeService api,
    Recipe? existingRecipe, //null to create, not null to edit
  }) async {
    if (existingRecipe != null) {
      return await updateRecipe(existingRecipe, authorId, api);
    } else {
      return await saveRecipe(authorId, api);
    }
  }

  // ===== VALIDATION =====

  /// Returns true if there are unsaved changes in the form.
  bool get hasUnsavedChanges {
    return state.title.isNotEmpty ||
        state.ingredients.isNotEmpty ||
        state.steps.isNotEmpty ||
        state.localImages.isNotEmpty ||
        state.authorComment?.isNotEmpty == true;
  }

  // Resets state to recipe values (undo changes)
  void resetToRecipe(Recipe recipe) {
    loadRecipeForEditing(recipe);
  }

  //Deletes local images, leaving only the URL
  void clearLocalImages() {
    state = state.copyWith(localImages: []);
  }

  /// Deletes image by index.
  ///
  /// [index] Position of image to delete
  /// [isLocalImage] true if deleting from localImages, false for imageUrls
  void removeImageAtIndex(int index, {bool isLocalImage = false}) {
    if (isLocalImage) {
      // Deleting a local file
      final list = [...state.localImages]..removeAt(index);
      state = state.copyWith(localImages: list);
    } else {
      // Delete URL
      final list = [...state.imageUrls]..removeAt(index);
      state = state.copyWith(imageUrls: list);
    }
  }

  /// Validates all form fields and returns error map.
  ///
  /// Returns: Map of field names to error messages (empty if valid)
  Map<String, String?> validateState() {
    final errors = <String, String?>{};
    
    if (state.title.isEmpty || state.title.length < 3) {
      errors['title'] = 'Titel muss mindestens 3 Zeichen haben';
    }
    
    if (state.ingredients.isEmpty) {
      errors['ingredients'] = 'Mindestens eine Zutat erforderlich';
    }
    
    if (state.steps.isEmpty) {
      errors['steps'] = 'Mindestens ein Schritt erforderlich';
    }
    
    if (state.categories.isEmpty) {
      errors['categories'] = 'Mindestens eine Kategorie auswählen';
    }
    
    // Save errors to state
    state = state.copyWith(
      titleError: errors['title'],
      ingredientsError: errors['ingredients'],
      stepsError: errors['steps'],
      categoriesError: errors['categories'],
    );
    
    return errors;
  }

  /// Clears all validation errors from state.
  void clearErrors() {
    state = state.copyWith(
      titleError: null,
      ingredientsError: null,
      stepsError: null,
      categoriesError: null,
    );
  }
}

/// Riverpod provider for recipe creation state management.
///
/// Exposes [RecipeCreateNotifier] to the widget tree, providing
/// access to recipe form state and operations.
final recipeCreateProvider =
    NotifierProvider<RecipeCreateNotifier, RecipeCreateState>(
  () => RecipeCreateNotifier(),
);

