import 'package:flutter/material.dart';
import 'types.dart';

class ItemCarousel<T extends DisplayableItem> extends StatelessWidget {
  final String title;
  final List<T> items;
  final void Function(String) onItemClicked;

  const ItemCarousel({
    super.key,
    required this.title,
    required this.items,
    required this.onItemClicked,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        SizedBox(
          height: 120, // Ensure a bounded height for the horizontal list
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return GestureDetector(
                onTap: () => onItemClicked(item.name),
                child: Container(
                  width: 100,
                  margin: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.0),
                    image: DecorationImage(
                      image: NetworkImage(item.imageUrl),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
