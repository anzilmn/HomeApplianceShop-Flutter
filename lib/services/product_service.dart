// services/product_service.dart

import 'package:flutter/material.dart';
import 'dart:io'; 
import '../models/product.dart';
import '../models/category.dart';
import '../models/order_item.dart'; // <<< NEW IMPORT for revertStock
import '../models/cart_item.dart'; // <<< NEW IMPORT for updateLocalStockAfterPurchase
import '../data/repositories/product_repository.dart';


class ProductService with ChangeNotifier {
  final ProductRepository _productRepository = ProductRepository();

  // --- State Variables ---
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  List<Category> _categories = [];
  bool _isLoading = false;
  int? _selectedCategoryId; 
  String _searchQuery = ''; 

  // --- Getters ---
  List<Product> get products => _filteredProducts;
  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  int? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery; 

  ProductService() {
    fetchInitialData(); 
  }

  // --- Core Methods ---

  // 1. Fetch All Categories and Products
  Future<void> fetchInitialData() async {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Fetch categories
      _categories = await _productRepository.getAllCategories();
      
      // 2. Fetch all products
      _allProducts = await _productRepository.getProducts();
      
      // 3. Initialize filtered list using the comprehensive filter logic
      _applyFilters(); 

    } catch (e) {
      print('Error fetching initial product data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 2. Filter Products by Category (Used by the Shop tab - calls _applyFilters)
  void filterProducts(int? categoryId) {
    _selectedCategoryId = categoryId;
    _applyFilters();
  }

  // 3. Search Products (NEW METHOD - calls _applyFilters)
  void searchProducts(String query) {
    _searchQuery = query.toLowerCase().trim();
    _applyFilters();
  }
  
  // 4. Comprehensive Filter Method
  void _applyFilters() {
    Iterable<Product> results = _allProducts;

    // Apply Category Filter first
    if (_selectedCategoryId != null) {
      results = results.where(
        (product) => product.categoryId == _selectedCategoryId,
      );
    }

    // Apply Search Filter second
    if (_searchQuery.isNotEmpty) {
      results = results.where((product) {
        final productName = product.name.toLowerCase();
        final productDescription = product.description.toLowerCase();

        return productName.contains(_searchQuery) || 
               productDescription.contains(_searchQuery);
      });
    }

    _filteredProducts = results.toList();
    notifyListeners();
  }

  // 5. Get Products by Category ID (Used by Category Browsing Screen)
  Future<List<Product>> getProductsByCategoryId(int? categoryId) async {
    if (categoryId == null) {
      return []; 
    }
    
    // Ensure data is loaded before filtering
    if (_allProducts.isEmpty && !_isLoading) {
      await fetchInitialData();
    }
    
    // Filter the complete list of products
    return _allProducts.where(
      (p) => p.categoryId == categoryId,
    ).toList();
  }

  // 6. Admin Function: Add Product
  Future<void> saveProduct(Product product) async {
    // Assuming product.id is null for a new product
    int id = await _productRepository.insertProduct(product);
    
    final newProduct = Product(
      id: id,
      name: product.name,
      description: product.description,
      price: product.price,
      stock: product.stock,
      categoryId: product.categoryId,
      imageUrl: product.imageUrl, 
    );

    _allProducts.add(newProduct);
    
    // Re-apply filter and notify listeners
    _applyFilters(); 
  }
  
  // 7. Admin Function: Update Product
  Future<void> updateProduct(Product updatedProduct, File? newImageFile) async {
    String? finalImageUrl = updatedProduct.imageUrl;

    if (newImageFile != null) {
      // 1. UPLOAD IMAGE
      // MOCK/PLACEHOLDER
      final newPath =
          'https://mock-cdn.com/products/${updatedProduct.id}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      finalImageUrl = newPath;
    }
    
    // 2. CREATE FINAL PRODUCT OBJECT
    final productToSave =
        updatedProduct.copyWith(imageUrl: finalImageUrl);

    // 3. UPDATE DATABASE
    await _productRepository.updateProduct(productToSave);
    
    // 4. UPDATE LOCAL STATE
    final index = _allProducts.indexWhere(
      (p) => p.id == productToSave.id,
    );
    if (index != -1) {
      _allProducts[index] = productToSave;
    }
    
    // Re-apply filter and notify listeners
    _applyFilters();
  }

  // 8. Admin Function: Delete Product
  Future<void> deleteProduct(int productId) async {
    await _productRepository.deleteProduct(productId);
    
    _allProducts.removeWhere((p) => p.id == productId);
    
    // Re-apply filter and notify listeners
    _applyFilters(); 
  }

  // 9. Admin Function: Add Category
  Future<void> addCategory(Category category) async {
    await _productRepository.addCategory(category);
    _categories = await _productRepository.getAllCategories();
    notifyListeners();
  }
  
  // 10. VRO FIX: Stock Reversal Method (Called by OrderService on cancellation)
  Future<void> revertStock(List<OrderItem> items) async {
    try {
      // 1. Update the stock in the database (This is assumed to work correctly)
      await _productRepository.updateStockForCancellation(items);
      
      // 2. VRO FIX: Update Local State and Notify Listeners
      for (var item in items) {
        final index = _allProducts.indexWhere((p) => p.id == item.productId);

        if (index != -1) {
          final oldProduct = _allProducts[index];
          
          // CRITICAL: Create a new product object with the increased stock
          final newStock = oldProduct.stock + item.quantity;

          _allProducts[index] = oldProduct.copyWith(
            stock: newStock,
          );
        }
      }
      
      // 3. Re-apply filters to update _filteredProducts and notify the UI
      _applyFilters(); 
      
    } catch (e) {
      debugPrint('Error reverting stock: $e');
      rethrow; 
    }
  }

  // 11. VRO CRITICAL FIX: Update Local Stock After Purchase (Called by OrderService)
  Future<void> updateLocalStockAfterPurchase(List<CartItem> items) async {
    for (var item in items) {
      final index = _allProducts.indexWhere((p) => p.id == item.productId);

      if (index != -1) {
        final oldProduct = _allProducts[index];
        
        // CRITICAL: Reduce the local stock amount
        final newStock = oldProduct.stock - item.quantity;

        // Update the local list with the reduced stock
        _allProducts[index] = oldProduct.copyWith(
          stock: newStock,
        );
      }
    }
    
    // Re-apply filters to update _filteredProducts and notify the UI
    // This is the step that makes the UI show 8 instead of 10 after purchase.
    _applyFilters();
  }
}