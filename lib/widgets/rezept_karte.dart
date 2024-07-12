import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:was_essen/pages/meinerezepte/rezepte_add.dart';

import '../DatenDb/datendb.dart';
import '../models/rezept.dart';
import '../models/rezept_zutat.dart';
import './rezept_karte_button.dart';

Uint8List placeholderImg = Uint8List(5);

// class RezeptKarte extends StatelessWidget {
class RezeptKarte extends StatefulWidget {
  final Rezept? rezept;
  final ScrollController? scrollController;

  const RezeptKarte({super.key, this.rezept, this.scrollController});

  @override
  RezeptKarteState createState() => RezeptKarteState();
}

class RezeptKarteState extends State<RezeptKarte> {
  Rezept rezept = Rezept(
      id: -1,
      name: "name",
      bewertung: -1,
      zubereitung: "zubereitung",
      notizen: "notizen",
      zutaten: [],
      image: Image.memory(Uint8List(0)));
  bool updated = false;
  Image image1 = Image.asset('assets/no-image-available.jpg');
  List<RezeptZutat> zutaten = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  void _printZutaten(List<RezeptZutat> zutaten) {
    zutaten.forEach((zutat) {
      print(
          'Name: ${zutat.name}, Menge: ${zutat.anzahl}, Einheit: ${zutat.einheit}');
    });
  }

  Future<void> _navigateAndDisplaySelection(BuildContext context) async {
    rezept = await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => AddRezeptScreen(rezept: rezept))
    );
    setState(() {
      rezept;

    });
  }

  @override
  Widget build(BuildContext context) {
    var datendb = context.watch<DatenDb>();

        // setState(() {rezept = datendb.rezeptById;});

    // } else {
    if(!updated){
      setState(() {rezept = widget.rezept!;});
    }
    // if (image1 != rezept.image) {
    //   image1 = rezept.image;
    // }
    zutaten = rezept.zutaten;
    return Card(
        margin: const EdgeInsets.all(16.0),
    shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12.0),
    ),
    elevation: 8.0,
    child:
    Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              alignment: Alignment.topRight,
              icon: const Icon(Icons.close),
              onPressed: () {
                //close card
                Navigator.of(context).pop();
              },
            ),

            Center(
              child: rezept.image,
            ),
            const SizedBox(height: 16.0),
            Row(
              children: [
                Flexible(
                  child: Text(
                    rezept.name,
                    softWrap: true,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold),
                  ).padding(bottom: 8),
                ),
                IconButton(
                    onPressed: () {
                      _navigateAndDisplaySelection(context);
                      updated = true;
                    },
                    icon: const Icon(Icons.edit_document)),
              ],
            ),
            rezept.getBewertungSterne().padding(bottom: 4),
            const Text(
              'Zutaten:',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ).padding(bottom: 4, top: 8),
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
                      ],
                      rows: zutaten
                          .map((zutat) => DataRow(
                                cells: <DataCell>[
                                  DataCell(Text(zutat.name)),
                                  DataCell(Center(
                                      child: Text(
                                          zutat.anzahl.toStringAsFixed(2)))),
                                  DataCell(
                                    Text(zutat.einheit),
                                  ),
                                ],
                              ))
                          .toList(),
                    ),
                  ),
                )),
            const Text(
              'Zubereitung:',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ).padding(bottom: 4, top: 8),
            Text(
              rezept.zubereitung,
              style: const TextStyle(fontSize: 16),
            ).padding(bottom: 8),
            const Text(
              'Notizen:',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ).padding(bottom: 8),
            Text(
              rezept.notizen,
              style: const TextStyle(fontSize: 16),
            ).padding(bottom: 8),
            //button group
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RezeptKartenButton(
                  initialLabel: 'Einkaufsliste',
                  confirmationLabel: 'In Einkaufsliste',
                  onPressed: () => _printZutaten(zutaten),
                ),
                const SizedBox(height: 4),
                RezeptKartenButton(
                  initialLabel: 'Meine Rezepte',
                  confirmationLabel: 'Rezept gespeichert!',
                  onPressed: () => {
                    datendb.addRezept(
                        name: rezept.name,
                        id: rezept.id,
                        zubereitung: rezept.zubereitung)
                  },
                ),
                const SizedBox(height: 4),
                RezeptKartenButton(
                  initialLabel: 'Kochverlauf',
                  confirmationLabel: 'Mahlzeit eingetragen',
                  onPressed: () => print('Kochverlauf pressed'),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
