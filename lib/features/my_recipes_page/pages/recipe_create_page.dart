import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';
import '../providers/recipe_create_provider.dart';
import '../../recipes/services/recipe_service.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/recipe.dart';

// Form widgets
import '../widgets/recipe_title_field.dart';
import '../widgets/serves_selector.dart';
import '../widgets/difficulty_selector.dart';
import '../widgets/duration_inputs.dart';
import '../widgets/ingredient_group.dart';
import '../widgets/steps_editor.dart';
import '../widgets/image_uploader.dart';
import '../widgets/author_comment_field.dart';
import '../widgets/categories_selector.dart';
import '../widgets/save_buttons_row.dart';
import '../widgets/image_constants.dart';
import '../../../shared/widgets/footer/responsive_footer.dart';

/// Page for creating or editing recipes.
///
/// Provides a comprehensive form for users to:
/// - Create new recipes with all required information
/// - Edit existing recipes (if [recipeId] is provided)
/// - Upload images, manage ingredients and steps
/// - Select categories and set cooking parameters
///
/// The form validates all inputs and provides real-time feedback.
class RecipeFormPage extends ConsumerStatefulWidget {
  final String? recipeId; 

  const RecipeFormPage({super.key, this.recipeId});

  @override
  ConsumerState<RecipeFormPage> createState() => _RecipeFormPageState();
}

class _RecipeFormPageState extends ConsumerState<RecipeFormPage> {
  late final TextEditingController _titleController;
  late final TextEditingController _commentController;
  
  // Key for Form
  final _formKey = GlobalKey<FormState>();
  final _titleFocusNode = FocusNode();
  
  // Scrolling controller
  final ScrollController _scrollController = ScrollController();
  
  // Mode flag
  bool get _isEditMode => widget.recipeId != null;
  
  // Data load flag
  bool _isLoadingData = false;
  Recipe? _existingRecipe;

  @override
  void initState() {
    super.initState();
    
    // Initialize controllers with empty values
    _titleController = TextEditingController();
    _commentController = TextEditingController();
    
    // If editing mode - load recipe data
    if (_isEditMode) {
      _loadRecipeData();
    } else {
      // Creation mode - focus on the title field
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _titleFocusNode.requestFocus();
      });
    }
  }

  /// Loads existing recipe data for editing.
  ///
  /// Fetches the recipe by ID and populates the form fields with
  /// the existing data. Shows loading indicator during the process.
  Future<void> _loadRecipeData() async {
    if (widget.recipeId == null) return;
    
    setState(() => _isLoadingData = true);
    
    try {
      final recipeService = RecipeService();
      final recipe = await recipeService.getRecipeById(widget.recipeId!);
      
      if (recipe != null && mounted) {
        _existingRecipe = recipe;

        // Fill in the form with recipe data
        _titleController.text = recipe.name;
        _commentController.text = recipe.authorComment ?? '';

        final notifier = ref.read(recipeCreateProvider.notifier);
        
        // Update the status of the provider with the recipe data
        notifier.reset(); // Reset the current state
        notifier.loadRecipeForEditing(recipe);
        }
    } catch (e) {
      debugPrint('Error loading recipe for edit: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fehler beim Laden des Rezepts')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingData = false);
        
        // Focus on the name field after loading
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _titleFocusNode.requestFocus();
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _commentController.dispose();
    _titleFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Validates and saves the recipe (create or update).
  ///
  /// Performs form validation, checks authentication, and either
  /// creates a new recipe or updates an existing one based on mode.
  /// Shows appropriate success/error messages.
  Future<void> _saveOrUpdateRecipe() async {
    _titleFocusNode.unfocus();

    final notifier = ref.read(recipeCreateProvider.notifier);
    final auth = ref.read(authProvider).value;

    // Updating title and comment from controllers
    notifier.setTitle(_titleController.text);
    notifier.setAuthorComment(_commentController.text);

    final state = ref.read(recipeCreateProvider);
    
    if (_isEditMode && state.originalRecipe != null && !notifier.hasChanges) {
      Navigator.pop(context);
      return;
    }
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Bitte überprüfen Sie die markierten Felder"),
        ),
      );
      return;
    }

    // Ingredient validation
    if (state.ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bitte fügen Sie Zutaten hinzu")),
      );
      return;
    }

    // Authorization check
    if (auth?.userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sie müssen eingeloggt sein")),
      );
      return;
    }

    if (!context.mounted) return;

    final recipeService = RecipeService();
    bool ok;
    
    if (_isEditMode && _existingRecipe != null) {
      // editing mode
      ok = await notifier.updateRecipe(
        _existingRecipe!,
        auth!.userId!,
        recipeService,
      );
    } else {
      ok = await notifier.saveRecipe(auth!.userId!, recipeService);
    }

    if (!context.mounted) return;
    
    if (ok == true) {
      notifier.reset();

      if (!mounted) return;
      Navigator.pop(context, true);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode 
              ? "Rezept erfolgreich aktualisiert"
              : "Rezept erfolgreich erstellt"
          ),
        ),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
              ? "Fehler: Rezept wurde nicht aktualisiert"
              : "Fehler: Rezept wurde nicht gespeichert"
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingData) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppPalette.primary),
        ),
      );
    }
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    
    // Build responsive navigation based on screen size   
    final nav = ResponsiveNav.build(
      context,
      ref,
      isDarkTheme
      ? "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/LogoDark.png"
      : "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    final state = ref.watch(recipeCreateProvider);
    final notifier = ref.read(recipeCreateProvider.notifier);

    // Listening to isLoading changes
    ref.listen<bool>(
      recipeCreateProvider.select((state) => state.isLoading),
      (previous, current) {
        if (current == true && context.mounted) {
          // Showing the dialogue
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => _LoadingDialog(
              message: _isEditMode 
                ? "Rezept wird aktualisiert..."
                : "Rezept wird gespeichert...",
            ),
          );
        } else if (previous == true && current == false && context.mounted) {
          // Closing the dialogue
          Navigator.of(context, rootNavigator: true).pop();
        }
      },
    );

    final isDesktop = nav.isDesktop;

    // Create content without external paddings
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Text(
          _isEditMode ? "Rezept bearbeiten" : "Rezept erstellen",
          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Divider(color: AppPalette.grey300),
        const SizedBox(height: 24),

        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              RecipeTitleField(
                controller: _titleController,
                focusNode: _titleFocusNode,
                onNext: () {},
              ),

              const SizedBox(height: 40),

              // Serves
              ServesSelector(
                initialValue: state.serves,
                onChanged: notifier.setServes,
              ),

              const SizedBox(height: 60),

              // Difficulty
              DifficultySelector(
                initial: state.difficulty,
                onChanged: notifier.setDifficulty,
              ),

              const SizedBox(height: 50),

              // Duration 
              DurationFormField(
                initialValue: Duration(
                  hours: state.hours,
                  minutes: state.minutes,
                ),
                validator: (duration) {
                  if (duration == null || 
                      (duration.inHours == 0 && duration.inMinutes == 0)) {
                    return "Bitte geben Sie die Dauer ein";
                  }
                  return null;
                },
                onChanged: (h, m) {
                  notifier.setHours(h);
                  notifier.setMinutes(m);
                },
              ),

              const SizedBox(height: 30),

              // Ingredients
              IngredientFormField(
                initialValue: state.ingredients,
                validator: (ingredients) {
                  if (ingredients == null || ingredients.isEmpty) {
                    return "Bitte fügen Sie mindestens eine Zutat hinzu";
                  }
                  return null;
                },
                onChanged: notifier.setIngredients,
              ),
              const SizedBox(height: 30),

              // Steps
              StepsFormField(
                initialValue: state.steps,
                validator: (steps) {
                  if (steps == null || steps.isEmpty) {
                    return "Bitte fügen Sie mindestens einen Zubereitungsschritt hinzu";
                  }
                  
                  for (var i = 0; i < steps.length; i++) {
                    if (steps[i].trim().isEmpty) {
                      return "Schritt ${i + 1} darf nicht leer sein";
                    }
                  }
                  
                  return null;
                },
                onChanged: notifier.setSteps,
              ),
              const SizedBox(height: 30),

              // Category
              CategoryFormField(
                initialValue: state.categories,
                validator: (categories) {
                  if (categories == null || categories.isEmpty) {
                    return "Bitte wählen Sie mindestens eine Kategorie";
                  }
                  return null;
                },
                onChanged: notifier.setCategories,
              ),
              const SizedBox(height: 40),

              // Images
              ImageUploadFormField(
                initialValue: state.imageUrls,
                validator: (urls) {
                  if (urls != null && urls.length > ImageConstants.maxImageCount) {
                    return "Zu viele Bilder (max. ${ImageConstants.maxImageCount})";
                  }
                  return null;
                },
                onChanged: (picked, existing) {
                  notifier.setLocalImages(picked);
                  notifier.setImages(existing);
                },
              ),
              const SizedBox(height: 50),

              // Author comment
              AuthorCommentField(controller: _commentController),
              const SizedBox(height: 30),

              // Save buttons
              SaveButtonsRow(
                onCancel: () {
                  ref.read(recipeCreateProvider.notifier).reset();
                  Navigator.pop(context);
                },
                onSave: () { 
                  _saveOrUpdateRecipe();
                },
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ],
    );

    // Desktop layout
    if (isDesktop) {
      return Scaffold(
        body: Column(
          children: [
            nav.widget,

            Expanded(
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  scrollbars: true,
                ),
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  trackVisibility: true,
                  radius: const Radius.circular(10),
                  thickness: 8,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 100),
                          child: content,
                        ),
                        const SizedBox(height: 60),
                        const ResponsiveFooter(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Mobile layout with drawer navigation
    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      body: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          scrollbars: true,
        ),
        child: Scrollbar(
          controller: _scrollController,
          thumbVisibility: true,
          radius: const Radius.circular(10),
          thickness: 6,
          child: SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: content,
                ), 
                const SizedBox(height: 60),
                const ResponsiveFooter(),
              ],
            ),  
          ),
        ),
      ),
    );
  }
}

/// Loading dialog shown during recipe save/update operations.
///
/// Displays a circular progress indicator with a contextual message.
/// Prevents user interaction while the operation is in progress.
class _LoadingDialog extends StatelessWidget {
  final String message;
  
  const _LoadingDialog({this.message = "Rezept wird gespeichert..."});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppPalette.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppPalette.black.withValues(alpha: 0.1),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              color: AppPalette.primary,
              strokeWidth: 3,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(
                fontSize: 16,
                color: AppPalette.grey700,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Bitte warten Sie",
              style: TextStyle(
                fontSize: 13,
                color: AppPalette.grey500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
