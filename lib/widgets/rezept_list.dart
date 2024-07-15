import 'package:flutter/material.dart';

import '../models/rezept.dart';
import '../DatenDb/datendb.dart';
import '../widgets/rezept_karte.dart';

Expanded rezeptListView({required List<Rezept> rezepte, required DatenDb datendb}){
  return               Expanded(
    child: ListView.builder(
      itemCount: rezepte.length,
      itemBuilder: (context, index) => Card(
        key: ValueKey(rezepte.elementAt(index).id),
        color: Colors.blue[600],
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
                        //height: 10,
                        child: Align(
                          alignment: Alignment.bottomRight,
                          child: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () {
                              int recipeId = rezepte.elementAt(index).id;
                              datendb.deleteFromRezepte(id: recipeId);
                              datendb.deleteRezeptZutaten(rezeptID: recipeId);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Recipe deleted successfully')),
                              );
                            },
                          ),
                        ),
                      ),
                      rezepte
                          .elementAt(index)
                          .getBewertungSterne(
                          textColor: Colors.white,
                          text1: "",
                          text2: "",
                          iconColor: Colors.yellow,
                          iconSize: 20),
                    ],
                  ),
                ],
              ),
            ],
          ),
          onTap: () {
            _onItemClicked(context, rezepte.elementAt(index));
          },
        ),
      ),
    ),
  );
}

void _onItemClicked(BuildContext context, Rezept rezept) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => DraggableScrollableSheet(
      initialChildSize: 1.0,
      minChildSize: 0.4,
      maxChildSize: 1.0,
      expand: true,
      builder: (context, scrollController) => SingleChildScrollView(
        controller: scrollController,
        child: RezeptKarte(
          rezept: rezept,
          scrollController: scrollController,
        ),
      ),
    ),
  );
}