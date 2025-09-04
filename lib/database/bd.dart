import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' as sql;
import 'package:sqflite/sqflite.dart';

class SqlDb {
  static Future<void> createTables(sql.Database database) async {
    await database.execute("""CREATE TABLE item (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOR NULL,
    title TEXT,
    description TEXT,
    createAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
    )
    """);
  }

  static Future<sql.Database> db() async {
    return sql.openDatabase(
      'dbteste.db',
      version: 1,
      onCreate: (sql.Database database, int version) async {
        await createTables(database);
      },
    );
  }

  Future<void> printDatabasePath() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'dbteste.db');

    print('O caminho para o banco de dados é $path');
  }

  //Insert
  static Future<int> insert(String title, String? description) async {
    final db = await SqlDb.db();

    final data = {'title': title, 'description': description};
    final id = await db.insert('items', data,
        conflictAlgorithm: sql.ConflictAlgorithm.replace);
    return id;
  }

  //Mostra todos itens
  static Future<List<Map<String, dynamic>>> buscarTodos() async {
    final db = await SqlDb.db();
    return db.query('items', orderBy: "id");
  }

//Buscar por itens
  static Future<List<Map<String, dynamic>>> buscaPorItem(int id) async {
    final db = await SqlDb.db();
    return db.query('items', where: "id = ?", whereArgs: [id], limit: 1);
  }

//Update
  static Future<int> atualizaItem(
      int id, String title, String? description) async {
    final db = await SqlDb.db();

    final data = {
      'title': title,
      'description': description,
      'createdAt': DateTime.now().toString()
    };

    final result =
        await db.update('items', data, where: 'id = ?', whereArgs: [id]);
    return result;
  }

//Delete
  static Future<void> deleteItem(int id) async {
    final db = await SqlDb.db();
    try {
      await db.delete('items', where: "id = ?", whereArgs: [id]);
    } catch (err) {
      debugPrint("Algo deu errado na exclusão do item: $err");
    }
  }
}
