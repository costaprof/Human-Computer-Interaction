import 'package:flutter/material.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:was_essen/widgets/item_tile.dart';

import 'package:was_essen/widgets/zutaten_hinzufuegen_bottom_sheet.dart';
import 'package:was_essen/widgets/item_list.dart';
import '../../models/zutat.dart';

class Einkaufsliste extends StatelessWidget {
  const Einkaufsliste({super.key});

  @override
  Widget build(BuildContext context) {
    return const CheckboxListTileExample();
  }
}

List<Zutat> mockShoppingItems = [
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

class CheckboxListTileExample extends StatefulWidget {
  const CheckboxListTileExample({super.key});

  @override
  State<CheckboxListTileExample> createState() =>
      _CheckboxListTileExampleState();
}

class _CheckboxListTileExampleState extends State<CheckboxListTileExample> {
  final List<Zutat> pendingItems =
      mockShoppingItems.where((item) => !item.erledigt).toList();
  final List<Zutat> completedItems =
      mockShoppingItems.where((item) => item.erledigt).toList();

  final GlobalKey<AnimatedListState> _pendingListKey =
      GlobalKey<AnimatedListState>();
  final GlobalKey<AnimatedListState> _completedListKey =
      GlobalKey<AnimatedListState>();

  void _handleCheckboxChange(Zutat item, bool? value) {
    setState(() {
      item.erledigt = value!;
    });
    // Bisschen warten, dann item zur anderen Liste schieben
    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        if (value == true) {
          _moveToCompleted(item);
        } else if (value == false) {
          _moveToPending(item);
        }
      });
    });
  }

  void _handleDeleteItem(Zutat item) {
    setState(() {
      if (item.erledigt) {
        completedItems.remove(item);
        _completedListKey.currentState?.removeItem(
          completedItems.indexOf(item),
          (context, animation) =>
              SizeTransition(sizeFactor: animation, child: Container()),
        );
      } else {
        pendingItems.remove(item);
        _pendingListKey.currentState?.removeItem(
          pendingItems.indexOf(item),
          (context, animation) =>
              SizeTransition(sizeFactor: animation, child: Container()),
        );
      }
      mockShoppingItems.remove(item);
    });
  }

  void _moveToCompleted(Zutat item) {
    final int index = pendingItems.indexOf(item);
    if (index != -1) {
      pendingItems.removeAt(index);
      _pendingListKey.currentState?.removeItem(
        index,
        (context, animation) => ItemTile(
          item: item,
          onChanged: _handleCheckboxChange,
          onDelete: _handleDeleteItem,
        ),
      );
      completedItems.insert(0, item);
      _completedListKey.currentState?.insertItem(0);
    }
  }

  void _moveToPending(Zutat item) {
    final int index = completedItems.indexOf(item);
    if (index != -1) {
      completedItems.removeAt(index);
      _completedListKey.currentState?.removeItem(
        index,
        (context, animation) => ItemTile(
          item: item,
          onChanged: _handleCheckboxChange,
          onDelete: _handleDeleteItem,
        ),
      );
      pendingItems.add(item);
      _pendingListKey.currentState?.insertItem(0);
    }
  }

  void _handleAddItem() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return ZutatHinzufuegenBottomSheet(
          onAddItem: (title, value) {
            setState(() {
              Zutat newItem =
                  Zutat(name: title, anzahl: value.toDouble(), erledigt: false);
              mockShoppingItems.add(newItem);
              pendingItems.add(newItem);
              _pendingListKey.currentState?.insertItem(pendingItems.length - 1);
            });
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
          child: Column(
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              "Einkaufen",
              textAlign: TextAlign.left,
              style: TextStyle(
                color: Colors.black,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ItemList(
            items: pendingItems,
            onItemChanged: _handleCheckboxChange,
            onItemDeleted: _handleDeleteItem,
            listKey: _pendingListKey,
          ),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              "Erledigt",
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.black,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ItemList(
            items: completedItems,
            onItemChanged: _handleCheckboxChange,
            onItemDeleted: _handleDeleteItem,
            listKey: _completedListKey,
          ),
        ],
      )),
      floatingActionButton: FloatingActionButton(
        onPressed: _handleAddItem,
        tooltip: 'Zutaten hinzufügen',
        child: const Icon(Icons.add),
      ),
    );
  }
}
