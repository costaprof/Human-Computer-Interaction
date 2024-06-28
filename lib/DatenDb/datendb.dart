import 'package:flutter/cupertino.dart';
import 'package:sqflite/sqflite.dart';
import 'package:was_essen/DatenDb/database_service.dart';
import 'package:was_essen/DatenDb/model/rezept.dart';
import 'dart:typed_data';
import 'package:flutter/services.dart';

class DatenDb extends ChangeNotifier {

  initialData() async {
    final ByteData data1 =
    await rootBundle.load('assets/all-american-burger.png');
    Uint8List bytes = data1.buffer.asUint8List();
    final rawRezept = await fetchRawRezeptByID(0);
    if (rawRezept.isNotEmpty){
      addRezept(name: 'All American Burger', zubereitung: "Die Zwiebel schälen, fein würfeln und mit dem Hackfleisch vermischen.\nDas Rinderhack mit Worcestersauce, Salz und Pfeffer kräftig würzen und daraus 4 flache Burger formen. Das Öl in einer Pfanne erhitzen und die Burger darin kräftig anbraten, anschließend auf kleiner Flamme 6 Minuten durchbraten, einmal wenden. Kurz bevor die Burger gar sind, auf jeden 1 Scheibe Käse legen und schmelzen lassen.\nIn der Zwischenzeit den Salat waschen und trocken schleudern. Die Tomaten waschen, trocknen, den grünen Stielansatz entfernen und die Tomaten in Scheiben schneiden.\nDie Hamburgerbrötchen halbieren und jeweils mit der Schnittfläche nach oben unter dem Backofengrill knusprig toasten.\nAnschließend alle unteren Hälften mit Salat belegen, darauf je 1 Burger mit geschmolzener Käsescheibe geben und mit der oberen Hälfte der Hamburgerbrötchen bedecken. Sofort servieren.\nTipp: Die All-American Burger können je nach Geschmack zusätzlich mit Gurken- und Zwiebelscheiben belegt und mit Senf oder Mayonnaise bestrichen werden. ", image: bytes);
    }
  }

  Future<void> createTable(Database database) async {
    //await database.execute("""CREATE TABLE IF NOT EXISTS $tableName (
    //"id"  INTEGER NOT NULL,
    //"title" TEXT NOT NULL,
    //"created_at"  INTEGER NOT NULL DEFAULT (cast(strftime('%s','now') as integer)),
    //"updated_at"  INTEGER,
    //PRIMARY KEY("id" AUTOINCREMENT)
    //);""");

    await database.execute("""CREATE TABLE IF NOT EXISTS Rezepte(
    "id" INTEGER, 
    "name" TEXT DEFAULT "", 
    "bewertung" INTEGER DEFAULT 0, 
    "zubereitung" TEXT DEFAULT "", 
    "notizen" TEXT DEFAULT "",
    "image" JSON , 
    PRIMARY KEY("id" AUTOINCREMENT)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS Zutaten(
    "id" INTEGER, 
    "name" TEXT,
    PRIMARY KEY("id" AUTOINCREMENT)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS MeineRezepte(
    "rezeptID" INTEGER,
    PRIMARY KEY("rezeptID"),
    FOREIGN KEY (rezeptID) REFERENCES Rezepte(id)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS Einkaufsliste(
    "zutatID" INTEGER,
    "eingekauft" INTEGER,
    PRIMARY KEY("zutatID"),
    FOREIGN KEY (zutatID) REFERENCES Zutaten(id)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS Inventar(
    "zutatID" INTEGER,
    "eingekauft" INTEGER,
    PRIMARY KEY("zutatID"),
    FOREIGN KEY (zutatID) REFERENCES Zutaten(id)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS Stichwortsuchverlauf(
    "id" INTEGER,
    "datetime" INTEGER,
    "suchbegriff" TEXT,
    PRIMARY KEY("id" AUTOINCREMENT)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS Kochverlauf(
    "id" INTEGER,
    "datetime" INTEGER,
    "rezeptID" INTEGER,
    PRIMARY KEY("id" AUTOINCREMENT),
    FOREIGN KEY (rezeptID) REFERENCES Rezepte(id)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS RezeptZutaten(
    "rezeptID" INTEGER,
    "zutatID" INTEGER,
    "anzahl" DOUBLE,
    "einheit" TEXT,
    PRIMARY KEY(rezeptID,zutatID),
    FOREIGN KEY (rezeptID) REFERENCES Rezepte(id),
    FOREIGN KEY (zutatID) REFERENCES Zutaten(id)
    );""");
  }

  Future addRezept({required String name,
    String zubereitung = "",
    String notizen = "",
    image}) async {
    final database = await DatabaseService().database;
    await database.insert("Rezepte", {
      "name": name,
      "bewertung": -1,
      "zubereitung": zubereitung,
      "notizen": notizen,
      "image": image
    });
    //print('${image}');
  }

  Future<List<Map<String, Object?>>> fetchRawRezepte() async {
    final database = await DatabaseService().database;
    //return await database.rawQuery(
    //    '''SELECT * from Rezepte ORDER BY COALESCE(id,name,bewertung,zubereitung,notizen,image)''');
    return await database.query("Rezepte",
        columns: [
          "id",
          "name",
          "bewertung",
          "zubereitung",
          "notizen",
          "image"
        ]);
  }

  Future<List<Rezept>> fetchRezepte() async {
    List<Map<String, Object?>> lrezepte = await fetchRawRezepte();
    return lrezepte
        .map((rezept) => Rezept.fromSqfliteDatabase(rezept))
        .toList();
  }

  Future<List<Map<String, Object?>>> fetchRawRezeptByID(int id) async {
    final database = await DatabaseService().database;
    //return await database.rawQuery('''SELECT * from Rezepte WHERE id = ?''', [id]);
    return await database.query("Rezepte",
        columns: ["id", "name", "bewertung", "zubereitung", "notizen", "image"],
        where: 'id = ?',
        whereArgs: [id]
    );
  }

  Future<Rezept> fetchRezeptById(int id) async {
    final rawRezept = await fetchRawRezeptByID(id);
    return Rezept.fromSqfliteDatabase(rawRezept.first);
  }
//
// Future<int> update({required int id, String? title}) async {
//   final database = await DatabaseService().database;
//   return await database.update(
//     tableName,
//     {
//       if(title != null) 'title': title,
//       'updated_at': DateTime.now().millisecondsSinceEpoch,
//     },
//     where: 'id = ?',
//     conflictAlgorithm: ConflictAlgorithm.rollback,
//     whereArgs: [id],
//   );
// }
//
// Future<void> delete(int id) async{
//   final database = await DatabaseService().database;
//   await database.rawDelete('''DELETE FROM $tableName WHERE id = ?''', [id]);
// }
}
