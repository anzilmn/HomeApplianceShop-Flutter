// data/database/db_helper.dart (Implementation of Migration)

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'sql_queries.dart';

class DbHelper {
  // Singleton instance
  static final DbHelper _instance = DbHelper._internal();
  factory DbHelper() => _instance;
  DbHelper._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, SqlQueries.databaseName);

    return await openDatabase(
      path,
      version: SqlQueries.version, // <<< NOW VERSION 4
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // Runs when DB is created for the first time
  Future<void> _onCreate(Database db, int version) async {
    // 1. Create all tables
    await db.execute(SqlQueries.createTableUsers);
    await db.execute(SqlQueries.createTableCategories);
    await db.execute(SqlQueries.createTableProducts);
    await db.execute(SqlQueries.createTableOrders);
    await db.execute(SqlQueries.createTableOrderItems);
    await db.execute(SqlQueries.createTableAddresses);
    await db.execute(SqlQueries.createTableSettings); // <<< ADDED

    // 2. Insert default admin user
    await db.rawInsert(SqlQueries.insertDefaultAdmin);

    // 3. Insert default categories
    await db.insert(SqlQueries.tableCategories, {
      'name': 'Fridge',
      'icon_path': 'assets/icons/fridge.png',
    });
    await db.insert(SqlQueries.tableCategories, {
      'name': 'Washing Machine',
      'icon_path': 'assets/icons/washer.png',
    });
    await db.insert(SqlQueries.tableCategories, {
      'name': 'AC',
      'icon_path': 'assets/icons/ac.png',
    });
    await db.insert(SqlQueries.tableCategories, {
      'name': 'TV',
      'icon_path': 'assets/icons/tv.png',
    });

    // 4. Insert default settings
    await db.rawInsert(SqlQueries.insertDefaultSettings); // <<< ADDED
  }

  // Handles schema changes when version increases
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    print('Starting database migration from version $oldVersion to $newVersion...');

    // ===== Migration to Version 2 =====
    // Add image_url to users + create addresses table
    if (oldVersion < 2) {
      try {
        await db.execute(
          "ALTER TABLE ${SqlQueries.tableUsers} ADD COLUMN image_url TEXT",
        );
        print('V2 Migration: Added image_url column to users table.');
      } catch (e) {
        print('V2 Migration error (users.image_url): $e');
      }

      try {
        await db.execute(SqlQueries.createTableAddresses);
        print('V2 Migration: Created addresses table.');
      } catch (e) {
        print('V2 Migration error (addresses table): $e');
      }
    }

    // ===== Migration to Version 3 =====
    // Add payment_method & cancellation_reason to orders
    if (oldVersion < 3) {
      try {
        await db.execute(
          "ALTER TABLE ${SqlQueries.tableOrders} ADD COLUMN payment_method TEXT",
        );
        await db.execute(
          "ALTER TABLE ${SqlQueries.tableOrders} ADD COLUMN cancellation_reason TEXT",
        );
        print('V3 Migration: Added payment_method & cancellation_reason to orders table.');
      } catch (e) {
        print('V3 Migration error (orders columns): $e');
      }
    }

    // ===== Migration to Version 4 =====
    // Add settings table
    if (oldVersion < 4) {
      try {
        await db.execute(SqlQueries.createTableSettings);
        await db.rawInsert(SqlQueries.insertDefaultSettings);
        print('V4 Migration: Created settings table & inserted defaults.');
      } catch (e) {
        print('V4 Migration error (settings table): $e');
      }
    }

    // Future migrations go here (oldVersion < 5, etc.)
  }
}
