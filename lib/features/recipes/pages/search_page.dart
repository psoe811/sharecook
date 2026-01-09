import 'package:flutter/material.dart';

import '../../../models/recipe.dart';
import '../services/recipe_service.dart';
import '../../../shared/widgets/recipe_card.dart' as shared;

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _service = RecipeService();

  late String _query;
  late Future<List<Recipe>> _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)?.settings.arguments;
    final incoming = (args is String) ? args.trim() : '';

    // nur neu laden, wenn sich query ändert
    if (!(_futureInitialized) || incoming != _query) {
      _query = incoming;
      _future = _service.searchRecipes(_query);
      _futureInitialized = true;
    }
  }

  bool _futureInitialized = false;

  void _newSearch() async {
    // optional: du kannst hier wieder den Dialog öffnen,
    // oder später ein Suchfeld auf der Page einbauen.
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    // simple responsive grid
    final crossAxisCount = width >= 1200 ? 4 : width >= 900 ? 3 : width >= 600 ? 2 : 1;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Suchergebnisse'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ergebnisse für: "$_query"',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),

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

                  if (recipes.isEmpty) {
                    return Center(
                      child: Text('Keine Rezepte gefunden für "$_query".'),
                    );
                  }

                  return GridView.builder(
                    itemCount: recipes.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.85,
                    ),
                    itemBuilder: (context, index) {
                      final recipe = recipes[index];
                      return shared.RecipeCard(
                        recipe: recipe,
                        onOpen: () {
                          Navigator.pushNamed(
                            context,
                            '/recipe-detail',
                            arguments: recipe.id,
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
