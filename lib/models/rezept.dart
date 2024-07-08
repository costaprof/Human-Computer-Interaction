import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:was_essen/models/zutat.dart';
import './rezept_zutat.dart';
import '../DatenDb/rezept_zutaten_table.dart';

class Rezept {
  final int id;
  final String name;
  final int bewertung;
  final String zubereitung;
  final String notizen;
  final Image image;
  List<RezeptZutat> zutaten;

  Rezept({
    required this.id,
    required this.name,
    required this.bewertung,
    required this.zubereitung,
    required this.notizen,
    required this.image,
    required this.zutaten,
  });

  factory Rezept.fromSqfliteDatabase(Map<String, dynamic> map) => Rezept(
        id: map['id']?.toInt() ?? -1,
        name: map['name'] ?? '',
        bewertung: map['bewertung'] ?? 0,
        zubereitung: map['zubereitung'] ?? '',
        notizen: map['notizen'] ?? '',
        image: Image.memory(Uint8List.fromList(map['image'])),
        zutaten: [],
      );
}
