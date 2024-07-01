import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../DatenDb/datendb.dart';
import '../../models/rezept.dart';
import './rezepte_add.dart';

class MeineRezepte extends StatefulWidget {
  const MeineRezepte({super.key});

  @override
  State<MeineRezepte> createState() => _MeineRezepteState();
}

class _MeineRezepteState extends State<MeineRezepte> {
  List<Rezept> _foundRezepte = [];
  // List<Rezept> _alleRezepte = [];

  @override
  void initState() {
    super.initState();
  }

  void _runFilter(String enteredKeyword, DatenDb datendb) {
    List<Rezept> results = [];
    if (enteredKeyword.isEmpty) {
      results = datendb.rezepte;
    } else {
      results = datendb.rezepte
          .where((rezept) => rezept.name
              .toLowerCase()
              .contains(enteredKeyword.toLowerCase()))
          .toList();
    }
    setState(() {
      _foundRezepte = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    var datendb = context.watch<DatenDb>();
    _runFilter('', datendb);
    return Scaffold(
      body: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              TextField(
                onChanged: (value) => _runFilter(value, datendb),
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
                      leading: Image(
                          image: Image.memory(Uint8List.fromList(
                                  _foundRezepte.elementAt(index).image))
                              .image),
                      // AssetImage(foundRezepte[index]['rezept']
                      //     .getImagePath)), // Use AssetImage here
                      title: Text(_foundRezepte.elementAt(index).name,
                          style: const TextStyle(
                              fontSize: 24, color: Colors.white)),
                      subtitle: Text(
                        _foundRezepte.elementAt(index).bewertung.toString(),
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
            MaterialPageRoute(builder: (context) => const AddRezeptScreen()),
          );
        },
        backgroundColor: Colors.blue[600],
        child: const Icon(Icons.add),
      ),
    );
  }
}
