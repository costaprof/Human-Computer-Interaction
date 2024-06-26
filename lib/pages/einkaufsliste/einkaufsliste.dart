import 'package:flutter/material.dart';
import 'package:was_essen/pages/einkaufsliste/einkaufsliste_bottom_sheet.dart';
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

  void _moveToCompleted(Zutat item) {
    final int index = pendingItems.indexOf(item);
    if (index != -1) {
      pendingItems.removeAt(index);
      _pendingListKey.currentState?.removeItem(
        index,
        (context, animation) => _buildItem(item, animation, false),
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
        (context, animation) => _buildItem(item, animation, true),
      );
      pendingItems.add(item);
      _pendingListKey.currentState?.insertItem(0);
    }
  }

  Widget _buildItem(Zutat item, Animation<double> animation, bool isPending) {
    return SizeTransition(
      sizeFactor: animation,
      child: CheckboxListTile(
        controlAffinity: ListTileControlAffinity.leading,
        value: item.erledigt,
        onChanged: (bool? value) {
          _handleCheckboxChange(item, value);
        },
        title: Text(item.name),
        secondary: item.anzahl != 0
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(item.anzahl.toString()),
                  const Icon(Icons.delete_outline),
                ],
              )
            : const Icon(Icons.delete_outline), // Handle null `anzahl`
      ),
    );
  }

  void _handleAddItem() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return EinkaufslisteBottomSheet(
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
      appBar: AppBar(
        title: const Text('Einkaufsliste'),
      ),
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
            AnimatedList(
              key: _pendingListKey,
              initialItemCount: pendingItems.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index, animation) {
                return _buildItem(pendingItems[index], animation, true);
              },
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
            AnimatedList(
              key: _completedListKey,
              initialItemCount: completedItems.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index, animation) {
                return _buildItem(completedItems[index], animation, false);
              },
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
