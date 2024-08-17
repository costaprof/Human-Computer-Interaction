import 'package:flutter/material.dart';
import 'package:was_essen/widgets/item_tile.dart';
import 'package:styled_widget/styled_widget.dart';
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
        return SizeTransition(
          sizeFactor: animation,
          child: Row(
            children: [
              Checkbox(
                value: widget.items[index].erledigt,
                onChanged: (bool? value) {
                  widget.onItemChanged;
                },
              ),
              Expanded(
                child: TextField(
                  controller: TextEditingController(text: widget.items[index].name),
                  onSubmitted: (newValue) {
                    widget.onItemNameChanged;
                  },
                  decoration: const InputDecoration(
                    border:  InputBorder.none,
                  ),
                ),
              ),
              Column(
                children: [
                  if (widget.items[index].anzahl != 0)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(widget.items[index].anzahl.toString()).padding(horizontal: 2.0),
                        Text(widget.items[index].einheit).padding(horizontal: 2.0),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () {
                            widget.listKey.currentState?.removeItem(
                              widget.items.indexOf(widget.items[index]),
                                  (context, animation) => _buildItem(widget.items[index], animation),
                            );
                            widget.onItemDeleted(widget.items[index]);
                          },
                        ),
                      ],
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () {
                        widget.listKey.currentState?.removeItem(
                          widget.items.indexOf(widget.items[index]),
                              (context, animation) => _buildItem(widget.items[index], animation),
                        );
                        widget.onItemDeleted(widget.items[index]);
                      },
                    ),
                ],
              ),
            ],
          ),
        );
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
