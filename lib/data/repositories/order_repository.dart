// data/repositories/order_repository.dart

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../../models/cart_item.dart';
import '../../models/order.dart';
import '../../models/order_item.dart';

import '../database/db_helper.dart';
import '../database/sql_queries.dart';

class OrderRepository {
  final DbHelper dbHelper = DbHelper();

  final String tableOrders = SqlQueries.tableOrders;
  final String tableOrderItems = SqlQueries.tableOrderItems;
  final String tableProducts = SqlQueries.tableProducts;
  final String tableUsers = SqlQueries.tableUsers;

  // ---------------------------------------------------------------------------
  // 1. CREATE ORDER (MAIN TRANSACTION)
  // Stock is reduced here ONLY ONCE
  // ---------------------------------------------------------------------------
  Future<int> createOrder({
    required int userId,
    required double totalAmount,
    required List<CartItem> items,
    required String paymentMethod,
  }) async {
    final db = await dbHelper.database;
    int orderId = -1;

    await db.transaction((txn) async {
      // 1. Insert Order Header
      final orderMap = Order(
        userId: userId,
        totalAmount: totalAmount,
        orderDate: DateTime.now(),
        paymentMethod: paymentMethod,
      ).toMap();

      orderId = await txn.insert(
        tableOrders,
        orderMap,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // 2. Insert Order Items + Reduce Stock
      for (final cartItem in items) {
        await txn.insert(
          tableOrderItems,
          cartItem.toOrderItemMap(orderId),
        );

        await txn.rawUpdate(
          '''
          UPDATE $tableProducts
          SET stock = stock - ?
          WHERE id = ?
          ''',
          [cartItem.quantity, cartItem.productId],
        );
      }
    });

    return orderId;
  }

  // ---------------------------------------------------------------------------
  // 2. FETCH USER ORDER HISTORY
  // ---------------------------------------------------------------------------
  Future<List<Order>> getOrdersByUserId(int userId) async {
    final db = await dbHelper.database;

    final List<Map<String, dynamic>> orderMaps = await db.query(
      tableOrders,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'order_date DESC',
    );

    final List<Order> orders = [];

    for (final map in orderMaps) {
      final order = Order.fromMap(map);

      final List<Map<String, dynamic>> itemMaps = await db.rawQuery(
        '''
        SELECT 
          oi.*,
          p.name AS product_name,
          p.image_url AS image_url
        FROM $tableOrderItems oi
        JOIN $tableProducts p ON oi.product_id = p.id
        WHERE oi.order_id = ?
        ''',
        [order.id],
      );

      order.items = itemMaps.map((itemMap) {
        final item = OrderItem.fromMap(itemMap);
        item.productName = itemMap['product_name'] as String?;
        item.imageUrl = itemMap['image_url'] as String?;
        return item;
      }).toList();

      orders.add(order);
    }

    return orders;
  }

  // ---------------------------------------------------------------------------
  // 3. FETCH ALL ORDERS (ADMIN)
  // ---------------------------------------------------------------------------
  Future<List<Order>> getAllOrders() async {
    final db = await dbHelper.database;

    final List<Map<String, dynamic>> orderMaps = await db.rawQuery(
      '''
      SELECT 
        o.*,
        u.name AS user_name
      FROM $tableOrders o
      JOIN $tableUsers u ON o.user_id = u.id
      ORDER BY o.order_date DESC
      ''',
    );

    return orderMaps.map((map) {
      final order = Order.fromMap(map);
      order.userName = map['user_name'] as String?;
      return order;
    }).toList();
  }

  // ---------------------------------------------------------------------------
  // 4. UPDATE ORDER STATUS (ADMIN)
  // ---------------------------------------------------------------------------
  Future<int> updateOrderStatus(int orderId, String newStatus) async {
    final db = await dbHelper.database;
    return db.update(
      tableOrders,
      {'status': newStatus},
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  // ---------------------------------------------------------------------------
  // 5. CANCEL ORDER
  // NOTE: Stock reversal is handled in ProductService (NOT here)
  // ---------------------------------------------------------------------------
  Future<void> cancelOrder(int orderId, String reason) async {
    final db = await dbHelper.database;

    await db.update(
      tableOrders,
      {
        'status': 'Cancelled',
        'cancellation_reason': reason,
      },
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  // ---------------------------------------------------------------------------
  // 6. DELETE ALL ORDERS FOR A USER
  // ---------------------------------------------------------------------------
  Future<void> deleteAllOrdersForUser(int userId) async {
    final db = await dbHelper.database;

    await db.transaction((txn) async {
      // 1. Fetch order IDs
      final orderIds = await txn.query(
        tableOrders,
        columns: ['id'],
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      if (orderIds.isEmpty) return;

      final ids =
          orderIds.map((e) => e['id'] as int).toList();

      final placeholders =
          List.filled(ids.length, '?').join(', ');

      // 2. Delete order items
      await txn.delete(
        tableOrderItems,
        where: 'order_id IN ($placeholders)',
        whereArgs: ids,
      );

      // 3. Delete orders
      await txn.delete(
        tableOrders,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
    });
  }

  // ---------------------------------------------------------------------------
  // 7. COUNT ORDERS BY USER ID (ADMIN DASHBOARD)
  // ---------------------------------------------------------------------------
  Future<int> getOrdersCountByUserId(int userId) async {
    final db = await dbHelper.database;

    try {
      final result = await db.rawQuery(
        '''
        SELECT COUNT(id) AS count
        FROM $tableOrders
        WHERE user_id = ?
        ''',
        [userId],
      );

      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      debugPrint(
        'OrderRepository Error (countOrders): $e',
      );
      return 0;
    }
  }
}
