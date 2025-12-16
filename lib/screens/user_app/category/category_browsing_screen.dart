// screens/user_app/category/category_browsing_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../services/product_service.dart'; // Changed from CategoryService to ProductService for consistency
import '../../../models/category.dart';
import '../../../utils/constants.dart';
import 'category_product_list_screen.dart'; // <<< NEW IMPORT (Assuming you create this file next)

class CategoryBrowsingScreen extends StatelessWidget {
  const CategoryBrowsingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // VRO FIX: Get ColorScheme
    final colorScheme = Theme.of(context).colorScheme;
    // Watch the ProductService to get the list of categories (more robust than CategoryService)
    final productService = context.watch<ProductService>();
    final List<Category> categories = productService.categories;
    
    if (productService.isLoading && categories.isEmpty) {
       // VRO FIX: Use accent color for progress indicator
       return Center(child: CircularProgressIndicator(color: colorScheme.secondary));
    }
    
    if (categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // VRO FIX: Use muted onSurface color for the empty state
            Icon(Icons.category_outlined, size: 80, color: colorScheme.onBackground.withOpacity(0.5)),
            const SizedBox(height: kPadding),
            // VRO FIX: Use muted onSurface color for the empty state text
            Text('No categories found.', style: TextStyle(color: colorScheme.onBackground.withOpacity(0.5), fontSize: 16)),
          ],
        ),
      );
    }
    
    return GridView.builder(
      padding: const EdgeInsets.all(kPadding),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // Two columns
        childAspectRatio: 0.9, // Make items slightly taller than wide
        crossAxisSpacing: kPadding,
        mainAxisSpacing: kPadding,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return _buildCategoryCard(context, category);
      },
    );
  }

  // --- Category Card Widget (Dark Mode UPDATED) ---
  Widget _buildCategoryCard(BuildContext context, Category category) {
    final colorScheme = Theme.of(context).colorScheme; // VRO FIX: Get ColorScheme
    
    return InkWell(
      onTap: () {
        // Navigate to the product list for the tapped category
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (ctx) => CategoryProductListScreen(category: category),
          ),
        );
      },
      child: Card(
        // VRO FIX: Use theme surface color for Card background
        color: colorScheme.surface,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kBorderRadius),
        ),
        child: Padding(
          padding: const EdgeInsets.all(kPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Display Category Icon/Image
              CircleAvatar(
                radius: 40,
                // VRO FIX: Use accent color with opacity for background
                backgroundColor: colorScheme.secondary.withOpacity(0.1),
                child: Icon(
                  _getCategoryIcon(category.name),
                  size: 40,
                  // VRO FIX: Use primary color for icon
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: kPadding),
              
              // Category Name
              Text(
                category.name,
                textAlign: TextAlign.center,
                style: TextStyle( // VRO FIX: TextStyle cannot be const
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  // VRO FIX: Use primary color for main text
                  color: colorScheme.primary,
                ),
              ),
              
              const SizedBox(height: 4),
              // Placeholder for item count
              Text(
                'View Products',
                style: TextStyle( // VRO FIX: TextStyle cannot be const
                  fontSize: 12,
                  // VRO FIX: Use muted onSurface color for hint text
                  color: colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Icon Helper (No Dark Mode changes needed here) ---
  IconData _getCategoryIcon(String name) {
    // Simple helper to match database names to material icons
    final lowerName = name.toLowerCase();
    if (lowerName.contains('fridge')) return Icons.kitchen_outlined;
    if (lowerName.contains('washing machine')) return Icons.local_laundry_service_outlined;
    if (lowerName.contains('ac')) return Icons.ac_unit_outlined;
    if (lowerName.contains('tv')) return Icons.tv_outlined;
    return Icons.widgets_outlined;
  }
}
