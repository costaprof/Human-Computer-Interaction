import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart'; // Import the package
import 'package:styled_widget/styled_widget.dart';
import 'package:was_essen/refrigerator_scanner/scanner.dart';
import 'package:was_essen/widgets/item_list.dart';
import 'package:was_essen/widgets/zutaten_hinzufuegen_bottom_sheet.dart';
import '../../models/zutat.dart';

class Inventar extends StatelessWidget {
  const Inventar({super.key});

  @override
  Widget build(BuildContext context) {
    return const InventarList();
  }
}

class InventarList extends StatefulWidget {
  const InventarList({super.key});

  @override
  State<InventarList> createState() => InventarState();
}

class InventarState extends State<InventarList> {
  List<Zutat> inventoryItems = [
    Zutat(name: 'Milch', erledigt: false, anzahl: 2, einheit: 'liter'),
    Zutat(name: 'Brot', erledigt: false, anzahl: 0),
    Zutat(name: 'Eier', erledigt: false, anzahl: 0),
    Zutat(name: 'Käse', erledigt: true, anzahl: 0),
    Zutat(name: 'Butter', erledigt: true, anzahl: 0),
    Zutat(name: 'Apfel', erledigt: false, anzahl: 0),
    Zutat(name: 'Bananen', erledigt: false, anzahl: 0),
  ];

  void _removeItem(Zutat item) {
    setState(() {
      inventoryItems.remove(item);
    });
  }

  void _updateItem(Zutat updatedItem, bool? erledigt) {
    setState(() {
      int index =
          inventoryItems.indexWhere((item) => item.name == updatedItem.name);
      if (index != -1) {
        inventoryItems[index].erledigt =
            erledigt ?? inventoryItems[index].erledigt;
      }
    });
  }

  void _addItem(Zutat newItem) {
    setState(() {
      inventoryItems.add(newItem);
    });
  }

  void _handleAddItem() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext bc) {
        return ZutatHinzufuegenBottomSheet(
          onAddItem: (String name, int anzahl) {
            _addItem(
                Zutat(name: name, erledigt: false, anzahl: anzahl.toDouble()));
          },
        );
      },
    );
  }

  void _handleOpenScanner() {
    // Define another action here
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => const RefrigeratorScannerPage()));
    print('todo');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            ItemList(
              items: inventoryItems,
              onItemChanged: _updateItem,
              onItemDeleted: _removeItem,
              listKey: GlobalKey<AnimatedListState>(),
            ),
          ],
        ),
      ),
      floatingActionButton: SpeedDial(
        animatedIcon: AnimatedIcons.menu_close,
        children: [
          SpeedDialChild(
            child: const Icon(Icons.add),
            label: 'Zutaten hinzufügen',
            onTap: _handleAddItem,
          ),
          SpeedDialChild(
            child: const Icon(Icons.camera_alt_outlined),
            label: 'Kühlschrankscanner',
            onTap: _handleOpenScanner,
          ),
        ],
      ),
    );
  }
}
