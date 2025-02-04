import 'package:sqflite/sqflite.dart' as sql;
import 'package:sqflite/sqflite.dart';

class QueryHelper {

  //table creation
  static Future<void> createTable(sql.Database database) async {
    await database.execute("""
    CREATE TABLE note(
      id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
      title TEXT,
      description TEXT,
      time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
    )
    """);
  }
  //ends

  //create database
  static Future<sql.Database> db() async {
    return sql.openDatabase("note_database.db", version: 1,
        onCreate: (sql.Database database, int version) async {
      await createTable(database);
    });
  }
  //ends

  //insert new note to the app
  static Future<int> createNote(String title, String description) async {
    final db = await QueryHelper.db();
    final dataNote = {'title': title, 'description': description};
    final id = await db.insert('note', dataNote);
    return id;
  }
  //ends

  //get all notes
  static Future<List<Map<String, dynamic>>> getAllNotes() async {
    final db = await QueryHelper.db();
    return db.query('note', orderBy: 'id');
  }
  //ends

  //get a single note
  static Future<List<Map<String, dynamic>>> getNote(int id) async {
    final db = await QueryHelper.db();
    return db.query('note', where: "id = ?", whereArgs: [id], limit: 1);
  }
  //ends

  //update note
  static Future<int> updateNote(
      int id, String title, String description) async {
    final db = await QueryHelper.db();
    final dataNote = {
      "title": title,
      "description": description,
      "time": DateTime.now().toString()
    };
    final result =
        await db.update('note', dataNote, where: "id = ?", whereArgs: [id]);
    return result;
  }
  //ends

  //delete note
  static Future<void> deleteNote(int id) async {
    final db = await QueryHelper.db();
    try {
      await db.delete('note', where: "id = ?", whereArgs: [id]);
    } catch (e) {
      e.toString();
    }
  }
  //ends

  //delete all notes
  static Future<void> deleteAllNotes() async {
    final db = await QueryHelper.db();
    try {
      await db.delete('note');
    } catch (e) {
      e.toString();
    }
  }
  //ends

  //get note count
  static Future<int> getNoteCount() async {
    final db = await QueryHelper.db();
    try {
      final count = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM note'),
      );
      return count ?? 0;
    } catch (e) {
      print(e.toString());
      return 0;
    }
  }
  //ends
}
