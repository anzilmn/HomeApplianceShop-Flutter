// models/order.dart

import 'package:intl/intl.dart'; // <<< ADDED: REQUIRED for robust date/time formatting
import 'order_item.dart'; // <<< Dependency

class Order {
  int? id;
  final int userId;
  final double totalAmount;
  String status; // 'Pending', 'Shipped', 'Delivered', 'Cancelled'
  final DateTime orderDate;
  
  // VRO FIX 1: ADDED - Required for OrderHistoryScreen and OrderRefundScreen
  final String paymentMethod; 

  // VRO FIX 2: ADDED - Required for OrderRepository to log the reason
  String? cancellationReason;
  
  // Transient field: Holds the detailed line items for this order
  List<OrderItem> items; 
  
  // Optional transient field: For displaying the user's name in the Admin panel
  String? userName;

  Order({
    this.id,
    required this.userId,
    required this.totalAmount,
    this.status = 'Pending',
    required this.orderDate,
    // FIX: Add required fields to constructor
    required this.paymentMethod, 
    this.cancellationReason,
    this.items = const [],
    this.userName,
  });

  // --- GETTER FIX 1: Required by OrderDetailsScreen ---
  String get formattedDateTime {
    // Formats date and time like "Dec 13, 2025 - 06:52 PM"
    // Requires the 'intl' package dependency.
    return DateFormat('MMM d, yyyy - hh:mm a').format(orderDate);
  }

  // --- GETTER FIX 2: Your original formattedDate, now using intl for consistency ---
  String get formattedDate {
    return DateFormat('dd/MM/yyyy').format(orderDate);
  }
  
  // Convert an Order object into a Map (excluding the items list)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'total_amount': totalAmount,
      'status': status,
      'payment_method': paymentMethod, // VRO FIX: Added to Map
      // Storing DateTime as an ISO 8601 string in the database
      'order_date': orderDate.toIso8601String(), 
      'cancellation_reason': cancellationReason, // VRO FIX: Added to Map
    };
  }

  // Convert a Map (from the database) into an Order object
  factory Order.fromMap(Map<String, dynamic> map, {List<OrderItem> items = const []}) {
    // Safely cast numbers from database (SQLite typically uses 'num' which is int or double)
    final totalAmountValue = (map['total_amount'] as num).toDouble();

    return Order(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      totalAmount: totalAmountValue,
      status: map['status'] as String,
      paymentMethod: map['payment_method'] as String? ?? 'Unknown', // VRO FIX: Read from Map
      orderDate: DateTime.parse(map['order_date'] as String),
      cancellationReason: map['cancellation_reason'] as String?, // VRO FIX: Read from Map
      items: items, // Populate items if provided by the repository
      userName: map['user_name'] as String?, // Assuming a join might include this
    );
  }
}