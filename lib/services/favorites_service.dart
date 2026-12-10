import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/recipe.dart';

class FavoritesService {
  static const String _favoritesKey = 'favorite_recipes';

  // Read saved favorites safely
  Future<List<Recipe>> getFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedFavorites = prefs.getStringList(_favoritesKey) ?? [];

      final List<Recipe> favorites = [];

      for (final item in savedFavorites) {
        try {
          final decoded = jsonDecode(item);

          if (decoded is! Map<String, dynamic>) {
            debugPrint('Invalid favorite recipe format. Skipping item.');
            continue;
          }

          final recipe = Recipe(
            id: decoded['id']?.toString() ?? '',
            name: decoded['name']?.toString() ?? '',
            image: decoded['image']?.toString() ?? '',
            category: decoded['category']?.toString() ?? '',
            area: decoded['area']?.toString() ?? '',
            instructions: decoded['instructions']?.toString() ?? '',
            ingredients: decoded['ingredients'] is List
                ? (decoded['ingredients'] as List)
                      .map((e) => e.toString())
                      .toList()
                : [],
            preparationTime:
                int.tryParse(decoded['preparationTime']?.toString() ?? '0') ??
                0,
          );

          if (recipe.id.isNotEmpty) {
            favorites.add(recipe);
          }
        } catch (e) {
          debugPrint('Error reading a favorite recipe: $e');
          continue;
        }
      }

      return favorites;
    } catch (e) {
      debugPrint('Error loading favorites: $e');
      return [];
    }
  }

  // Add a recipe to favorites
  Future<void> addFavorite(Recipe recipe) async {
    try {
      final favorites = await getFavorites();

      if (favorites.any((item) => item.id == recipe.id)) {
        return;
      }

      favorites.add(recipe);

      await _saveFavorites(favorites);
    } catch (e) {
      debugPrint('Error adding favorite: $e');
    }
  }

  // Remove a recipe from favorites
  Future<void> removeFavorite(String recipeId) async {
    try {
      final favorites = await getFavorites();

      favorites.removeWhere((item) => item.id == recipeId);

      await _saveFavorites(favorites);
    } catch (e) {
      debugPrint('Error removing favorite: $e');
    }
  }

  // Check if a recipe is a favorite
  Future<bool> isFavorite(String recipeId) async {
    try {
      final favorites = await getFavorites();

      return favorites.any((item) => item.id == recipeId);
    } catch (e) {
      debugPrint('Error checking favorite: $e');
      return false;
    }
  }

  // Save favorites safely
  Future<void> _saveFavorites(List<Recipe> favorites) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedFavorites = favorites.map((recipe) {
        return jsonEncode({
          'id': recipe.id,
          'name': recipe.name,
          'image': recipe.image,
          'category': recipe.category,
          'area': recipe.area,
          'instructions': recipe.instructions,
          'ingredients': recipe.ingredients,
          'preparationTime': recipe.preparationTime,
        });
      }).toList();

      final success = await prefs.setStringList(_favoritesKey, savedFavorites);

      if (!success) {
        debugPrint('Failed to save favorites.');
      }
    } catch (e) {
      debugPrint('Error saving favorites: $e');
    }
  }
}
