// screens/user_app/home/product_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/product.dart';
import '../../../services/cart_service.dart';
import '../../../utils/constants.dart';
import '../../../widgets/custom_app_bar.dart';
import '../../../widgets/product_image_widget.dart'; // <<< NEW IMPORT

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  void _incrementQuantity() {
    setState(() {
      // Stock check: Don't exceed available stock
      if (_quantity < widget.product.stock) {
        _quantity++;
      } else {
        // VRO FIX: Use theme colors for SnackBar background/text
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Maximum stock (${widget.product.stock}) reached.',
              style: const TextStyle(color: Colors.black),
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    });
  }

  void _decrementQuantity() {
    setState(() {
      if (_quantity > 1) {
        _quantity--;
      }
    });
  }

  void _addToCart(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    if (widget.product.stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This item is currently out of stock.',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    final responseMessage = context.read<CartService>().addToCart(widget.product, _quantity);
    final isSuccess = responseMessage.contains('Success');
    
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isSuccess
            ? '$_quantity x ${widget.product.name} added to cart!' 
            : responseMessage,
          style: TextStyle(color: isSuccess ? colorScheme.onPrimary : Colors.black),
        ),
        backgroundColor: isSuccess ? colorScheme.primary : Colors.orange,
      ),
    );
    
    setState(() {
      _quantity = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: CustomAppBar(title: widget.product.name, showBackButton: true, showCart: true),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 300,
                  width: double.infinity,
                  color: colorScheme.surface,
                  child: ProductImageWidget(
                    imageUrl: widget.product.imageUrl,
                    fit: BoxFit.cover,
                  ),
                ),
                
                Padding(
                  padding: const EdgeInsets.all(kPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '\$${widget.product.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: colorScheme.secondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.product.name,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onBackground,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      Text(
                        'Description',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorScheme.onBackground),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.product.description,
                        style: TextStyle(fontSize: 16, color: colorScheme.onBackground.withOpacity(0.8)),
                      ),
                      const SizedBox(height: 20),
                      
                      Text(
                        'Stock: ${widget.product.stock > 0 ? widget.product.stock : 'Out of Stock'}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: widget.product.stock < 5 && widget.product.stock > 0 
                            ? Colors.orange 
                            : (widget.product.stock > 0 ? colorScheme.onBackground : Colors.red),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomActionPanel(context),
          ),
        ],
      ),
    );
  }
  
  Widget _buildBottomActionPanel(BuildContext context) {
    final bool isInStock = widget.product.stock > 0;
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      padding: const EdgeInsets.all(kPadding),
      decoration: BoxDecoration( 
        color: colorScheme.surface,
        boxShadow: [ 
          BoxShadow(
            color: Colors.black.withOpacity(0.5), 
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, -3), 
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            decoration: BoxDecoration(
              color: colorScheme.background,
              borderRadius: BorderRadius.circular(kBorderRadius),
              border: Border.all(color: Colors.grey.shade700),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min, 
              children: [
                IconButton(
                  icon: const Icon(Icons.remove, size: 20),
                  onPressed: isInStock ? _decrementQuantity : null,
                  color: isInStock ? colorScheme.onBackground : Colors.grey,
                ),
                Text(
                  _quantity.toString(),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorScheme.onBackground),
                ),
                IconButton(
                  icon: const Icon(Icons.add, size: 20),
                  onPressed: isInStock ? _incrementQuantity : null,
                  color: isInStock ? colorScheme.onBackground : Colors.grey,
                ),
              ],
            ),
          ),
          const SizedBox(width: kPadding),
          
          Expanded(
            child: ElevatedButton.icon(
              onPressed: isInStock ? () => _addToCart(context) : null,
              icon: Icon(Icons.shopping_cart_outlined, color: colorScheme.onSecondary),
              label: Text(
                isInStock ? 'Add to Cart' : 'Out of Stock',
                style: TextStyle(fontSize: 18, color: colorScheme.onSecondary),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: isInStock ? colorScheme.secondary : Colors.grey,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kBorderRadius)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
