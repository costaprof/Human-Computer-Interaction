import 'package:flutter/material.dart';

import 'types.dart';

class RecipeList extends StatelessWidget {
  final String title;
  final List<Recipe> recipes;
  final void Function(String) onRecipeClicked;

  const RecipeList({
    super.key,
    required this.title,
    required this.recipes,
    required this.onRecipeClicked,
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
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              final recipe = recipes[index];
              return GestureDetector(
                onTap: () => onRecipeClicked(recipe.name),
                child: Container(
                  width: 100,
                  margin: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.0),
                    image: DecorationImage(
                      image: NetworkImage(recipe.imageUrl),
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
