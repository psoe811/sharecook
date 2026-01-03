import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_navigation/responsive_nav.dart';
import '../../../shared/widgets/app_navigation/mobile_drawer.dart';
import '../../../shared/enums/category_type.dart' as my;
import '../../../models/recipe.dart';
import '../../../shared/widgets/recipe_card.dart';
import '../../recipes/services/recipe_service.dart';

class CategoryRecipesPage extends ConsumerStatefulWidget {
  final my.Category category;

  const CategoryRecipesPage({
    super.key,
    required this.category,
  });

  @override
  ConsumerState<CategoryRecipesPage> createState() =>
      _CategoryRecipesPageState();
}

class _CategoryRecipesPageState extends ConsumerState<CategoryRecipesPage> {
  final service = RecipeService();

  final int pageSize = 20;
  int offset = 0;
  bool loading = false;
  bool hasMore = true;

  List<Recipe> recipes = [];
  String? sort;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  @override
  Widget build(BuildContext context) {
    final nav = ResponsiveNav.build(
      context,
      ref,
      "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
      null,
    );

    if (nav.isDesktop) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            nav.widget,
            Expanded(
              child: _buildContent(context, true),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: nav.widget as PreferredSizeWidget,
      drawer: const MobileDrawer(),
      backgroundColor: Colors.white,
      body: _buildContent(context, false),
    );
  }

  Widget _buildContent(BuildContext context, bool isDesktop) {
    if (recipes.isEmpty && loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final sortedRecipes = _sortRecipes(recipes);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderImage(isDesktop),
          SizedBox(height: isDesktop? 20 : 8),

          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 100 : 16,
              vertical: isDesktop ? 32 : 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderBlock(
                  context,
                  recipes.length,
                  isDesktop,
                ),

                _buildSortingRow(isDesktop),

                SizedBox(height: isDesktop? 24 : 10),

                if (recipes.isEmpty && !loading)
                  const Text('Keine Rezepte in dieser Kategorie'),

                if (recipes.isNotEmpty)
                  _buildGrid(context, sortedRecipes, isDesktop),

                const SizedBox(height: 24),

                if (loading)
                  const Center(child: CircularProgressIndicator()),

                if (!loading && hasMore)
                  Center(
                    child: TextButton(
                      onPressed: _loadMore,
                      child: const Text('mehr laden'),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Header image
  Widget _buildHeaderImage(bool isDesktop) {
    final double height = isDesktop ? 297 : 110;
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Image.network(
        _categoryHeaderImage(widget.category),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          color: Colors.grey.shade200,
          child: const Icon(Icons.image_not_supported, size: 50),
        ),
      ),
    );
  }

  // Header block
  Widget _buildHeaderBlock(
    BuildContext context,
    int recipeCount,
    bool isDesktop,
  ) {
    double fontSizeTitle = isDesktop ? 32 : 24;
    double iconSize = isDesktop ? 32 : 24;
    double horizontalSpacing = isDesktop ? 16 : 8;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Padding(
                    padding: const EdgeInsets.all(1),
                    child: Icon(
                      Icons.keyboard_backspace,
                      size: iconSize,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ),
                SizedBox(width: horizontalSpacing),

                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      widget.category.displayName,
                      style: TextStyle(
                        fontSize: fontSizeTitle,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '($recipeCount Rezepte)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 16),

        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: double.infinity),
          child: Text(
            widget.category.description,
            textAlign: TextAlign.justify,
            style: TextStyle(
              fontSize: 16,
              height: 1.5,
              color: Colors.grey.shade700,
            ),
          ),
        ),
      ],
    );
  }

  // Sorting row 
  Widget _buildSortingRow(bool isDesktop) {
    return Container(
      margin:  EdgeInsets.only(
        top: 16,
        left: isDesktop ? 0 : 16,  
        right: isDesktop ? 0 : 16,),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Dropdown 
          DropdownButton<String>(
            value: sort,
            hint: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 30 : 10,
                  ),
                  child: Text(
                    'Sortieren',
                    style: TextStyle(
                      fontSize: isDesktop ? 16 : 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
            onChanged: (v) {
              setState(() => sort = v);
            },

            dropdownColor: const Color.fromARGB(255, 248, 243, 243),
            borderRadius: BorderRadius.circular(12),
            elevation: 8,
            menuMaxHeight: 300,

            padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 0 : 5
                ),

            style: TextStyle(
              fontSize: isDesktop ? 16 : 14,
              color: Colors.black,
            ),

            items: const [
              DropdownMenuItem(
                value: 'newest',
                child: Text('Neueste'),
              ),
              DropdownMenuItem(
                value: 'name_asc',
                child: Text('Name ↑'),
              ),
              DropdownMenuItem(
                value: 'name_desc',
                child: Text('Name ↓'),
              ),
              DropdownMenuItem(
                value: 'difficulty',
                child: Text('Schwierigkeit'),
              ),
              DropdownMenuItem(
                value: 'time',
                child: Text('Kochzeit'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Sort logic
  List<Recipe> _sortRecipes(List<Recipe> recipes) {
    final items = [...recipes];

    switch (sort) {
      case 'name_asc':
        items.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'name_desc':
        items.sort((a, b) => b.name.compareTo(a.name));
        break;
      case 'difficulty':
        items.sort(
          (a, b) => a.challenge.index.compareTo(b.challenge.index),
        );
        break;
      case 'time':
        items.sort((a, b) {
          final ta = a.cookHours * 60 + a.cookMinutes;
          final tb = b.cookHours * 60 + b.cookMinutes;
          return ta.compareTo(tb);
        });
        break;
      case 'newest':
      default:
        items.sort(
          (a, b) => b.createdAt.compareTo(a.createdAt),
        );
    }
    return items;
  }

  Future<void> _loadMore() async {
    if (loading || !hasMore) return;

    setState(() => loading = true);

    try {
      final fetched = await service.getRecipesByCategory(
        category: widget.category,
        limit: pageSize,
        offset: offset,
      );

      setState(() {
        recipes.addAll(fetched);
        offset += fetched.length;
        hasMore = fetched.length == pageSize;
      });
    } catch (e) {
      debugPrint('Error loading more recipes: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  // Grid
  Widget _buildGrid(
    BuildContext context,
    List<Recipe> recipes,
    bool isDesktop,
  ) {
    if (recipes.isEmpty && loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: recipes.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isDesktop ? 4 : 2,
        crossAxisSpacing: isDesktop ? 30 : 16,
        mainAxisSpacing: isDesktop ? 30 : 16,
        childAspectRatio: isDesktop ? 0.96 : 0.85,
      ),
      itemBuilder: (_, i) {
        final recipe = recipes[i];
        return RecipeCard(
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
  }

  String _categoryHeaderImage(my.Category category) {
    return 'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/category-headers/${category.name}.png';
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../../../shared/widgets/app_navigation/responsive_nav.dart';
// import '../../../shared/widgets/app_navigation/mobile_drawer.dart';
// import '../../../shared/enums/category_type.dart' as my;
// import '../../../models/recipe.dart';
// import '../../../shared/widgets/recipe_card.dart';
// import '../../recipes/services/recipe_service.dart';



// class CategoryRecipesPage extends ConsumerStatefulWidget {
//   final my.Category category;

//   const CategoryRecipesPage({
//     super.key,
//     required this.category,
//   });

//   @override
//   ConsumerState<CategoryRecipesPage> createState() =>
//       _CategoryRecipesPageState();
// }

//   class _CategoryRecipesPageState extends ConsumerState<CategoryRecipesPage> {
//     final service = RecipeService();

//     final int pageSize = 20;
//     int offset = 0; 
//     bool loading = false;
//     bool hasMore = true;

//     List<Recipe> recipes = [];
//     String? sort;

//     @override
//     void initState() {
//       super.initState();
//       _loadMore();
//     }

//     @override
//     Widget build(BuildContext context) {
//       final nav = ResponsiveNav.build(
//         context,
//         ref,
//         "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/Logo.png",
//         null,
//       );

//     if (nav.isDesktop) {
//       return Scaffold(
//         backgroundColor: Colors.white,
//         body: Column(
//           children: [
//             nav.widget,
//             Expanded(
//               child: _buildContent(context, true),
//             ),
//           ],
//         ),
//       );
//     }

//     return Scaffold(
//       appBar: nav.widget as PreferredSizeWidget,
//       drawer: const MobileDrawer(),
//       backgroundColor: Colors.white,
//       body: _buildContent(context,  false),
//     );
//   }

//   Widget _buildContent(
//     BuildContext context,
//     bool isDesktop,
    
//   ) {
//     if (recipes.isEmpty && loading) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     final sortedRecipes = _sortRecipes(recipes);

//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildHeaderImage(isDesktop),
//           const SizedBox(height: 20),

//           Padding(
//             padding: EdgeInsets.symmetric(
//               horizontal: isDesktop ? 100 : 16,
//               vertical: isDesktop ? 32 : 16,
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _buildHeaderBlock(
//                   context,
//                   recipes.length,
//                   isDesktop,
//                 ),
//                 const SizedBox(height: 16),

//                 if (recipes.isEmpty && !loading)
//                   const Text('Keine Rezepte in dieser Kategorie'),

//                 if (recipes.isNotEmpty)
//                   _buildGrid(context, sortedRecipes, isDesktop),

//                 const SizedBox(height: 24),

//                 if (loading)
//                   const Center(child: CircularProgressIndicator()),

//                 if (!loading && hasMore)
//                   Center(
//                     child: TextButton(
//                       onPressed: _loadMore,
//                       child: const Text('mehr laden'),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Header image
//   Widget _buildHeaderImage(bool isDesktop) {
//     final double height = isDesktop ? 297 : 110; 
//     return SizedBox(
//       width: double.infinity,
//       height: height,
//       child: Image.network(
//         _categoryHeaderImage(widget.category),
//         fit: BoxFit.cover,
//         errorBuilder: (_, _, _) => Container(
//         color: Colors.grey.shade200,
//         child: const Icon(Icons.image_not_supported, size: 50),
//       ),
//       ),
//     );
//   }

//   // Header block
//   Widget _buildHeaderBlock(
//     BuildContext context,
//     int recipeCount,
//     bool isDesktop,
//   ) {

//     double fontSizeTitle = isDesktop ? 32 : 20;
//     double iconSize = isDesktop ? 32 : 24;
//     double horizontalSpacing = isDesktop ? 16 : 6;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           crossAxisAlignment: CrossAxisAlignment.baseline, 
//           textBaseline: TextBaseline.alphabetic,
//           children: [
//             Row(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 GestureDetector(
//                   onTap: () => Navigator.of(context).pop(),
//                   child: Padding(
//                     padding: const EdgeInsets.all(1), 
//                     child: Icon(
//                       Icons.keyboard_backspace,
//                       size: iconSize,
//                       color: Colors.grey.shade500,
//                     ),
//                   ),
//                 ),
//                 SizedBox(width: horizontalSpacing),
                
//                 Row(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.baseline,
//                   textBaseline: TextBaseline.alphabetic,
//                   children: [
//                     Text(
//                       widget.category.displayName,
//                       style:  TextStyle(
//                         fontSize: fontSizeTitle,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     Text(
//                       '($recipeCount Rezepte)',
//                       style: const TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w400,
//                         color: Colors.grey,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
            
//             // Dropdown 
//             DropdownButton<String>(
//               value: sort,
//               hint: const Text('Sortieren'),
//               onChanged: (v) {
//                 setState(() => sort = v);
//               },
//               items: const [
//                 DropdownMenuItem(
//                   value: 'newest',
//                   child: Text('Neueste'),
//                 ),
//                 DropdownMenuItem(
//                   value: 'name_asc',
//                   child: Text('Name ↑'),
//                 ),
//                 DropdownMenuItem(
//                   value: 'name_desc',
//                   child: Text('Name ↓'),
//                 ),
//                 DropdownMenuItem(
//                   value: 'difficulty',
//                   child: Text('Schwierigkeit'),
//                 ),
//                 DropdownMenuItem(
//                   value: 'time',
//                   child: Text('Kochzeit'),
//                 ),
//               ],
//             ),
//           ],
//         ),
        
//         const SizedBox(height: 16),
        
//         ConstrainedBox(
//           constraints: const BoxConstraints(maxWidth: double.infinity),
//           child: Text(
//             widget.category.description,
//             textAlign: TextAlign.justify,
//             style: TextStyle(
//               fontSize: 16,
//               height: 1.5,
//               color: Colors.grey.shade700,
//             ),
//           ),
//         ),
        
//         const SizedBox(height: 24),
//       ],
//     );
//   }

//   // Sort logic 
//   List<Recipe> _sortRecipes(List<Recipe> recipes) {
//     final items = [...recipes];

//     switch (sort) {
//       case 'name_asc':
//         items.sort((a, b) => a.name.compareTo(b.name));
//         break;
//       case 'name_desc':
//         items.sort((a, b) => b.name.compareTo(a.name));
//         break;
//       case 'difficulty':
//         items.sort(
//           (a, b) => a.challenge.index.compareTo(b.challenge.index),
//         );
//         break;
//       case 'time':
//         items.sort((a, b) {
//           final ta = a.cookHours * 60 + a.cookMinutes;
//           final tb = b.cookHours * 60 + b.cookMinutes;
//           return ta.compareTo(tb);
//         });
//         break;
//       case 'newest':
//       default:
//         items.sort(
//           (a, b) => b.createdAt.compareTo(a.createdAt),
//         );
//     }
//     return items;
//   }

//   Future<void> _loadMore() async {
//     if (loading || !hasMore) return;

//     setState(() => loading = true);

//     try {
//       final fetched = await service.getRecipesByCategory(
//         category: widget.category,
//         limit: pageSize,
//         offset: offset,
//       );

//       setState(() {
//         recipes.addAll(fetched);
//         offset += fetched.length;
//         hasMore = fetched.length == pageSize;
//       });
//     } catch (e) {
//       debugPrint('Error loading more recipes: $e');
//     } finally {
//       setState(() => loading = false);
//     }
//   }

//   // Grid
//   Widget _buildGrid(
//     BuildContext context,
//     List<Recipe> recipes,
//     bool isDesktop,
//   ) {
//     if (recipes.isEmpty && loading) {
//     return const Center(child: CircularProgressIndicator());
//   }

//     return GridView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       itemCount: recipes.length,
//       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: isDesktop ? 4 : 2,
//         crossAxisSpacing: isDesktop ? 30 : 16,
//         mainAxisSpacing: isDesktop ? 30 : 16,
//         childAspectRatio: isDesktop ? 0.96 : 0.85,
//       ),
//       itemBuilder: (_, i) {
//         final recipe = recipes[i];
//         return RecipeCard(
//           recipe: recipe,
//           onOpen: () {
//             Navigator.pushNamed(
//               context,
//               '/recipe-detail',
//               arguments: recipe.id,
//             );
//           },
//         );
//       },
//     );
//   }
//   String _categoryHeaderImage(my.Category category) {
//     return 'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/category-headers/${category.name}.png';
//   }
// }

