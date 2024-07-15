import 'dart:io';

import 'package:flutter/material.dart';
import 'package:was_essen/DatenDb/rezepte_table.dart';

import '../models/rezept.dart';
import '../models/rezept_zutat.dart';
import '../services/my_food_db.dart';
import '../widgets/rezept_karte.dart';
import 'DatenDb/datendb.dart';

Future<List<Rezept>> fetchRecipesByCategory(
    {required MealApiService apiService, required String category}) async {
  List<Rezept> rezepte = [];
  try {
    final response = await apiService.filterByCategory(category);
    if (response != null && response['meals'] != null) {
      final List<dynamic> meals = response['meals'];
      List<int> idMeals = [];
      for (var meal in meals) {
        idMeals.add(int.parse(meal['idMeal']));
      }
      RezepteTable rezepteTable = RezepteTable();
      for (int idMeal in idMeals) {
        if (await rezepteTable.checkIfRezeptIdNotExists(id: idMeal)) {
          await rezepteTable.addRezeptFromMfdId(id: idMeal);
        }
      }
      for (int idMeal in idMeals) {
        Rezept? sqRezept =
            await rezepteTable.fetchRezeptByID(id: idMeal);
        if (sqRezept != null) {
          rezepte.add(sqRezept);
        }
      }
      return rezepte;
    }
  } catch (error) {
    print('Error fetching recipes: $error');
  }
  return [];
}

Future<void> handleRecipeClicked(BuildContext context, Rezept rezept) async {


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
    // }
  // } catch (error) {
  //   print('Error fetching recipe details: $error');
  // }
}
