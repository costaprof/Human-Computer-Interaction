import 'package:flutter/cupertino.dart';
import 'package:sqflite/sqflite.dart';
import 'package:was_essen/DatenDb/database_service.dart';
import 'package:was_essen/DatenDb/model/rezept.dart';
import 'dart:typed_data';
import 'package:flutter/services.dart';

class DatenDb extends ChangeNotifier {
  List<Rezept> rezepte = [];
  Rezept rezept = Rezept(
      id: -1,
      name: 'name',
      bewertung: -1,
      zubereitung: 'zubereitung',
      notizen: 'notizen',
      image: 'image');

  List<Rezept> getRezepte() {
    return rezepte;
  }

  initialData() async {
    final ByteData data1 =
        await rootBundle.load('assets/all-american-burger.png');
    Uint8List bytes = data1.buffer.asUint8List();
    addRezept(name: 'name', image: bytes);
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

    //await database.execute("""CREATE TABLE IF NOT EXISTS Zutaten(
    //"id" INTEGER PRIMARY KEY ASC, name TEXT)
    //PRIMARY KEY("id" AUTOINCREMENT
    //);""");
  }

  Future addRezept(
      {required String name,
      String zubereitung = "",
      String notizen = "",
      image}) async {
    final database = await DatabaseService().database;
    // await database.rawInsert(
    //   """INSERT INTO Rezepte(name, zubereitung, notizen, image) VALUES (?,?,?,?)""",
    //   [name, zubereitung, notizen, image
    //   ],);
    await database.insert("Rezepte", {
      "name": name,
      "bewertung": -1,
      "zubereitung": zubereitung,
      "notizen": notizen,
      "image": image
    });
    print('${image}');
  }

  Future<List<Rezept>> fetchAll() async {
    final database = await DatabaseService().database;
    final lrezepte = await database.rawQuery(
        '''SELECT * from Rezepte ORDER BY COALESCE(id,name,bewertung,zubereitung,notizen,image)''');
    return lrezepte
        .map((rezept) => Rezept.fromSqfliteDatabase(rezept))
        .toList();
  }

  fetchById(int id) async {
    final database = await DatabaseService().database;
    final lrezept =
        await database.rawQuery('''SELECT * from Rezepte WHERE id = ?''', [id]);
    rezept = Rezept.fromSqfliteDatabase(lrezept.first);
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
