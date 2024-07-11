import 'database_service.dart';
import 'rezepte_table.dart';

class MeineRezepteTable {
  RezepteTable rezepteTable = RezepteTable();

  Future<void> addToMeineRezepte({required int rezeptID}) async {
    // print('MeineRezepteTable().addToMeineRezepte(rezeptID: rezeptID)');
    final database = await DatabaseService().database;
    if (await rezepteTable.checkIfRezeptIdNotExists(id: rezeptID)) {
      await database.insert("MeineRezepte", {"rezeptID": rezeptID});
    }
  }

  Future<void> deleteFromMeineRezepte({required int rezeptID}) async {
    // print('MeineRezepteTable().deleteFromMeineRezepte(rezeptID: rezeptID)');
    final database = await DatabaseService().database;
    await database
        .delete("MeineRezepte", where: 'rezeptID = ?', whereArgs: [rezeptID]);
  }
}