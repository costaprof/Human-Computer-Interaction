import 'package:was_essen/models/list_zutat.dart';

import 'database_service.dart';

class ListZutatenTable {
  final List<String> table = ['Einkaufsliste', 'Inventar'];

  Future<void> addListZutat(
      {required int zutatID,
      required String table,
      int anzahl = -1,
      int erledigt = -1}) async {
    // print('ListZutatenTable().addListZutat(zutatID: zutatID, table: table)');
    final database = await DatabaseService().database;
  }

  Future<void> deleteListZutat({required String table,
    required int zutatID}) async{
    final database = await DatabaseService().database;
    await database.delete(table, where: 'zutatID = ?', whereArgs: [zutatID]);
  }

  Future<List<Map<String, Object?>>> fetchRawListZutatByID(
      {required int zutatID, required String table}) async {
    // print('ListZutatenTable().fetchRawListZutatByID(zutatID: zutatID, table: table)');
    final database = await DatabaseService().database;
    return await database.query(table,
        columns: ["zutatID", "zutatID", "erledigt"],
        where: 'zutatID = ?',
        whereArgs: [zutatID]);
  }

  Future<List<Map<String, Object?>>> fetchRawListZutaten(
      {required String table}) async {
    // print('ListZutatenTable().fetchRawListZutaten(table: table)');
    final database = await DatabaseService().database;
    return await database.rawQuery(
        """SELECT id,zutatID,name,einheit,anzahl,erledigt FROM $table JOIN Zutaten ON Zutaten.id = RezeptZutaten.zutatID;""");
  }

  Future<List<ListZutat>> fetchListZutaten({required String table}) async {
    // print('ListZutatenTable().fetchRezepte(table: table)');
    List<Map<String, Object?>> lrezepte =
        await fetchRawListZutaten(table: table);
    if (lrezepte.isEmpty) {
      return [];
    } else {
      return lrezepte
          .map((rezept) => ListZutat.fromSqfliteDatabase(rezept))
          .toList();
    }
  }

  Future<void> updateListZutat(
      {required String table,
      required int zutatID,
      int anzahl = -1,
      int erledigt = -1}) async {
    final database = await DatabaseService().database;
    if (anzahl != -1) {
      await database.update(table, {'anzahl': anzahl},
          where: 'zutatID = ?', whereArgs: [zutatID]);
    }
    if (erledigt != -1) {
      await database.update(table, {'erledigt': erledigt},
          where: 'zutatID = ?', whereArgs: [zutatID]);
    }
  }
}
