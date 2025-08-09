import 'package:notes_app/model/notes_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class SqlDb {
  static Database? _db;

  Future<Database> get db async {
    _db ??= await _initializeDb();
    return _db!;
  }

  Future<Database> _initializeDb() async {
    String dataBasePath = await getDatabasesPath();
    String path = join(dataBasePath, "my_notes.db");

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onOpen: (db) async {
        // Enable foreign key constraints
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        note TEXT NOT NULL,
        creation_date TEXT NOT NULL,
        last_modified_date TEXT
      )
    ''');
  }

  static Future<List<Notes>> loadNotes() async {
    final db = await SqlDb().db;
    final List<Map<String, dynamic>> result = await db.query(
      'notes',
      orderBy: 'last_modified_date DESC', // newest modified first
    );
    return result.map((map) => Notes.fromMap(map)).toList();
  }

  static Future<int> addNote(Notes note) async {
    final db = await SqlDb().db;
    return await db.insert(
      'notes',
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<int> updateNote(Notes note) async {
    final db = await SqlDb().db;
    return await db.update(
      'notes',
      {
        'title': note.title,
        'note': note.note,
        'last_modified_date': note.lastModifiedDate.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  static Future<int> deleteNote(int noteId) async {
    final db = await SqlDb().db;
    return await db.delete('notes', where: 'id = ?', whereArgs: [noteId]);
  }
}
