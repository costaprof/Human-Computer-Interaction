import './database_service.dart';

class ZutatenTable {
  static int idCounter = 2;

  Future addZutat(
      {required String name,
        int id = -1,
        String einheit = ""
      }) async {
    final database = await DatabaseService().database;
    int newId = id == -1 ? await getIdCounter() : id;
      if (await checkIfZutatIdNotExists(id: id)) {
        await database.insert("Zutaten",
            {"id": newId,
              "name": name,
              "einheit": einheit});
      }

  }

  Future<bool> checkIfZutatIdNotExists({required int id}) async{
    if(id>=1) {
      List<Map<String, Object?>> rawZutat = await fetchRawZutatByID(id);
      if (rawZutat.isEmpty) {
        return true;
      } else {
        return false;
      }
    } else {
      return true;
    }
  }

  Future<bool> checkIfZutatNotExists({required String name, required String einheit}) async{
    final database = await DatabaseService().database;
    List<Map<String, Object?>> rawZutat = await database.query("Zutaten",
        columns: ["id", "name", "einheit"], where: 'name = ? AND einheit = ?', whereArgs: [name,einheit]);
    if(rawZutat.isEmpty){
      return true;
    }else{
      return false;
    }
  }

  Future<List<Map<String, Object?>>> fetchRawZutatByID(int id) async {
    final database = await DatabaseService().database;
    return await database.query("Zutaten",
        columns: ["id", "name", "einheit"], where: 'id = ?', whereArgs: [id]);
  }

  Future<int> getIdCounter() async {
    bool isIdAvailable = false;
    while (!isIdAvailable) {
      ZutatenTable.idCounter += 1;
      if (await checkIfZutatIdNotExists(id: ZutatenTable.idCounter)) {
          isIdAvailable = true;
      }
    }
    return ZutatenTable.idCounter;
  }
}
