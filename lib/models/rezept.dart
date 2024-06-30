import 'package:was_essen/models/zutat.dart';

class Rezept {
  final int id;
  String imagePath;
  String name;
  int bewertung;
  List<Zutat> zutaten;
  String zubereitung;
  String notizen;

  Rezept({
    this.id = 0,
    required this.imagePath,
    required this.name,
    this.bewertung = 0,
    required this.zutaten,
    required this.zubereitung,
    required this.notizen,
  });

  factory Rezept.fromSqfliteDatabase(Map<String, dynamic> data) {
    return Rezept(
      id: data['id'] as int,
      name: data['name'] as String,
      bewertung: data['bewertung'] as int? ?? 0,
      zubereitung: data['zubereitung'] as String? ?? '',
      notizen: data['notizen'] as String? ?? '',
      imagePath: data['image'] as String? ?? '',
      zutaten: (data['zutaten'] as List<dynamic>?)
              ?.map((item) => Zutat.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  // Getters
  String get getImagePath => imagePath;
  String get getName => name;
  int get getBewertung => bewertung;
  List<Zutat> get getZutaten => zutaten;
  String get getZubereitung => zubereitung;
  String get getNotizen => notizen;

  // Setters
  set setImagePath(String newImagePath) {
    imagePath = newImagePath;
  }

  set setName(String newName) {
    name = newName;
  }

  set setBewertung(int newBewertung) {
    bewertung = newBewertung;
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
