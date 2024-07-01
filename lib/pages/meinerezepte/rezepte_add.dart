import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:was_essen/models/rezept.dart';
import 'dart:io';
import 'package:was_essen/list_extension.dart';
import 'package:was_essen/models/zutat.dart';

class AddRezeptScreen extends StatefulWidget {
  const AddRezeptScreen({super.key});

  @override
  _AddRezeptScreenState createState() => _AddRezeptScreenState();
}

class _AddRezeptScreenState extends State<AddRezeptScreen> {
  File? _imageFile;
  final List<Zutat> _zutaten = [];
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  double _menge = 0.0;
  String _einheit = '';
  final String _zubereitung = '';
  final String _notizen = '';
  final List<Map<String, dynamic>> _allrezepte = [];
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
          _zutaten.add(Zutat(
              name: _name, menge: _menge, einheit: _einheit, erledigt: true));
        });
      }

      _nameController.clear();
      _mengeController.clear();
      _einheitController.clear();
    }
  }

  // void saveRezept() {
  //   _formKey.currentState!.save();
  //
  //   // Create a new Rezept object
  //   Rezept newRezept = Rezept(
  //     imagePath: _imageFile!.path,
  //     name: _name,
  //     zutaten: _zutaten,
  //     zubereitung: _zubereitung,
  //     notizen: _notizen,
  //   );
  //
  //   // Add the new Rezept to the _allrezepte list
  //   bool saveSuccessful = false;
  //   try {
  //     setState(() {
  //       _allrezepte.add({
  //         'id': _allrezepte.length + 1,
  //         'name': newRezept.getName,
  //         'bewertung': 5,
  //         'rezept': newRezept
  //       });
  //       saveSuccessful = true;
  //     });
  //   } catch (e) {
  //     saveSuccessful = false;
  //   }
  //
  //   // Clear the form
  //   _nameController.clear();
  //   _mengeController.clear();
  //   _einheitController.clear();
  //   _zubereitungController.clear();
  //   _notizenController.clear();
  //   _zutaten.clear();
  //   _imageFile = null;
  //
  //   // Show a SnackBar with a success message
  //   if (saveSuccessful) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text('Rezept saved successfully!'),
  //         duration: Duration(seconds: 2),
  //       ),
  //     );
  //   } else {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text('Failed to save Rezept!'),
  //         duration: Duration(seconds: 2),
  //       ),
  //     );
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add a new Rezept'),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: <Widget>[
              Container(
                width: 450.0, // Set the width of the Container
                padding: const EdgeInsets.all(10.0),
                child: TextFormField(
                  maxLines: 1,
                  maxLength: 30,
                  decoration: const InputDecoration(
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
                child: const Text('Upload Image'),
              ),
              if (_imageFile != null) Image.file(_imageFile!),
              Form(
                key: _formKey,
                child: Column(
                  children: <Widget>[
                    Container(
                      width: 200.0, // Set the width of the Container
                      padding: const EdgeInsets.all(10.0),
                      child: TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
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
                      padding: const EdgeInsets.all(10.0),
                      child: TextFormField(
                        keyboardType: TextInputType.number,
                        controller: _mengeController,
                        decoration: const InputDecoration(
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
                              const SnackBar(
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
                      padding: const EdgeInsets.all(10.0),
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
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
                      child: const Text('Add Zutat'),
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
                                        icon: const Icon(Icons.delete),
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
                padding: const EdgeInsets.all(10.0),
                child: TextFormField(
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  decoration: const InputDecoration(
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
                padding: const EdgeInsets.all(10.0),
                child: TextFormField(
                  maxLines: 1,
                  maxLength: 50,
                  decoration: const InputDecoration(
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
        onPressed: () {}/*saveRezept*/,
        backgroundColor: Colors.white,
        foregroundColor:
            Colors.black,
        child: const Text('Save'), // Set the text color to black for visibility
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
