import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/favorites_service.dart';

class RecipeDetailsScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailsScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailsScreen> createState() => _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState extends State<RecipeDetailsScreen> {
  final FavoritesService favoritesService = FavoritesService();

  bool isFavorite = false;
  bool isLoadingFavorite = true;

  Recipe get recipe => widget.recipe;

  @override
  void initState() {
    super.initState();
    _loadFavoriteStatus();
  }

  Future<void> _loadFavoriteStatus() async {
    final result = await favoritesService.isFavorite(recipe.id);

    if (!mounted) return;

    setState(() {
      isFavorite = result;
      isLoadingFavorite = false;
    });
  }

  Future<void> _toggleFavorite() async {
    if (isLoadingFavorite) return;

    try {
      if (isFavorite) {
        await favoritesService.removeFavorite(recipe.id);
      } else {
        await favoritesService.addFavorite(recipe);
      }

      if (!mounted) return;

      setState(() {
        isFavorite = !isFavorite;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isFavorite
                ? 'Recipe added to favorites ❤️'
                : 'Recipe removed from favorites',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
        ),
      );
    }
  }

  // Detect local recipes
  bool get isLocalRecipe {
    return RegExp(r'^(fr|bh|ly|qa|ps|jo|kr)_').hasMatch(recipe.id);
  }

  // Display local asset images and external network images
  Widget _recipeImage() {
    if (recipe.image.trim().isEmpty) {
      return _defaultImage();
    }

    final isNetworkImage =
        recipe.image.startsWith('http://') ||
        recipe.image.startsWith('https://');

    if (isNetworkImage) {
      return Image.network(
        recipe.image,
        width: double.infinity,
        height: 260,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _defaultImage();
        },
      );
    }

    return Image.asset(
      recipe.image,
      width: double.infinity,
      height: 260,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _defaultImage();
      },
    );
  }

  // Get local preparation steps
  List<String> getPreparationSteps() {
    if (recipe.instructions.trim().isEmpty) {
      return [];
    }

    return recipe.instructions
        .replaceAll('\r\n', '\n')
        .split(RegExp(r'\n+'))
        .map((step) => step.trim())
        .where((step) => step.isNotEmpty)
        .map((step) {
          return step
              .replaceFirst(
                RegExp(r'^Step\s+\d+\s*:\s*', caseSensitive: false),
                '',
              )
              .trim();
        })
        .where((step) => step.isNotEmpty)
        .toList();
  }

  // Information chips
  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFE8EEDC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: const Color(0xFF526B45)),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFF526B45),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Default image
  Widget _defaultImage() {
    return Container(
      height: 260,
      width: double.infinity,
      color: const Color(0xFFE8EEDC),
      child: const Center(
        child: Icon(Icons.restaurant, size: 65, color: Color(0xFF526B45)),
      ),
    );
  }

  // Display each local preparation step
  Widget _preparationStep(int index, String instruction) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE8EEDC)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFE8EEDC),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Step ${index + 1}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF526B45),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              instruction,
              style: const TextStyle(
                fontSize: 15,
                height: 1.7,
                color: Color(0xFF333333),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Display original external API instructions
  Widget _externalInstructions() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE8EEDC)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        recipe.instructions.trim().isEmpty
            ? 'No preparation instructions available.'
            : recipe.instructions,
        style: const TextStyle(
          fontSize: 15,
          height: 1.7,
          color: Color(0xFF333333),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final steps = isLocalRecipe ? getPreparationSteps() : <String>[];

    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF7),

      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFDF7),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF526B45)),
        title: const Text(
          'Recipe Details',
          style: TextStyle(
            color: Color(0xFF526B45),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: isLoadingFavorite ? null : _toggleFavorite,
            tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
            icon: isLoadingFavorite
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF526B45),
                    ),
                  )
                : Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : const Color(0xFF526B45),
                    size: 27,
                  ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Recipe image
            _recipeImage(),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Recipe name
                  Text(
                    recipe.name,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF263326),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Category and origin
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _infoChip(
                        Icons.restaurant,
                        recipe.category.isEmpty
                            ? 'Category not specified'
                            : recipe.category,
                      ),
                      _infoChip(
                        Icons.public,
                        recipe.area.isEmpty
                            ? 'Origin not specified'
                            : recipe.area,
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // Ingredients
                  const Text(
                    'Ingredients 🥗',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF526B45),
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (recipe.ingredients.isEmpty)
                    const Text(
                      'No ingredients available.',
                      style: TextStyle(fontSize: 15),
                    )
                  else
                    ...recipe.ingredients.map((ingredient) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: Color(0xFF789568),
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                ingredient,
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Color(0xFF333333),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                  const SizedBox(height: 25),

                  // Preparation instructions
                  const Text(
                    'Preparation Instructions 👨‍🍳',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF526B45),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Local recipes
                  if (isLocalRecipe) ...[
                    Text(
                      '${steps.length} preparation steps',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),

                    const SizedBox(height: 15),

                    if (steps.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: const Color(0xFFE8EEDC)),
                        ),
                        child: const Text(
                          'No preparation instructions available.',
                          style: TextStyle(
                            fontSize: 15,
                            color: Color(0xFF333333),
                          ),
                        ),
                      )
                    else
                      ...List.generate(
                        steps.length,
                        (index) => _preparationStep(index, steps[index]),
                      ),
                  ]
                  // External API recipes
                  else
                    _externalInstructions(),

                  const SizedBox(height: 30),

                  // Back button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.arrow_back),
                      label: const Text(
                        'Back to Recipes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF526B45),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
