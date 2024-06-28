import 'package:flutter/material.dart';
import 'package:was_essen/DatenDb/model/rezept.dart';
import 'package:was_essen/widgets/rezept_karte.dart';
import '../../widgets/item_carousel.dart';
import '../models/types.dart';
import '../global_vars.dart';
import '../widgets/search_box.dart';
import '../services/the_meal_db_endpoints.dart';

final List<Recipe> recipes = [
  // Your list of recipes
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  final MealApiService _mealApiService = MealApiService();
  final TextEditingController _searchController = TextEditingController();

  List<dynamic> _searchResults = [];

  @override
  void initState() {
    super.initState();
    isSearchReciepPressed.value = false;
  }

  Future<void> _onItemClicked(BuildContext context, Recipe recipe) async {
    final response = await _mealApiService.lookupRandomMeal();
    if (response != null && response['meals'] != null) {
      final meal = response['meals'][0];
      final rezept = Rezept(
        id: int.parse(meal['idMeal']),
        name: meal['strMeal'],
        bewertung: 5, // Assuming a default rating
        zubereitung: meal['strInstructions'],
        notizen: meal['strTags'] ?? '',
        image: meal['strMealThumb'],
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
  }

  void _onSearchResults(List<dynamic> results) {
    setState(() {
      _searchResults = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: isSearchReciepPressed,
      builder: (context, value, _) {
        return isSearchReciepPressed.value
            ? Column(
                children: [
                  SearchBox(
                    hintText: 'Search Recipe',
                    controller: _searchController,
                    onSearchResults: _onSearchResults,
                    boxWidth: MediaQuery.of(context).size.width,
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final recipe = _searchResults[index];
                        return ListTile(
                          title: Text(recipe['strMeal']),
                          onTap: () {
                            //TODO: open card with recipe
                            print('Selected recipe: ${recipe['strMeal']}');
                            // Handle recipe tap
                          },
                        );
                      },
                    ),
                  ),
                ],
              )
            : _homePageRecieps(context);
      },
    );
  }

  Widget _homePageRecieps(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildItemCarousel('Klassiker', context),
          _buildItemCarousel('Vegane Woche', context),
          _buildItemCarousel('Dessert', context),
        ],
      ),
    );
  }

  Widget _buildItemCarousel(String title, BuildContext context) {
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
