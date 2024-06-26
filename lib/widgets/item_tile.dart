import 'package:flutter/material.dart';
import '../../models/zutat.dart';

class ItemTile extends StatelessWidget {
  final Zutat item;
  final Function(Zutat, bool?) onChanged;

  const ItemTile({
    required this.item,
    required this.onChanged,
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
      secondary: item.anzahl != 0
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(item.anzahl.toString()),
                const Icon(Icons.delete_outline),
              ],
            )
          : const Icon(Icons.delete_outline),
    );
  }
}
