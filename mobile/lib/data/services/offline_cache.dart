import 'dart:convert';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class OfflineCache {
  Database? _db;

  Future<Database> _database() async {
    if (_db != null) return _db!;
    final path = join(await getDatabasesPath(), 'product_scanner.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE products_cache (
            id TEXT PRIMARY KEY,
            json TEXT NOT NULL,
            cached_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE history_cache (
            id TEXT PRIMARY KEY,
            json TEXT NOT NULL,
            cached_at INTEGER NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  Future<void> cacheProduct(Map<String, dynamic> productJson) async {
    final db = await _database();
    await db.insert(
      'products_cache',
      {
        'id': productJson['id'],
        'json': jsonEncode(productJson),
        'cached_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getProduct(String id) async {
    final db = await _database();
    final rows = await db.query('products_cache', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return jsonDecode(rows.first['json'] as String) as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> getRecentProducts({int limit = 50}) async {
    final db = await _database();
    final rows = await db.query('products_cache', orderBy: 'cached_at DESC', limit: limit);
    return rows.map((r) => jsonDecode(r['json'] as String) as Map<String, dynamic>).toList();
  }

  Future<void> cacheHistory(List<Map<String, dynamic>> entries) async {
    final db = await _database();
    final batch = db.batch();
    for (final e in entries) {
      batch.insert(
        'history_cache',
        {
          'id': e['id'],
          'json': jsonEncode(e),
          'cached_at': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getHistory({int limit = 50}) async {
    final db = await _database();
    final rows = await db.query('history_cache', orderBy: 'cached_at DESC', limit: limit);
    return rows.map((r) => jsonDecode(r['json'] as String) as Map<String, dynamic>).toList();
  }

  Future<void> clear() async {
    final db = await _database();
    await db.delete('products_cache');
    await db.delete('history_cache');
  }
}