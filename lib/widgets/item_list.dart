import 'package:flutter/material.dart';
import 'package:was_essen/widgets/item_tile.dart';
import '../../models/zutat.dart';

class ItemList extends StatefulWidget {
  final List<Zutat> items;
  final Function(Zutat, bool?) onItemChanged;
  final GlobalKey<AnimatedListState> listKey;

  const ItemList({
    required this.items,
    required this.onItemChanged,
    required this.listKey,
    Key? key,
  }) : super(key: key);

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

  Widget _buildItem(Zutat item, Animation<double> animation) {
    return SizeTransition(
      sizeFactor: animation,
      child: ItemTile(
        item: item,
        onChanged: widget.onItemChanged,
      ),
    );
  }
}
