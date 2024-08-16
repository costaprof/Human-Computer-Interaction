import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:provider/provider.dart';
import 'package:was_essen/DatenDb/datendb.dart';
import 'package:was_essen/pages/einkaufsliste/markt_suche.dart';
import 'package:was_essen/widgets/empty_page_placeholder.dart';
import 'package:was_essen/widgets/item_list.dart';
import 'package:was_essen/widgets/zutaten_hinzufuegen_bottom_sheet.dart';
import '../../models/list_zutat.dart';
import 'package:styled_widget/styled_widget.dart';

// class Einkaufsliste extends StatelessWidget {
//   const Einkaufsliste({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return const EinkaufslisteContent();
//   }
// }

class Einkaufsliste extends StatefulWidget {
  const Einkaufsliste({super.key});

  @override
  State<Einkaufsliste> createState() => _EinkaufslisteState();
}

class _EinkaufslisteState extends State<Einkaufsliste> {
  final GlobalKey<AnimatedListState> _pendingListKey =
      GlobalKey<AnimatedListState>();
  final GlobalKey<AnimatedListState> _completedListKey =
      GlobalKey<AnimatedListState>();
  List<ListZutat> einkaufsliste = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // final datenDb = Provider.of<DatenDb>(context, listen: false);
      // datenDb.fetchEinkaufsliste().then((_) {
      //   setState(() {
      //     // No additional state update needed, as fetchEinkaufsliste() updates the provider state
      //   });
      // });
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
      // datenDb.einkaufsliste.remove(item);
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
              onAddItem: (String name, double menge, String einheit) {
            _addItem(ListZutat(
                id: 0,
                name: name,
                erledigt: false,
                anzahl: menge,
                einheit: einheit));
          }),
        );
      },
    );
  }

  void _addItem(ListZutat newItem) {
    final datenDb = Provider.of<DatenDb>(context, listen: false);
    setState(() {
      datenDb.addEinkaufZutat(name: newItem.name, einheit: newItem.einheit, anzahl: newItem.anzahl, erledigt: newItem.erledigt==true ? 1 : 0);
      //datenDb.einkaufsliste.add(newItem);
      einkaufsliste = datendb.einkaufsliste;
      setState(() {});
      _pendingListKey.currentState
          ?.insertItem(datenDb.einkaufsliste.length - 1);
    });
  }

  void marktSucheAufmachen(BuildContext context, List<ListZutat> l) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MarktSucheScreen(items: l)),
    );
  }

  Widget _buildRemovedItem({required Animation<double> animation}) {
    return SizeTransition(
      sizeFactor: animation,
      child: Container(),
    );
  }

  @override
  Widget build(BuildContext context) {
    var datendb = context.watch<DatenDb>();
    setState(() {
      einkaufsliste = datendb.einkaufsliste;
    });
    final pendingItems =
        einkaufsliste.where((item) => !item.erledigt).toList();
    final completedItems =
        einkaufsliste.where((item) => item.erledigt).toList();

    return Scaffold(
      body: pendingItems.isEmpty && completedItems.isEmpty
          ? const EmptyPagePlaceholder(
              title: 'Your shopping list is empty!',
              message: 'Add ingredients here, or load them from a recipe')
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
                  getItemList(listZutaten: pendingItems, listKey: _pendingListKey),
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
                  getItemList(listZutaten: completedItems, listKey: _completedListKey),
                ],
              ),
            ),
      floatingActionButton: SpeedDial(
        icon: Icons.add,
        activeIcon: Icons.close,
        spaceBetweenChildren: 10,
        children: [
          SpeedDialChild(
            child: const Icon(Icons.add),
            label: 'Zutaten hinzufügen',
            onTap: _handleAddItem,
            shape: const CircleBorder(),
          ),
          SpeedDialChild(
            child: const Icon(Icons.storefront),
            label: 'Marktsuche',
            onTap: () => marktSucheAufmachen(context, pendingItems),
            shape: const CircleBorder(),
          ),
        ],
      ),
    );
  }
  AnimatedList getItemList({
    required List<ListZutat> listZutaten,
    required GlobalKey<AnimatedListState> listKey
  }){
    return AnimatedList(
      key: listKey,
      initialItemCount: listZutaten.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index, animation) {
        return SizeTransition(
          sizeFactor: animation,
          child: getItemTile(listZutaten: listZutaten, listZutat: listZutaten[index], listKey: listKey),
        );
      },
    );
  }

  Row getItemTile({required List<ListZutat> listZutaten,
    required ListZutat listZutat,
    required GlobalKey<AnimatedListState> listKey}){
    return Row(
      children: [
        Checkbox(
          value: listZutat.erledigt,
          onChanged: (bool? value) {
            _handleCheckboxChange(listZutat, value);
          },
        ),
        Expanded(
          child: TextField(
            controller: TextEditingController(text: listZutat.name),
            onSubmitted: (newValue) {
              _handleNameChange(listZutat, newValue);
            },
            decoration: const InputDecoration(
              border:  InputBorder.none,
            ),
          ),
        ),
        Column(
          children: [
            if (listZutat.anzahl != 0)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(listZutat.anzahl.toString()).padding(horizontal: 2.0),
                  Text(listZutat.einheit).padding(horizontal: 2.0),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () {
                      listKey.currentState?.removeItem(
                        listZutaten.indexOf(listZutat),
                            (context, animation) =>
                            _buildItem(listZutaten: listZutaten, listZutat: listZutat,
                                animation: animation, listKey: listKey),
                      );
                      _handleDeleteItem(listZutat);
                    },
                  ),
                ],
              )
            else
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  listKey.currentState?.removeItem(
                    listZutaten.indexOf(listZutat),
                        (context, animation) => _buildItem(listZutaten: listZutaten, listZutat: listZutat,
                            animation: animation, listKey: listKey),
                  );
                  _handleDeleteItem(listZutat);
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildItem({
    required List<ListZutat> listZutaten,
    required ListZutat listZutat,
    required Animation<double> animation,
  required GlobalKey<AnimatedListState> listKey}) {
    return SizeTransition(
      sizeFactor: animation,
      child: getItemTile(listZutaten: listZutaten, listZutat: listZutat, listKey: listKey),
    );
  }
}
