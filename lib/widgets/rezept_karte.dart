import 'package:flutter/material.dart';
import 'package:styled_widget/styled_widget.dart';
import 'dart:typed_data';
import 'package:provider/provider.dart';
import 'package:was_essen/DatenDb/rezepte_table.dart';

import '../models/rezept.dart';
import '../models/rezept_zutat.dart';
import '../DatenDb/rezept_zutaten_table.dart';
import '../DatenDb/datendb.dart';

Uint8List placeholderImg = Uint8List(5);

class RezeptKarte extends StatelessWidget {
  final Rezept rezept;
  final ScrollController scrollController;

  const RezeptKarte({
    super.key,
    required this.rezept,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    Image image1 = Image.asset('assets/no-image-available.jpg');
    if(image1 != rezept.image){
      image1 = rezept.image;
    }
    var datendb = context.watch<DatenDb>();
    List<RezeptZutat> zutaten = rezept.zutaten;
    return Card(
      margin: const EdgeInsets.all(16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      elevation: 8.0,
      child: Padding(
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
            Text(
              rezept.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ).padding(bottom: 8),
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
                                      child: Text(zutat.anzahl.toStringAsFixed(2)))),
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
                CustomButton(
                  initialLabel: 'Einkaufsliste',
                  confirmationLabel: 'In Einkaufsliste',
                  onPressed: () => _printZutaten(zutaten),
                ),
                const SizedBox(height: 4),
                CustomButton(
                  initialLabel: 'Meine Rezepte',
                  confirmationLabel: 'Rezept gespeichert!',
                  onPressed: () => datendb.addRezept(
                      name: rezept.name,
                      id: rezept.id,
                      zubereitung: rezept.zubereitung),
                ),
                const SizedBox(height: 4),
                CustomButton(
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

  void _printZutaten(List<RezeptZutat> zutaten) {
    zutaten.forEach((zutat) {
      print(
          'Name: ${zutat.name}, Menge: ${zutat.anzahl}, Einheit: ${zutat.einheit}');
    });
  }
}

class CustomButton extends StatefulWidget {
  final String initialLabel;
  final String confirmationLabel;
  final VoidCallback onPressed;

  const CustomButton({
    super.key,
    required this.initialLabel,
    required this.confirmationLabel,
    required this.onPressed,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool isConfirmed = false;

  void _handlePressed() {
    widget.onPressed(); // callback
    setState(() {
      isConfirmed = !isConfirmed;
    });
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: _handlePressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(isConfirmed ? Icons.remove : Icons.add),
          const SizedBox(width: 8),
          Text(isConfirmed ? widget.confirmationLabel : widget.initialLabel),
        ],
      ),
    );
  }
}
