import 'package:flutter/material.dart';
import 'package:was_essen/models/Gekocht.dart';
import 'package:was_essen/models/rezept.dart';
import 'package:was_essen/models/zutat.dart';

class Provider extends ChangeNotifier {
  final List<Rezept> _rezepte = [];
  final List<Rezept> _meineRezepte = [];
  final List<Zutat> _einkaufsliste = [];
  final List<Zutat> _inventar = [];
  final List<String> _stichwortsuchverlauf = [];
  final List<Gekocht> _kochverlauf = [];

  // Getter methods
  List<Rezept> get rezepte => _rezepte;
  List<Rezept> get meineRezepte => _meineRezepte;
  List<Zutat> get einkaufsliste => _einkaufsliste;
  List<Zutat> get inventar => _inventar;
  List<String> get stichwortsuchverlauf => _stichwortsuchverlauf;
  List<Gekocht> get kochverlauf => _kochverlauf;

  // Method to search in recipes
  List<Rezept> searchInRezepte(String suchbegriff) {
    return _rezepte
        .where((rezept) => rezept.name.contains(suchbegriff))
        .toList();
  }

  // Method to get my recipes
  List<Rezept> getMeineRezepte() {
    return _meineRezepte;
  }

  // Method to add a recipe to my recipes
  void addToMeineRezepte(Rezept rezept) {
    _meineRezepte.add(rezept);
    notifyListeners();
  }

  // Method to get shopping list
  List<Zutat> getEinkaufsliste() {
    return _einkaufsliste;
  }

  // Method to add to shopping list
  void addToEinkaufsliste(Zutat zutat) {
    _einkaufsliste.add(zutat);
    notifyListeners();
  }

  // Method to mark an item in the shopping list as done
  // void setEinkaufslisteErledigt(bool erledigt, int zutatPosition) {
  //   if (zutatPosition >= 0 && zutatPosition < _einkaufsliste.length) {
  //     _einkaufsliste[zutatPosition].erledigt = erledigt;
  //     notifyListeners();
  //   }
  // }

  // Method to get inventory
  List<Zutat> getInventar() {
    return _inventar;
  }

  // Method to add to inventory
  void addToInventar(Zutat zutat) {
    _inventar.add(zutat);
    notifyListeners();
  }

  // Method to mark an item in the inventory as done
  // void setInventarErledigt(bool erledigt, int zutatPosition) {
  //   if (zutatPosition >= 0 && zutatPosition < _inventar.length) {
  //     _inventar[zutatPosition].erledigt = erledigt;
  //     notifyListeners();
  //   }
  // }

  // Method to get search history
  List<String> getStichwortsuchverlauf() {
    return _stichwortsuchverlauf;
  }

  // Method to add to search history
  void addToStichwortsuchverlauf(String stichwort) {
    _stichwortsuchverlauf.add(stichwort);
    notifyListeners();
  }

  // Method to get cooking history
  List<Gekocht> getKochverlauf() {
    return _kochverlauf;
  }

  // Method to add to cooking history
  void addToKochverlauf(Gekocht gekocht) {
    _kochverlauf.add(gekocht);
    notifyListeners();
  }
}
