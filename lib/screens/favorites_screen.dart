import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/favorites_service.dart';
import '../data/custom_recipes.dart';
import 'recipe_details_screen.dart';

class FavoritesScreen extends StatefulWidget {
  final VoidCallback onExplore;

  const FavoritesScreen({super.key, required this.onExplore});

  @override
  State<FavoritesScreen> createState() => FavoritesScreenState();
}

class FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesService favoritesService = FavoritesService();

  List<Recipe> favorites = [];
  bool isLoading = true;

  static const Color primaryColor = Color(0xFF526B45);
  static const Color backgroundColor = Color(0xFFFFFDF7);

  // Local images for custom recipes
  String customRecipeImage(String id) {
    const images = {
      'fr_1': 'ratatouille.jpg',
      'fr_2': 'quiche_lorraine.jpg',
      'fr_3': 'french_crepes.jpg',
      'bh_1': 'bahraini_machboos.jpg',
      'bh_2': 'muhammar.jpg',
      'bh_3': 'balaleet.jpg',
      'ly_1': 'libyan_bazin.jpg',
      'ly_2': 'libyan_couscous.jpg',
      'ly_3': 'mbatan.jpg',
      'qa_1': 'qatari_machboos.jpg',
      'qa_2': 'qatari_balaleet.jpg',
      'qa_3': 'thareed.jpg',
      'ps_1': 'musakhan.jpg',
      'ps_2': 'maqluba.jpg',
      'ps_3': 'palestinian_knafeh.jpg',
      'jo_1': 'jordanian_mansaf.jpg',
      'jo_2': 'jordanian_zarb.jpg',
      'jo_3': 'galayet_bandora.jpg',
      'kr_1': 'bibimbap.jpg',
      'kr_2': 'bulgogi.jpg',
      'kr_3': 'japchae.jpg',
    };

    final filename = images[id];

    if (filename == null) return '';

    return 'assets/images/recipes/$filename';
  }

  // Convert local recipes into Recipe objects
  Recipe convertToRecipe(Map<String, dynamic> item) {
    final id = item['id']?.toString() ?? '';
    final image = item['image']?.toString() ?? '';

    return Recipe(
      id: id,
      name: item['name']?.toString() ?? 'Recipe',
      image: image.isNotEmpty ? image : customRecipeImage(id),
      category: item['category']?.toString() ?? 'Local',
      area: item['area']?.toString() ?? '',
      instructions: item['instructions']?.toString() ?? '',
      ingredients: List<String>.from(item['ingredients'] ?? []),
    );
  }

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  // Load saved favorites
  Future<void> loadFavorites() async {
    final result = await favoritesService.getFavorites();

    if (!mounted) return;

    setState(() {
      favorites = result;
      isLoading = false;
    });
  }

  // Remove a recipe from favorites
  Future<void> _removeFavorite(Recipe recipe) async {
    await favoritesService.removeFavorite(recipe.id);
    await loadFavorites();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Recipe removed from favorites'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // Open recipe details
  Future<void> _openRecipe(Recipe recipe) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailsScreen(recipe: recipe),
      ),
    );

    await loadFavorites();
  }

  // Default image
  Widget _defaultImage({double size = 110}) {
    return Container(
      width: size,
      height: size,
      color: const Color(0xFFE8EEDC),
      child: const Icon(Icons.restaurant, size: 40, color: primaryColor),
    );
  }

  // Display local or network image
  Widget _recipeImage(Recipe recipe, {double size = 110}) {
    if (recipe.image.trim().isEmpty) {
      return _defaultImage(size: size);
    }

    final isNetworkImage =
        recipe.image.startsWith('http://') ||
        recipe.image.startsWith('https://');

    if (isNetworkImage) {
      return Image.network(
        recipe.image,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _defaultImage(size: size);
        },
      );
    }

    return Image.asset(
      recipe.image,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _defaultImage(size: size);
      },
    );
  }

  // Get recommended recipes that are not already favorites
  List<Recipe> get recommendedRecipes {
    final favoriteIds = favorites.map((recipe) => recipe.id).toSet();

    return customRecipes
        .where((item) => !favoriteIds.contains(item['id'].toString()))
        .take(6)
        .map((item) => convertToRecipe(item))
        .toList();
  }

  // Favorite recipe card
  Widget _favoriteCard(Recipe recipe) {
    return Card(
      color: Colors.white,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openRecipe(recipe),
        child: Row(
          children: [
            _recipeImage(recipe),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF263326),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      recipe.area.isEmpty
                          ? 'Origin not specified'
                          : recipe.area,
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      children: [
                        Icon(Icons.favorite, color: Colors.red, size: 17),
                        SizedBox(width: 5),
                        Text(
                          'Favorite recipe',
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              onPressed: () => _removeFavorite(recipe),
              tooltip: 'Remove from favorites',
              icon: const Icon(Icons.delete_outline, color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }

  // Recommended recipe card
  Widget _recommendedCard(Recipe recipe) {
    return SizedBox(
      width: 165,
      child: Card(
        color: Colors.white,
        elevation: 2,
        margin: const EdgeInsets.only(right: 12, bottom: 5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openRecipe(recipe),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                height: 115,
                child: _recipeImage(recipe, size: 165),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF263326),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      recipe.area,
                      style: const TextStyle(fontSize: 12, color: primaryColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Recommended recipes section
  Widget _recommendedSection() {
    final recommendations = recommendedRecipes;

    if (recommendations.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 25),
        const Text(
          'Recommended Recipes',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF263326),
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Discover more delicious dishes!',
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 205,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: recommendations.length,
            itemBuilder: (context, index) {
              return _recommendedCard(recommendations[index]);
            },
          ),
        ),
      ],
    );
  }

  // Empty favorites screen
  Widget _emptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 30),

        Container(
          width: 145,
          height: 145,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF0E5),
            borderRadius: BorderRadius.circular(75),
          ),
          child: const Icon(
            Icons.favorite_border_rounded,
            size: 75,
            color: primaryColor,
          ),
        ),

        const SizedBox(height: 20),

        const Text(
          'No saved recipes yet!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF263326),
          ),
        ),

        const SizedBox(height: 10),

        Text(
          'Start exploring and save your favorite recipes here.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: Colors.grey.shade600,
          ),
        ),

        const SizedBox(height: 20),

        ElevatedButton.icon(
          onPressed: widget.onExplore,
          icon: const Icon(Icons.explore_outlined),
          label: const Text('Explore Now'),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        title: const Text(
          'My Favorites',
          style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: loadFavorites,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh, color: primaryColor),
          ),
        ],
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryColor))
          : RefreshIndicator(
              color: primaryColor,
              onRefresh: loadFavorites,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (favorites.isEmpty)
                    _emptyState()
                  else ...[
                    Text(
                      '${favorites.length} saved ${favorites.length == 1 ? 'recipe' : 'recipes'}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 15),
                    ...favorites.map(_favoriteCard),
                  ],

                  _recommendedSection(),

                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}
