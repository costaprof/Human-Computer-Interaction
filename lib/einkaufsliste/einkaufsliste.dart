import 'package:flutter/material.dart';

class Einkaufsliste extends StatelessWidget {
  const Einkaufsliste({super.key});

  @override
  Widget build(BuildContext context) {
    return const CheckboxListTileExample();
  }
}

List<Map<String, dynamic>> mockShoppingItems = [
  {'title': 'Milch', 'value': false},
  {'title': 'Brot', 'value': false},
  {'title': 'Eier', 'value': false},
  {'title': 'Käse', 'value': true},
  {'title': 'Butter', 'value': true},
  {'title': 'Apfel', 'value': false},
  {'title': 'Bananen', 'value': false},
];

class CheckboxListTileExample extends StatefulWidget {
  const CheckboxListTileExample({super.key});

  @override
  State<CheckboxListTileExample> createState() =>
      _CheckboxListTileExampleState();
}

class _CheckboxListTileExampleState extends State<CheckboxListTileExample> {
  final List<Map<String, dynamic>> pendingItems =
      mockShoppingItems.where((item) => item['value'] == false).toList();
  final List<Map<String, dynamic>> completedItems =
      mockShoppingItems.where((item) => item['value'] == true).toList();

  final GlobalKey<AnimatedListState> _pendingListKey =
      GlobalKey<AnimatedListState>();
  final GlobalKey<AnimatedListState> _completedListKey =
      GlobalKey<AnimatedListState>();

  void _handleCheckboxChange(Map<String, dynamic> item, bool? value) {
    setState(() {
      item['value'] = value!;
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        if (value == true) {
          print('value: $value');
          print('Moving $item to completed');
          _moveToCompleted(item);
        } else if (value == false) {
          print('Moving $item to pending');
          _moveToPending(item);
        }
      });
    });
  }

  void _moveToCompleted(Map<String, dynamic> item) {
    final int index = pendingItems.indexOf(item);
    if (index != -1) {
      pendingItems.removeAt(index);
      _pendingListKey.currentState?.removeItem(
        index,
        (context, animation) => _buildItem(item, animation, false),
      );
      completedItems.add(item);
      _completedListKey.currentState?.insertItem(0);
    }
  }

  void _moveToPending(Map<String, dynamic> item) {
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

  Widget _buildItem(
      Map<String, dynamic> item, Animation<double> animation, bool isPending) {
    return SizeTransition(
      sizeFactor: animation,
      child: CheckboxListTile(
        controlAffinity: ListTileControlAffinity.leading,
        value: item['value'],
        onChanged: (bool? value) {
          _handleCheckboxChange(item, value);
        },
        title: Text(item['title']),
      ),
    );
  }

  void _showAddItemSheet(BuildContext context) {
    String newItemTitle = '';
    bool newItemValue = false;

    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Zutat',
                ),
                onChanged: (value) {
                  newItemTitle = value;
                },
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    mockShoppingItems.add({
                      'title': newItemTitle,
                      'value': newItemValue,
                    });

                    pendingItems.add({
                      'title': newItemTitle,
                      'value': newItemValue,
                    });
                    _pendingListKey.currentState
                        ?.insertItem(pendingItems.length - 1);
                  });
                  Navigator.pop(context);
                },
                child: const Text('Zur Einkaufsliste hinzufügen'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleAddItem() {
    _showAddItemSheet(context);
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
                  fontSize: 26,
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
                "Completed",
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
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
