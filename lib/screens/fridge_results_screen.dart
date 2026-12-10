import 'package:flutter/material.dart';

import '../models/recipe.dart';
import 'recipe_details_screen.dart';

class FridgeResultsScreen extends StatelessWidget {
  final List<Recipe> recipes;
  final List<String> selectedIngredients;

  const FridgeResultsScreen({
    super.key,
    required this.recipes,
    required this.selectedIngredients,
  });

  String normalize(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'\([^)]*\)'), '')
        .replaceAll(
          RegExp(
            r'\b(g|kg|ml|l|tbsp|tsp|cups?|grams?|pieces?|cloves?|'
            r'medium|large|small|fresh|dried|chopped|ground|grated|'
            r'ripe|thinly|sliced|melted|cooked|crushed|whole|finely|extra)\b',
          ),
          '',
        )
        .replaceAll(RegExp(r'[^a-z\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String singular(String word) {
    const plurals = {
      'tomatoes': 'tomato',
      'potatoes': 'potato',
      'onions': 'onion',
      'eggs': 'egg',
      'carrots': 'carrot',
      'mushrooms': 'mushroom',
      'zucchinis': 'zucchini',
      'eggplants': 'eggplant',
      'peppers': 'pepper',
      'chickpeas': 'chickpea',
    };

    if (plurals.containsKey(word)) return plurals[word]!;

    if (word.endsWith('ies') && word.length > 4) {
      return '${word.substring(0, word.length - 3)}y';
    }

    if (word.endsWith('s') && !word.endsWith('ss') && word.length > 3) {
      return word.substring(0, word.length - 1);
    }

    return word;
  }

  bool containsIngredient(String recipeIngredient, String selected) {
    final recipeText = normalize(recipeIngredient)
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map(singular)
        .join(' ');

    final selectedText = normalize(selected)
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map(singular)
        .join(' ');

    return (' $recipeText ').contains(' $selectedText ');
  }

  List<String> missingIngredients(Recipe recipe) {
    return recipe.ingredients.where((ingredient) {
      return !selectedIngredients.any(
        (selected) => containsIngredient(ingredient, selected),
      );
    }).toList();
  }

  Widget recipeImage(Recipe recipe) {
    if (recipe.image.startsWith('http')) {
      return Image.network(
        recipe.image,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.restaurant, size: 45),
      );
    }

    if (recipe.image.isNotEmpty) {
      return Image.asset(
        recipe.image,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.restaurant, size: 45),
      );
    }

    return const Icon(Icons.restaurant, size: 45);
  }

  Widget recipeCard(BuildContext context, Recipe recipe) {
    final missing = missingIngredients(recipe);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RecipeDetailsScreen(recipe: recipe),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 180,
              width: double.infinity,
              child: recipeImage(recipe),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (recipe.area.isNotEmpty)
                    Text(
                      recipe.area,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  const SizedBox(height: 12),
                  if (missing.isEmpty)
                    const Text(
                      'You have all ingredients!',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else ...[
                    Text(
                      '${missing.length} ingredients missing:',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 5),
                    Text(missing.join(', ')),
                  ],
                  const SizedBox(height: 12),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'View Recipe →',
                      style: TextStyle(
                        color: Colors.deepOrange,
                        fontWeight: FontWeight.bold,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Recipe Results',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: recipes.isEmpty
          ? const Center(
              child: Text(
                'No recipes found. Try other ingredients.',
                textAlign: TextAlign.center,
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  '${recipes.length} recipes found',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Based on: ${selectedIngredients.join(', ')}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 20),
                ...recipes.map((recipe) => recipeCard(context, recipe)),
              ],
            ),
    );
  }
}
