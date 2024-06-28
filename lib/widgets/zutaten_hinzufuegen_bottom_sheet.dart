import 'package:flutter/material.dart';
import 'package:was_essen/pages/einkaufsliste/markt_suche.dart';

class ZutatHinzufuegenBottomSheet extends StatefulWidget {
  final Function(String, int) onAddItem;

  const ZutatHinzufuegenBottomSheet({super.key, required this.onAddItem});

  @override
  ZutatHinzufuegenBottomSheetState createState() =>
      ZutatHinzufuegenBottomSheetState();
}

class ZutatHinzufuegenBottomSheetState
    extends State<ZutatHinzufuegenBottomSheet> {
  String newItemTitle = '';
  int newItemValue = 0;

  void marktSucheAufmachen(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MarktSucheScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Zutat hinzufügen',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Zutat',
            ),
            onChanged: (value) {
              newItemTitle = value;
            },
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Anzahl',
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    newItemValue = int.tryParse(value) ?? 0;
                  },
                ),
              ),
              Column(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_drop_up),
                    onPressed: () {
                      setState(() {
                        newItemValue++;
                      });
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_drop_down),
                    onPressed: () {
                      setState(() {
                        if (newItemValue > 0) newItemValue--;
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              ElevatedButton(
                onPressed: () {
                  widget.onAddItem(newItemTitle, newItemValue);
                  Navigator.pop(context);
                },
                child: const Text('Speichern'),
              ),
              ElevatedButton(
                onPressed: () => marktSucheAufmachen(context),
                child: const Text('Marktverfügbarkeit'),
              )
            ],
          )
        ],
      ),
    );
  }
}
