// screens/user_app/category/category_product_list_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/category.dart';
import '../../../services/product_service.dart';
import '../../../utils/constants.dart';
import '../../../widgets/product_card.dart';
import '../../../models/product.dart'; // <<< Ensure Product model is imported for the list type

class CategoryProductListScreen extends StatefulWidget {
  final Category category;

  const CategoryProductListScreen({super.key, required this.category});

  @override
  State<CategoryProductListScreen> createState() => _CategoryProductListScreenState();
}

class _CategoryProductListScreenState extends State<CategoryProductListScreen> {
  
  // This screen will manage its own loading state for the specific category products
  bool _isLoading = true;
  // Initialize with a proper type, assuming 'Product' model is available
  List<Product> _categoryProducts = []; 

  @override
  void initState() {
    super.initState();
    // Fetch products specific to this category when the screen loads
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    // Get the ProductService instance
    final productService = Provider.of<ProductService>(context, listen: false);
    
    setState(() {
      _isLoading = true;
    });

    try {
      // Call the service method to fetch filtered products
      final products = await productService.getProductsByCategoryId(widget.category.id);
      
      setState(() {
        _categoryProducts = products;
        _isLoading = false;
      });
    } catch (e) {
      print('Error fetching products for category ${widget.category.name}: $e');
      setState(() {
        _isLoading = false;
        // Optionally show an error message
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // VRO FIX: Get ColorScheme
    final colorScheme = Theme.of(context).colorScheme;
        
    return Scaffold(
      // VRO FIX: Use theme background color
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        // VRO FIX: Use primary color for AppBar background
        backgroundColor: colorScheme.primary,
        // VRO FIX: Use black foreground color
        foregroundColor: Colors.black, 
        title: Text(widget.category.name), // Title is the category name
      ),
      body: _isLoading
        // VRO FIX: Use accent color for progress indicator
        ? Center(child: CircularProgressIndicator(color: colorScheme.secondary))
        : _categoryProducts.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // VRO FIX: Use muted onSurface color for the empty state icon
                    Icon(
                      Icons.sentiment_dissatisfied_outlined, 
                      size: 60, 
                      color: colorScheme.onBackground.withOpacity(0.5)
                    ),
                    const SizedBox(height: kPadding),
                    Text(
                      'No products found in the ${widget.category.name} category.',
                      // VRO FIX: Use muted onSurface color for the empty state text
                      style: TextStyle(
                        fontSize: 16, 
                        color: colorScheme.onBackground.withOpacity(0.5)
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            : GridView.builder(
                padding: const EdgeInsets.all(kPadding),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // Two items per row
                  childAspectRatio: 0.75, // Aspect ratio for card height
                  crossAxisSpacing: kPadding,
                  mainAxisSpacing: kPadding,
                ),
                itemCount: _categoryProducts.length,
                itemBuilder: (context, index) {
                  final product = _categoryProducts[index];
                  return ProductCard(product: product);
                },
              ),
    );
  }
}
