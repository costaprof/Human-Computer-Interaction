import './database_service.dart';
import '../models/rezept.dart';

class RezepteTable{
  Future addRezept(
      {required String name,
        required int id,
        required String zubereitung,
        required String notizen,
        required image}) async {
    final database = await DatabaseService().database;
      if(await checkIfRezeptIdNotExists(id: id)){
        await database.insert("Rezepte", {
          "id": id==-1 ? '' : id,
          "name": name,
          "bewertung": -1,
          "zubereitung": zubereitung,
          "notizen": notizen,
          "image": image
        });
      }
  }

  Future<bool> checkIfRezeptIdNotExists({required int id}) async{
      if(id>=1) {
        List<Map<String, Object?>> rawRezept = await fetchRawRezeptByID(id);
        if (rawRezept.isEmpty) {
          return true;
        } else {
          return false;
        }
      }else{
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
    if(lrezepte.isEmpty){
      return [];
    }else{
      return lrezepte
          .map((rezept) => Rezept.fromSqfliteDatabase(rezept))
          .toList();
    }

  }

  Future<List<Map<String, Object?>>> fetchRawRezeptByID(int id) async {
    final database = await DatabaseService().database;
    //return await database.rawQuery('''SELECT * from Rezepte WHERE id = ?''', [id]);
    return await database.query(
        "Rezepte",
        columns: ["id", "name", "bewertung", "zubereitung", "notizen", "image"],
        where: 'id = ?',
        whereArgs: [id]
    );
  }

  Future<Rezept> fetchRezeptByID(int id) async {
    final rawRezept = await fetchRawRezeptByID(id);
    return Rezept.fromSqfliteDatabase(rawRezept.first);
  }

// Future<int> updateRezept({required int id, String? title}) async {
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
// Future<void> deleteRezept(int id) async{
//   final database = await DatabaseService().database;
//   await database.rawDelete('''DELETE FROM $tableName WHERE id = ?''', [id]);
// }
}