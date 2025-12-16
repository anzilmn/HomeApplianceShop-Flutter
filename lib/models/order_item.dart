// models/order_item.dart

class OrderItem {
  int? id;
  final int orderId;
  final int productId;
  final int quantity;
  final double priceAtOrder;
  
  // Optional: Add transient fields for display (denormalized from Product table)
  String? productName;
  String? imageUrl;

  OrderItem({
    this.id,
    required this.orderId,
    required this.productId,
    required this.quantity,
    required this.priceAtOrder,
    this.productName,
    this.imageUrl,
  });

  // --- COMPATIBILITY FIXES FOR UI ---
  // The UI expects 'unitPrice' -> maps to priceAtOrder
  double get unitPrice => priceAtOrder;
  
  // The UI expects 'subTotal' -> maps to the calculated total
  double get subTotal => quantity * priceAtOrder; 
  // ------------------------------------

  // Calculate the total cost for this order line item
  double get total => quantity * priceAtOrder;

  // Convert an OrderItem object into a Map (for DB insertion)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'quantity': quantity,
      'price_at_order': priceAtOrder,
      // NOTE: productName and imageUrl are NOT saved here, as they are part of the Product model.
      // However, if you chose to denormalize them into the OrderItem table (which is safer), 
      // you would include them here. Assuming for now they are not in the OrderItem table.
    };
  }

  // Convert a Map (from the database) into an OrderItem object
  // NOTE: This factory now safely handles num to double conversion.
  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'] as int?,
      orderId: map['order_id'] as int,
      productId: map['product_id'] as int,
      quantity: map['quantity'] as int,
      // Safely convert from DB number type to Dart double
      priceAtOrder: (map['price_at_order'] as num).toDouble(), 
      
      // If your JOIN query includes these fields, they are passed into the map:
      productName: map['product_name'] as String?, 
      imageUrl: map['image_url'] as String?,
    );
  }
}