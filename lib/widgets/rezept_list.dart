import 'package:flutter/material.dart';

import '../models/rezept.dart';
import '../DatenDb/datendb.dart';
import '../widgets/rezept_karte.dart';

Expanded rezeptListView(
    {required List<Rezept> rezepte, required DatenDb datendb}) {
  return Expanded(
    child: ListView.builder(
      itemCount: rezepte.length,
      itemBuilder: (context, index) => Container(
        decoration: BoxDecoration(
          border: Border.all(
              color: Colors.blue,
              width: 2), // Change the color and width as needed
          borderRadius:
              BorderRadius.circular(4), // Match the card's border radius
        ),
        child: Card(
          key: ValueKey(rezepte.elementAt(index).id),
          elevation: 4,
          child: ListTile(
            title: Column(
              children: [
                Row(
                  children: [
                    Image(
                      image: rezepte.elementAt(index).image.image,
                      width: MediaQuery.of(context).size.width * 0.46,
                    ),
                    const SizedBox(width: 3),
                    Column(
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.width * 0.32,
                          width: MediaQuery.of(context).size.width * 0.39,
                          child: Center(
                            child: Text(
                              softWrap: true,
                              rezepte.elementAt(index).name,
                              style: const TextStyle(
                                  fontSize: 24, color: Colors.white),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.39,
                          child: Align(
                            alignment: Alignment.bottomRight,
                            child: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () {
                                int recipeId = rezepte.elementAt(index).id;
                                datendb.deleteFromRezepte(id: recipeId);
                                datendb.deleteRezeptZutaten(rezeptID: recipeId);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content:
                                          Text('Recipe deleted successfully')),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void _onItemClicked(BuildContext context, Rezept rezept) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => RezeptKarte(
        rezept: rezept,
      ),
    ),
  );
}
