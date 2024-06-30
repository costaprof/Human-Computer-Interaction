import 'package:flutter/material.dart';
import '../models/zutat.dart';

class ZutatProvider extends ChangeNotifier {
  final List<Zutat> _ingredients = [];

  void addZutat(Zutat z) {
    _ingredients.add(z);
    notifyListeners();
  }

  List<Zutat> get ingredients => _ingredients;

  Zutat? getZutat(int index) {
    if (index < 0 || index >= _ingredients.length) {
      return null;
    }
    return _ingredients[index];
  }

  void updateZutat(int index, Zutat updatedZutat) {
    if (index < 0 || index >= _ingredients.length) {
      return;
    }
    _ingredients[index] = updatedZutat;
    notifyListeners();
  }

  void deleteZutat(int index) {
    if (index < 0 || index >= _ingredients.length) {
      return;
    }
    _ingredients.removeAt(index);
    notifyListeners();
  }
}
