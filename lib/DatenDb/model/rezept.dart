import 'package:flutter/widgets.dart';
import 'package:was_essen/DatenDb/utitility.dart';
import 'dart:typed_data';

class Rezept {
  final int id;
  final String name;
  final int bewertung;
  final String zubereitung;
  final String notizen;
  final image;
  Rezept(
      {required this.id,
      required this.name,
      required this.bewertung,
      required this.zubereitung,
      required this.notizen,
      required this.image});

  factory Rezept.fromSqfliteDatabase(Map<String, dynamic> map) => Rezept(
        id: map['id']?.toInt() ?? -1,
        name: map['name'] ?? '',
        bewertung: map['bewertung'] ?? '',
        zubereitung: map['zubereitung'] ?? '',
        notizen: map['notizen'] ?? '',
        image: map['image'],
      );
}
