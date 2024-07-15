import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:was_essen/DatenDb/datendb.dart';
import 'package:was_essen/widgets/item_list.dart';
import 'package:was_essen/widgets/zutaten_hinzufuegen_bottom_sheet.dart';
import '../../models/list_zutat.dart';

class Einkaufsliste extends StatelessWidget {
  const Einkaufsliste({super.key});

  @override
  Widget build(BuildContext context) {
    return const EinkaufslisteContent();
  }
}

class EinkaufslisteContent extends StatefulWidget {
  const EinkaufslisteContent({super.key});

  @override
  State<EinkaufslisteContent> createState() => _EinkaufslisteContentState();
}

class _EinkaufslisteContentState extends State<EinkaufslisteContent> {
  final GlobalKey<AnimatedListState> _pendingListKey =
      GlobalKey<AnimatedListState>();
  final GlobalKey<AnimatedListState> _completedListKey =
      GlobalKey<AnimatedListState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final datenDb = Provider.of<DatenDb>(context, listen: false);
      datenDb.fetchEinkaufsliste().then((_) {
        setState(() {
          // No additional state update needed, as fetchEinkaufsliste() updates the provider state
        });
      });
    });
  }

  void _handleCheckboxChange(ListZutat item, bool? value) async {
    if (value != null) {
      final datenDb = Provider.of<DatenDb>(context, listen: false);
      final previousIndex = datenDb.einkaufsliste.indexOf(item);
      setState(() {
        item.erledigt = value;
      });
      await datenDb.updateEinkaufZutat(
          zutatID: item.id, erledigt: value ? 1 : 0);

      if (value) {
        // Move item to completed
        _pendingListKey.currentState?.removeItem(
          previousIndex,
          (context, animation) => _buildRemovedItem(item, animation),
        );
        _completedListKey.currentState?.insertItem(0);
      } else {
        // Move item to pending
        _completedListKey.currentState?.removeItem(
          previousIndex,
          (context, animation) => _buildRemovedItem(item, animation),
        );
        _pendingListKey.currentState?.insertItem(0);
      }
    }
  }

  void _handleDeleteItem(ListZutat item) async {
    final datenDb = Provider.of<DatenDb>(context, listen: false);
    final index = datenDb.einkaufsliste.indexOf(item);
    setState(() {
      datenDb.einkaufsliste.remove(item);
    });
    await datenDb.deleteEinkaufZutat(zutatID: item.id);

    // Remove item from the list with animation
    if (item.erledigt) {
      _completedListKey.currentState?.removeItem(
        index,
        (context, animation) => _buildRemovedItem(item, animation),
      );
    } else {
      _pendingListKey.currentState?.removeItem(
        index,
        (context, animation) => _buildRemovedItem(item, animation),
      );
    }
  }

  void _handleNameChange(ListZutat item, String newName) async {
    final datenDb = Provider.of<DatenDb>(context, listen: false);
    setState(() {
      item.name = newName;
    });
    await datenDb.updateEinkaufZutat(
        zutatID: item.id,
        anzahl: item.anzahl.toInt(),
        erledigt: item.erledigt ? 1 : 0);
  }

  void _handleAddItem() {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (BuildContext bc) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: ZutatHinzufuegenBottomSheet(
              onAddItem: (String name, double menge) {
            _addItem(ListZutat(
                id: 0,
                name: name,
                erledigt: false,
                anzahl: menge,
                einheit: ''));
          }),
        );
      },
    );
  }

  void _addItem(ListZutat newItem) {
    final datenDb = Provider.of<DatenDb>(context, listen: false);
    setState(() {
      datenDb.einkaufsliste.add(newItem);
      _pendingListKey.currentState
          ?.insertItem(datenDb.einkaufsliste.length - 1);
    });
  }

  Widget _buildRemovedItem(ListZutat item, Animation<double> animation) {
    return SizeTransition(
      sizeFactor: animation,
      child: Container(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final datenDb = Provider.of<DatenDb>(context);
    final pendingItems =
        datenDb.einkaufsliste.where((item) => !item.erledigt).toList();
    final completedItems =
        datenDb.einkaufsliste.where((item) => item.erledigt).toList();

    return Scaffold(
      
      body: pendingItems.isEmpty && completedItems.isEmpty
          ? const Center(
              child: Padding(
              padding: EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 20),
                  Text(
                    'Your shopping list is empty!',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Add ingredients here, or load them from a recipe.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  SizedBox(height: 30),
                ],
              ),
            ))
          : SingleChildScrollView(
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
                    onItemNameChanged: _handleNameChange,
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
                    onItemNameChanged: _handleNameChange,
                    listKey: _completedListKey,
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _handleAddItem,
        tooltip: 'Zutaten hinzufügen',
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
