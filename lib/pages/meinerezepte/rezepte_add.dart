import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:was_essen/list_extension.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:was_essen/main.dart';
import 'package:was_essen/models/rezept.dart';
import 'package:was_essen/models/rezept_zutat.dart';

import '../../DatenDb/datendb.dart';
import '../../models/zutat.dart';

class AddRezeptScreen extends StatefulWidget {
  final Rezept? rezept;

  const AddRezeptScreen({super.key, this.rezept});

  @override
  _AddRezeptScreenState createState() => _AddRezeptScreenState();
}

class _AddRezeptScreenState extends State<AddRezeptScreen> {
  File? _imageFile;
  final List<RezeptZutat> _zutaten = [];
  final _zutatFormKey = GlobalKey<FormState>();
  final _rezeptFormKey = GlobalKey<FormState>();
  String name = '';
  String _einheit = '';
  double menge = 0;
  String _zubereitung = '';
  String _notizen = '';
  final List<Map<String, dynamic>> _allrezepte = [];
  final TextEditingController _rezeptNameController = TextEditingController();
  final TextEditingController _zutatNameController = TextEditingController();
  final TextEditingController _mengeController = TextEditingController();
  final TextEditingController _einheitController = TextEditingController();
  final TextEditingController _zubereitungController = TextEditingController();
  final TextEditingController _notizenController = TextEditingController();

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

  @override
  void initState() {
    super.initState();
    if (widget.rezept != null) {
      final rezept = widget.rezept!;
      name = rezept.name;
      _zubereitung = rezept.zubereitung;
      _notizen = rezept.notizen;
      _zutaten.addAll(rezept.zutaten);
      _rezeptNameController.text = rezept.name;
      _zubereitungController.text = rezept.zubereitung;
      _notizenController.text = rezept.notizen;
    }
  }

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
    if (_zutatFormKey.currentState!.validate()) {
      _zutatFormKey.currentState!.save();
      // Check if a Zutat with the same name already exists
      RezeptZutat? existingZutat = _zutaten
          .firstWhereOrNull((z) => z.name.toLowerCase() == name.toLowerCase());

      if (existingZutat != null) {
        // If it does, add the amounts together
        RezeptZutat existingZutat1 = existingZutat;
        setState(() {
          //existingZutat1.anzahl += _menge;
        });
      } else {
        // If it doesn't, add the Zutat to the list as before
        setState(() {
          _zutaten.add(RezeptZutat(
              zutatID: -1, name: name, anzahl: menge, einheit: _einheit));
        });
      }

      _zutatNameController.clear();
      _mengeController.clear();
      _einheitController.clear();
    }
  }

  addRezept(DatenDb datendb) async {
    if (_imageFile != null) {
      Uint8List data = _imageFile!.readAsBytesSync();
      await datendb.addRezept(
          name: name,
          zubereitung: _zubereitung,
          notizen: _notizen,
          image: data);
    } else {
      await datendb.addRezept(
          name: name, zubereitung: _zubereitung, notizen: _notizen);
    }
  }

  void saveRezept(DatenDb datendb) async {
    if (_rezeptFormKey.currentState!.validate()) {
      _rezeptFormKey.currentState!.save();
      await addRezept(datendb);

      _rezeptNameController.clear();
      _mengeController.clear();
      _einheitController.clear();
      _zubereitungController.clear();
      _notizenController.clear();
      _zutaten.clear();
      _imageFile = null;

      // Navigate back  main screen
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const WasSollIchEssen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    var datendb = context.watch<DatenDb>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.rezept != null ? 'Rezept bearbeiten' : 'Rezept erstellen'),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Form(
            key: _rezeptFormKey,
            child: Column(
              children: <Widget>[
                Column(
                  children: [
                    Container(
                      width: 450.0,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10.0, vertical: 5),
                      child: TextFormField(
                        controller: _rezeptNameController,
                        maxLines: 1,
                        decoration: const InputDecoration(
                          labelText: 'Rezept Name',
                          border: OutlineInputBorder(),
                        ),
                        onSaved: (value) {
                          name = value!;
                        },
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please enter a name';
                          }
                          return null;
                        },
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: ElevatedButton(
                        onPressed: pickImage,
                        child: const Text('Upload Image'),
                      ),
                    ),
                    if (_imageFile != null) Image.file(_imageFile!),
                    Container(
                      width: 450.0,
                      padding: const EdgeInsets.all(10.0),
                      child: TextFormField(
                        controller: _zubereitungController,
                        maxLines: null,
                        keyboardType: TextInputType.multiline,
                        decoration: const InputDecoration(
                          labelText: 'Zubereitung',
                          border: OutlineInputBorder(),
                        ),
                        onSaved: (value) {
                          _zubereitung = value!;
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
                      width: 450.0,
                      padding: const EdgeInsets.all(10.0),
                      child: TextFormField(
                        controller: _notizenController,
                        decoration: const InputDecoration(
                          labelText: 'Notizen',
                          border: OutlineInputBorder(),
                        ),
                        onSaved: (value) {
                          _notizen = value!;
                        },
                      ),
                    ),
                  ],
                ),
                Form(
                  key: _zutatFormKey,
                  child: Column(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 30.0, vertical: 10),
                        child: TextFormField(
                          controller: _zutatNameController,
                          decoration: const InputDecoration(
                            labelText: 'Zutat',
                            border: OutlineInputBorder(),
                          ),
                          onSaved: (value) {
                            name = value!;
                          },
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Bitte geben Sie eine Bezeichnung ein';
                            }
                            if (RegExp(r'^\d+$').hasMatch(value)) {
                              return 'Bitte geben Sie einen Buchstaben an';
                            }
                            return null;
                          },
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 30.0, vertical: 10),
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            labelText: 'Einheit',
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
                              return 'Bitte wählen Sie eine Einheit aus';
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
                  scrollDirection: Axis.horizontal,
                  child: Card(
                    margin: const EdgeInsets.all(8.0),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: DataTable(
                        columnSpacing: 10,
                        columns: const <DataColumn>[
                          DataColumn(
                            label: Text('Name'),
                          ),
                          DataColumn(
                            label: Text('Menge'),
                          ),
                          DataColumn(
                            label: Text('Einheit'),
                          ),
                          DataColumn(
                            label: Text(''),
                          ),
                        ],
                        rows: _zutaten
                            .map((zutat) => DataRow(
                                  cells: <DataCell>[
                                    DataCell(Text(zutat.name)),
                                    const DataCell(Center(
                                        child: Text(
                                            '' /*zutat.menge.toString()*/))),
                                    DataCell(
                                      Text(zutat.einheit),
                                    ),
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
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          saveRezept(datendb);
        },
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        child: const Text('Save'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
