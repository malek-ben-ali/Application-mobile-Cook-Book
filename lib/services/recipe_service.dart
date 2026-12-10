import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/recipe.dart';

class RecipeService {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  static const Duration requestTimeout = Duration(seconds: 15);

  // --------------------------------------------------
  // 1. GET POPULAR RECIPES
  // --------------------------------------------------

  Future<List<Recipe>> getPopularRecipes() async {
    final url = Uri.parse('$baseUrl/search.php?s=');

    final response = await http.get(url).timeout(requestTimeout);

    if (response.statusCode != 200) {
      throw Exception('Error loading popular recipes');
    }

    final data = jsonDecode(response.body);

    final List meals = data['meals'] ?? [];

    return meals.map((meal) {
      return Recipe.fromJson(Map<String, dynamic>.from(meal));
    }).toList();
  }

  // --------------------------------------------------
  // 2. SEARCH RECIPES BY NAME
  // --------------------------------------------------

  Future<List<Recipe>> searchRecipes(String query) async {
    final url = Uri.parse('$baseUrl/search.php')
        .replace(queryParameters: {'s': query});

    final response = await http.get(url).timeout(requestTimeout);

    if (response.statusCode != 200) {
      throw Exception('Error searching recipes');
    }

    final data = jsonDecode(response.body);

    final List meals = data['meals'] ?? [];

    return meals.map((meal) {
      return Recipe.fromJson(Map<String, dynamic>.from(meal));
    }).toList();
  }

  // --------------------------------------------------
  // 3. GET AVAILABLE COUNTRIES
  // --------------------------------------------------

  Future<List<String>> getAreas() async {
    final url = Uri.parse('$baseUrl/list.php?a=list');

    final response = await http.get(url).timeout(requestTimeout);

    if (response.statusCode != 200) {
      throw Exception('Error loading countries');
    }

    final data = jsonDecode(response.body);

    final List areas = data['meals'] ?? [];

    return areas.map((area) {
      return area['strArea'].toString();
    }).toList();
  }

  // --------------------------------------------------
  // 4. GET RECIPES BY COUNTRY
  // --------------------------------------------------

  Future<List<Recipe>> getRecipesByArea(String area) async {
    final url = Uri.parse('$baseUrl/filter.php')
        .replace(queryParameters: {'a': area});

    final response = await http.get(url).timeout(requestTimeout);

    if (response.statusCode != 200) {
      throw Exception('Error loading recipes by country');
    }

    final data = jsonDecode(response.body);

    final List meals = data['meals'] ?? [];

    if (meals.isEmpty) {
      return [];
    }

    final detailedMeals = <dynamic>[];

    // Load complete recipe details in batches of 5.
    const int batchSize = 5;

    for (int i = 0; i < meals.length; i += batchSize) {
      final batch = meals.skip(i).take(batchSize).toList();

      final results = await Future.wait(
        batch.map((meal) async {
          try {
            final id = meal['idMeal'].toString();

            final detailUrl = Uri.parse('$baseUrl/lookup.php')
                .replace(queryParameters: {'i': id});

            final detailResponse = await http
                .get(detailUrl)
                .timeout(requestTimeout);

            if (detailResponse.statusCode == 200) {
              final detailData = jsonDecode(detailResponse.body);

              final List details = detailData['meals'] ?? [];

              if (details.isNotEmpty) {
                return details.first;
              }
            }
          } catch (e) {
            debugPrint('Error loading recipe details: $e');
          }

          return null;
        }),
      );

      detailedMeals.addAll(results.where((meal) => meal != null));
    }

    // Return original API data without translation.
    return detailedMeals.map((meal) {
      return Recipe.fromJson(Map<String, dynamic>.from(meal));
    }).toList();
  }
}
