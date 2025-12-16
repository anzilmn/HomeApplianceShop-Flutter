// models/cart_item.dart

import 'product.dart';

class CartItem {
  final int productId;
  final String name;
  final double price;
  int quantity;

  // We can also include the full Product object for richer display data
  final Product product; 

  CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.product,
  });

  // Calculate the total cost for this single item
  double get subTotal => price * quantity;
  
  // Method to convert this cart item into an OrderItem map for DB insertion
  Map<String, dynamic> toOrderItemMap(int orderId) {
    return {
      'order_id': orderId,
      'product_id': productId,
      'quantity': quantity,
      'price_at_order': price, // The price is locked at the time of order
    };
  }

  // Factory to create from a Product (e.g., when adding a new item)
  // FIX: Added the optional named parameter 'initialQuantity' to support the CartService logic.
  factory CartItem.fromProduct(Product product, {int initialQuantity = 1}) {
    // We assume the product has a non-null ID when converting to a CartItem
    if (product.id == null) {
      throw ArgumentError('Product must have a valid ID to be added to the cart.');
    }
    
    return CartItem(
      productId: product.id!,
      name: product.name,
      price: product.price,
      quantity: initialQuantity, // Use the passed quantity
      product: product,
    );
  }
}