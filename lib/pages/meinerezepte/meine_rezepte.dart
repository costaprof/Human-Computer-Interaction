import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';


import '../../DatenDb/datendb.dart';
import '../../models/rezept.dart';
import '../../widgets/rezept_karte.dart';
import './rezepte_add.dart';

class MeineRezepte extends StatefulWidget {
  const MeineRezepte({super.key});

  @override
  State<MeineRezepte> createState() => _MeineRezepteState();
}

class _MeineRezepteState extends State<MeineRezepte> {
  List<Rezept> _foundRezepte = [];
  List<Rezept> rezepte = [];
  String suchbegriff = "";
  // List<Rezept> _alleRezepte = [];

  @override
  void initState() {
    super.initState();
  }

  void _runFilter(String enteredKeyword, DatenDb datendb) {
    List<Rezept> results = [];
    if(rezepte.length != datendb.rezepte.length){
      rezepte = datendb.rezepte;
    }
    if (enteredKeyword.isEmpty) {
      results = rezepte;
    } else {
      results = rezepte
          .where((rezept) =>
              rezept.name
                  .toLowerCase()
                  .contains(enteredKeyword.toLowerCase()))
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

  @override
  Widget build(BuildContext context) {
    var datendb = context.watch<DatenDb>();
    _runFilter(suchbegriff, datendb);
    return Scaffold(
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
                    child:
                    ListTile(
                      leading: _foundRezepte.elementAt(index).image,
                      title: Text(
                        _foundRezepte.elementAt(index).name,
                        style: const TextStyle(fontSize: 24, color: Colors.white),
                      ),
                      subtitle: Row(
                        children: [
                          Text(
                            _foundRezepte.elementAt(index).bewertung.toString(),
                            style: const TextStyle(fontSize: 24, color: Colors.white),
                          ),
                          SizedBox(width: 4),
                          RatingBarIndicator(
                            rating: _foundRezepte.elementAt(index).bewertung.toDouble(),
                            itemBuilder: (context, index) => Icon(
                              Icons.star,
                              color: Colors.amber,
                            ),
                            itemSize: 20.0,
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          var recipeId = _foundRezepte.elementAt(index).id;
                          datendb.deleteRecipeById(recipeId);
                          setState(() {
                            _foundRezepte.removeAt(index);
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Recipe deleted successfully')),
                          );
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
