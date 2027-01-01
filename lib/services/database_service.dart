import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' hide Transaction;
import '../models/models.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();
  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'hamrah_man.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT DEFAULT '',
            priority INTEGER DEFAULT 1,
            due_at INTEGER NOT NULL,
            done INTEGER DEFAULT 0,
            category TEXT DEFAULT 'عمومی'
          )''');
        await db.execute('''
          CREATE TABLE transactions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            type TEXT NOT NULL,
            amount REAL NOT NULL,
            date INTEGER NOT NULL,
            category TEXT NOT NULL,
            note TEXT DEFAULT ''
          )''');
        await db.execute('''
          CREATE TABLE food_entries(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            calories REAL NOT NULL,
            protein REAL DEFAULT 0,
            meal_type TEXT NOT NULL,
            date INTEGER NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE articles(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            summary TEXT DEFAULT '',
            persian_summary TEXT DEFAULT '',
            source TEXT DEFAULT '',
            url TEXT UNIQUE,
            topic TEXT DEFAULT '',
            published_at INTEGER NOT NULL,
            bookmarked INTEGER DEFAULT 0
          )''');
        await db.execute('''
          CREATE TABLE profile(
            id INTEGER PRIMARY KEY,
            age INTEGER, height REAL, weight REAL, target_weight REAL,
            gender TEXT, activity REAL, deficit REAL, diet TEXT, taste TEXT
          )''');
      },
    );
  }

  Future<String> databasePath() async {
    final dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, 'hamrah_man.db');
  }

  // ---------- Tasks ----------
  Future<List<TaskItem>> getTasks() async {
    final d = await db;
    final rows = await d.query('tasks', orderBy: 'done ASC, due_at ASC');
    return rows.map(TaskItem.fromMap).toList();
  }

  Future<int> insertTask(TaskItem t) async => (await db).insert('tasks', t.toMap());
  Future<void> updateTask(TaskItem t) async => (await db).update('tasks', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  Future<void> deleteTask(int id) async => (await db).delete('tasks', where: 'id = ?', whereArgs: [id]);

  // ---------- Transactions ----------
  Future<List<Transaction>> getTransactions() async {
    final d = await db;
    final rows = await d.query('transactions', orderBy: 'date DESC');
    return rows.map((row) => app_models.Transaction.fromMap(row)).toList();

  }

  Future<int> insertTransaction(Transaction t) async => (await db).insert('transactions', t.toMap());
  Future<void> updateTransaction(Transaction t) async => (await db).update('transactions', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  Future<void> deleteTransaction(int id) async => (await db).delete('transactions', where: 'id = ?', whereArgs: [id]);

  // ---------- Food ----------
  Future<List<FoodEntry>> getFoods(DateTime day) async {
    final d = await db;
    final start = DateTime(day.year, day.month, day.day).millisecondsSinceEpoch;
    final end = start + 86400000;
    final rows = await d.query('food_entries', where: 'date >= ? AND date < ?', whereArgs: [start, end], orderBy: 'date ASC');
    return rows.map(FoodEntry.fromMap).toList();
  }

  Future<int> insertFood(FoodEntry f) async => (await db).insert('food_entries', f.toMap());
  Future<void> updateFood(FoodEntry f) async => (await db).update('food_entries', f.toMap(), where: 'id = ?', whereArgs: [f.id]);
  Future<void> deleteFood(int id) async => (await db).delete('food_entries', where: 'id = ?', whereArgs: [id]);

  // ---------- Articles ----------
  Future<List<Article>> getBookmarkedArticles() async {
    final d = await db;
    final rows = await d.query('articles', where: 'bookmarked = 1', orderBy: 'published_at DESC');
    return rows.map(Article.fromMap).toList();
  }

  Future<void> saveArticle(Article a) async {
    final d = await db;
    final existing = await d.query('articles', where: 'url = ?', whereArgs: [a.url], limit: 1);
    if (existing.isEmpty) {
      await d.insert('articles', a.toMap());
    } else {
      final id = existing.first['id'] as int;
      final map = a.toMap()..remove('id');
      map['bookmarked'] = 1;
      await d.update('articles', map, where: 'id = ?', whereArgs: [id]);
    }
  }

  Future<void> removeBookmark(int id) async => (await db).delete('articles', where: 'id = ?', whereArgs: [id]);

  // ---------- Profile ----------
  Future<UserProfile> getProfile() async {
    final d = await db;
    final rows = await d.query('profile', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return UserProfile();
    return UserProfile.fromMap(rows.first);
  }

  Future<void> saveProfile(UserProfile p) async {
    final d = await db;
    await d.insert('profile', p.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // ---------- Backup / Restore ----------
  Future<File> backupTo(File destination) async {
    final sourcePath = await databasePath();
    await (await db).close();
    _db = null;
    final source = File(sourcePath);
    final bytes = await source.readAsBytes();
    await destination.writeAsBytes(bytes, flush: true);
    return destination;
  }

  Future<void> restoreFrom(File source) async {
    final targetPath = await databasePath();
    if (_db != null) {
      await _db!.close();
      _db = null;
    }
    final bytes = await source.readAsBytes();
    await File(targetPath).writeAsBytes(bytes, flush: true);
  }
}
