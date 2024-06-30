import 'package:flutter/material.dart';
import 'package:was_essen/models/Gekocht.dart';
import 'package:was_essen/models/rezept.dart';
import 'package:was_essen/models/zutat.dart';
import 'package:was_essen/DatenDb/datendb.dart';

class FoodProvider extends ChangeNotifier {
  final DatenDb _datenDb;

  FoodProvider(this._datenDb) {
    _initializeData();
  }

  void _initializeData() async {
    await _datenDb.initialData();
    notifyListeners();
  }

  Future<List<Rezept>> get rezepte async => await _datenDb.fetchRezepte();
  Future<List<Rezept>> get meineRezepte async => await _fetchMeineRezepte();
  Future<List<Zutat>> get einkaufsliste async => await _fetchEinkaufsliste();
  Future<List<Zutat>> get inventar async => await _fetchInventar();
  Future<List<String>> get stichwortsuchverlauf async =>
      await _fetchStichwortsuchverlauf();
  Future<List<Gekocht>> get kochverlauf async => await _fetchKochverlauf();

  Future<List<Rezept>> searchInRezepte(String suchbegriff) async {
    List<Rezept> allRezepte = await rezepte;
    return allRezepte
        .where((rezept) => rezept.name.contains(suchbegriff))
        .toList();
  }

  Future<void> addRezept(Rezept rezept) async {
    await _datenDb.addRezept(
      name: rezept.name,
      zubereitung: rezept.zubereitung,
      notizen: rezept.notizen,
      image: rezept.imagePath,
    );
    notifyListeners();
  }

  Future<void> addToMeineRezepte(Rezept rezept) async {
    // Implement add to meineRezepte in the database
    notifyListeners();
  }

  Future<void> addToEinkaufsliste(Zutat zutat) async {
    // Implement add to einkaufsliste in the database
    notifyListeners();
  }

  Future<void> addToInventar(Zutat zutat) async {
    // Implement add to inventar in the database
    notifyListeners();
  }

  Future<void> addToStichwortsuchverlauf(String stichwort) async {
    // Implement add to stichwortsuchverlauf in the database
    notifyListeners();
  }

  Future<void> addToKochverlauf(Gekocht gekocht) async {
    // Implement add to kochverlauf in the database
    notifyListeners();
  }

  Future<List<Rezept>> _fetchMeineRezepte() async {
    // Implement fetch meineRezepte from the database
    return [];
  }

  Future<List<Zutat>> _fetchEinkaufsliste() async {
    // Implement fetch einkaufsliste from the database
    return [];
  }

  Future<List<Zutat>> _fetchInventar() async {
    // Implement fetch inventar from the database
    return [];
  }

  Future<List<String>> _fetchStichwortsuchverlauf() async {
    // Implement fetch stichwortsuchverlauf from the database
    return [];
  }

  Future<List<Gekocht>> _fetchKochverlauf() async {
    // Implement fetch kochverlauf from the database
    return [];
  }
}
