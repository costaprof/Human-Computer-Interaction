import 'package:flutter/material.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../../models/zutat.dart';

class ItemTile extends StatelessWidget {
  final Zutat item;
  final Function(Zutat, bool?) onChanged;
  final Function(Zutat) onDelete;

  const ItemTile({
    required this.item,
    required this.onChanged,
    required this.onDelete,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
        controlAffinity: ListTileControlAffinity.leading,
        value: item.erledigt,
        onChanged: (bool? value) {
          onChanged(item, value);
        },
        title: Text(item.name),
        secondary: Column(
          children: [
            item.anzahl != 0
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(item.anzahl.toString()).padding(horizontal: 2.0),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => onDelete(item),
                      ),
                    ],
                  )
                : IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => onDelete(item),
                  ),
          ],
        ));
  }
}
