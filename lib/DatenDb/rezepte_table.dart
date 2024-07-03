import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import './database_service.dart';
import '../models/rezept.dart';
import 'package:flutter/services.dart';

class RezepteTable {
  Future addRezept(
      {required String name,
      required int id,
      required String zubereitung,
      required String notizen,
      required Uint8List image}) async {
    final database = await DatabaseService().database;
    if (await checkIfRezeptIdNotExists(id: id)) {
      await database.insert("Rezepte", {
        "id": id == -1 ? '' : id,
        "name": name,
        "bewertung": -1,
        "zubereitung": zubereitung,
        "notizen": notizen,
        "image": image
      });
    }
  }

  Future<bool> checkIfRezeptIdNotExists({required int id}) async {
    if (id >= 1) {
      List<Map<String, Object?>> rawRezept = await fetchRawRezeptByID(id);
      if (rawRezept.isEmpty) {
        return true;
      } else {
        return false;
      }
    } else {
      return true;
    }
  }

  Future<List<Map<String, Object?>>> fetchRawRezepte() async {
    final database = await DatabaseService().database;
    //return await database.rawQuery(
    //    '''SELECT * from Rezepte ORDER BY COALESCE(id,name,bewertung,zubereitung,notizen,image)''');
    return await database.query("Rezepte", columns: [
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
    if (lrezepte.isEmpty) {
      return [];
    } else {
      return lrezepte
          .map((rezept) => Rezept.fromSqfliteDatabase(rezept))
          .toList();
    }
  }

  Future<List<Map<String, Object?>>> fetchRawRezeptByID(int id) async {
    final database = await DatabaseService().database;
    //return await database.rawQuery('''SELECT * from Rezepte WHERE id = ?''', [id]);
    return await database.query("Rezepte",
        columns: ["id", "name", "bewertung", "zubereitung", "notizen", "image"],
        where: 'id = ?',
        whereArgs: [id]);
  }

  Future<Rezept> fetchRezeptByID(int id) async {
    final rawRezept = await fetchRawRezeptByID(id);
    return Rezept.fromSqfliteDatabase(rawRezept.first);
  }

  Future updateRezept(
      {required int id,
      String name = "",
      String zubereitung = "",
      String notizen = ""}) async {
    final database = await DatabaseService().database;
    await database.update(
      "Rezepte",
      {
        if (name != "") "name": name,
        if (zubereitung != "") "zubereitung": zubereitung,
        if (notizen != "") "notizen": notizen,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future updateRezeptImage({required int id, required Uint8List image}) async {
    final database = await DatabaseService().database;
    await database.update(
      "Rezepte",
      {"image": image},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteRezept(int id) async {
    final database = await DatabaseService().database;
    // await database.rawDelete('''DELETE FROM Rezepte WHERE id = ?''', [id]);
    await database.delete("Rezepte", where: 'id = ?', whereArgs: [id]);
  }
}
