// data/repositories/user_repository.dart

import 'package:sqflite/sqflite.dart';
import '../../models/user.dart';
import '../database/db_helper.dart';
import '../database/sql_queries.dart';

class UserRepository {
  final DbHelper dbHelper = DbHelper();
  final String tableName = SqlQueries.tableUsers;

  // --- 1. USER REGISTRATION (SIGN UP) ---
  Future<User?> registerUser(User user) async {
    final db = await dbHelper.database;
    try {
      final existingUser = await db.query(
        tableName,
        where: 'email = ?',
        whereArgs: [user.email],
      );

      if (existingUser.isNotEmpty) {
        return null; // User already exists
      }

      final id = await db.insert(
        tableName,
        user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );

      return user.copyWith(id: id);
    } catch (e) {
      print('Error registering user: $e');
      return null;
    }
  }

  // --- 2. USER LOGIN ---
  Future<User?> loginUser(String email, String password) async {
    final db = await dbHelper.database;

    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  // --- 3. GET USER BY ID ---
  Future<User?> getUserById(int id) async {
    final db = await dbHelper.database;

    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  // --- 4. UPDATE USER PROFILE ---
  Future<bool> updateUser(User user) async {
    final db = await dbHelper.database;

    final Map<String, dynamic> updateMap = {
      'name': user.name,
      'email': user.email,
      'image_url': user.imageUrl,
    };

    try {
      final count = await db.update(
        tableName,
        updateMap,
        where: 'id = ?',
        whereArgs: [user.id],
        conflictAlgorithm: ConflictAlgorithm.rollback,
      );

      return count > 0;
    } catch (e) {
      print('Error updating user profile: $e');
      return false;
    }
  }

  // --- 5. VERIFY CURRENT PASSWORD ---
  Future<bool> verifyUserPassword(
      int userId, String currentPassword) async {
    final db = await dbHelper.database;

    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'id = ? AND password = ?',
      whereArgs: [userId, currentPassword],
    );

    return maps.isNotEmpty;
  }

  // --- 6. UPDATE USER PASSWORD ---
  Future<bool> updateUserPassword(
      int userId, String newPassword) async {
    final db = await dbHelper.database;

    final Map<String, dynamic> updateMap = {
      'password': newPassword,
    };

    try {
      final count = await db.update(
        tableName,
        updateMap,
        where: 'id = ?',
        whereArgs: [userId],
      );

      return count > 0;
    } catch (e) {
      print('Error updating password: $e');
      return false;
    }
  }

  // --- 7. GET ALL USERS (ADMIN PANEL) ---
  Future<List<User>> getAllUsers() async {
    final db = await dbHelper.database;
    try {
      final List<Map<String, dynamic>> maps =
          await db.query(tableName);

      return List.generate(
        maps.length,
        (i) => User.fromMap(maps[i]),
      );
    } catch (e) {
      print('Error getting all users: $e');
      return [];
    }
  }

  // --- 8. DELETE USER (ADMIN PANEL) ---
  Future<bool> deleteUser(int id) async {
    final db = await dbHelper.database;
    try {
      final count = await db.delete(
        tableName,
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } catch (e) {
      print('Error deleting user: $e');
      return false;
    }
  }
}
