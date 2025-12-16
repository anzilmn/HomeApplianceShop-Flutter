// data/repositories/product_repository.dart

import 'package:sqflite/sqflite.dart';
import '../../models/category.dart';
import '../../models/product.dart';
import '../../models/order_item.dart'; // <<< NEW IMPORT for stock reversal
import '../database/db_helper.dart';
import '../database/sql_queries.dart';

class ProductRepository {
  final DbHelper dbHelper = DbHelper();
  final String tableProducts = SqlQueries.tableProducts;
  final String tableCategories = SqlQueries.tableCategories;

  // --- CATEGORY OPERATIONS ---

  // 1. Get All Categories
  Future<List<Category>> getAllCategories() async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(tableCategories);

    return List.generate(maps.length, (i) {
      return Category.fromMap(maps[i]);
    });
  }
  
  // 2. Add New Category (Admin Function)
  Future<int> addCategory(Category category) async {
    final db = await dbHelper.database;
    return await db.insert(
      tableCategories,
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore, // Don't crash if duplicate name
    );
  }

  // --- PRODUCT OPERATIONS ---

  // 3. Insert a Product (Admin Function)
  Future<int> insertProduct(Product product) async {
    final db = await dbHelper.database;
    return await db.insert(
      tableProducts,
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // 4. Update a Product (Admin Function)
  Future<int> updateProduct(Product product) async {
    final db = await dbHelper.database;
    return await db.update(
      tableProducts,
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  // 5. Delete a Product (Admin Function)
  Future<int> deleteProduct(int id) async {
    final db = await dbHelper.database;
    return await db.delete(
      tableProducts,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  
  // 6. VRO FIX: Update Stock for Cancellation (Increases stock)
  Future<void> updateStockForCancellation(List<OrderItem> items) async {
    final db = await dbHelper.database;
    
    await db.transaction((txn) async {
      for (var item in items) {
        // SQL to increment the stock of the product by the quantity cancelled
        await txn.rawUpdate(
          'UPDATE $tableProducts SET stock = stock + ? WHERE id = ?',
          [item.quantity, item.productId],
        );
      }
    });
  }

  // 7. Get All Products (or by Category ID)
  Future<List<Product>> getProducts({int? categoryId}) async {
    final db = await dbHelper.database;

    // Use a JOIN query to get both Product and Category details at once
    String whereClause = categoryId != null ? 'WHERE p.category_id = ?' : '';
    List<dynamic> whereArgs = categoryId != null ? [categoryId] : [];

    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT 
        p.*, 
        c.name AS category_name, 
        c.icon_path AS category_icon 
      FROM $tableProducts p
      JOIN $tableCategories c ON p.category_id = c.id
      $whereClause
    ''', whereArgs);

    return List.generate(maps.length, (i) {
      final map = maps[i];
      
      // 1. Create the base product object (without category)
      final product = Product.fromMap(map);
      
      // 2. Create the Category object from the join data
      final Category productCategory = Category(
        id: map['category_id'] as int,
        name: map['category_name'] as String,
        iconPath: map['category_icon'] as String?,
      );
      
      // 3. Use copyWith to create a new Product object that includes the Category
      return product.copyWith(category: productCategory);
    });
  }

  // 8. Get Single Product by ID
  Future<Product?> getProductById(int id) async {
    final db = await dbHelper.database;
    
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT 
        p.*, 
        c.name AS category_name, 
        c.icon_path AS category_icon 
      FROM $tableProducts p
      JOIN $tableCategories c ON p.category_id = c.id
      WHERE p.id = ?
    ''', [id]);

    if (maps.isNotEmpty) {
      final map = maps.first;
      
      // 1. Create the base product object (without category)
      final product = Product.fromMap(map);
      
      // 2. Create the Category object from the join data
      final Category productCategory = Category(
        id: map['category_id'] as int,
        name: map['category_name'] as String,
        iconPath: map['category_icon'] as String?,
      );
      
      // 3. Use copyWith to create a new Product object that includes the Category
      return product.copyWith(category: productCategory);
    }
    return null;
  }
}
