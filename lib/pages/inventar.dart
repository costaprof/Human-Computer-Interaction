import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart'; // Import the package
import 'package:was_essen/models/rezept.dart';
import 'package:was_essen/models/types.dart';
import 'package:was_essen/services/my_food_db.dart';
import 'package:was_essen/widgets/item_carousel.dart';
import 'package:was_essen/pages/refrigerator_scanner/scanner.dart';
import 'package:was_essen/widgets/item_list.dart';
import 'package:was_essen/widgets/zutaten_hinzufuegen_bottom_sheet.dart';
import '../../models/list_zutat.dart';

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
  List<ListZutat> inventoryItems = [
    ListZutat(
        zutatID: 0,
        listID: 0,
        name: 'Milk',
        erledigt: false,
        menge: 2,
        einheit: 'liter'),
    ListZutat(
        zutatID: 0,
        listID: 0,
        name: 'Eier',
        erledigt: false,
        menge: 2,
        einheit: ''),
    ListZutat(
        zutatID: 0,
        listID: 0,
        name: 'Cheese',
        erledigt: false,
        menge: 2,
        einheit: ''),
    ListZutat(
        zutatID: 0,
        listID: 0,
        name: 'Butter',
        erledigt: true,
        menge: 2,
        einheit: ''),
    ListZutat(
        zutatID: 0,
        listID: 0,
        name: 'Rice',
        erledigt: false,
        menge: 2,
        einheit: 'gramm'),
    ListZutat(
        zutatID: 0,
        listID: 0,
        name: 'Banana',
        erledigt: false,
        menge: 2,
        einheit: 'pieces'),
  ];

  List<Rezept> recipes = [];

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

  void _removeItem(ListZutat item) {
    setState(() {
      inventoryItems.remove(item);
      _fetchAndLogRecipes();
    });
  }

  void _updateItem(ListZutat updatedItem, bool? erledigt) {
    setState(() {
      int index =
          inventoryItems.indexWhere((item) => item.name == updatedItem.name);
      if (index != -1) {
        inventoryItems[index].erledigt =
            erledigt ?? inventoryItems[index].erledigt;
        _fetchAndLogRecipes();
      }
    });
  }

  void _addItem(ListZutat newItem) {
    setState(() {
      inventoryItems.add(newItem);
      _fetchAndLogRecipes(); // Fetch and log recipes after adding an item
    });
  }

  void _handleAddItem() {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (BuildContext bc) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: ZutatHinzufuegenBottomSheet(
              onAddItem: (String name, double menge) {
            _addItem(ListZutat(
                listID: 0,
                zutatID: 0,
                name: name,
                erledigt: false,
                menge: menge,
                einheit: ''));
          }),
        );
      },
    );
  }

  void _handleOpenScanner() {
    // Define another action here
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => const RefrigeratorScannerPage()));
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
