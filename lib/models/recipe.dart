class Recipe {
  final String id;
  final String name;
  final String image;
  final String category;
  final String area;
  final String instructions;
  final List<String> ingredients;
  final int preparationTime;

  Recipe({
    required this.id,
    required this.name,
    required this.image,
    required this.category,
    required this.area,
    required this.instructions,
    required this.ingredients,
    this.preparationTime = 0,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    List<String> ingredientsList = [];

    for (int i = 1; i <= 20; i++) {
      final ingredient = json['strIngredient$i'];

      if (ingredient != null && ingredient.toString().trim().isNotEmpty) {
        final measure = json['strMeasure$i'] ?? '';

        ingredientsList.add(
          '${measure.toString().trim()} ${ingredient.toString().trim()}'.trim(),
        );
      }
    }

    return Recipe(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal'] ?? '',
      image: json['strMealThumb'] ?? '',
      category: json['strCategory'] ?? '',
      area: json['strArea'] ?? '',
      instructions: json['strInstructions'] ?? '',
      ingredients: ingredientsList,
    );
  }
}
