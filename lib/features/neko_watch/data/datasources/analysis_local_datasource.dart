import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../../domain/entities/analysis_result.dart';
import '../../domain/entities/analysis_history_item.dart';

class AnalysisLocalDatasource {
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'neko_watch.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE analysis_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            image_path TEXT NOT NULL,
            result_json TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<void> insert(String imagePath, AnalysisResult result) async {
    final db = await database;
    await db.insert('analysis_history', {
      'image_path': imagePath,
      'result_json': jsonEncode(result.toJson()),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<AnalysisHistoryItem>> getAll() async {
    final db = await database;
    final rows = await db.query(
      'analysis_history',
      orderBy: 'created_at DESC',
    );
    return rows.map(_rowToItem).toList();
  }

  Future<AnalysisHistoryItem?> getById(int id) async {
    final db = await database;
    final rows = await db.query(
      'analysis_history',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (rows.isEmpty) return null;
    return _rowToItem(rows.first);
  }

  Future<void> delete(int id) async {
    final db = await database;
    await db.delete('analysis_history', where: 'id = ?', whereArgs: [id]);
  }

  AnalysisHistoryItem _rowToItem(Map<String, dynamic> row) {
    return AnalysisHistoryItem(
      id: row['id'] as int,
      imagePath: row['image_path'] as String,
      result: AnalysisResult.fromJson(
        jsonDecode(row['result_json'] as String) as Map<String, dynamic>,
      ),
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}
