import './database_service.dart';

class ZutatenTable {
  Future addZutat({required String name, int id = -1}) async {
    final database = await DatabaseService().database;
    if(await checkIfZutatIdNotExists(id: id)){
      await database.insert(
          "Zutaten",
          {"id": id == -1 ? '' : id,
            "name": name
          }
      );
    }

  }

  Future<bool> checkIfZutatIdNotExists({required int id}) async{
    if(id>=0) {
      List<Map<String, Object?>> rawZutat = await fetchRawZutatByID(id);
      if (rawZutat.isEmpty) {
        return true;
      } else {
        return false;
      }
    }else{
      return true;
    }
  }

  Future<List<Map<String, Object?>>> fetchRawZutatByID(int id) async {
    final database = await DatabaseService().database;
    return await database.query(
        "Zutaten",
        columns: ["id", "name"],
        where: 'id = ?',
        whereArgs: [id]
    );
  }
}
