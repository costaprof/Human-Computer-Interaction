import 'package:flutter/material.dart';
import 'package:was_essen/models/rezept.dart';
import 'package:was_essen/utils.dart';
import 'package:provider/provider.dart';

import '../widgets/item_carousel.dart';
import '../global_vars.dart';
import '../search_reciep.dart';
import '../services/my_food_db.dart';
import '../DatenDb/datendb.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MealApiService _mealApiService = MealApiService();
  List<Rezept> _dessertRecipes = [];
  List<Rezept> _pastaRecipes = [];
  List<Rezept> _veganRecipes = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    isSearchReciepPressed.value = false;
    fetchInitRecipes();
  }

  Future<void> fetchInitRecipes() async {
    try {
      print('fetchInitRecipes Starttime: ${DateTime.now().toIso8601String()}');
      final dessertRecipes =
          await fetchRecipesByCategory(apiService: _mealApiService, category: 'Dessert');
      final pastaRecipes =
          await fetchRecipesByCategory(apiService: _mealApiService, category: 'Pasta');
      final veganRecipes =
          await fetchRecipesByCategory(apiService: _mealApiService, category: 'Vegan');
      print('fetchInitRecipes Endtime: ${DateTime.now().toIso8601String()}');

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

  @override
  Widget build(BuildContext context) {
    // var datendb = context.watch<DatenDb>();
    // datendb.fetchRezepte();
    // datendb.fetchZutaten();
    return ValueListenableBuilder(
      valueListenable: isSearchReciepPressed,
      builder: (context, value, _) {
        if (_isLoading) {
          return const Center(child: Row(
            children: [
              Text('Daten werden heruntergeladen'),
              CircularProgressIndicator(),
            ],
          ));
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
      String title, BuildContext context, List<Rezept> recipes) {
    return ItemCarousel(
      title: title,
      items: recipes,
      onItemClicked: (itemName) {
        final recipe = recipes.firstWhere((recipe) => recipe.name == itemName);
        handleRecipeClicked(context, recipe);
      },
    );
  }
}
