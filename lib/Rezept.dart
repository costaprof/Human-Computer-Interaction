//import 'dart:ui';
import 'package:was_essen/Zutat.dart';
import 'package:flutter/material.dart';

class Rezept {
  String imagePath; // Change this to String
  String name;
  List<Zutat> zutaten;
  String zubereitung;
  String notizen;

  Rezept(this.imagePath, this.name, this.zutaten, this.zubereitung, this.notizen); // Change this to imagePath

  // Getters
  String get getImagePath => imagePath; // This now returns a String
  String get getName => name;
  List<Zutat> get getZutaten => zutaten;
  String get getZubereitung => zubereitung;
  String get getNotizen => notizen;

  // Setters
  set setImagePath(String newImagePath) { // Change this to setImagePath
    imagePath = newImagePath;
  }

  set setName(String newName) {
    name = newName;
  }

  set setZutaten(List<Zutat> newZutaten) {
    zutaten = newZutaten;
  }

  set setZubereitung(String newZubereitung) {
    zubereitung = newZubereitung;
  }

  set setNotizen(String newNotizen) {
    notizen = newNotizen;
  }
}