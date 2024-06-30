import 'package:flutter/material.dart';
import 'package:was_essen/models/rezept.dart';
import '../models/rezept.dart';

class RecipesProvider extends ChangeNotifier {
  final List<Rezept> _recipes = [];

  void addRecipe(Rezept recipe) {
    _recipes.add(recipe);
    notifyListeners();
  }

  List<Rezept> get recipes => _recipes;

  Rezept? getRecipe(int index) {
    if (index < 0 || index >= _recipes.length) {
      return null;
    }
    return _recipes[index];
  }

  void updateRecipe(int index, Rezept updatedRecipe) {
    if (index < 0 || index >= _recipes.length) {
      return;
    }
    _recipes[index] = updatedRecipe;
    notifyListeners();
  }

  void deleteRecipe(int index) {
    if (index < 0 || index >= _recipes.length) {
      return;
    }
    _recipes.removeAt(index);
    notifyListeners();
  }
}
