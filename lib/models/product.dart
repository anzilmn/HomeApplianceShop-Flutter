// models/product.dart

import 'category.dart'; // Import the Category model file

class Product {
  // Fields are final for immutability (best practice in Flutter)
  final int? id; // Null for new products
  final String name;
  final String description;
  final double price;
  final int stock;
  final int categoryId;
  final String? imageUrl; // Nullable
  
  // Optional: A transient field to hold the Category object (not stored in DB)
  final Category? category; // This is now correctly handled as final

  const Product({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.categoryId,
    this.imageUrl,
    this.category, // Initialized in constructor
  });

  // ------------------------------------
  // The essential copyWith method
  // ------------------------------------
  Product copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    int? stock,
    int? categoryId,
    String? imageUrl,
    Category? category,
  }) {
    return Product(
      // Use the new value if provided, otherwise use the existing value
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      categoryId: categoryId ?? this.categoryId,
      
      // Use the new value if provided, otherwise use the existing value
      imageUrl: imageUrl ?? this.imageUrl, 
      category: category ?? this.category,
    );
  }


  // Convert a Product object into a Map (for insertion/update into DB)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'category_id': categoryId,
      'image_url': imageUrl,
    };
  }

  // ------------------------------------
  // Factory constructor to create a Product from a database Map.
  // It handles the transient 'category' field optionally.
  // ------------------------------------
  factory Product.fromMap(Map<String, dynamic> map, {Category? category}) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String,
      price: (map['price'] as num).toDouble(), // Use num and toDouble() for safety
      stock: map['stock'] as int,
      categoryId: map['category_id'] as int,
      imageUrl: map['image_url'] as String?,
      
      // Initialize the final 'category' field here
      category: category, 
    );
  }
}