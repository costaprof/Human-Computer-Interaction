//import 'dart:ui';
import 'package:was_essen/Zutat.dart';
import 'package:flutter/material.dart';

class Rezept {
  Image image;
  String name;
  List<Zutat> zutaten;
  String zubereitung;
  String notizen;

  Rezept(this.image, this.name, this.zutaten, this.zubereitung, this.notizen);

  // Getters
  Image get getImage => image;
  String get getName => name;
  List<Zutat> get getZutaten => zutaten;
  String get getZubereitung => zubereitung;
  String get getNotizen => notizen;

  // Setters
  set setImage(Image newImage) {
    image = newImage;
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