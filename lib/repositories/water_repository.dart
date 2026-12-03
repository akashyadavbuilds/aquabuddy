// lib/repositories/water_repository.dart
import 'package:sqflite/sqflite.dart';
import '../models/water_entry.dart';
import 'database_helper.dart';

abstract class WaterRepository {
  Future<List<WaterEntry>> getAllEntries();
  Future<List<WaterEntry>> getEntriesForDay(DateTime day);
  Future<void> insertEntry(WaterEntry entry);
  Future<void> deleteEntry(String id);
  Future<void> deleteAllEntries();
}

class SqliteWaterRepository implements WaterRepository {
  final DatabaseHelper _dbHelper;

  SqliteWaterRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper();

  @override
  Future<List<WaterEntry>> getAllEntries() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableEntries,
      orderBy: 'timestamp DESC',
    );
    return maps.map(WaterEntry.fromMap).toList();
  }

  @override
  Future<List<WaterEntry>> getEntriesForDay(DateTime day) async {
    final db = await _dbHelper.database;
    final startOfDay = DateTime(day.year, day.month, day.day);
    final endOfDay = DateTime(day.year, day.month, day.day, 23, 59, 59, 999);
    final maps = await db.query(
      DatabaseHelper.tableEntries,
      where: 'timestamp >= ? AND timestamp <= ?',
      whereArgs: [
        startOfDay.toIso8601String(),
        endOfDay.toIso8601String(),
      ],
      orderBy: 'timestamp DESC',
    );
    return maps.map(WaterEntry.fromMap).toList();
  }

  @override
  Future<void> insertEntry(WaterEntry entry) async {
    final db = await _dbHelper.database;
    await db.insert(
      DatabaseHelper.tableEntries,
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteEntry(String id) async {
    final db = await _dbHelper.database;
    await db.delete(
      DatabaseHelper.tableEntries,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> deleteAllEntries() async {
    final db = await _dbHelper.database;
    await db.delete(DatabaseHelper.tableEntries);
  }
}
