import 'package:flutter_localdb/models/note_models.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('notes.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = '$dbPath/$filePath';

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        deadline TEXT,
        updatedAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE tags (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        color INTEGER NOT NULL DEFAULT 4280391411
      )
    ''');

    await db.execute('''
      CREATE TABLE note_tags (
        noteId INTEGER NOT NULL,
        tagId INTEGER NOT NULL,
        PRIMARY KEY (noteId, tagId),
        FOREIGN KEY (noteId) REFERENCES notes(id) ON DELETE CASCADE,
        FOREIGN KEY (tagId) REFERENCES tags(id) ON DELETE CASCADE
      )
    ''');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add new columns to notes
      await db.execute('ALTER TABLE notes ADD COLUMN deadline TEXT');
      await db.execute('ALTER TABLE notes ADD COLUMN updatedAt TEXT');

      // Create tags and note_tags tables
      await db.execute('''
        CREATE TABLE IF NOT EXISTS tags (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL UNIQUE,
          color INTEGER NOT NULL DEFAULT 4280391411
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS note_tags (
          noteId INTEGER NOT NULL,
          tagId INTEGER NOT NULL,
          PRIMARY KEY (noteId, tagId),
          FOREIGN KEY (noteId) REFERENCES notes(id) ON DELETE CASCADE,
          FOREIGN KEY (tagId) REFERENCES tags(id) ON DELETE CASCADE
        )
      ''');
    }
  }

  // ==================== NOTES ====================

  Future<int> insertNote(Note note) async {
    final db = await database;
    final id = await db.insert('notes', note.toMap());

    // Insert tag relationships
    for (final tag in note.tags) {
      if (tag.id != null) {
        await db.insert('note_tags', {
          'noteId': id,
          'tagId': tag.id,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    }
    return id;
  }

  Future<List<Note>> getAllNotes() async {
    final db = await database;
    final maps = await db.query('notes', orderBy: 'createdAt DESC');
    final notes = <Note>[];

    for (final map in maps) {
      final note = Note.fromMap(map);
      note.tags = await getTagsForNote(note.id!);
      notes.add(note);
    }
    return notes;
  }

  Future<Note?> getNoteById(int id) async {
    final db = await database;
    final maps = await db.query('notes', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      final note = Note.fromMap(maps.first);
      note.tags = await getTagsForNote(id);
      return note;
    }
    return null;
  }

  Future<int> updateNote(Note note) async {
    final db = await database;
    final result = await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );

    // Re-sync tags: delete all, then re-insert
    await db.delete('note_tags', where: 'noteId = ?', whereArgs: [note.id]);
    for (final tag in note.tags) {
      if (tag.id != null) {
        await db.insert('note_tags', {
          'noteId': note.id,
          'tagId': tag.id,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    }
    return result;
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    await db.delete('note_tags', where: 'noteId = ?', whereArgs: [id]);
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Note>> getNotesByTag(int tagId) async {
    final db = await database;
    final maps = await db.rawQuery(
      '''
      SELECT n.* FROM notes n
      INNER JOIN note_tags nt ON n.id = nt.noteId
      WHERE nt.tagId = ?
      ORDER BY n.createdAt DESC
    ''',
      [tagId],
    );

    final notes = <Note>[];
    for (final map in maps) {
      final note = Note.fromMap(map);
      note.tags = await getTagsForNote(note.id!);
      notes.add(note);
    }
    return notes;
  }

  // ==================== TAGS ====================

  Future<int> insertTag(Tag tag) async {
    final db = await database;
    return await db.insert(
      'tags',
      tag.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<Tag>> getAllTags() async {
    final db = await database;
    final maps = await db.query('tags', orderBy: 'name ASC');
    return maps.map((map) => Tag.fromMap(map)).toList();
  }

  Future<int> deleteTag(int id) async {
    final db = await database;
    await db.delete('note_tags', where: 'tagId = ?', whereArgs: [id]);
    return await db.delete('tags', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Tag>> getTagsForNote(int noteId) async {
    final db = await database;
    final maps = await db.rawQuery(
      '''
      SELECT t.* FROM tags t
      INNER JOIN note_tags nt ON t.id = nt.tagId
      WHERE nt.noteId = ?
      ORDER BY t.name ASC
    ''',
      [noteId],
    );
    return maps.map((map) => Tag.fromMap(map)).toList();
  }

  Future<void> addTagToNote(int noteId, int tagId) async {
    final db = await database;
    await db.insert('note_tags', {
      'noteId': noteId,
      'tagId': tagId,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> removeTagFromNote(int noteId, int tagId) async {
    final db = await database;
    await db.delete(
      'note_tags',
      where: 'noteId = ? AND tagId = ?',
      whereArgs: [noteId, tagId],
    );
  }
}
