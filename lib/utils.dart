import 'package:flutter/material.dart';
import 'package:was_essen/DatenDb/rezepte_table.dart';

import '../models/rezept.dart';
import '../models/rezept_zutat.dart';
import '../services/my_food_db.dart';
import '../widgets/rezept_karte.dart';
import 'DatenDb/datendb.dart';

Future<List<Rezept>> fetchRecipesByCategory(
    {required MealApiService apiService,
    required String category,
    /*required DatenDb datendb*/}) async {
  List<Rezept> rezepte = [];
  try {
    final response = await apiService.filterByCategory(category);
    if (response != null && response['meals'] != null) {
      final List<dynamic> meals = response['meals'];
      for (var meal in meals) {
        int idMeal = int.parse(meal['idMeal']);
        Rezept? sqRezept =
            await DatenDb().rezepteTable.fetchRezeptByID(id: idMeal);
        if (sqRezept == null) {
          DatenDb().addRezeptFromMfdId(id: idMeal);
          Rezept? sqRezept =
              await RezepteTable().fetchRezeptByID(id: idMeal);
        }
        if(sqRezept!=null){
          rezepte.add(sqRezept);
        }
        //   if (await RezepteTable().checkIfRezeptIdNotExists(id: idMeal)) {
        //     Image image = Image.network(meal['strMealThumb']);
        //     rezepte.add(Rezept(
        //         id: idMeal,
        //         name: meal['strMeal'],
        //         zubereitung: "",
        //         image: image,
        //         zutaten: []));
        //   } else {
        //     rezepte.add(await RezepteTable().fetchRezeptByID(id: idMeal));
        //   }
      }
      return rezepte;
    }
  } catch (error) {
    print('Error fetching recipes: $error');
  }
  return [];
}

Future<void> handleRecipeClicked(BuildContext context, Rezept recipe) async {
  try {
    final response =
        await MealApiService().lookupMealById(recipe.id.toString());
    if (response != null && response['meals'] != null) {
      final meal = response['meals'][0];

      // Extract ingredients from API response
      List<RezeptZutat> zutaten = [];
      for (int i = 1; i <= 20; i++) {
        final ingredient = meal['strIngredient$i'];
        final measureRaw = meal['strMeasure$i'];
        String measure = "";
        String splittedMeasure2nd = "";
        double anzahl = 1.0;
        if (ingredient != null && ingredient.isNotEmpty) {
          List<String> splittedMeasure = measureRaw.toString().split(' ');
          int zahlenabschnitte = 0;
          for (var measure in splittedMeasure) {
            if (double.tryParse(measure) != null) zahlenabschnitte += 1;
          }
          if (zahlenabschnitte <= 1) {
            for (int i = 1; i < splittedMeasure.length; i++) {
              splittedMeasure2nd += ("${splittedMeasure.elementAt(i)} ");
            }
            final anzahlRaw = double.tryParse(splittedMeasure.elementAt(0));
            if (anzahlRaw != null) {
              anzahl = anzahlRaw;
              measure = splittedMeasure2nd;
            } else if (splittedMeasure.elementAt(0).contains('/')) {
              List<String> bruchzahl = splittedMeasure.elementAt(0).split('/');
              var zahl0 = double.tryParse(bruchzahl.elementAt(0));
              var zahl1 = double.tryParse(bruchzahl.elementAt(1));
              if (bruchzahl.length == 2 && zahl0 != null && zahl1 != null) {
                anzahl = zahl0 / zahl1;
                measure = splittedMeasure2nd;
              }
            } else if (measureRaw.replaceAll(new RegExp(r'[0-9]'), '') == 'g') {
              final anzahlRaw = double.tryParse(
                  measureRaw.replaceAll(new RegExp(r'[^0-9]'), ''));
              if (anzahlRaw != null) {
                anzahl = anzahlRaw;
                measure = 'gramm';
              }
            }
          } else {
            anzahl = 1.0;
            measure = measureRaw;
          }

          zutaten.add(RezeptZutat(
            zutatID: 0,
            name: ingredient,
            anzahl: anzahl,
            // anzahl: double.tryParse(measure) ?? 1.0,
            einheit: measure,
          ));
        }
      }

      final rezept = Rezept(
        id: int.parse(meal['idMeal'].toString()),
        name: meal['strMeal'],
        bewertung: 0,
        zubereitung: meal['strInstructions'],
        notizen: meal['strTags'] ?? '',
        image: Image.network(meal['strMealThumb']),
        zutaten: zutaten,
      );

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
  } catch (error) {
    print('Error fetching recipe details: $error');
  }
}
