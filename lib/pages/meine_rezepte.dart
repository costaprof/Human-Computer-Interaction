import 'package:flutter/material.dart';
import 'package:was_essen/Zutat.dart';
import 'package:was_essen/Rezept.dart';
import 'package:image_picker/image_picker.dart';


class MeineRezepte extends StatefulWidget {
  const MeineRezepte({Key? key}) : super(key: key);

  @override
  _MeineRezepteState createState() => _MeineRezepteState();
}

class _MeineRezepteState extends State<MeineRezepte> {
  List<Map<String, dynamic>> _allrezepte = [];
  List<Map<String, dynamic>> _foundrezepte = [];

  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _imagePath = '';
  String _zutaten = '';
  String _preparationSteps = '';
  String _notizen = '';
  @override
  void initState() {
    super.initState();

    // Define Zutat objects for each ingredient
    Zutat bun = Zutat('Bun', 2, 'pieces', true);
    Zutat beef = Zutat('Beef', 1, 'piece', true);
    Zutat cheese = Zutat('Cheese', 1, 'slice', true);

    Zutat dough = Zutat('Dough', 1, 'piece', true);
    Zutat tomatoSauce = Zutat('Tomato Sauce', 1, 'cup', true);
    Zutat mozzarella = Zutat('Mozzarella', 1, 'cup', true);

    Zutat chicken = Zutat('Chicken', 1, 'piece', true);
    Zutat curryPowder = Zutat('Curry Powder', 1, 'tbsp', true);
    Zutat rice = Zutat('Rice', 1, 'cup', true);

    // Define Rezept objects for each recipe
    Rezept burger = Rezept('assets/burger.png', 'Burger', [bun, beef, cheese], 'Cook the beef and put it between the buns with cheese.', 'Delicious with ketchup.');
    Rezept pizza = Rezept('assets/pizza.png', 'Pizza', [dough, tomatoSauce, mozzarella], 'Spread the sauce on the dough and sprinkle with cheese. Bake until golden.', 'Add your favorite toppings.');
    Rezept chickenCurry = Rezept('assets/chicken_curry.png', 'Chicken Curry', [chicken, curryPowder, rice], 'Cook the chicken with curry powder and serve with rice.', 'Spicy and flavorful.');

    // Add the Rezept objects to the _allrezepte list
    _allrezepte = [
      {'id': 1, 'name': burger.getName, 'bewertung': 5, 'rezept': burger},
      {'id': 2, 'name': pizza.getName, 'bewertung': 4, 'rezept': pizza},
      {'id': 3, 'name': chickenCurry.getName, 'bewertung': 3, 'rezept': chickenCurry},
    ];

    _foundrezepte = _allrezepte;
  }

  void _runFilter(String enteredKeyword) {
    List<Map<String, dynamic>> results = [];
    if (enteredKeyword.isEmpty) {
      results = _allrezepte;
    } else {
      results = _allrezepte
          .where((rezept) =>
          rezept['name'].toString().toLowerCase().contains(enteredKeyword.toLowerCase()))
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
          child: Column(children: [
            const SizedBox(height: 20),
            TextField(
              onChanged: (value) => _runFilter(value),
              decoration: InputDecoration(
                  labelText: 'Search', suffixIcon: Icon(Icons.search)
              ),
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
                    leading: Image(image: AssetImage(_foundrezepte[index]['rezept'].getImagePath)), // Use AssetImage here
                    title: Text(_foundrezepte[index]['name'],
                        style: const TextStyle(fontSize: 24, color: Colors.white)
                    ),
                    subtitle: Text(
                      _foundrezepte[index]['bewertung'].toString(),
                      style: const TextStyle(fontSize: 24, color: Colors.white),
                    ),
                    trailing: const Icon(Icons.more_vert),
                    onTap: () {},
                  ),
                ),
              ),
            ),
          ],)
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Add a new Rezept'),
                content: Form(
                  child: Column(
                    children: <Widget>[
                      TextFormField(
                        decoration: InputDecoration(labelText: 'Name'),
                        onSaved: (value) {
                          _name = value ?? '';
                        },
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          final ImagePicker _picker = ImagePicker();
                          final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                          if (image != null) {
                            _imagePath = image.path;
                          }
                        },
                        child: Text('Upload Photo'),
                      ),
                      TextFormField(
                        decoration: InputDecoration(labelText: 'Zutat Name'),
                        onSaved: (value) {
                          _zutaten = value ?? '';
                        },
                      ),
                      TextFormField(
                        decoration: InputDecoration(labelText: 'Preparation Steps'),
                        onSaved: (value) {
                          _preparationSteps = value ?? '';
                        },
                      ),
                      TextFormField(
                        decoration: InputDecoration(labelText: 'Notizen'),
                        onSaved: (value) {
                          _notizen = value ?? '';
                        },
                      ),
                    ],
                  ),
                ),
                actions: <Widget>[
                  TextButton(
                    child: Text('Cancel'),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                  TextButton(
                      child: Text('Save'),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          _formKey.currentState!.save();

                          // Create a new Rezept object
                          Rezept newRezept = Rezept(_imagePath, _name, _zutaten.split(',').map((zutat) => Zutat(zutat.trim(), 1, 'piece', true)).toList(), _preparationSteps, _notizen);
                          setState(() {
                            _allrezepte.add({
                              'id': _allrezepte.length + 1,
                              'name': newRezept.getName,
                              'bewertung': 5, // You can change this as per your requirement
                              'rezept': newRezept
                            });
                          });
                        }
                      }
                  ) // Closing parenthesis for TextButton
                ],
              );
            },
          );
        },
        backgroundColor: Colors.blue[600],
        child: const Icon(Icons.add),
      ),
    );
  }
}
