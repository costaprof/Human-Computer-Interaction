import 'package:flutter/material.dart';
import 'package:was_essen/widgets/item_tile.dart';
import 'package:was_essen/widgets/zutaten_hinzufuegen_bottom_sheet.dart';
import 'package:was_essen/widgets/item_list.dart';
import '../../models/list_zutat.dart';

class Einkaufsliste extends StatelessWidget {
  const Einkaufsliste({super.key});

  @override
  Widget build(BuildContext context) {
    return const CheckboxListTileExample();
  }
}

List<ListZutat> mockShoppingItems = [
  ListZutat(
      zutatID: 0,
      listID: 0,
      name: 'Milch',
      erledigt: false,
      menge: 2,
      einheit: 'liter'),
  ListZutat(
      zutatID: 0,
      listID: 0,
      name: 'Brot',
      erledigt: false,
      menge: 2,
      einheit: ''),
  ListZutat(
      zutatID: 0,
      listID: 0,
      name: 'Eier',
      erledigt: false,
      menge: 2,
      einheit: ''),
  ListZutat(
      zutatID: 0,
      listID: 0,
      name: 'Käse',
      erledigt: false,
      menge: 2,
      einheit: ''),
  ListZutat(
      zutatID: 0,
      listID: 0,
      name: 'Butter',
      erledigt: true,
      menge: 2,
      einheit: ''),
  ListZutat(
      zutatID: 0,
      listID: 0,
      name: 'Apfel',
      erledigt: false,
      menge: 2,
      einheit: 'liter'),
  ListZutat(
      zutatID: 0,
      listID: 0,
      name: 'Bananen',
      erledigt: false,
      menge: 2,
      einheit: ''),
];

class CheckboxListTileExample extends StatefulWidget {
  const CheckboxListTileExample({super.key});

  @override
  State<CheckboxListTileExample> createState() =>
      _CheckboxListTileExampleState();
}

class _CheckboxListTileExampleState extends State<CheckboxListTileExample> {
  final List<ListZutat> pendingItems =
      mockShoppingItems.where((item) => !item.erledigt).toList();
  final List<ListZutat> completedItems =
      mockShoppingItems.where((item) => item.erledigt).toList();

  final GlobalKey<AnimatedListState> _pendingListKey =
      GlobalKey<AnimatedListState>();
  final GlobalKey<AnimatedListState> _completedListKey =
      GlobalKey<AnimatedListState>();

  void _handleCheckboxChange(ListZutat item, bool? value) {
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

  void _handleDeleteItem(ListZutat item) {
    setState(() {
      if (item.erledigt) {
        _completedListKey.currentState?.removeItem(
          completedItems.indexOf(item),
          (context, animation) =>
              SizeTransition(sizeFactor: animation, child: Container()),
        );
        completedItems.remove(item);
      } else {
        _pendingListKey.currentState?.removeItem(
          pendingItems.indexOf(item),
          (context, animation) =>
              SizeTransition(sizeFactor: animation, child: Container()),
        );
        pendingItems.remove(item);
      }
      mockShoppingItems.remove(item);
    });
  }

  void _moveToCompleted(ListZutat item) {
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

  void _moveToPending(ListZutat item) {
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
      isScrollControlled: true,
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: ZutatHinzufuegenBottomSheet(
            onAddItem: (title, value) {
              setState(() {
                ListZutat newItem = ListZutat(
                  listID: 0,
                  zutatID: 0,
                  name: title,
                  menge: value,
                  erledigt: false,
                  einheit: '',
                );
                mockShoppingItems.add(newItem);
                pendingItems.add(newItem);
                _pendingListKey.currentState
                    ?.insertItem(pendingItems.length - 1);
              });
            },
          ),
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
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _handleAddItem,
        tooltip: 'Zutaten hinzufügen',
        child: const Icon(Icons.add),
      ),
    );
  }
}
