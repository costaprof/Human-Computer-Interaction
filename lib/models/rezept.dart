
import 'package:was_essen/models/zutat.dart';

// class Rezept {
//   final int id;
//   String imagePath;
//   String name;
//   int bewertung;
//   List<Zutat> zutaten;
//   String zubereitung;
//   String notizen;
//
//   Rezept({
//     this.id = 0,
//     required this.imagePath,
//     required this.name,
//     this.bewertung = 0,
//     required this.zutaten,
//     required this.zubereitung,
//     required this.notizen,
//   });
//
//   // Factory constructor for creating a new Rezept instance from a map.
//   factory Rezept.fromSqfliteDatabase(Map<String, dynamic> map) {
//     return Rezept(
//       id: map['id']?.toInt() ?? -1,
//       imagePath: map['imagePath'] ?? '',
//       name: map['name'] ?? '',
//       bewertung: map['bewertung']?.toInt() ?? 0,
//       zutaten:
//           (map['zutaten'] as List).map((item) => Zutat.fromMap(item)).toList(),
//       zubereitung: map['zubereitung'] ?? '',
//       notizen: map['notizen'] ?? '',
//     );
//   }
//
//   // Getters
//   String get getImagePath => imagePath;
//   String get getName => name;
//   int get getBewertung => bewertung;
//   List<Zutat> get getZutaten => zutaten;
//   String get getZubereitung => zubereitung;
//   String get getNotizen => notizen;
//
//   // Setters
//   set setImagePath(String newImagePath) {
//     imagePath = newImagePath;
//   }
//
//   set setName(String newName) {
//     name = newName;
//   }
//
//   set setBewertung(int newBewertung) {
//     bewertung = newBewertung;
//   }
//
//   set setZutaten(List<Zutat> newZutaten) {
//     zutaten = newZutaten;
//   }
//
//   set setZubereitung(String newZubereitung) {
//     zubereitung = newZubereitung;
//   }
//
//   set setNotizen(String newNotizen) {
//     notizen = newNotizen;
//   }
// }


class Rezept{
  final int id;
  final String name;
  final int bewertung;
  final String zubereitung;
  final String notizen;
  final image;
  Rezept({
    required this.id,
    required this.name,
    required this.bewertung,
    required this.zubereitung,
    required this.notizen,
    required this.image
  });

  factory Rezept.fromSqfliteDatabase(Map<String, dynamic> map) => Rezept(
    id: map['id']?.toInt() ?? -1,
    name: map['name'] ?? '',
    bewertung: map['bewertung'] ?? '',
    zubereitung: map['zubereitung'] ?? '',
    notizen: map['notizen'] ?? '',
    image: map['image'],
  );
}
