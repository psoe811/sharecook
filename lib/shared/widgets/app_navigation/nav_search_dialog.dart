import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';

import '../../../models/recipe.dart';
import '../../../shared/enums/category_type.dart' as my;
import '../../../features/recipes/services/recipe_service.dart';


/// Global overlay entry used by [openNavSearchDialog] to ensure only one search
/// overlay is shown at a time.
OverlayEntry? _entry;

/// Debounce timer for query changes to avoid triggering a backend request on
/// every keystroke.
Timer? _debounce;

/// Opens a navigation search overlay below the top navigation bar.
///
/// The overlay provides a quick search experience with live suggestions:
/// - **Recipes** are fetched via [RecipeService.searchRecipes] (limited preview)
/// - **Categories** are matched locally against [my.Category] values
///
/// ## User interactions
/// - Typing triggers debounced suggestion loading.
/// - Submitting (Enter/Search) returns the query string.
/// - Tapping a recipe navigates directly to the recipe detail page.
/// - Tapping a category navigates to the category recipe list page.
/// - Clicking outside the panel closes the overlay.
///
/// ## Return value
/// Returns a `Future<String?>`:
/// - `String` when the user submits a query or chooses "show all results"
/// - `null` when the overlay is dismissed
///
/// The caller (navigation layer) can use the returned query to navigate to a
/// dedicated results page.
Future<String?> openNavSearchDialog(
  BuildContext context, {
  double topOffset = 90,
  double width = 650,
}) async {
  // Wenn schon offen -> nichts machen
  if (_entry != null) return null;

  final overlay = Overlay.of(context);
  final completer = Completer<String?>();

  final controller = TextEditingController();
  final focusNode = FocusNode();

  // services
  final recipeService = RecipeService();

  // UI state in overlay
  final recipes = ValueNotifier<List<Recipe>>(<Recipe>[]);
  final categories = ValueNotifier<List<my.Category>>(<my.Category>[]);
  final isLoading = ValueNotifier<bool>(false);

    /// Closes the overlay and completes the returned future.
  ///
  /// Disposes all local controllers/notifiers and removes the global overlay entry.
  /// If [result] is provided, it is returned to the caller.
  void close([String? result]) {
    _debounce?.cancel();
    _debounce = null;

    recipes.dispose();
    categories.dispose();
    isLoading.dispose();

    controller.dispose();
    focusNode.dispose();

    _entry?.remove();
    _entry = null;

    if (!completer.isCompleted) {
      completer.complete(result);
    }
  }

  /// Loads live suggestions for the given query.
  ///
  /// - Recipes are fetched from the backend (preview is limited to a small set).
  /// - Categories are matched locally based on name/displayName to avoid
  ///   unnecessary backend calls.
  ///
  /// Empty queries clear all suggestions.
  Future<void> fetchSuggestions(String q) async {
    final query = q.trim();
    if (query.isEmpty) {
      recipes.value = <Recipe>[];
      categories.value = <my.Category>[];
      return;
    }

    isLoading.value = true;
    try {
      // 1) Rezepte (limit klein für Vorschau)
      final r = await recipeService.searchRecipes(query);
      recipes.value = r.take(5).toList();

      // 2) Kategorien matchen (lokal, ohne DB)
      final lower = query.toLowerCase();
      final matchedCats = my.Category.values
        .where((c) => c.displayName.toLowerCase().contains(lower) || c.name.toLowerCase().contains(lower))
        .take(3)
        .toList();

      categories.value = matchedCats;
    } catch (_) {
      // Fehler ignorieren in Vorschau (Page macht dann richtig error state)
      recipes.value = <Recipe>[];
      categories.value = <my.Category>[];
    } finally {
      isLoading.value = false;
    }
  }

  /// Debounced handler for search input changes.
  ///
  /// Uses a short debounce window so the backend is not queried for every
  /// keystroke while still feeling responsive.
  void onTextChanged(String v) {
    // debounce, damit nicht bei jedem Keypress Supabase feuert
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      fetchSuggestions(v);
    });
  }

  // Entry (WICHTIG: nur EIN OverlayEntry, kein doppeltes insert)
  _entry = OverlayEntry(
    builder: (ctx) {
      return Stack(
        children: [
          // NICHT die ganze Seite blockieren:
          // Nur Klick außerhalb des Panels schließt. Panel selbst bleibt interaktiv.
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => close(null),
              child: const SizedBox.shrink(),
            ),
          ),

          Positioned(
            top: topOffset,
            left: 0,
            right: 0,
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: width),
                  child: GestureDetector(
                    // verhindert, dass Klicks im Panel "durch" gehen und sofort schließen
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppPalette.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppPalette.grey300),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 25,
                            spreadRadius: 2,
                            color: AppPalette.black.withValues(alpha: 0.15),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Search input row
                          TextField(
                            controller: controller,
                            focusNode: focusNode,
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: 'Suchen… (z.B. Nudeln, Torte)',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () => close(null),
                                tooltip: 'Schließen',
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                            onChanged: onTextChanged,
                            onSubmitted: (v) {
                              final q = v.trim();
                              if (q.isEmpty) return;
                              // Return query -> Nav navigiert auf Results Page
                              close(q);
                            },
                          ),

                          const SizedBox(height: 10),

                          // Live suggestion area
                          ValueListenableBuilder<bool>(
                            valueListenable: isLoading,
                            builder: (_, loading, _) {
                              return ValueListenableBuilder<List<my.Category>>(
                                valueListenable: categories,
                                builder: (_, cats, _) {
                                  return ValueListenableBuilder<List<Recipe>>(
                                    valueListenable: recipes,
                                    builder: (_, recs, _) {
                                      final q = controller.text.trim();
                                      final hasAnything =
                                          q.isNotEmpty && (cats.isNotEmpty || recs.isNotEmpty);

                                      if (q.isEmpty) {
                                        // nix anzeigen wenn leer
                                        return const SizedBox.shrink();
                                      }

                                      return Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (loading)
                                            const Padding(
                                              padding: EdgeInsets.symmetric(vertical: 8),
                                              child: LinearProgressIndicator(minHeight: 2),
                                            ),

                                          if (!hasAnything && !loading)
                                            Padding(
                                              padding: const EdgeInsets.only(top: 6),
                                              child: Text(
                                                'Keine Treffer für "$q".',
                                                style: TextStyle(color: AppPalette.grey700),
                                              ),
                                            ),

                                          if (cats.isNotEmpty) ...[
                                            const SizedBox(height: 8),
                                            _SectionTitle(title: 'Kategorien'),
                                            const SizedBox(height: 6),
                                            ...cats.map((c) => _CategoryTile(
                                                  category: c,
                                                  onTap: () {
                                                    close(null);
                                                    Navigator.pushNamed(
                                                      context,
                                                      '/category-recipes',
                                                      arguments: c,
                                                    );
                                                  },
                                                )),
                                          ],

                                          if (recs.isNotEmpty) ...[
                                            const SizedBox(height: 10),
                                            _SectionTitle(title: 'Rezepte'),
                                            const SizedBox(height: 6),
                                            ...recs.map((r) => _RecipeTile(
                                                  recipe: r,
                                                  onTap: () {
                                                    close(null);
                                                    Navigator.pushNamed(
                                                      context,
                                                      '/recipe-detail',
                                                      arguments: r.id,
                                                    );
                                                  },
                                                )),
                                          ],

                                          const SizedBox(height: 10),

                                          // "Alle anzeigen" => wir geben query zurück
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: TextButton(
                                              onPressed: q.isEmpty
                                                  ? null
                                                  : () {
                                                      close(q);
                                                    },
                                              child: Text('Alle Ergebnisse anzeigen'),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );

  overlay.insert(_entry!);

  // Fokus rein und initialer state
  WidgetsBinding.instance.addPostFrameCallback((_) {
    focusNode.requestFocus();
  });

  return completer.future;
}

/// Small section header used inside the search overlay (e.g. "Categories", "Recipes").
class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// List tile used to display a single category suggestion.
class _CategoryTile extends StatelessWidget {
  final my.Category category;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: const CircleAvatar(child: Icon(Icons.category)),
      title: Text(category.displayName),
      subtitle: const Text('Kategorie'),
      onTap: onTap,
    );
  }
}

/// List tile used to display a single recipe suggestion.
///
/// Shows a small thumbnail if available and falls back to an icon placeholder
/// when no image URL exists.
class _RecipeTile extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;

  const _RecipeTile({
    required this.recipe,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = recipe.imageUrls.isNotEmpty ? recipe.imageUrls.first : null;

    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 46,
          height: 46,
          child: imageUrl == null || imageUrl.isEmpty
              ? Container(
                  color: AppPalette.grey200,
                  child: const Icon(Icons.restaurant),
                )
              : Image.network(imageUrl, fit: BoxFit.cover),
        ),
      ),
      title: Text(
        recipe.name.trim().isEmpty ? 'Unbenanntes Rezept' : recipe.name.trim(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: const Text('Rezept'),
      onTap: onTap,
    );
  }
}

