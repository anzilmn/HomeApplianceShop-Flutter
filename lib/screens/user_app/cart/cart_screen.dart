// screens/user_app/cart/cart_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../services/cart_service.dart';
import '../../../models/cart_item.dart';
import '../../../utils/constants.dart';
import 'checkout_screen.dart';
// *** NEW IMPORT ***
import '../../../widgets/product_image_widget.dart'; // Import to handle image display correctly

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch the CartService to rebuild when cart content changes
    final cartService = context.watch<CartService>();
    final colorScheme = Theme.of(context).colorScheme; // VRO FIX: Get ColorScheme

    return Scaffold(
      // VRO FIX: Use theme background color
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        // VRO FIX: Use primary color for AppBar background
        backgroundColor: colorScheme.primary,
        // VRO FIX: Use black foreground color
        foregroundColor: Colors.black, 
        title: const Text('Your Shopping Cart'),
        centerTitle: false,
        actions: [
          if (cartService.itemCount > 0)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () => _confirmClearCart(context, cartService),
              tooltip: 'Clear Cart',
            ),
        ],
      ),

      // If cart is empty, show a message
      body: cartService.itemCount == 0
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // VRO FIX: Use theme primary color for icon
                  Icon(Icons.remove_shopping_cart, size: 80, color: colorScheme.primary),
                  const SizedBox(height: 16),
                  // VRO NOTE: Text styles should inherit from the theme (which is dark-mode aware)
                  Text('Your cart is empty!', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text('Start browsing our appliances.', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            )
          : Column(
              children: [
                // 1. List of Cart Items
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: kPadding),
                    itemCount: cartService.itemCount,
                    itemBuilder: (context, index) {
                      return CartItemTile(item: cartService.cartItems[index]);
                    },
                  ),
                ),

                // 2. Cart Summary and Checkout Button
                _buildCartSummary(context, cartService),
              ],
            ),
    );
  }

  // --- Utility method to confirm clearing the cart (UPDATED) ---
  void _confirmClearCart(BuildContext context, CartService cartService) {
    final colorScheme = Theme.of(context).colorScheme; // VRO FIX: Get ColorScheme

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        // VRO FIX: Use theme colors for AlertDialog elements
        backgroundColor: colorScheme.surface,
        title: Text('Clear Cart', style: TextStyle(color: colorScheme.onSurface)),
        content: Text('Are you sure you want to remove all items from your cart?', style: TextStyle(color: colorScheme.onSurface.withOpacity(0.8))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            // VRO FIX: Use theme primary color for "Cancel"
            child: Text('Cancel', style: TextStyle(color: colorScheme.primary)),
          ),
          ElevatedButton(
            onPressed: () {
              cartService.clearCart();
              Navigator.of(ctx).pop();
            },
            // VRO FIX: Set button colors for contrast (Red background, white/light text)
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Clear'), // Text color is now set by styleFrom foregroundColor
          ),
        ],
      ),
    );
  }

  // --- Widget for Cart Summary (Bottom Card) (UPDATED) ---
  Widget _buildCartSummary(BuildContext context, CartService cartService) {
    final colorScheme = Theme.of(context).colorScheme; // VRO FIX: Get ColorScheme

    return Container(
      padding: const EdgeInsets.all(kPadding),
      decoration: BoxDecoration(
        // VRO FIX: Use theme surface color for the background
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            // VRO FIX: Use darker shadow for visibility
            color: Colors.black.withOpacity(0.5),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(kBorderRadius)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Subtotal Row
          _summaryRow(context, 'Subtotal (${cartService.totalQuantity} items):', cartService.subtotal),
          const SizedBox(height: 8),

          // Shipping Row
          _summaryRow(context, 'Shipping:', CartService.shippingFee),
          // VRO FIX: Use onSurface for divider color
          Divider(color: colorScheme.onSurface.withOpacity(0.5), height: 20),

          // Total Row (Premium Highlight)
          _summaryRow(
            context,
            'Order Total:',
            cartService.totalAmount,
            isTotal: true,
          ),
          const SizedBox(height: kPadding),

          // Checkout Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const CheckoutScreen()),
                );
              },
              // VRO FIX: Use onAccent color for icon (e.g., black on orange)
              icon: Icon(Icons.arrow_forward_rounded, color: colorScheme.onSecondary),
              label: Text(
                'Proceed to Checkout', 
                // VRO FIX: Use onAccent color for text
                style: TextStyle(fontSize: 18, color: colorScheme.onSecondary)
              ),
              style: ElevatedButton.styleFrom(
                // VRO FIX: Use accent color for button background
                backgroundColor: colorScheme.secondary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(kBorderRadius),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper for Summary Rows (UPDATED) ---
  Widget _summaryRow(BuildContext context, String title, double amount, {bool isTotal = false}) {
    final colorScheme = Theme.of(context).colorScheme; // VRO FIX: Get ColorScheme

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTotal ? 20 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            // VRO FIX: Use onSurface color for text
            color: isTotal ? colorScheme.onSurface : colorScheme.onSurface.withOpacity(0.8),
          ),
        ),
        Text(
          '\$${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: isTotal ? 20 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            // VRO FIX: Use accent color for total, onSurface for others
            color: isTotal ? colorScheme.secondary : colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

// --- Widget for individual Cart Item in the List (UPDATED) ---

class CartItemTile extends StatelessWidget {
  final CartItem item;

  const CartItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final cartService = Provider.of<CartService>(context, listen: false);
    final colorScheme = Theme.of(context).colorScheme; // VRO FIX: Get ColorScheme
    final isStockAvailable = item.product.stock > item.quantity;

    final String? imageUrl = item.product.imageUrl;
    final bool isNetworkUrlValid = imageUrl != null && imageUrl.isNotEmpty && !imageUrl.startsWith('file://');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kPadding, vertical: 8.0),
      child: Card(
        // VRO FIX: Use theme surface color for Card background
        color: colorScheme.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kBorderRadius)),
        child: Padding(
          padding: const EdgeInsets.all(kPadding / 2),
          child: Row(
            children: [
              // 1. Image Placeholder
              Container(
                width: 70,
                height: 70,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  // VRO FIX: Use theme background color for image placeholder background
                  color: colorScheme.background,
                  borderRadius: BorderRadius.circular(kBorderRadius / 2),
                ),
                // *** UPDATED IMAGE WIDGET IMPLEMENTATION ***
                child: isNetworkUrlValid
                    ? ProductImageWidget(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                      )
                    : Center(
                        // VRO FIX: Use theme primary color for placeholder icon
                        child: Icon(Icons.microwave_outlined, size: 30, color: colorScheme.primary),
                      ),
                // *******************************************
              ),
              const SizedBox(width: kPadding),

              // 2. Product Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      // VRO FIX: Use onSurface for text color
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: colorScheme.onSurface),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // VRO FIX: Use muted onSurface for unit price
                    Text('\$${item.price.toStringAsFixed(2)} per unit', style: TextStyle(color: colorScheme.onSurface.withOpacity(0.6))),
                    if (!isStockAvailable)
                      const Padding(
                        padding: EdgeInsets.only(top: 4.0),
                        child: Text('Max stock reached!', style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
              ),

              // 3. Quantity Controls and Subtotal
              Column(
                children: [
                  // Quantity Controls
                  Container(
                    decoration: BoxDecoration(
                      // VRO FIX: Use onSurface border for dark mode
                      border: Border.all(color: colorScheme.onSurface.withOpacity(0.3)),
                      borderRadius: BorderRadius.circular(kBorderRadius),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Decrease Button
                        IconButton(
                          icon: const Icon(Icons.remove, size: 20),
                          // VRO FIX: Use onSurface for icon color
                          color: colorScheme.onSurface,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                          onPressed: () => cartService.decreaseQuantity(item.productId),
                        ),

                        // Quantity Display
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          // VRO FIX: Use onSurface for quantity text color
                          child: Text(item.quantity.toString(), style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
                        ),

                        // Increase Button
                        IconButton(
                          icon: const Icon(Icons.add, size: 20),
                          // VRO FIX: Use onSurface for icon color, disable color logic for `onPressed: null`
                          color: isStockAvailable ? colorScheme.onSurface : Colors.grey,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                          onPressed: isStockAvailable
                              ? () => cartService.addToCart(item.product, 1)
                              : null, // Disable if max stock is reached
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Subtotal Price
                  Text(
                    '\$${item.subTotal.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      // VRO FIX: Use accent color for price
                      color: colorScheme.secondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
