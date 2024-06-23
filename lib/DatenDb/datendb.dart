import 'package:flutter/cupertino.dart';
import 'package:sqflite/sqflite.dart';
import 'package:was_essen/DatenDb/database_service.dart';
import 'package:was_essen/DatenDb/model/todo.dart';

class DatenDb extends ChangeNotifier {

  Future<void> createTable(Database database) async {
    //await database.execute("""CREATE TABLE IF NOT EXISTS $tableName (
    //"id"  INTEGER NOT NULL,
    //"title" TEXT NOT NULL,
    //"created_at"  INTEGER NOT NULL DEFAULT (cast(strftime('%s','now') as integer)),
    //"updated_at"  INTEGER,
    //PRIMARY KEY("id" AUTOINCREMENT)
    //);""");

    await database.execute("""CREATE TABLE IF NOT EXISTS Rezepte(
    "id" INTEGER NOT NULL, 
    "image" BLOB, 
    "name" TEXT NOT NULL DEFAULT "", 
    "bewertung" INTEGER NOT NULL DEFAULT 0, 
    "zubereitung" TEXT NOT NULL DEFAULT "", 
    "notitzen" TEXT NOT NULL DEFAULT "",
    PRIMARY KEY("id" AUTOINCREMENT
    );""");

    //await database.execute("""CREATE TABLE IF NOT EXISTS Zutaten(
    //"id" INTEGER PRIMARY KEY ASC, name TEXT)
    //PRIMARY KEY("id" AUTOINCREMENT
    //);""");
  }

  Future<int> addRezept({required String title}) async {
    final database = await DatabaseService().database;
    return await database.rawInsert(
      '''INSERT INTO Rezepte(image, name, bewertung, zubereitung, notitzen) VALUES (?,?,?,?)''',
      [title, DateTime
          .now()
          .millisecondsSinceEpoch
      ],);
  }

  Future<List<Todo>> fetchAll() async {
    final database = await DatabaseService().database;
    final todos = await database.rawQuery(
        '''SELECT * from $tableName ORDER BY COALESCE(updated_at,created_at)''');
    return todos.map((todo) => Todo.fromSqfliteDatabase(todo)).toList();
  }

  Future<Todo> fetchById(int id) async {
    final database = await DatabaseService().database;
    final todo = await database.rawQuery(
        '''SELECT * from $tableName WHERE id = ?''', [id]);
    return Todo.fromSqfliteDatabase(todo.first);
  }

  Future<int> update({required int id, String? title}) async {
    final database = await DatabaseService().database;
    return await database.update(
      tableName,
      {
        if(title != null) 'title': title,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      conflictAlgorithm: ConflictAlgorithm.rollback,
      whereArgs: [id],
    );
  }

  Future<void> delete(int id) async{
    final database = await DatabaseService().database;
    await database.rawDelete('''DELETE FROM $tableName WHERE id = ?''', [id]);
  }
}