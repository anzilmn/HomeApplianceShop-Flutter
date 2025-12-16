// data/repositories/address_repository.dart

import 'package:sqflite/sqflite.dart';
import '../../models/address.dart';
import '../database/db_helper.dart';
import '../database/sql_queries.dart';

class AddressRepository {
  final DbHelper dbHelper = DbHelper();
  final String tableName = SqlQueries.tableAddresses;

  // --- 1. Fetch All Addresses for a User ---
  Future<List<Address>> fetchAddressesByUserId(int userId) async {
    final db = await dbHelper.database;
    
    // Query addresses for the given user, ordered by default status (default first)
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'is_default DESC, id ASC', // Default address first
    );

    if (maps.isEmpty) {
      return [];
    }

    return List.generate(maps.length, (i) {
      return Address.fromMap(maps[i]);
    });
  }

  // --- 2. Add a New Address ---
  Future<int?> addAddress(Address address) async {
    final db = await dbHelper.database;
    
    // If the new address is marked as default, unset all other default addresses first
    if (address.isDefault) {
      await _clearDefaultAddress(db, address.userId);
    }
    
    try {
      final id = await db.insert(
        tableName,
        address.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return id;
    } catch (e) {
      print('Error adding address: $e');
      return null;
    }
  }

  // --- 3. Update an Existing Address ---
  Future<bool> updateAddress(Address address) async {
    final db = await dbHelper.database;
    
    if (address.id == null) return false;

    // If the address is being set as default, clear all other defaults for this user
    if (address.isDefault) {
      await _clearDefaultAddress(db, address.userId, excludeAddressId: address.id);
    }
    
    try {
      final count = await db.update(
        tableName,
        address.toMap(),
        where: 'id = ? AND user_id = ?',
        whereArgs: [address.id, address.userId],
      );
      return count > 0;
    } catch (e) {
      print('Error updating address: $e');
      return false;
    }
  }

  // --- 4. Delete an Address ---
  Future<bool> deleteAddress(int addressId, int userId) async {
    final db = await dbHelper.database;
    
    final count = await db.delete(
      tableName,
      where: 'id = ? AND user_id = ?',
      whereArgs: [addressId, userId],
    );

    return count > 0;
  }
  
  // --- Helper to ensure only one address is default for a user ---
  Future<void> _clearDefaultAddress(Database db, int userId, {int? excludeAddressId}) async {
    // Start with a basic update query to set all other addresses to not default (0)
    String whereClause = 'user_id = ? AND is_default = 1';
    List<dynamic> whereArgs = [userId];

    // If we are updating an address (not inserting a new one), exclude it from being unset
    if (excludeAddressId != null) {
      whereClause += ' AND id != ?';
      whereArgs.add(excludeAddressId);
    }
    
    await db.update(
      tableName,
      {'is_default': 0},
      where: whereClause,
      whereArgs: whereArgs,
    );
  }
}