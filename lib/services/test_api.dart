import 'package:flutter/foundation.dart';

import 'recipe_service.dart';

void main() async {
  final service = RecipeService();

  try {
    final recipes = await service.getPopularRecipes();

    debugPrint('Nombre de recettes : ${recipes.length}');

    for (var recipe in recipes) {
      debugPrint('Nom : ${recipe.name}');
      debugPrint('Catégorie : ${recipe.category}');
      debugPrint('Image : ${recipe.image}');
      debugPrint('----------------------');
    }
  } catch (e) {
    debugPrint('Erreur : $e');
  }
}
