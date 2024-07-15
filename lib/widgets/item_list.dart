import 'package:flutter/material.dart';
import 'package:was_essen/widgets/item_tile.dart';
import '../../../models/list_zutat.dart';

class ItemList extends StatefulWidget {
  final List<ListZutat> items;
  final Function(ListZutat, bool?) onItemChanged;
  final Function(ListZutat) onItemDeleted;
  final Function(ListZutat, String) onItemNameChanged;
  final GlobalKey<AnimatedListState> listKey;

  const ItemList({
    required this.items,
    required this.onItemChanged,
    required this.onItemDeleted,
    required this.onItemNameChanged,
    required this.listKey,
    super.key,
  });

  @override
  State<ItemList> createState() => _ItemListState();
}

class _ItemListState extends State<ItemList> {
  @override
  Widget build(BuildContext context) {
    return AnimatedList(
      key: widget.listKey,
      initialItemCount: widget.items.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index, animation) {
        return _buildItem(widget.items[index], animation);
      },
    );
  }

  Widget _buildItem(ListZutat item, Animation<double> animation) {
    return SizeTransition(
      sizeFactor: animation,
      child: ItemTile(
        item: item,
        onNameChanged: widget.onItemNameChanged,
        onChanged: widget.onItemChanged,
        onDelete: (item) {
          widget.listKey.currentState?.removeItem(
            widget.items.indexOf(item),
            (context, animation) => _buildItem(item, animation),
          );
          widget.onItemDeleted(item);
        },
      ),
    );
  }
}
