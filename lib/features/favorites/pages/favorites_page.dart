import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/shared/constants.dart';

import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';
import '../../../shared/widgets/recipe_card.dart';

import '../services/favorites_service.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/recipe.dart';
import '../../auth/widgets/auth_required.dart';
import '../../auth/widgets/auth_page_wrapper.dart';

class FavoritesPage extends ConsumerStatefulWidget {
  const FavoritesPage({super.key});

  @override
  ConsumerState<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends ConsumerState<FavoritesPage> {
  final FavoritesService service = FavoritesService();

  bool _wasAuthenticated = false;
  bool _didInitialLoad = false;

  // pagination
  final int pageSize = 20;
  int offset = 0;
  bool loading = false;
  bool hasMore = true;

  // data
  List<Recipe> recipes = [];

  // selection
  bool selectionMode = false;
  final Set<String> selectedIds = {};

  // sorting
  String? sort;

  @override
  void initState() {
    super.initState();
   
  }

  Future<void> _refresh() async {
    final auth = ref.read(authProvider);
    final userId = auth.asData?.value.userId;
    if (userId == null) return;

    setState(() {
      loading = true;
      offset = 0;
      hasMore = true;
      recipes.clear();
      selectedIds.clear();
      selectionMode = false;
    });

    try {
      final fetched = await service.getFavorites(
        userId: userId,
        limit: pageSize,
        offset: 0,
        sort: sort,
      );

      setState(() {
        recipes = fetched;
        offset = fetched.length;
        hasMore = fetched.length == pageSize;
      });
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> _loadMore() async {
    if (loading || !hasMore) return;

    final auth = ref.read(authProvider);
    final userId = auth.asData?.value.userId;
    if (userId == null) return;

    setState(() => loading = true);

    try {
      final fetched = await service.getFavorites(
        userId: userId,
        limit: pageSize,
        offset: offset,
        sort: sort,
      );

      setState(() {
        recipes.addAll(fetched);
        offset += fetched.length;
        hasMore = fetched.length == pageSize;
      });
    } finally {
      setState(() => loading = false);
    }
  }

  void _toggleSelection(String recipeId) {
    setState(() {
      if (selectedIds.contains(recipeId)) {
        selectedIds.remove(recipeId);
      } else {
        selectedIds.add(recipeId);
      }
    });
  }

  void _selectAll() {
    setState(() {
      selectedIds
        ..clear()
        ..addAll(recipes.map((r) => r.id));
      selectionMode = true;
    });
  }

  Future<void> _confirmRemoveSingle(Recipe recipe) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Aus Merkliste entfernen'),
      content: Text(
        'Möchtest du "${recipe.name}" aus deiner Merkliste entfernen?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Abbrechen'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Entfernen'),
        ),
      ],
    ),
  );

  if (ok != true) return;

  final userId = ref.read(authProvider).value?.userId;
  if (userId == null) return;

  try {
    await service.removeFromFavorites(userId, recipe.id);

    if (!mounted) return;
    setState(() {
      recipes.removeWhere((r) => r.id == recipe.id);
      selectedIds.remove(recipe.id);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Rezept aus Merkliste entfernt')),
    );
  } catch (e) {
    debugPrint('Single remove error: $e');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fehler beim Entfernen')),
    );
  }
}


  Future<void> _confirmRemoveSelected() async {
    // If nothing is selected, do not show the dialog
    if (selectedIds.isEmpty) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Aus Merkliste entfernen'),
        content: const Text(
          'Möchtest du die ausgewählten Rezepte aus deiner Merkliste entfernen?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Entfernen'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    // Get userId and check for null
    final userIdNullable = ref.read(authProvider).value?.userId;
    if (userIdNullable == null) return;
    final userId = userIdNullable; 

    // Filter selectedIds, exclude null and empty strings
    final idsToRemove = selectedIds.where((id) => id.isNotEmpty).cast<String>().toList();

    for (final recipeId in idsToRemove) {
      try {
        await service.removeFromFavorites(userId, recipeId);
      } catch (e) {
        debugPrint('Fehler beim Entfernen von $recipeId: $e');

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Fehler beim Entfernen eines Rezepts'),
          ),
        );
      }
    }

    // Updating UI after deletion
    setState(() {
      recipes.removeWhere((r) => selectedIds.contains(r.id));
      selectedIds.clear();
      selectionMode = false;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ausgewählte Rezepte entfernt')),
    );
  }


  @override
  Widget build(BuildContext context) {
    final nav = ResponsiveNav.build(
      context,
      ref,
      "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    final authAsync = ref.watch(authProvider);
    ref.listen(authProvider, (previous, next) {
      final isAuth = next.value?.isAuthenticated ?? false;

      if (!_wasAuthenticated && isAuth) {
        _refresh();
      }

      _wasAuthenticated = isAuth;
    });

    if (!_didInitialLoad && authAsync.value?.isAuthenticated == true) {
      _didInitialLoad = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _refresh();
      });
    }

    Widget content;

    if (authAsync.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (!authAsync.value!.isAuthenticated) {
      // not authenticated 
      content = const AuthRequired(
        message: 'Bitte melde dich an, um deine Merkliste zu sehen.',
      );
    } else {
      // authenticated 
      content = _buildFavoritesContent(nav.isDesktop);
    }

    if (nav.isDesktop) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            nav.widget,
            Expanded(child: content),
          ],
        ),
      );
    }
    // Mobile
    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      body: content is AuthRequired
        ? Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30), 
          child: AuthPageWrapper(child: content),
        )
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: content,
          ),
    );
  }

  Widget _buildFavoritesContent(bool isDesktop) {
    final padding = isDesktop 
      ? const EdgeInsets.symmetric(horizontal: 100, vertical: 30)
      : const EdgeInsets.symmetric(horizontal: 20, vertical: 10);
    return SingleChildScrollView(
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 12),
            Container(
            height: 2,
            color: Colors.grey.shade300,
          ),
            const SizedBox(height: 12),
            _buildActionsRow(),
            const SizedBox(height: 24),
            _buildGrid(isDesktop),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Image.network(
          "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/icon_favorite.png",
          width: 32,
        ),
        const SizedBox(width: 8),
        const Text(
          'Merkliste',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        DropdownButton<String>(
          value: sort,
          hint: const Text('Sortieren'),
          onChanged: (v) {
            setState(() => sort = v);
            _refresh();
          },
          items: const [
            DropdownMenuItem(value: 'name_asc', child: Text('Name ↑')),
            DropdownMenuItem(value: 'name_desc', child: Text('Name ↓')),
            DropdownMenuItem(value: 'newest', child: Text('Neueste')),
            DropdownMenuItem(value: 'difficulty', child: Text('Schwierigkeit')),
            DropdownMenuItem(value: 'time', child: Text('Kochzeit')),
          ],
        ),
      ],
    );
  }

  Widget _buildActionsRow() {
    return Row(
      children: [
        Text('${recipes.length} Rezepte'),
        const SizedBox(width: 8),

        TextButton.icon(
          onPressed: () => setState(() => selectionMode = !selectionMode),
          icon: const Icon(Icons.check_box_outlined),
          label: const Text('Auswählen'),
        ),

        TextButton(
          onPressed: _selectAll,
          child: const Text('Alle'),
        ),

        const Spacer(),

        if (selectedIds.isNotEmpty)
          TextButton.icon(
            onPressed: _confirmRemoveSelected,
            icon: const Icon(Icons.delete, color: primaryOrange),
            label: const Text('Löschen'),
          ),
      ],
    );
  }

  Widget _buildGrid(bool isDesktop) {
    if (recipes.isEmpty && !loading) {
      return const Center(child: Text('Deine Merkliste ist leer'));
    }
    final childAspectRatio = isDesktop ? 0.96 : 0.85;
    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: recipes.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isDesktop ? 4 : 2,
            crossAxisSpacing: 30,
            mainAxisSpacing: 30,
            childAspectRatio: childAspectRatio,
          ),
          itemBuilder: (_, i) {
            final r = recipes[i];
            return RecipeCard(
              recipe: r,
              onOpen: () {
                Navigator.pushNamed(
                  context,
                  '/recipe-detail',
                  arguments: r.id,
                );
              },
              onDelete: () => _confirmRemoveSingle(r),
              selectable: selectionMode,
              selected: selectedIds.contains(r.id),
              onSelectToggle: () => _toggleSelection(r.id),
            );
          },
        ),

        const SizedBox(height: 16),

        if (loading) const CircularProgressIndicator(),

        if (!loading && hasMore)
          TextButton(
            onPressed: _loadMore,
            child: const Text('mehr laden'),
          ),
      ],
    );
  }

  
}
