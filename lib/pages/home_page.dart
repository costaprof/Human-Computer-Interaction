import 'package:flutter/material.dart';
import 'package:was_essen/DatenDb/model/rezept.dart';
import 'package:was_essen/widgets/rezept_karte.dart';
import '../../widgets/item_carousel.dart';
import '../models/types.dart';
import '../global_vars.dart';
import '../search_reciep.dart';
import '../services/my_food_db.dart'; // Update the path accordingly

final List<Recipe> recipes = [
  Recipe(
      name: 'Burger',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/452791137770019/bilder/1519646/crop-642x428/all-american-burger.jpg'),
  Recipe(
      name: 'Recipe 2',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/1124231218724962/bilder/529207/crop-642x428/snickers-salat.jpg'),
  Recipe(
      name: 'Recipe 3',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/289591107806145/bilder/936384/crop-642x428/blaetterteigschnecken.jpg'),
  Recipe(
      name: 'recipe 4',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/820791186571522/bilder/1462382/crop-642x428/blaetterteig-tomaten-quadrate.jpg'),
  Recipe(
      name: 'recipe 5',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/1367341241598798/bilder/967472/crop-642x428/mini-party-quiches.jpg'),
  Recipe(
      name: 'Burger',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/452791137770019/bilder/1519646/crop-642x428/all-american-burger.jpg'),
  Recipe(
      name: 'Recipe 2',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/1124231218724962/bilder/529207/crop-642x428/snickers-salat.jpg'),
  Recipe(
      name: 'Recipe 3',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/289591107806145/bilder/936384/crop-642x428/blaetterteigschnecken.jpg'),
  Recipe(
      name: 'recipe 4',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/820791186571522/bilder/1462382/crop-642x428/blaetterteig-tomaten-quadrate.jpg'),
  Recipe(
      name: 'recipe 5',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/1367341241598798/bilder/967472/crop-642x428/mini-party-quiches.jpg')
];

Rezept mockRezept = Rezept(
  id: 1,
  name: 'Spaghetti Bolognese',
  bewertung: 5,
  zubereitung: 'hackfleisch mischen patties machen braten',
  // zutaten??
  notizen: 'käse und tomaten net vergessen',
  image:
      'https://img.chefkoch-cdn.de/rezepte/452791137770019/bilder/1519646/crop-642x428/all-american-burger.jpg', // or Uint8List if image is stored as bytes
);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MealApiService _mealApiService = MealApiService();

  @override
  void initState() {
    isSearchReciepPressed.value = false;
    super.initState();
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
        builder: (context) {
          return DraggableScrollableSheet(
            initialChildSize: 0.6,
            minChildSize: 0.4,
            maxChildSize: 0.9,
            expand: false,
            builder: (BuildContext context, ScrollController scrollController) {
              return SingleChildScrollView(
                controller: scrollController,
                child: RezeptKarte(rezept: rezept),
              );
            },
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: isSearchReciepPressed,
      builder: (context, value, _) {
        if (isSearchReciepPressed.value) {
          return SearchReciepe(reciepeList: recipes);
        }
        return homePageRecieps(context);
      },
    );
  }

  Widget homePageRecieps(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          ItemCarousel<Recipe>(
            title: 'Klassiker',
            items: recipes,
            onItemClicked: (itemName) {
              final recipe =
                  recipes.firstWhere((recipe) => recipe.name == itemName);
              _onItemClicked(context, recipe);
            },
          ),
          ItemCarousel<Recipe>(
            title: 'Vegane Woche',
            items: recipes,
            onItemClicked: (itemName) {
              final recipe =
                  recipes.firstWhere((recipe) => recipe.name == itemName);
              _onItemClicked(context, recipe);
            },
          ),
          ItemCarousel<Recipe>(
            title: 'Dessert',
            items: recipes,
            onItemClicked: (itemName) {
              final recipe =
                  recipes.firstWhere((recipe) => recipe.name == itemName);
              _onItemClicked(context, recipe);
            },
          ),
        ],
      ),
    );
  }
}
