import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/constants.dart';
import '../services/cart_service.dart';
import '../screens/user_app/cart/cart_screen.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showCart;
  final bool showBackButton;
  final VoidCallback? onSearch;
  final double titleFontSize; // <-- Added parameter

  const CustomAppBar({
    super.key,
    required this.title,
    this.showCart = true,
    this.showBackButton = true,
    this.onSearch,
    this.titleFontSize = 16, // default font size
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final cartService = context.watch<CartService>();
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    final cartItemCount = cartService.totalQuantity;

    return AppBar(
      title: Text(
        title,
        style: TextStyle(
          // Set title color based on dark/light mode
          color: brightness == Brightness.dark
              ? Colors.black
              : colorScheme.onPrimary,
          fontWeight: FontWeight.bold,
          fontSize: titleFontSize, // <-- Apply the font size here
        ),
      ),
      automaticallyImplyLeading: showBackButton,
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      actions: [
        if (onSearch != null)
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: onSearch,
            tooltip: 'Search',
          ),
        if (showCart)
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const CartScreen(),
                    ),
                  );
                },
                tooltip: 'Shopping Cart',
              ),
              if (cartItemCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: colorScheme.secondary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      cartItemCount.toString(),
                      style: TextStyle(
                        color: colorScheme.onSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        const SizedBox(width: 8),
      ],
    );
  }
}
