import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/recipe.dart';
import '../services/recipe_service.dart';

import '../../homepage/widgets/recipe_card.dart' as home; // ⭐ schöne Card
import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';

/// Displays recipe search results for a given query.
///
/// This page is opened after a search action (e.g. from the navigation search
/// dialog) and renders a responsive grid of matching recipes.
///
/// ## Responsibilities
/// - Receives the search query via route arguments
/// - Executes the search request using [RecipeService]
/// - Displays loading, error and empty states
/// - Renders results in a responsive grid layout
///
/// ## Navigation
/// The page can be closed via the close action in the header, returning the
/// user to the previous screen (e.g. the search dialog or homepage).
class SearchResultsPage extends ConsumerStatefulWidget {
  const SearchResultsPage({super.key});

  @override
  ConsumerState<SearchResultsPage> createState() => _SearchResultsPageState();
}


/// Stateful logic for [SearchResultsPage].
///
/// A stateful widget is required to:
/// - Cache the active search query
/// - Avoid re-running the search request on every rebuild
/// - Re-trigger the search only when the incoming query changes
class _SearchResultsPageState extends ConsumerState<SearchResultsPage> {
  /// Service used to perform recipe search requests.
  final _service = RecipeService();

  /// Current active search query.
  String _query = '';

  /// Tracks whether the search future has been initialized.
  ///
  /// Prevents unnecessary re-fetching when the widget rebuilds.
  bool _futureInitialized = false;

  /// Cached future for the current search request.
  late Future<List<Recipe>> _future;


  /// Initializes or updates the search request based on route arguments.
  ///
  /// The search query is passed via `ModalRoute` arguments. The request is only
  /// re-executed if:
  /// - the page is opened for the first time, or
  /// - the incoming query differs from the previously stored query
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)?.settings.arguments;
    final incoming = (args is String) ? args.trim() : '';

    if (!_futureInitialized || incoming != _query) {
      _query = incoming;
      _future = _service.searchRecipes(_query);
      _futureInitialized = true;
    }
  }

  void _clearAndBack() {
    Navigator.of(context).pop(); // zurück zur vorherigen Seite (Navbar Search kann dann neu öffnen)
  }

  /// Builds the responsive search results layout.
  ///
  /// The page adapts between desktop and mobile layouts using [ResponsiveNav].
  /// Results are displayed in a grid whose column count depends on the
  /// available screen width.
  ///
  /// States handled:
  /// - Loading: shows a progress indicator
  /// - Error: displays an error message
  /// - Empty result: informs the user that no recipes were found
  /// - Success: renders a grid of recipe cards
  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    
    final nav = ResponsiveNav.build(
      context,
      ref,
      isDarkTheme
      ? "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/LogoDark.png"
      : "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    final width = MediaQuery.of(context).size.width;

    // Grid wie Screenshot 1: luftiger, aber nicht riesig
    final crossAxisCount = width >= 1200 ? 4 : width >= 900 ? 3 : width >= 650 ? 2 : 1;

    final pageBody = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header (wirkt "fertig")
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Suchergebnisse',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      _query.isEmpty ? '' : 'für „$_query“',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.grey[700],
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Suche schließen',
                    onPressed: _clearAndBack,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              Expanded(
                child: FutureBuilder<List<Recipe>>(
                  future: _future,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text('Fehler beim Laden: ${snapshot.error}'),
                      );
                    }

                    final recipes = snapshot.data ?? [];

                    // Result count rechts wie Screenshot 1
                    // (Ohne "342" weil deine Query aktuell nur 20 liefert.)
                    final countRow = Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Text(
                            _query.isEmpty ? '' : _query,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const Spacer(),
                          Text(
                            '(${recipes.length} Rezepte)',
                            style: TextStyle(color: Colors.grey[700]),
                          ),
                        ],
                      ),
                    );

                    if (recipes.isEmpty) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          countRow,
                          const SizedBox(height: 40),
                          Center(
                            child: Text(
                              'Keine Rezepte gefunden für „$_query“.',
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                          ),
                        ],
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        countRow,
                        Expanded(
                          child: GridView.builder(
                            itemCount: recipes.length,
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 22,
                              mainAxisSpacing: 22,
                              // Die Homepage-Card ist "schlanker" -> passt mit ~0.9-1.0 gut
                              childAspectRatio: crossAxisCount == 1 ? 1.15 : 0.95,
                            ),
                            itemBuilder: (context, index) {
                              final recipe = recipes[index];
                              return home.RecipeCard(
                                recipe: recipe,
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    '/recipe-detail',
                                    arguments: recipe.id,
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // Desktop
    if (nav.isDesktop) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            nav.widget,
            Expanded(child: pageBody),
          ],
        ),
      );
    }

    // Mobile/Tablet
    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      backgroundColor: Colors.white,
      body: pageBody,
    );
  }
}
