import 'dart:math';

import 'package:flutter/material.dart';
import 'package:was_essen/models/rezept_zutat.dart';
import '../models/rezept.dart';
import '../widgets/rezept_karte.dart';
import '../../widgets/item_carousel.dart';
import '../models/types.dart';
import '../global_vars.dart';
import '../search_reciep.dart';
import '../services/my_food_db.dart';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MealApiService _mealApiService = MealApiService();
  List<Recipe> _dessertRecipes = [];
  List<Recipe> _pastaRecipes = [];
  List<Recipe> _veganRecipes = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    isSearchReciepPressed.value = false;
    fetchInitRecipes();
  }

  Future<void> fetchInitRecipes() async {
    try {
      // Fetch Desserts
      final dessertResponse = await _mealApiService.filterByCategory('Dessert');
      List<Recipe> dessertRecipes = [];
      if (dessertResponse != null && dessertResponse['meals'] != null) {
        final List<dynamic> meals = dessertResponse['meals'];
        dessertRecipes = meals.map((meal) => Recipe.fromJson(meal)).toList();
      }

      // Fetch Pasta
      final pastaResponse = await _mealApiService.filterByCategory('Pasta');
      List<Recipe> pastaRecipes = [];
      if (pastaResponse != null && pastaResponse['meals'] != null) {
        final List<dynamic> meals = pastaResponse['meals'];
        pastaRecipes = meals.map((meal) => Recipe.fromJson(meal)).toList();
      }

      // Fetch Vegan
      final veganResponse = await _mealApiService.filterByCategory('Vegan');
      List<Recipe> veganRecipes = [];
      if (veganResponse != null && veganResponse['meals'] != null) {
        final List<dynamic> meals = veganResponse['meals'];
        veganRecipes = meals.map((meal) => Recipe.fromJson(meal)).toList();
      }

      setState(() {
        _dessertRecipes = dessertRecipes;
        _pastaRecipes = pastaRecipes;
        _veganRecipes = veganRecipes;
        _isLoading = false;
      });
    } catch (error) {
      print('Error fetching recipes: $error');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _onItemClicked(BuildContext context, Recipe recipe) async {
    try {
      final response =
          await _mealApiService.lookupMealById(recipe.id.toString());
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

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: isSearchReciepPressed,
      builder: (context, value, _) {
        if (_isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        return isSearchReciepPressed.value
            ? SearchReciepe(reciepeList: _dessertRecipes)
            : _homePageRecieps(context);
      },
    );
  }

  Widget _homePageRecieps(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildItemCarousel('Pasta Party', context, _pastaRecipes),
          _buildItemCarousel('Vegane Woche', context, _veganRecipes),
          _buildItemCarousel('Nachtisch', context, _dessertRecipes),
        ],
      ),
    );
  }

  Widget _buildItemCarousel(
      String title, BuildContext context, List<Recipe> recipes) {
    return ItemCarousel<Recipe>(
      title: title,
      items: recipes,
      onItemClicked: (itemName) {
        final recipe = recipes.firstWhere((recipe) => recipe.name == itemName);
        _onItemClicked(context, recipe);
      },
    );
  }
}
