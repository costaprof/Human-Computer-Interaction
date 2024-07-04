import 'package:flutter/material.dart';
import '../models/rezept.dart';
import '../models/rezept_zutat.dart';
import '../models/types.dart';
import '../services/my_food_db.dart';
import '../widgets/rezept_karte.dart';

Future<List<Recipe>> fetchRecipesByCategory(
    MealApiService apiService, String category) async {
  try {
    final response = await apiService.filterByCategory(category);
    if (response != null && response['meals'] != null) {
      final List<dynamic> meals = response['meals'];
      return meals.map((meal) => Recipe.fromJson(meal)).toList();
    }
  } catch (error) {
    print('Error fetching recipes: $error');
  }
  return [];
}

Future<void> handleItemClicked(
    BuildContext context, Recipe recipe, MealApiService apiService) async {
  try {
    final response = await apiService.lookupMealById(recipe.id.toString());
    if (response != null && response['meals'] != null) {
      final meal = response['meals'][0];

      // Extract ingredients from API response
      List<RezeptZutat> zutaten = [];
      for (int i = 1; i <= 20; i++) {
        final ingredient = meal['strIngredient$i'];
        final measure = meal['strMeasure$i'];
        if (ingredient != null && ingredient.isNotEmpty) {
          zutaten.add(RezeptZutat(
            zutatID: 0,
            name: ingredient,
            anzahl: double.tryParse(measure) ?? 1.0,
            einheit: measure ?? '',
          ));
        }
      }

      final rezept = Rezept(
        id: int.parse(meal['idMeal']),
        name: meal['strMeal'],
        bewertung: 0,
        zubereitung: meal['strInstructions'],
        notizen: meal['strTags'] ?? '',
        image: Image.network(meal['strMealThumb']),
        zutaten: zutaten,
      );

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (context) => DraggableScrollableSheet(
          initialChildSize: 1.0,
          minChildSize: 0.4,
          maxChildSize: 1.0,
          expand: true,
          builder: (context, scrollController) => SingleChildScrollView(
            controller: scrollController,
            child: RezeptKarte(
              rezept: rezept,
              scrollController: scrollController,
            ),
          ),
        ),
      );
    }
  } catch (error) {
    print('Error fetching recipe details: $error');
  }
}
