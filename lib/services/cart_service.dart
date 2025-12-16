// services/cart_service.dart

import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import 'product_service.dart';

class CartService with ChangeNotifier {
  // Key: Product ID, Value: CartItem object
  final Map<int, CartItem> _items = {};

  // Dependency: We need ProductService to check stock and fetch product details
  final ProductService productService; 

  CartService(this.productService);

  // --- Getters ---
  List<CartItem> get cartItems => _items.values.toList();
  int get itemCount => _items.length;
  int get totalQuantity => _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal {
    // Note: subTotal on CartItem automatically calculates price * quantity
    return _items.values.fold(0.0, (sum, item) => sum + item.subTotal);
  }
  
  // A simple dummy shipping fee for now
  static const double shippingFee = 50.00;
  
  double get totalAmount => subtotal + shippingFee;


  // --- Core Methods ---

  // 1. Add/Increment Item to Cart
  // FIX: Added the required 'int quantity' parameter to match the UI call.
  String addToCart(Product product, int quantity) {
    if (product.id == null) {
      return 'Error: Product ID is missing.';
    }

    final int productId = product.id!;
    final currentStock = product.stock;
    
    // Calculate the target quantity: current in cart + new quantity being added
    int existingQuantity = _items.containsKey(productId) ? _items[productId]!.quantity : 0;
    int targetQuantity = existingQuantity + quantity;

    if (targetQuantity > currentStock) {
      // If adding the quantity exceeds stock, limit it to currentStock
      quantity = currentStock - existingQuantity;

      if (quantity <= 0) {
        return 'Error: Cannot add more. Only ${currentStock} in stock.';
      }
    }

    // Check if the item already exists in the cart
    if (_items.containsKey(productId)) {
      final item = _items[productId]!;
      
      // Increment quantity
      item.quantity = targetQuantity;
      _items[productId] = item;
      
    } else {
      // Add new item to cart
      if (quantity < 1) {
        return 'Error: Cannot add zero or negative quantity.';
      }
      if (currentStock < 1) {
          return 'Error: Out of stock.';
      }

      final newItem = CartItem.fromProduct(product, initialQuantity: quantity);
      _items[productId] = newItem;
    }
    
    notifyListeners();
    return 'Success: Item(s) added to cart.';
  }

  // 2. Decrement Item Quantity or Remove Item
  void decreaseQuantity(int productId) {
    if (!_items.containsKey(productId)) return;

    final item = _items[productId]!;

    if (item.quantity > 1) {
      // Decrement quantity
      item.quantity--;
      _items[productId] = item;
    } else {
      // Remove item if quantity is 1
      _items.remove(productId);
    }
    notifyListeners();
  }

  // 3. Remove Item Completely
  void removeItem(int productId) {
    _items.remove(productId);
    notifyListeners();
  }

  // 4. Clear the entire cart (used after placing an order)
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
  
  // 5. Get a specific item by ID
  CartItem? getItemById(int productId) {
    return _items[productId];
  }
}