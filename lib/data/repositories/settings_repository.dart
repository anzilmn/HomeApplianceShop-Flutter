// data/repositories/settings_repository.dart

import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';
import '../database/sql_queries.dart';

class SettingsRepository {
  final DbHelper dbHelper = DbHelper();
  final String tableName = SqlQueries.tableSettings; // Assuming this table exists

  // --- Initialize Default Settings (Run on first start) ---
  Future<void> initializeDefaultSettings() async {
    final db = await dbHelper.database;
    // Check if settings table is empty
    final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM $tableName'));
    
    if (count == 0) {
      await db.insert(tableName, {'key': 'tax_rate', 'value': 0.08}, conflictAlgorithm: ConflictAlgorithm.replace);
      await db.insert(tableName, {'key': 'shipping_cost', 'value': 5.00}, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  // --- Get a Single Setting Value ---
  Future<double> getSettingValue(String key, double defaultValue) async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'key = ?',
      whereArgs: [key],
    );

    if (maps.isNotEmpty) {
      // Assuming 'value' is stored as a REAL/TEXT and can be parsed to double
      final dynamic storedValue = maps.first['value'];
      if (storedValue is double) {
        return storedValue;
      } else if (storedValue is int) {
        return storedValue.toDouble();
      } else if (storedValue is String) {
        return double.tryParse(storedValue) ?? defaultValue;
      }
    }
    return defaultValue;
  }

  // --- Update a Single Setting Value ---
  Future<bool> updateSettingValue(String key, double value) async {
    final db = await dbHelper.database;
    final count = await db.update(
      tableName,
      {'value': value}, // Store as a double
      where: 'key = ?',
      whereArgs: [key],
    );
    return count > 0;
  }
} 