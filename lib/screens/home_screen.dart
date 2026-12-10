import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/recipe_service.dart';
import '../data/custom_recipes.dart';
import '../widgets/recipe_card.dart';
import '../widgets/recipe_search_bar.dart';
import '../widgets/country_dropdown.dart';
import '../widgets/section_title.dart';
import 'recipe_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RecipeService recipeService = RecipeService();

  final TextEditingController searchController = TextEditingController();

  List<dynamic> recipes = [];
  List<String> countries = [];

  String selectedCountry = 'All countries';

  bool isLoading = true;
  String? errorMessage;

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

  // Convert country names into cuisine names
  String displayCountry(String area) {
    switch (area.toLowerCase().trim()) {
      case 'france':
      case 'french':
        return 'French';

      case 'bahrain':
      case 'bahraini':
        return 'Bahraini';

      case 'libya':
      case 'libyan':
        return 'Libyan';

      case 'qatar':
      case 'qatari':
        return 'Qatari';

      case 'palestine':
      case 'palestinian':
        return 'Palestinian';

      case 'jordan':
      case 'jordanian':
        return 'Jordanian';

      case 'south korea':
      case 'south korean':
      case 'korean':
        return 'Korean';

      default:
        return area;
    }
  }

  // Get the cuisine name sent to the API
  String apiCountry(String country) {
    return country;
  }

  // Check whether the selected cuisine matches
  bool matchesCountry(String area, String country) {
    if (country == 'All countries') {
      return true;
    }

    return displayCountry(area).toLowerCase() == country.toLowerCase();
  }

  // Convert a local recipe into a Recipe object
  Recipe convertToRecipe(dynamic selectedRecipe) {
    if (selectedRecipe is Recipe) {
      return selectedRecipe;
    }

    final id = selectedRecipe['id']?.toString() ?? '';
    final image = selectedRecipe['image']?.toString() ?? '';

    return Recipe(
      id: id,
      name: selectedRecipe['name']?.toString() ?? 'Recipe',
      image: image.isNotEmpty ? image : customRecipeImage(id),
      category: selectedRecipe['category']?.toString() ?? 'Local',
      area: selectedRecipe['area']?.toString() ?? '',
      instructions: selectedRecipe['instructions']?.toString() ?? '',
      ingredients: List<String>.from(selectedRecipe['ingredients'] ?? []),
    );
  }

  @override
  void initState() {
    super.initState();
    initializeData();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Load recipes and cuisines
  Future<void> initializeData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    List<Recipe> apiRecipes = [];
    List<String> apiCountries = [];
    bool apiFailed = false;

    try {
      final results = await Future.wait([
        recipeService.getPopularRecipes(),
        recipeService.getAreas(),
      ]);

      apiRecipes = results[0] as List<Recipe>;
      apiCountries = results[1] as List<String>;
    } catch (e) {
      apiFailed = true;
      debugPrint('API error: $e');
    }

    final allCountries = <String>{
      ...apiCountries.map(displayCountry),
      ...customRecipes.map(
        (recipe) => displayCountry(recipe['area'].toString()),
      ),
    };

    final allRecipes = [...apiRecipes, ...customRecipes];

    if (!mounted) return;

    setState(() {
      recipes = allRecipes;
      countries = allCountries.toList()..sort();
      isLoading = false;

      if (apiFailed && allRecipes.isEmpty) {
        errorMessage =
            'Unable to connect. Please check your internet connection.';
      }
    });
  }

  // Load recipes based on the selected cuisine
  Future<void> loadRecipesByCountry(String country) async {
    setState(() {
      selectedCountry = country;
      isLoading = true;
      errorMessage = null;
    });

    List<Recipe> apiRecipes = [];
    bool apiFailed = false;

    try {
      if (country == 'All countries') {
        apiRecipes = await recipeService.getPopularRecipes();
      } else {
        apiRecipes = await recipeService.getRecipesByArea(apiCountry(country));
      }
    } catch (e) {
      apiFailed = true;
      debugPrint('Error loading recipes: $e');
    }

    final localRecipes = country == 'All countries'
        ? customRecipes
        : customRecipes.where((recipe) {
            return matchesCountry(recipe['area'].toString(), country);
          }).toList();

    final allRecipes = [...apiRecipes, ...localRecipes];

    if (!mounted) return;

    setState(() {
      recipes = allRecipes;
      isLoading = false;

      if (apiFailed && allRecipes.isEmpty) {
        errorMessage =
            'Unable to connect. Please check your internet connection.';
      }
    });
  }

  // Search for recipes
  Future<void> searchRecipes(String query) async {
    if (query.trim().isEmpty) {
      await loadRecipesByCountry(selectedCountry);
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    List<Recipe> apiResults = [];
    bool apiFailed = false;

    try {
      apiResults = await recipeService.searchRecipes(query.trim());
    } catch (e) {
      apiFailed = true;
      debugPrint('Search error: $e');
    }

    final filteredApiRecipes = apiResults.where((recipe) {
      return matchesCountry(recipe.area, selectedCountry);
    }).toList();

    final filteredCustomRecipes = customRecipes.where((recipe) {
      final name = recipe['name'].toString().toLowerCase();

      final ingredients = (recipe['ingredients'] as List)
          .join(' ')
          .toLowerCase();

      final searchQuery = query.trim().toLowerCase();

      final matchesSearch =
          name.contains(searchQuery) || ingredients.contains(searchQuery);

      final matchesSelectedCountry = matchesCountry(
        recipe['area'].toString(),
        selectedCountry,
      );

      return matchesSearch && matchesSelectedCountry;
    }).toList();

    final searchResults = [...filteredApiRecipes, ...filteredCustomRecipes];

    if (!mounted) return;

    setState(() {
      recipes = searchResults;
      isLoading = false;

      if (apiFailed && searchResults.isEmpty) {
        errorMessage =
            'Unable to connect. Please check your internet connection.';
      }
    });
  }

  // Open the recipe details page
  void openRecipeDetails(dynamic selectedRecipe) {
    final Recipe recipe = convertToRecipe(selectedRecipe);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailsScreen(recipe: recipe),
      ),
    );
  }

  // Empty search results illustration
  Widget buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 20),
        child: Column(
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF0E5),
                borderRadius: BorderRadius.circular(60),
              ),
              child: Image.asset(
                'assets/images/recipes/no_recipes_found.png',
                width: 120,
                height: 120,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No recipes found!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF202820),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Try another keyword or choose a different country.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  // Internet error illustration
  Widget buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 20),
        child: Column(
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEEE),
                borderRadius: BorderRadius.circular(60),
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 65,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Oops! Something went wrong.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF202820),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              errorMessage ?? 'Please try again.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                final query = searchController.text.trim();

                if (query.isNotEmpty) {
                  searchRecipes(query);
                } else {
                  loadRecipesByCountry(selectedCountry);
                }
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF526B45),
                foregroundColor: Colors.white,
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
      backgroundColor: const Color(0xFFFFFDF7),

      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFDF7),
        elevation: 0,
        title: const Text(
          'CookBook 🍽️',
          style: TextStyle(
            color: Color(0xFF526B45),
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Discover delicious recipes!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF202820),
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Explore flavors from around the world.',
              style: TextStyle(color: Colors.grey, fontSize: 15),
            ),

            const SizedBox(height: 25),

            // Search bar
            RecipeSearchBar(
              controller: searchController,
              onSubmitted: searchRecipes,
              onClear: () {
                searchController.clear();
                loadRecipesByCountry(selectedCountry);
              },
            ),

            const SizedBox(height: 25),

            // Explore by country
            const SectionTitle(title: 'Explore by country'),

            const SizedBox(height: 15),

            CountryDropdown(
              selectedCountry: selectedCountry,
              countries: countries,
              onChanged: (value) {
                searchController.clear();
                loadRecipesByCountry(value);
              },
            ),

            const SizedBox(height: 30),

            // Recipes title
            SectionTitle(
              title: selectedCountry == 'All countries'
                  ? 'Popular Recipes'
                  : 'Cuisine: $selectedCountry',
            ),

            const SizedBox(height: 15),

            // Loading indicator
            if (isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: CircularProgressIndicator(color: Color(0xFF526B45)),
                ),
              )
            // Internet error
            else if (errorMessage != null)
              buildErrorState()
            // No recipes found
            else if (recipes.isEmpty)
              buildEmptyState()
            // Recipes grid
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recipes.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 15,
                  childAspectRatio: 0.72,
                ),
                itemBuilder: (context, index) {
                  final recipe = convertToRecipe(recipes[index]);

                  return RecipeCard(
                    recipe: recipe,
                    onTap: () {
                      openRecipeDetails(recipe);
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
