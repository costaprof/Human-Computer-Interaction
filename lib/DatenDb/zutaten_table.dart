import './database_service.dart';
import '../models/zutat.dart';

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

  Future<List<Map<String, Object?>>> fetchRawZutatByID(int id) async {
    final database = await DatabaseService().database;
    return await database.query("Zutaten",
        columns: ["id", "name", "einheit"], where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, Object?>>> fetchRawZutaten() async {
    final database = await DatabaseService().database;
    return await database.query("Zutaten",
        columns: ["id", "name", "einheit"]);
  }
  
  Future<Zutat> fetchZutatByID(int id) async{
    List<Map<String, Object?>> lzutaten = await fetchRawZutatByID(id);

      return Zutat.fromSqfliteDatabase(lzutaten.first);
  }

  Future<List<Zutat>> fetchZutaten() async{
    List<Map<String, Object?>> lzutaten = await fetchRawZutaten();
    if(lzutaten.isEmpty){
      return [];
    }else{
      return lzutaten.map((zutat) => Zutat.fromSqfliteDatabase(zutat)).toList();
    }
  }

  Future<int> getZutatId({required String name, required String einheit}) async{
    final database = await DatabaseService().database;
    List<Map<String, Object?>> rawZutat = await database.query("Zutaten",
        columns: ["id", "name", "einheit"], where: 'name = ? AND einheit = ?', whereArgs: [name,einheit]);
    if(rawZutat.isEmpty){
      return -1;
    }else{
      Map<String, Object?> map = rawZutat.first;
      
      return int.parse(map['id'].toString());
    }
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
