import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart'; // Import the package
import 'package:was_essen/models/types.dart';
import 'package:was_essen/services/my_food_db.dart';
import 'package:was_essen/widgets/item_carousel.dart';
import 'package:was_essen/widgets/item_list.dart';
import 'package:was_essen/widgets/zutaten_hinzufuegen_bottom_sheet.dart';
import '../../models/zutat.dart';

class Inventar extends StatelessWidget {
  const Inventar({super.key});

  @override
  Widget build(BuildContext context) {
    return const InventarList();
  }
}

class InventarList extends StatefulWidget {
  const InventarList({super.key});

  @override
  State<InventarList> createState() => InventarState();
}

class InventarState extends State<InventarList> {
  List<Zutat> inventoryItems = [
    Zutat(name: 'Tomato', erledigt: false, menge: 2, einheit: 'liter'),
    Zutat(name: 'Lettuce', erledigt: false, menge: 0),
    Zutat(name: 'Eggs', erledigt: false, menge: 0),
    Zutat(name: 'Chocolate', erledigt: true, menge: 1, einheit: 'bar'),
    Zutat(name: 'Butter', erledigt: true, menge: 0),
    Zutat(name: 'Apfel', erledigt: false, menge: 0),
    Zutat(name: 'Bananen', erledigt: false, menge: 0),
  ];

  List<DisplayableItem> recipes = [];

  @override
  void initState() {
    super.initState();
    _fetchAndLogRecipes();
  }

  void _fetchAndLogRecipes() async {
    List<String> ingredientNames =
        inventoryItems.map((item) => item.name).toList();
    MealApiService apiService = MealApiService();

    try {
      var response = await apiService.filterByIngredients(ingredientNames);
      if (response != null && response['meals'] != null) {
        setState(() {
          recipes = response['meals']
              .map<Recipe>((meal) => Recipe.fromJson(meal))
              .toList();
        });
        print('Recipes: ${response['meals']}');
      } else {
        print('No recipes found with the current ingredients.');
      }
    } catch (e) {
      print('Error fetching recipes: $e');
    }
  }

  void _removeItem(Zutat item) {
    setState(() {
      inventoryItems.remove(item);
      _fetchAndLogRecipes();
    });
  }

  void _updateItem(Zutat updatedItem, bool? erledigt) {
    setState(() {
      int index =
          inventoryItems.indexWhere((item) => item.name == updatedItem.name);
      if (index != -1) {
        inventoryItems[index].erledigt =
            erledigt ?? inventoryItems[index].erledigt;
        _fetchAndLogRecipes(); // Fetch and log recipes after updating an item
      }
    });
  }

  void _addItem(Zutat newItem) {
    setState(() {
      inventoryItems.add(newItem);
      _fetchAndLogRecipes(); // Fetch and log recipes after adding an item
    });
  }

  void _handleAddItem() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext bc) {
        return ZutatHinzufuegenBottomSheet(
          onAddItem: (String name, int menge) {
            _addItem(
                Zutat(name: name, erledigt: false, menge: menge.toDouble()));
          },
        );
      },
    );
  }

  void _handleOpenScanner() {
    // Define another action here
    print('todo');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            ItemList(
              items: inventoryItems,
              onItemChanged: _updateItem,
              onItemDeleted: _removeItem,
              listKey: GlobalKey<AnimatedListState>(),
            ),
            ItemCarousel(
              title: 'Recipes with current ingredients',
              items: recipes,
              onItemClicked: (String name) {
                // Handle item click, e.g., navigate to recipe details
                print('Recipe clicked: $name');
              },
            ),
          ],
        ),
      ),
      floatingActionButton: SpeedDial(
        animatedIcon: AnimatedIcons.menu_close,
        children: [
          SpeedDialChild(
            child: const Icon(Icons.add),
            label: 'Zutaten hinzufügen',
            onTap: _handleAddItem,
          ),
          SpeedDialChild(
            child: const Icon(Icons.camera_alt_outlined),
            label: 'Kühlschrankscanner',
            onTap: _handleOpenScanner,
          ),
        ],
      ),
    );
  }
}
