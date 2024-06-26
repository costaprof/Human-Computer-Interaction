import 'package:flutter/material.dart';
import 'package:was_essen/widgets/item_list.dart';
import '../../models/zutat.dart';

class Inventar extends StatelessWidget {
  List<Zutat> inventoryItems = [
    Zutat(name: 'Milch', erledigt: false, anzahl: 2, einheit: 'liter'),
    Zutat(name: 'Brot', erledigt: false, anzahl: 0),
    Zutat(name: 'Eier', erledigt: false, anzahl: 0),
    Zutat(
      name: 'Käse',
      erledigt: true,
      anzahl: 0,
    ),
    Zutat(
      name: 'Butter',
      erledigt: true,
      anzahl: 0,
    ),
    Zutat(
      name: 'Apfel',
      erledigt: false,
      anzahl: 0,
    ),
    Zutat(
      name: 'Bananen',
      erledigt: false,
      anzahl: 0,
    ),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventar'),
      ),
      body: ItemList(
        items: inventoryItems,
        onItemChanged: (item, value) {},
        listKey: GlobalKey<AnimatedListState>(),
      ),
    );
  }
}
