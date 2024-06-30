import 'package:flutter/material.dart';
import 'package:was_essen/Zutat.dart';
import 'package:was_essen/Rezept.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:was_essen/list_extension.dart';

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
    Rezept burger = Rezept(
        'assets/burger.png',
        'Burger',
        [bun, beef, cheese],
        'Cook the beef and put it between the buns with cheese.',
        'Delicious with ketchup.');
    Rezept pizza = Rezept(
        'assets/pizza.png',
        'Pizza',
        [dough, tomatoSauce, mozzarella],
        'Spread the sauce on the dough and sprinkle with cheese. Bake until golden.',
        'Add your favorite toppings.');
    Rezept chickenCurry = Rezept(
        'assets/chicken_curry.png',
        'Chicken Curry',
        [chicken, curryPowder, rice],
        'Cook the chicken with curry powder and serve with rice.',
        'Spicy and flavorful.');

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

class AddRezeptScreen extends StatefulWidget {
  @override
  _AddRezeptScreenState createState() => _AddRezeptScreenState();
}

class _AddRezeptScreenState extends State<AddRezeptScreen> {
  File? _imageFile;
  List<Zutat> _zutaten = [];
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  double _menge = 0.0;
  String _einheit = '';
  String _zubereitung = '';
  String _notizen = '';
  List<Map<String, dynamic>> _allrezepte = [];
  final TextEditingController _zubereitungController = TextEditingController();
  final TextEditingController _notizenController = TextEditingController();
  Future pickImage() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );

    if (result != null) {
      setState(() {
        _imageFile = File(result.files.single.path!);
      });
    }
  }

  void addZutat() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      // Check if a Zutat with the same name already exists
      var existingZutat = _zutaten
          .firstWhereOrNull((z) => z.name.toLowerCase() == _name.toLowerCase());

      if (existingZutat != null) {
        // If it does, add the amounts together
        setState(() {
          existingZutat.menge += _menge;
        });
      } else {
        // If it doesn't, add the Zutat to the list as before
        setState(() {
          _zutaten.add(Zutat(_name, _menge, _einheit, true));
        });
      }

      _nameController.clear();
      _mengeController.clear();
      _einheitController.clear();
    }
  }

  void saveRezept() {
    _formKey.currentState!.save();

    // Create a new Rezept object
    Rezept newRezept = Rezept(
      _imageFile!.path, // Image path
      _name, // Name
      _zutaten, // Zutaten
      _zubereitung, // Zubereitung
      _notizen, // Notizen
    );

    // Add the new Rezept to the _allrezepte list
    bool saveSuccessful = false;
    try {
      setState(() {
        _allrezepte.add({
          'id': _allrezepte.length + 1,
          'name': newRezept.getName,
          'bewertung': 5,
          'rezept': newRezept
        });
        saveSuccessful = true;
      });
    } catch (e) {
      saveSuccessful = false;
    }

    // Clear the form
    _nameController.clear();
    _mengeController.clear();
    _einheitController.clear();
    _zubereitungController.clear();
    _notizenController.clear();
    _zutaten.clear();
    _imageFile = null;

    // Show a SnackBar with a success message
    if (saveSuccessful) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Rezept saved successfully!'),
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save Rezept!'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add a new Rezept'),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: <Widget>[
              Container(
                width: 450.0, // Set the width of the Container
                padding: EdgeInsets.all(10.0),
                child: TextFormField(
                  maxLines: 1,
                  maxLength: 30,
                  decoration: InputDecoration(
                    labelText: 'Rezept Name',
                    border:
                        OutlineInputBorder(), // Add a border to the input field
                  ),
                  onSaved: (value) {
                    _name = value!;
                  },
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter a name';
                    }
                    return null;
                  },
                ),
              ),
              ElevatedButton(
                onPressed: pickImage,
                child: Text('Upload Image'),
              ),
              if (_imageFile != null) Image.file(_imageFile!),
              Form(
                key: _formKey,
                child: Column(
                  children: <Widget>[
                    Container(
                      width: 200.0, // Set the width of the Container
                      padding: EdgeInsets.all(10.0),
                      child: TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Zutat',
                          border:
                              OutlineInputBorder(), // Add a border to the input field
                        ),
                        onSaved: (value) {
                          _name = value!;
                        },
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please enter a name';
                          }
                          if (RegExp(r'^\d+$').hasMatch(value)) {
                            return 'Please enter a non-integer value';
                          }
                          return null;
                        },
                      ),
                    ),
                    Container(
                      width: 200.0, // Set the width of the Container
                      padding: EdgeInsets.all(10.0),
                      child: TextFormField(
                        controller: _mengeController,
                        decoration: InputDecoration(
                          labelText: 'Amount',
                          border:
                              OutlineInputBorder(), // Add a border to the input field
                        ),
                        onSaved: (value) {
                          double? parsedValue = double.tryParse(value!);
                          if (parsedValue != null) {
                            _menge = parsedValue;
                            print('Saved value: $_menge'); // Add this line
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Invalid input: Please enter a valid number'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please enter an amount';
                          }
                          if (!RegExp(r'^\d+(\.\d+)?([eE][+]?\d+)?$')
                              .hasMatch(value)) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                    ),
                    Container(
                      width: 200.0, // Set the width of the Container
                      padding: EdgeInsets.all(10.0),
                      child: DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: 'Unit',
                          border: OutlineInputBorder(),
                        ),
                        items: _units.map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _einheit = newValue!;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select a unit';
                          }
                          return null;
                        },
                      ),
                    ),
                    ElevatedButton(
                      onPressed: addZutat,
                      child: Text('Add Zutat'),
                    ),
                  ],
                ),
              ),
              SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: Card(
                    margin: const EdgeInsets.all(8.0),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: DataTable(
                        columns: const <DataColumn>[
                          DataColumn(
                            label: Text('Name'),
                          ),
                          DataColumn(
                            label: Text('Amount'),
                          ),
                          DataColumn(
                            label: Text('Unit'),
                          ),
                          DataColumn(
                            label: Text(''),
                          ),
                        ],
                        rows: _zutaten
                            .map((zutat) => DataRow(
                                  cells: <DataCell>[
                                    DataCell(Text(zutat.name)),
                                    DataCell(Center(
                                        child: Text(zutat.menge.toString()))),
                                    DataCell(
                                        Center(child: Text(zutat.einheit))),
                                    DataCell(
                                      IconButton(
                                        icon: Icon(Icons.delete),
                                        onPressed: () {
                                          setState(() {
                                            _zutaten.remove(zutat);
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ))
                            .toList(),
                      ),
                    ),
                  )),
              Container(
                width: 450.0, // Set the width of the Container
                padding: EdgeInsets.all(10.0),
                child: TextFormField(
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  decoration: InputDecoration(
                    labelText: 'Zubereitung',
                    border:
                        OutlineInputBorder(), // Add a border to the input field
                  ),
                  onSaved: (value) {
                    // Save the value to the Zubereitung attribute of the Rezept
                  },
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter a Zubereitung';
                    }
                    return null;
                  },
                ),
              ),
              Container(
                width: 450.0, // Set the width of the Container
                padding: EdgeInsets.all(10.0),
                child: TextFormField(
                  maxLines: 1,
                  maxLength: 50,
                  decoration: InputDecoration(
                    labelText: 'Notizen',
                    border:
                        OutlineInputBorder(), // Add a border to the input field
                  ),
                  onSaved: (value) {
                    // Save the value to the Notizen attribute of the Rezept
                  },
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter a Notizen';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: saveRezept,
        child: Text('Save'),
        backgroundColor: Colors.white,
        foregroundColor:
            Colors.black, // Set the text color to black for visibility
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

final _nameController = TextEditingController();
final _mengeController = TextEditingController();
final _einheitController = TextEditingController();
List<String> _units = [
  'teaspoon',
  'tablespoon',
  'cup',
  'ounce',
  'pound',
  'piece',
  'pinch',
  'dash',
  'milliliter',
  'liter',
  'gram',
  'kilogram'
];
