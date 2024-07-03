import 'package:flutter/material.dart';
import 'package:styled_widget/styled_widget.dart';
import 'dart:typed_data';
import 'package:provider/provider.dart';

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
    var datendb = context.watch<DatenDb>();
    List<RezeptZutat> _zutaten = rezept.zutaten;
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
            Text(
              'Bewertung: ${rezept.bewertung}',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ).padding(bottom: 4),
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
                      rows: _zutaten
                          .map((zutat) => DataRow(
                        cells: <DataCell>[
                          DataCell(Text(zutat.name)),
                          DataCell(Center(
                              child: Text(zutat.anzahl.toString()))),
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
                  onPressed: () => print('Einkaufsliste pressed'),
                ),
                const SizedBox(height: 4),
                CustomButton(
                  initialLabel: 'Meine Rezepte',
                  confirmationLabel: 'Rezept gespeichert!',
                  onPressed: () => print('Meine Rezepte pressed'),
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
