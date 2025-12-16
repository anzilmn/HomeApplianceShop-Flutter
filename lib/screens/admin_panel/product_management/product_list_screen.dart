// screens/admin_panel/product_management/product_list_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../services/product_service.dart';
import '../../../models/product.dart';
import '../../../models/category.dart';
import '../../../utils/constants.dart';
import 'add_product_screen.dart';
import 'edit_product_screen.dart';
import '../../../widgets/product_image_widget.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();

  int? _selectedCategoryId;
  bool _showLowStockOnly = false;

  Future<void> _refreshProducts(BuildContext context) async {
    await context.read<ProductService>().fetchInitialData();
  }

  // --- FILTER LOGIC ---
  List<Product> _applyFilters(
    List<Product> products,
  ) {
    return products.where((product) {
      final matchesSearch = product.name
          .toLowerCase()
          .contains(_searchController.text.toLowerCase());

      final matchesCategory = _selectedCategoryId == null ||
          product.categoryId == _selectedCategoryId;

      final matchesStock =
          !_showLowStockOnly || product.stock <= 5;

      return matchesSearch && matchesCategory && matchesStock;
    }).toList();
  }

  // --- DELETE HANDLER ---
  void _confirmDelete(BuildContext context, Product product) {
    final colorScheme = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Confirm Deletion',
          style: TextStyle(color: colorScheme.onSurface),
        ),
        content: Text(
          'Are you sure you want to delete "${product.name}"?',
          style: TextStyle(color: colorScheme.onSurface),
        ),
        backgroundColor: colorScheme.surface,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel',
                style: TextStyle(color: colorScheme.primary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.error),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await context
                  .read<ProductService>()
                  .deleteProduct(product.id!);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text('${product.name} deleted successfully!'),
                  backgroundColor: colorScheme.error,
                ),
              );
            },
            child: Text('Delete',
                style: TextStyle(color: colorScheme.onError)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productService = context.watch<ProductService>();
    final categories = productService.categories;
    final colorScheme = Theme.of(context).colorScheme;
    final isDarkMode =
        Theme.of(context).brightness == Brightness.dark;

    final filteredProducts =
        _applyFilters(productService.products);

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: const Text('Product Management'),
        backgroundColor:
            isDarkMode ? colorScheme.surface : Colors.lightBlue.shade700,
        foregroundColor:
            isDarkMode ? colorScheme.onSurface : Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.add_box_outlined,
                color: colorScheme.secondary),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const AddProductScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchAndFilterBar(categories),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _refreshProducts(context),
              color: colorScheme.secondary,
              child: productService.isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                          color: colorScheme.secondary),
                    )
                  : filteredProducts.isEmpty
                      ? Center(
                          child: Text(
                            'No products found',
                            style: TextStyle(
                                color: colorScheme.onBackground),
                          ),
                        )
                      : ListView.builder(
                          padding:
                              const EdgeInsets.all(kPadding),
                          itemCount: filteredProducts.length,
                          itemBuilder: (context, index) {
                            return _buildProductTile(
                                context,
                                filteredProducts[index]);
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }

  // --- SEARCH & FILTER UI ---
  Widget _buildSearchAndFilterBar(List<Category> categories) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(kPadding),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search products...',
              prefixIcon:
                  Icon(Icons.search, color: colorScheme.primary),
              filled: true,
              fillColor: colorScheme.surface,
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(kBorderRadius),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: _selectedCategoryId,
                  hint: const Text('All Categories'),
                  dropdownColor: colorScheme.surface,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: colorScheme.surface,
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(kBorderRadius),
                    ),
                  ),
                  items: categories.map((c) {
                    return DropdownMenuItem<int>(
                      value: c.id,
                      child: Text(c.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategoryId = value;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Low Stock'),
                selected: _showLowStockOnly,
                selectedColor:
                    colorScheme.error.withOpacity(0.2),
                onSelected: (value) {
                  setState(() {
                    _showLowStockOnly = value;
                  });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- PRODUCT TILE ---
  Widget _buildProductTile(BuildContext context, Product product) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
      ),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 50,
            height: 50,
            child: ProductImageWidget(
              imageUrl: product.imageUrl,
              fit: BoxFit.cover,
            ),
          ),
        ),
        title: Text(
          product.name,
          style: TextStyle(
              fontWeight: FontWeight.bold,
              color: colorScheme.primary),
        ),
        subtitle: Text(
          'Stock: ${product.stock}',
          style: TextStyle(
            color: product.stock <= 5
                ? colorScheme.error
                : colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon:
                  Icon(Icons.edit, color: colorScheme.primary),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        EditProductScreen(product: product),
                  ),
                );
              },
            ),
            IconButton(
              icon:
                  Icon(Icons.delete, color: colorScheme.error),
              onPressed: () =>
                  _confirmDelete(context, product),
            ),
          ],
        ),
      ),
    );
  }
}
