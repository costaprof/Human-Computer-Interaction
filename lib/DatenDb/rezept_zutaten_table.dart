import './database_service.dart';
import '../models/rezept_zutat.dart';

class RezeptZutatenTable {
  Future addZutatZuRezept(
      {required int rezeptID,
      required int zutatID,
      required double anzahl,
      required String einheit}) async {
    final database = await DatabaseService().database;
    await database.insert("RezeptZutaten", {
      "rezeptID": rezeptID,
      "zutatID": zutatID,
      "anzahl": anzahl,
      "einheit": einheit
    });
  }

  Future<List<Map<String, Object?>>> fetchRawZutatenByID(
      {required int rezeptID}) async {
    final database = await DatabaseService().database;
    return await database.rawQuery(
        """SELECT zutatID,name,anzahl,einheit FROM RezeptZutaten JOIN Zutaten ON Zutaten.id = RezeptZutaten.zutatID ;""");
  }

  Future<List<RezeptZutat>> fetchZutatenByID(
      {required int rezeptID}) async{
    List<Map<String, Object?>> lrezepte = await fetchRawZutatenByID(rezeptID: rezeptID);
    return lrezepte.map((rezeptZutat) => RezeptZutat.fromSqfliteDatabase(rezeptZutat)).toList();
  }
}
