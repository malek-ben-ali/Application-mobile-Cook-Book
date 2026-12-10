import 'package:flutter/material.dart';

import 'fridge_results_screen.dart';
import '../models/recipe.dart';
import '../services/recipe_service.dart';
import '../data/custom_recipes.dart';
import 'recipe_details_screen.dart';

class FridgeScreen extends StatefulWidget {
  const FridgeScreen({super.key});

  @override
  State<FridgeScreen> createState() => _FridgeScreenState();
}

class _FridgeScreenState extends State<FridgeScreen> {
  final RecipeService recipeService = RecipeService();

  List<Recipe> allRecipes = [];
  List<Recipe> matchingRecipes = [];

  bool isLoading = true;
  bool showResults = false;

  final Set<String> selectedIngredients = {};

  final List<String> ingredients = [
    'Tomato',
    'Potato',
    'Onion',
    'Garlic',
    'Egg',
    'Milk',
    'Cheese',
    'Chicken',
    'Beef',
    'Lamb',
    'Fish',
    'Rice',
    'Pasta',
    'Flour',
    'Bread',
    'Carrot',
    'Bell Pepper',
    'Zucchini',
    'Eggplant',
    'Mushroom',
    'Spinach',
    'Cucumber',
    'Lemon',
    'Olive Oil',
    'Butter',
    'Sugar',
    'Salt',
    'Black Pepper',
    'Parsley',
    'Ginger',
    'Soy Sauce',
    'Corn',
    'Chickpeas',
    'Yogurt',
  ];

  final Map<String, String> customImages = {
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

  @override
  void initState() {
    super.initState();
    loadRecipes();
  }

  Future<void> loadRecipes() async {
    List<Recipe> apiRecipes = [];

    try {
      apiRecipes = await recipeService.getPopularRecipes();
    } catch (e) {
      debugPrint('Error loading API recipes: $e');
    }

    final List<Recipe> localRecipes = customRecipes.map((item) {
      final id = item['id'].toString();
      final filename = customImages[id];

      return Recipe(
        id: id,
        name: item['name']?.toString() ?? '',
        image: filename == null ? '' : 'assets/images/recipes/$filename',
        category: item['category']?.toString() ?? '',
        area: item['area']?.toString() ?? '',
        instructions: item['instructions']?.toString() ?? '',
        ingredients: List<String>.from(item['ingredients'] ?? []),
      );
    }).toList();

    if (!mounted) return;

    setState(() {
      allRecipes = [...apiRecipes, ...localRecipes];
      isLoading = false;
    });
  }

  String normalizeIngredient(String text) {
    text = text.toLowerCase();

    // Remove quantities and measurements.
    text = text.replaceAll(RegExp(r'\([^)]*\)'), '');

    text = text.replaceAll(
      RegExp(
        r'\b(g|kg|ml|l|tbsp|tsp|cups?|grams?|'
        r'pieces?|cloves?|medium|large|small|'
        r'fresh|dried|chopped|ground|grated|'
        r'ripe|thinly|sliced|melted|cooked|'
        r'crushed|whole|finely|extra)\b',
      ),
      '',
    );

    text = text.replaceAll(RegExp(r'[^a-z\s]'), ' ');

    text = text.replaceAll(RegExp(r'\s+'), ' ');

    return text.trim();
  }

  String singularIngredient(String word) {
    const Map<String, String> plurals = {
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
      'cloves': 'clove',
      'leaves': 'leaf',
      'berries': 'berry',
    };

    if (plurals.containsKey(word)) {
      return plurals[word]!;
    }

    if (word.endsWith('ies') && word.length > 4) {
      return '${word.substring(0, word.length - 3)}y';
    }

    if (word.endsWith('s') && !word.endsWith('ss') && word.length > 3) {
      return word.substring(0, word.length - 1);
    }

    return word;
  }

  bool containsIngredient(String recipeIngredient, String selectedIngredient) {
    final recipeText = normalizeIngredient(recipeIngredient)
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map(singularIngredient)
        .join(' ');

    final selectedText = normalizeIngredient(selectedIngredient)
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map(singularIngredient)
        .join(' ');

    return (' $recipeText ').contains(' $selectedText ');
  }

  bool recipeHasIngredient(Recipe recipe, String selectedIngredient) {
    return recipe.ingredients.any(
      (ingredient) => containsIngredient(ingredient, selectedIngredient),
    );
  }

  void findRecipes() {
    if (selectedIngredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one ingredient.')),
      );
      return;
    }

    final results = allRecipes.where((recipe) {
      return selectedIngredients.any(
        (ingredient) => recipeHasIngredient(recipe, ingredient),
      );
    }).toList();

    results.sort((a, b) {
      return getMissingIngredients(a).length
          .compareTo(getMissingIngredients(b).length);
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FridgeResultsScreen(
          recipes: results,
          selectedIngredients: selectedIngredients.toList(),
        ),
      ),
    );
  }

  List<String> getMissingIngredients(Recipe recipe) {
    return recipe.ingredients.where((ingredient) {
      return !selectedIngredients.any(
        (selected) => containsIngredient(ingredient, selected),
      );
    }).toList();
  }

  void clearSelection() {
    setState(() {
      selectedIngredients.clear();
      matchingRecipes.clear();
      showResults = false;
    });
  }

  void toggleIngredient(String ingredient) {
    setState(() {
      if (selectedIngredients.contains(ingredient)) {
        selectedIngredients.remove(ingredient);
      } else {
        selectedIngredients.add(ingredient);
      }

      showResults = false;
    });
  }

  void openRecipeDetails(Recipe recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailsScreen(recipe: recipe),
      ),
    );
  }

  Widget buildRecipeImage(Recipe recipe) {
    final image = recipe.image;

    if (image.startsWith('http')) {
      return Image.network(
        image,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.restaurant, size: 45, color: Colors.grey);
        },
      );
    }

    if (image.isNotEmpty) {
      return Image.asset(
        image,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.restaurant, size: 45, color: Colors.grey);
        },
      );
    }

    return const Icon(Icons.restaurant, size: 45, color: Colors.grey);
  }

  Widget buildRecipeCard(Recipe recipe) {
    final missingIngredients = getMissingIngredients(recipe);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => openRecipeDetails(recipe),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 170,
              width: double.infinity,
              child: buildRecipeImage(recipe),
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
                  const SizedBox(height: 10),
                  if (missingIngredients.isEmpty)
                    const Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 18),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'You have all ingredients!',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    )
                  else ...[
                    Text(
                      '${missingIngredients.length} ingredients missing:',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      missingIngredients.join(', '),
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                  const SizedBox(height: 10),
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
          'My Fridge 🥬',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'What ingredients do you have?',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select the ingredients available in your fridge '
                    'and discover recipes you can prepare.',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 20),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ingredients.map((ingredient) {
                      final isSelected = selectedIngredients.contains(
                        ingredient,
                      );

                      return FilterChip(
                        label: Text(ingredient),
                        selected: isSelected,
                        onSelected: (_) {
                          toggleIngredient(ingredient);
                        },
                        selectedColor: Colors.deepOrange.shade100,
                        checkmarkColor: Colors.deepOrange,
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: findRecipes,
                          icon: const Icon(Icons.search),
                          label: const Text('Find Recipes'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepOrange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: clearSelection,
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
