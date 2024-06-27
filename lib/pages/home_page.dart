import 'package:flutter/material.dart';
import 'package:was_essen/DatenDb/model/rezept.dart';
import 'package:was_essen/widgets/rezept_karte.dart';
import '../../widgets/item_carousel.dart';
import '../models/types.dart';
import '../global_vars.dart';
import '../search_reciep.dart';
import '../services/my_food_db.dart';

final List<Recipe> recipes = [
  Recipe(
    name: 'Burger',
    imageUrl:
        'https://img.chefkoch-cdn.de/rezepte/452791137770019/bilder/1519646/crop-642x428/all-american-burger.jpg',
  ),
  Recipe(
    name: 'Recipe 2',
    imageUrl:
        'https://img.chefkoch-cdn.de/rezepte/1124231218724962/bilder/529207/crop-642x428/snickers-salat.jpg',
  ),
  Recipe(
    name: 'Recipe 3',
    imageUrl:
        'https://img.chefkoch-cdn.de/rezepte/289591107806145/bilder/936384/crop-642x428/blaetterteigschnecken.jpg',
  ),
  Recipe(
    name: 'Recipe 4',
    imageUrl:
        'https://img.chefkoch-cdn.de/rezepte/820791186571522/bilder/1462382/crop-642x428/blaetterteig-tomaten-quadrate.jpg',
  ),
  Recipe(
    name: 'Recipe 5',
    imageUrl:
        'https://img.chefkoch-cdn.de/rezepte/1367341241598798/bilder/967472/crop-642x428/mini-party-quiches.jpg',
  ),
  Recipe(
    name: 'Burger',
    imageUrl:
        'https://img.chefkoch-cdn.de/rezepte/452791137770019/bilder/1519646/crop-642x428/all-american-burger.jpg',
  ),
  Recipe(
    name: 'Recipe 2',
    imageUrl:
        'https://img.chefkoch-cdn.de/rezepte/1124231218724962/bilder/529207/crop-642x428/snickers-salat.jpg',
  ),
  Recipe(
    name: 'Recipe 3',
    imageUrl:
        'https://img.chefkoch-cdn.de/rezepte/289591107806145/bilder/936384/crop-642x428/blaetterteigschnecken.jpg',
  ),
  Recipe(
    name: 'Recipe 4',
    imageUrl:
        'https://img.chefkoch-cdn.de/rezepte/820791186571522/bilder/1462382/crop-642x428/blaetterteig-tomaten-quadrate.jpg',
  ),
  Recipe(
    name: 'Recipe 5',
    imageUrl:
        'https://img.chefkoch-cdn.de/rezepte/1367341241598798/bilder/967472/crop-642x428/mini-party-quiches.jpg',
  ),
];

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MealApiService _mealApiService = MealApiService();
  final ScrollController _scrollController = ScrollController();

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

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: isSearchReciepPressed,
      builder: (context, value, _) {
        return isSearchReciepPressed.value
            ? SearchReciepe(reciepeList: recipes)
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
