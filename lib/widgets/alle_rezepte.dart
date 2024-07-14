import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../DatenDb/datendb.dart';
import '../models/rezept.dart';
import '../widgets/rezept_karte.dart';
import '../widgets/rezepte_add.dart';

class AlleRezepte extends StatefulWidget {

  const AlleRezepte({super.key});

  @override
  State<AlleRezepte> createState() => _AlleRezepteState();
}

class _AlleRezepteState extends State<AlleRezepte> {
  List<Rezept> _foundRezepte = [];
  List<Rezept> rezepte = [];
  String suchbegriff = "";

  @override
  void initState() {
    super.initState();
  }

  void _runFilter(String enteredKeyword, DatenDb datendb) {
    List<Rezept> results = [];
    List<Rezept> dbRezept = datendb.rezepte;
    if (!listEquals(rezepte, dbRezept)) {
      rezepte = dbRezept;
    }
    if (enteredKeyword.isEmpty) {
      results = rezepte;
    } else {
      results = rezepte
          .where((rezept) =>
              rezept.name.toLowerCase().contains(enteredKeyword.toLowerCase()))
          .toList();
    }
    setState(() {
      _foundRezepte = results;
    });
  }

  void _onItemClicked(BuildContext context, Rezept rezept) {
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

  void deleteRezept(int index, DatenDb datendb, BuildContext context) {
    int recipeId = _foundRezepte.elementAt(index).id;
    datendb.deleteFromRezepte(id: recipeId);
    datendb.deleteRezeptZutaten(rezeptID: recipeId);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Recipe deleted successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    var datendb = context.watch<DatenDb>();
    _runFilter(suchbegriff, datendb);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alle Rezepte'),
        leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () {Navigator.of(context).pop();}),
      ),
      body: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              TextField(
                onChanged: (value) {
                  suchbegriff = value;
                  _runFilter(value, datendb);
                },
                decoration: const InputDecoration(
                    labelText: 'Search', suffixIcon: Icon(Icons.search)),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _foundRezepte.length,
                  itemBuilder: (context, index) => Card(
                    key: ValueKey(_foundRezepte.elementAt(index).id),
                    color: Colors.blue[600],
                    elevation: 4,
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    child: ListTile(
                      leading: _foundRezepte.elementAt(index).image,
                      title: Text(
                        _foundRezepte.elementAt(index).name,
                        style:
                            const TextStyle(fontSize: 24, color: Colors.white),
                      ),
                      subtitle: _foundRezepte
                          .elementAt(index)
                          .getBewertungSterne(
                              textColor: Colors.white,
                              text1: "",
                              text2: "",
                              iconColor: Colors.yellow,
                              iconSize: 20),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          deleteRezept(index, datendb, context);
                        },
                      ),
                      onTap: () {
                        _onItemClicked(context, _foundRezepte.elementAt(index));
                      },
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
            MaterialPageRoute(builder: (context) => const AddRezeptScreen()),
          );
        },
        backgroundColor: Colors.blue[600],
        child: const Icon(Icons.add),
      ),
    );
  }
}
