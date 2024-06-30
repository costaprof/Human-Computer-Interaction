import 'package:flutter/material.dart';
import 'package:was_essen/models/rezept.dart';
import 'package:was_essen/models/zutat.dart';
import './rezepte_add.dart';

class MeineRezepte extends StatefulWidget {
  const MeineRezepte({Key? key}) : super(key: key);

  @override
  _MeineRezepteState createState() => _MeineRezepteState();
}

class _MeineRezepteState extends State<MeineRezepte> {
  List<Map<String, dynamic>> _allrezepte = [];
  List<Map<String, dynamic>> _foundrezepte = [];

  @override
  void initState() {
    super.initState();

    // Define Zutat objects for each ingredient
    Zutat bun = Zutat(name: 'Bun', menge: 2, einheit: 'pieces', erledigt: true);
    Zutat beef =
        Zutat(name: 'Beef', menge: 1, einheit: 'piece', erledigt: true);
    Zutat cheese =
        Zutat(name: 'Cheese', menge: 1, einheit: 'slice', erledigt: true);

    Zutat dough =
        Zutat(name: 'Dough', menge: 1, einheit: 'piece', erledigt: true);
    Zutat tomatoSauce =
        Zutat(name: 'Tomato Sauce', menge: 1, einheit: 'cup', erledigt: true);
    Zutat mozzarella =
        Zutat(name: 'Mozzarella', menge: 1, einheit: 'cup', erledigt: true);

    Zutat chicken =
        Zutat(name: 'Chicken', menge: 1, einheit: 'piece', erledigt: true);
    Zutat curryPowder =
        Zutat(name: 'Curry Powder', menge: 1, einheit: 'tbsp', erledigt: true);
    Zutat rice = Zutat(name: 'Rice', menge: 1, einheit: 'cup', erledigt: true);

    // Define Rezept objects for each recipe
    Rezept burger = Rezept(
        name: 'Burger',
        imagePath: 'assets/burger.png',
        zutaten: [bun],
        zubereitung: 'Cook the beef and put it between the buns with cheese.',
        notizen: 'Delicious with ketchup.');
    Rezept pizza = Rezept(
        imagePath: 'assets/pizza.png',
        name: 'Pizza',
        zutaten: [dough, tomatoSauce, mozzarella],
        zubereitung:
            'Spread the sauce on the dough and sprinkle with cheese. Bake until golden.',
        notizen: 'Add your favorite toppings.');
    Rezept chickenCurry = Rezept(
        imagePath: 'assets/chicken_curry.png',
        name: 'Chicken Curry',
        zutaten: [chicken, curryPowder, rice],
        zubereitung: 'Cook the chicken with curry powder and serve with rice.',
        notizen: 'Spicy and flavorful.');

    // Add the Rezept objects to the _allrezepte list
    _allrezepte = [
      {'id': 1, 'name': burger.getName, 'bewertung': 5, 'rezept': burger},
      {'id': 2, 'name': pizza.getName, 'bewertung': 4, 'rezept': pizza},
      {
        'id': 3,
        'name': chickenCurry.getName,
        'bewertung': 3,
        'rezept': chickenCurry
      },
    ];

    _foundrezepte = _allrezepte;
  }

  void _runFilter(String enteredKeyword) {
    List<Map<String, dynamic>> results = [];
    if (enteredKeyword.isEmpty) {
      results = _allrezepte;
    } else {
      results = _allrezepte
          .where((rezept) => rezept['name']
              .toString()
              .toLowerCase()
              .contains(enteredKeyword.toLowerCase()))
          .toList();
    }
    setState(() {
      _foundrezepte = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              TextField(
                onChanged: (value) => _runFilter(value),
                decoration: InputDecoration(
                    labelText: 'Search', suffixIcon: Icon(Icons.search)),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _foundrezepte.length,
                  itemBuilder: (context, index) => Card(
                    key: ValueKey(_foundrezepte[index]['id']),
                    color: Colors.blue[600],
                    elevation: 4,
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    child: ListTile(
                      leading: Image(
                          image: AssetImage(_foundrezepte[index]['rezept']
                              .getImagePath)), // Use AssetImage here
                      title: Text(_foundrezepte[index]['name'],
                          style: const TextStyle(
                              fontSize: 24, color: Colors.white)),
                      subtitle: Text(
                        _foundrezepte[index]['bewertung'].toString(),
                        style:
                            const TextStyle(fontSize: 24, color: Colors.white),
                      ),
                      trailing: const Icon(Icons.more_vert),
                      onTap: () {},
                    ),
                  ),
                ),
              ),
            ],
          )),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddRezeptScreen()),
          );
        },
        backgroundColor: Colors.blue[600],
        child: const Icon(Icons.add),
      ),
    );
  }
}
